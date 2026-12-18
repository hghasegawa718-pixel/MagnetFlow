package com.coretools.magnet;

import android.content.Context;
import android.util.Log;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import com.coretools.magnet.engine.CdpClient;
import com.coretools.magnet.engine.DigitAudioCnn;
import com.coretools.magnet.engine.DigitCnnOnnx;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/**
 * WebView + CDP automatic solver for PikPak Tencent Tianyu audio captcha.
 *
 * Design (does not depend on PikPak's Vue frontend, which fails to mount on
 * WebView 83 because ES2021 APIs like WeakRef are missing):
 *  1) Plain HTTP call to captcha/init with a captured captcha_sign triple and
 *     action=POST:/v1/auth/verification -> returns the txCaptcha.html url.
 *  2) WebView loads mypikpak.com only to provide a correct parent origin.
 *  3) CDP injects an iframe pointing at that url.
 *  4) CDP operates inside the iframe execution context: click checkbox,
 *     switch to accessibility mode, read audio, fill digits, click confirm.
 *     The confirm click MUST use CDP Input.dispatchMouseEvent because
 *     JS click produces isTrusted=false which Tianyu rejects.
 *  5) Network events give errorCode / ticket.
 */
/** 无界面版 PikpakRegActivity：不建窗口/不 setContentView，全部跑离屏 WebView。 */
public final class HeadlessFlow {

    private static final String TAG = "HeadlessFlow";
    private static volatile Context sApp;
    private static volatile HeadlessFlow sInst;
    public static volatile boolean sRunning;
    /** 最近一次 captcha/init 被限流（HTTP 409 too frequent）的时间；0=没遇到。 */
    public static volatile long sRateLimitedAt = 0;
    private static volatile WebView sWv;
    private static volatile String sProxyIn = null;
    private static volatile String sEmailIn = null;
    private static volatile String sSignDevIn = null;
    private static volatile String sSignTsIn = null;
    private static volatile String sSignValIn = null;

    public static volatile String sTicket = null;
    public static volatile String sRandstr = null;
    public static volatile String sError = null;
    public static volatile String sLog = "";
    public static volatile CountDownLatch sDone = new CountDownLatch(1);
    public static volatile String sAccessToken = null;
    public static volatile String sRefreshToken = null;
    public static volatile String sUserId = null;
    public static volatile String sEmail = null;
    public static volatile String sPassword = null;
    public static volatile String sStage = "";
    /** auth/verification 返回的 is_user：true=邮箱已注册，false=可注册 */
    public static volatile Boolean sIsUser = null;
    /** 最后一次错误码（用于上层判断 4024 IP 限制 / 4002 captcha / 10 太频繁）*/
    public static volatile String sLastError = null;

    /** 全方位静音：媒体元素、autoplay、AudioContext、Audio() 全压到 0。 */
    static final String MUTE_JS =
        "(function(){try{if(window.__MUTED)return 'already';window.__MUTED=1;}catch(e){}"
        + "var P=HTMLMediaElement.prototype;"
        + "var vd=Object.getOwnPropertyDescriptor(P,'volume'),md=Object.getOwnPropertyDescriptor(P,'muted');"
        + "var k=function(m){try{if(md&&md.set)md.set.call(m,true);else m.muted=true;}catch(e){}"
        + "try{if(vd&&vd.set)vd.set.call(m,0);else m.volume=0;}catch(e){}"
        + "try{m.setAttribute('muted','')}catch(e){}};"
        // 把属性换成「永远 0/永远静音」，但 setter 仍写回原生 0，避免自己设不进去
        + "try{if(vd&&vd.set)Object.defineProperty(P,'volume',{configurable:true,"
        + "get:function(){return 0},set:function(v){try{vd.set.call(this,0)}catch(e){}}});"
        + "if(md&&md.set)Object.defineProperty(P,'muted',{configurable:true,"
        + "get:function(){return true},set:function(v){try{md.set.call(this,true)}catch(e){}}});}catch(e){}"
        // play() 先静音再放
        + "try{var op=P.play;P.play=function(){k(this);try{return op.apply(this,arguments)}catch(e){return Promise.resolve()}}}catch(e){}"
        // autoplay / src 赋值时立刻静音
        + "try{var sa=P.setAttribute;P.setAttribute=function(n,v){try{if(/^(autoplay|src|srcobject)$/i.test(n))k(this)}catch(e){};return sa.apply(this,arguments)}}catch(e){}"
        // 新建媒体元素即静音
        + "try{var ce=document.createElement;document.createElement=function(t){var e=ce.apply(document,arguments);"
        + "try{if(/^(audio|video)$/i.test(String(t)))k(e)}catch(x){}return e}}catch(e){}"
        + "try{var ao=window.Audio;if(ao){window.Audio=function(){var e=ao.apply(this,arguments);k(e);return e};"
        + "window.Audio.prototype=ao.prototype}}catch(e){}"
        // WebAudio 输出压 0
        + "try{var AC=window.AudioContext||window.webkitAudioContext;if(AC){var oc=AC.prototype.createGain;"
        + "AC.prototype.createGain=function(){var g=oc.apply(this,arguments);try{g.gain.value=0}catch(e){}return g};"
        + "var origC=AC.prototype.createOscillator;"
        + "var gd=Object.getOwnPropertyDescriptor(AC.prototype,'destination');"
        + "if(gd&&gd.get)Object.defineProperty(AC.prototype,'destination',{configurable:true,get:function(){"
        + "var d=gd.get.call(this);try{var g=this.createGain();g.gain.value=0;g.connect(d);return g}catch(e){return d}}});"
        + "}}catch(e){}"
        // 已有 + 后插入的元素一律静音
        + "try{Array.prototype.forEach.call(document.querySelectorAll('audio,video'),k)}catch(e){}"
        + "try{new MutationObserver(function(ms){for(var i=0;i<ms.length;i++){var ns=ms[i].addedNodes||[];"
        + "for(var j=0;j<ns.length;j++){var n=ns[j];if(!n||!n.tagName)continue;"
        + "if(/^(AUDIO|VIDEO)$/i.test(n.tagName))k(n);"
        + "else if(n.querySelectorAll)Array.prototype.forEach.call(n.querySelectorAll('audio,video'),k)}}})"
        + ".observe(document.documentElement||document,{childList:true,subtree:true})}catch(e){}"
        + "return 'muted'})()";

    /** 静音探针：造一个媒体元素，回报原生 volume/muted 是否真被压住。 */
    static final String MUTE_PROBE =
        "(function(){try{var a=document.createElement('audio');a.src='data:audio/mpeg;base64,';"
        + "a.setAttribute('autoplay','');document.body.appendChild(a);"
        + "try{a.play()}catch(e){}"
        + "var r='v='+a.volume+' muted='+a.muted+' attr='+a.hasAttribute('muted')+' paused='+a.paused;"
        + "try{a.pause();a.removeAttribute('src');a.load();a.parentNode.removeChild(a)}catch(x){}"
        + "return r;"
        + "}catch(e){return 'probe err '+e}})()";

    /** WebView 用 UA_HTTP（页面渲染需要 Mozilla 特征）。 */
    private static final String UA_WEB =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) "
            + "Chrome/131.0.0.0 Safari/537.36";

    /** ★★★ 纯 HTTP 请求用 UA_HTTP。
     *  逆向自 APK La/a/a/h/d;->b() + XbaseApiClientOption.clientVersion：
     *    "ANDROID-" + packageName + "/" + clientVersion + " " + packageName
     *  实测：用 Mozilla 会被服务端判定为浏览器并拒绝带 client_secret 的请求
     *  （403 permission_denied "[Danger] Please Do Not Save Your client_secret in browser"）。*/
    private static final String PKG_NAME = "com.pikcloud.pikpak";
    private static final String SDK_CLIENT_VER = "1.0.13.101400";
    private static final String UA_HTTP =
            "ANDROID-" + PKG_NAME + "/" + SDK_CLIENT_VER + " " + PKG_NAME;

    // Verified captcha/init triple (captured from Playwright, replay returned 200)
    private static final String CAP_CID = "YUMx5nI8ZU8Ap8pm";
    private static final String CAP_DEV = "9e1bfb60bbe64e7bb2df6358614e3ef3";
    private static final String CAP_TS = "1796723984813";
    private static final String CAP_SIGN = "3ffa1569f0cfb38b2216bb40c77e8bc7";
    private static final String CAP_VER = "undefined";
    private static final String CAP_SECRET = "1NIH5R1IEe2pAxZE3hv3uA";
    /** APK 里 ReviewActivity 的真实回调 scheme（base64 eGxhY2NzZGswMTov... 解出） */
    private static final String RV_REDIRECT_URI =
            "xlaccsdk01://xbase.cloud/callback?state=harbor";
    private static final String CAP_PKG = "drive.mypikpak.com";

    private final StringBuilder logBuf = new StringBuilder();
    private java.net.Proxy netProxy = java.net.Proxy.NO_PROXY;
    private volatile String mDev = null;
    private volatile String mTs = null;
    private volatile String mSign = null;
    private volatile String mInitToken = null;

    /** SharedPreferences 里的 deviceId 键（复刻 APK 的 "xl-acc-device-id"）。 */
    private static final String SP_NAME = "pikpak_dev";
    private static final String SP_DEVICE_ID = "xl-acc-device-id";
    private static final String SP_DEVICESIGN = "xl-acc-devicesign";

    /** 当前 deviceId：内存 > SharedPreferences > APK 抓包常量。 */
    private String maskEmail(String e) {
        if (e == null || e.length() < 4) return "***";
        int at = e.indexOf('@');
        if (at <= 0) return e.substring(0, 1) + "***";
        return e.substring(0, Math.min(3, at)) + "***" + e.substring(at);
    }

    private String shortDev() {
        try {
            String d = curDev();
            return d == null ? "" : (d.length() > 8 ? d.substring(0, 8) : d);
        } catch (Throwable t) { return ""; }
    }

    private String curDev() {
        if (mDev != null) return mDev;
        try {
            android.content.SharedPreferences sp =
                    sApp.getSharedPreferences(SP_NAME, Context.MODE_PRIVATE);
            String saved = sp.getString(SP_DEVICE_ID, null);
            if (saved != null && saved.length() == 32) {
                mDev = saved;
                L("deviceId from SP: " + saved);
                return saved;
            }
        } catch (Throwable ignored) { }
        return CAP_DEV;
    }

    /**
     * 计算 devicesign（第 40 轮逆向：SHA-1 → hex40 → MD5 → "div101." + deviceId + hex32）。
     * 见 {@code cred/PikpakDeviceSign.java}。
     */
    private String curDeviceSign() {
        String dev = curDev();
        String sign = com.coretools.magnet.cred.PikpakDeviceSign.compute(dev);
        if (sign != null) {
            L("devicesign len=" + sign.length() + " = " + sign);
        }
        return sign;
    }

    /**
     * 持久化 deviceId（模拟 APK：首次启动生成后写 SP，后续复用）。
     * 传 null 或空串表示清空（换设备身份）。
     */
    private void saveDeviceId(String deviceId) {
        try {
            android.content.SharedPreferences sp =
                    sApp.getSharedPreferences(SP_NAME, Context.MODE_PRIVATE);
            android.content.SharedPreferences.Editor e = sp.edit();
            if (deviceId == null || deviceId.length() == 0) {
                e.remove(SP_DEVICE_ID).remove(SP_DEVICESIGN);
                mDev = null;
                L("deviceId CLEARED (换设备身份)");
            } else {
                e.putString(SP_DEVICE_ID, deviceId);
                String ds = com.coretools.magnet.cred.PikpakDeviceSign.compute(deviceId);
                if (ds != null) e.putString(SP_DEVICESIGN, ds);
                mDev = deviceId;
                L("deviceId SAVED: " + deviceId);
            }
            e.apply();
        } catch (Throwable t) {
            L("saveDeviceId err " + t);
        }
    }

    /** 生成一个新的 deviceId（32 hex，模拟 APK 的 md5 结果格式）。 */
    private static String newDeviceId() {
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("MD5");
            String seed = android.os.Build.FINGERPRINT + "|" + android.os.Build.SERIAL
                    + "|" + System.nanoTime() + "|" + Math.random();
            byte[] d = md.digest(seed.getBytes("UTF-8"));
            return com.coretools.magnet.cred.PikpakDeviceSign.hexLower(d);
        } catch (Throwable t) {
            return CAP_DEV;
        }
    }
    private String curTs() { return mTs != null ? mTs : CAP_TS; }
    private String curSign() { return mSign != null ? mSign : CAP_SIGN; }


    private void L(String s) {
        Log.i(TAG, s);
        logBuf.append(s).append('\n');
        sLog = logBuf.toString();
    }


    /**
     * 这里原来会把系统媒体流静音（ADJUST_MUTE），补号结束再 UNMUTE。
     *
     * <p>已停用：用户反馈「一下载音量就被调到 0」。原因是 mute 之后的恢复
     * 只写在 runFlow 的 finally 里 —— 流程被中断、进程被回收、或用户中途
     * 杀掉任务时，finally 不执行，系统音量就永远停在 0。
     * 音量是用户的系统状态，程序不该动它。
     */
    private static void muteMedia() {
        Log.i(TAG, "muteMedia skipped（不再修改系统音量）");
    }

    private static void unmuteMedia() {
        // 不做任何事：既不再静音，也不强行改回某个值。
    }

    /** 入口：后台线程跑整条注册链，不显示任何界面。 */
    public static void start(final Context ctx) {
        start(ctx, null, null, null, null, null);
    }

    public static void start(final Context ctx, String proxy, String email,
                             String signDev, String signTs, String signVal) {
        if (sRunning) { Log.i(TAG, "already running, skip"); return; }
        sApp = ctx.getApplicationContext();
        sProxyIn = proxy; sEmailIn = email;
        sSignDevIn = signDev; sSignTsIn = signTs; sSignValIn = signVal;
        sTicket = null; sRandstr = null; sError = null; sLog = "";
        sAccessToken = null; sRefreshToken = null; sUserId = null;
        sIsUser = null; sLastError = null;
        sDone = new CountDownLatch(1);
        sStage = "";
        sInst = new HeadlessFlow();
        sRunning = true;
        // 不再静音系统媒体流（见 muteMedia 注释）
        new android.os.Handler(android.os.Looper.getMainLooper()).post(new Runnable() {
            public void run() {
                try {
                    WebView.setWebContentsDebuggingEnabled(true);
                    WebView wv = new WebView(sApp);
                    wv.getSettings().setJavaScriptEnabled(true);
                    wv.getSettings().setUserAgentString(UA_WEB);
                    wv.getSettings().setDomStorageEnabled(true);
                    wv.getSettings().setMediaPlaybackRequiresUserGesture(true);
                    wv.setSoundEffectsEnabled(false);
                    wv.setWebViewClient(new WebViewClient() {
                        @Override public void onPageFinished(WebView v, String url) {
                            Log.i(TAG, "pageFinished " + url);
                        }
                    });
                    wv.measure(android.view.View.MeasureSpec.makeMeasureSpec(1080, android.view.View.MeasureSpec.EXACTLY),
                            android.view.View.MeasureSpec.makeMeasureSpec(1920, android.view.View.MeasureSpec.EXACTLY));
                    wv.layout(0, 0, 1080, 1920);
                    // 不再 addView 到 WindowManager：清单没声明 SYSTEM_ALERT_WINDOW，
                    // TYPE_APPLICATION_OVERLAY 必然 BadTokenException。
                    // evaluateJavascript 在未 attach 的 WebView 上同样能执行，
                    // 之前的 null 是 await 超时，不是没跑。
                    sWv = wv;
                    wv.loadUrl("https://mypikpak.com/zh-CN");
                    L2("offscreen WebView ready");
                } catch (Throwable t) {
                    sError = String.valueOf(t);
                    L2("webview init err " + t);
                    sDone.countDown();
                }
            }
        });
        new Thread(new Runnable() {
            public void run() {
                try {
                    sInst.runFlow();
                } catch (Exception e) {
                    sError = String.valueOf(e);
                    L2("FATAL " + e);
                    Log.e(TAG, "fatal", e);
                } finally {
                    sRunning = false;
                    unmuteMedia();
                    sDone.countDown();
                }
            }
        }, "headless-flow").start();
    }

    private static void L2(String s) { Log.i(TAG, s); }

    private void runFlow() throws Exception {
        // Proxy must be set on a worker thread (await() on main thread causes ANR on MIUI)
        String proxySpec = sProxyIn;
        if (proxySpec != null && proxySpec.contains(":")) {
            try {
                String[] parts = proxySpec.split(":");
                androidx.webkit.ProxyConfig cfg = new androidx.webkit.ProxyConfig.Builder()
                        .addProxyRule("http://" + parts[0] + ":" + parts[1]).build();
                final CountDownLatch ready = new CountDownLatch(1);
                androidx.webkit.ProxyController.getInstance().setProxyOverride(cfg,
                        new java.util.concurrent.Executor() {
                            public void execute(Runnable c) { new android.os.Handler(android.os.Looper.getMainLooper()).post(c); }
                        },
                        new Runnable() { public void run() { ready.countDown(); } });
                boolean ok = ready.await(10, TimeUnit.SECONDS);
                netProxy = new java.net.Proxy(java.net.Proxy.Type.HTTP,
                        new java.net.InetSocketAddress(parts[0], Integer.parseInt(parts[1])));
                L("proxy=" + proxySpec + " ok=" + ok + " netProxy=" + netProxy);
            } catch (Throwable t) {
                L("proxy set failed: " + t);
            }
        }
        Thread.sleep(3000);

        String email = sEmailIn;
        if (email == null || email.length() == 0) {
            try {
                email = new com.coretools.magnet.cred.TempTfMail(netProxy).createOutlook();
                L("tempMailbox=" + email);
            } catch (Exception me) {
                L("tempMailbox err " + me);
            }
            if (email == null || email.length() == 0) {
                email = "probe" + (System.currentTimeMillis() % 1000000) + "@euploading.com";
            }
        }
        L("email=" + email);
        sEmail = email;

        // Fresh sign passed in from the launcher (avoids the short-lived captcha_sign problem)
        String xiDev = sSignDevIn;
        String xiTs = sSignTsIn;
        String xiSign = sSignValIn;
        if (xiDev != null && xiDev.length() > 8) mDev = xiDev;

        if (xiTs != null && xiTs.length() > 5) mTs = xiTs;
        if (xiSign != null && xiSign.length() > 20) mSign = xiSign;
        L("sign source: dev=" + curDev() + " ts=" + curTs()
                + " sign=" + curSign().substring(0, Math.min(12, curSign().length())) + "...");

        final String PWD = "PkTest12345@2026";
        sPassword = PWD;
        // txUrl is resolved later: if PikPak's Vue mounted (modern WebView), we drive the UI
        // instead of constructing captcha/init ourselves.
        String txUrl = null;

        // Connect to main target with retry (page may still be loading)
        CdpClient cdp = null;
        String mainWs = null;
        for (int attempt = 0; attempt < 6 && cdp == null; attempt++) {
            mainWs = findPageTarget();
            if (mainWs == null) {
                L("attempt " + attempt + ": no target, wait");
                Thread.sleep(2000);
                continue;
            }
            // webview_devtools_remote 的 backlog 只有 1，findPageTarget 自己刚用过一次连接，
            // 立刻 connect 会 EAGAIN（Try again）。等它回收再连。
            Thread.sleep(1500);
            try {
                CdpClient c = CdpClient.connect();
                c.websocketHandshake(mainWs);
                c.call("Runtime.enable", null);
                c.call("Page.enable", null);
                try {
                    JSONObject mp = new JSONObject();
                    mp.put("source", MUTE_JS);
                    c.call("Page.addScriptToEvaluateOnNewDocument", mp);
                    L("mute script registered");
                } catch (Throwable t) { L("mute register err " + t); }
                cdp = c;
                L("cdp connected (attempt " + attempt + ") target=" + mainWs);
            } catch (Exception e) {
                L("attempt " + attempt + " handshake fail: " + e);
                // abstract socket 的 backlog 只有 1，上一次失败的连接要几秒才回收。
                // 2 秒不够，会连续 EAGAIN；这里拉到 4 秒。
                Thread.sleep(4000);
            }
        }
        // CDP 握手在这台机器上会抛 IOException("Try again")（abstract socket
        // backlog 已满），不再当成致命错误：eval() 会自动降级到
        // WebView.evaluateJavascript，注册流程照常走完。
        if (cdp == null) L("cdp unavailable -> evaluateJavascript fallback");

        try {
            JSONObject em = new JSONObject();
            em.put("width", 1280);
            em.put("height", 900);
            em.put("deviceScaleFactor", 1);
            em.put("mobile", false);
            cdp.call("Emulation.setDeviceMetricsOverride", em);
        } catch (Exception ignored) { }
        try { L("mute main -> " + value(cdp, -1, MUTE_JS)); } catch (Throwable t) { L("mute main err " + t); }
        Thread.sleep(1500);

        // Check whether PikPak's Vue app mounted on this WebView
        String vueState = value(cdp, -1,
                "(function(){var o=[];"
                + "o.push('hasWeakRef='+(typeof WeakRef));"
                + "o.push('header='+(document.querySelector('header')?'yes':'no'));"
                + "o.push('signUpIn='+(document.querySelector('.sign-up-in')?'yes':'no'));"
                + "o.push('app='+(document.querySelector('#app')?'yes:'+document.querySelector('#app').innerHTML.length:'no'));"
                + "o.push('btns='+document.querySelectorAll('button').length);"
                + "o.push('elems='+document.querySelectorAll('*').length);"
                + "var t=[...document.querySelectorAll('*')].filter(function(e){(e.innerText||'').trim()==='\u767b\u5f55/\u6ce8\u518c';});"
                + "o.push('loginText='+t.length);"
                + "return o.join(' ');})()");
        L("VUE " + vueState);
        boolean vueOk = false; // force Path B: HTTP captcha/init -> txCaptcha iframe -> CDP 天御求解

        L("vueOk=" + vueOk);

        if (vueOk) {
            // ---- Path A: Vue mounted -> drive the real UI ----
            L("Path A: driving UI");
            // open login dialog
            for (String label : new String[]{"登录/注册", "登录", "免费尝试"}) {
                jsClickText(cdp, label);
                Thread.sleep(2500);
                String hasEmail = value(cdp, -1, "!!document.querySelector('.icon-email')");
                if ("true".equals(hasEmail)) { L("dialog opened via " + label); break; }
            }
            jsClickSelector(cdp, -1, ".icon-email");
            Thread.sleep(3000);

            // Vue-controlled inputs ignore JS value assignment -> use CDP real input.
            String filled = "pending";
            for (int i = 0; i < 15; i++) {
                String has = value(cdp, -1,
                        "(function(){var e=document.querySelector('input[placeholder*=\u90ae\u7bb1]');"
                        + "var p=document.querySelector('input[type=password]');"
                        + "return (e?1:0)+','+(p?1:0);})()");
                if (has != null && has.startsWith("1,1")) { filled = "found"; break; }
                Thread.sleep(700);
            }
            L("inputs " + filled);

            // Focus via JS (coordinates can be off inside the dialog), then CDP insertText
            String fe = value(cdp, -1,
                    "(function(){var e=document.querySelector('input[placeholder*=\u90ae\u7bb1]');"
                    + "if(!e)return 'nil';e.focus();e.click();"
                    + "return (document.activeElement===e)?'focused':'notfocused';})()");
            L("emailFocus " + fe);
            Thread.sleep(400);
            int typed = typeTextViaCdp(cdp, email);
            L("email typed " + typed + "/" + email.length());
            Thread.sleep(600);

            String fp = value(cdp, -1,
                    "(function(){var p=document.querySelector('input[type=password]');"
                    + "if(!p)return 'nil';p.focus();p.click();"
                    + "return (document.activeElement===p)?'focused':'notfocused';})()");
            L("pwdFocus " + fp);
            Thread.sleep(400);
            int typed2 = typeTextViaCdp(cdp, "PkTest12345@2026");
            L("pwd typed " + typed2);
            Thread.sleep(600);
            String vals = value(cdp, -1,
                    "(function(){var e=document.querySelector('input[placeholder*=\u90ae\u7bb1]');"
                    + "var p=document.querySelector('input[type=password]');"
                    + "return 'e='+(e?e.value.length:-1)+' p='+(p?p.value.length:-1);})()");
            L("filled " + vals);
            Thread.sleep(800);
            // ⚠ 第 68 轮修复：改用 CDP Network 层拦请求体。
            // 原来 hook XMLHttpRequest.prototype.send —— 但 PikPak 用 fetch，
            // 所以 sigBody 永远是 0。Network.requestWillBeSent 不依赖 JS 框架，
            // 能拿到 request.postData（第 47 轮 Python gen_sign.py 就是这么做的）。
            try {
                JSONObject np = new JSONObject();
                np.put("maxTotalBufferSize", 10 * 1024 * 1024);
                np.put("maxResourceBufferSize", 5 * 1024 * 1024);
                cdp.call("Network.enable", np);
                L("Network.enable ok");
            } catch (Exception ne) {
                L("Network.enable err " + ne);
            }

            // Hook XHR BEFORE clicking login, so we can steal the fresh captcha_sign
            String sigHook = value(cdp, -1,
                    "(function(){try{"
                    + "if(window.__PK_SIG__)return 'already';"
                    + "window.__PK_SIG__=null;"
                    + "var XO=XMLHttpRequest.prototype.open;"
                    + "var XS=XMLHttpRequest.prototype.send;"
                    + "XMLHttpRequest.prototype.open=function(m,u){this.__u=u;return XO.apply(this,arguments);};"
                    + "XMLHttpRequest.prototype.send=function(b){"
                    + "  try{if((this.__u||'').indexOf('captcha/init')>=0&&b){window.__PK_SIG__=String(b);}}catch(e){}"
                    + "  return XS.apply(this,arguments);};"
                    // 同时 hook fetch（PikPak 实际用的）
                    + "if(window.fetch){var OF=window.fetch;"
                    + "window.fetch=function(a,b){try{"
                    + "  var u=typeof a==='string'?a:(a&&a.url)||'';"
                    + "  var bd=b&&b.body;"
                    + "  if(String(u).indexOf('captcha/init')>=0&&bd){window.__PK_SIG__=String(bd);}"
                    + "}catch(e){}return OF.apply(this,arguments);};}"
                    + "return 'hooked';}catch(e){return 'ERR:'+e;}})()");
            L("sigHook " + sigHook);

            jsClickText(cdp, "登录");
            Thread.sleep(6000);

            // Wait for PikPak to create the captcha iframe (correct structure -> renders fine)
            boolean iframeReady = false;
            for (int i = 0; i < 30; i++) {
                String n = value(cdp, -1,
                        "(function(){var fs=[].slice.call(document.querySelectorAll('iframe'));"
                        + "for(var i=0;i<fs.length;i++){var s=fs[i].src||'';"
                        + "if(s.indexOf('txCaptcha')>=0||s.indexOf('turing')>=0)return 'y';}return 'n';})()");
                if ("y".equals(n)) { iframeReady = true; L("captcha iframe created by PikPak at " + i + "s"); break; }
                Thread.sleep(1000);
            }
            if (!iframeReady) { L("WARN: PikPak did not create captcha iframe"); }

            // Steal the fresh captcha_sign that the page just sent
            // ⚠ 第 68 轮：优先从 CDP Network 事件拿（不受 JS 框架影响），
            // 退而用 JS hook 的 __PK_SIG__。
            String sigBody = null;
            java.util.List<JSONObject> netEvs = cdp.pumpEvents(400);
            for (JSONObject ev : netEvs) {
                String m = ev.optString("method", "");
                if (!"Network.requestWillBeSent".equals(m)) continue;
                JSONObject pp = ev.optJSONObject("params");
                JSONObject rq = pp == null ? null : pp.optJSONObject("request");
                if (rq == null) continue;
                String u = rq.optString("url", "");
                if (u == null || u.indexOf("captcha/init") < 0) continue;
                String pd = rq.optString("postData", "");
                if (pd != null && pd.length() > 10 && pd.indexOf("captcha_sign") >= 0) {
                    sigBody = pd;
                    L("NET_SIG captured len=" + pd.length());
                    break;
                }
            }
            if (sigBody == null) {
                sigBody = value(cdp, -1, "window.__PK_SIG__||''");
                L("sigBody(JS hook) len=" + (sigBody == null ? -1 : sigBody.length()));
            } else {
                L("sigBody(NET) len=" + sigBody.length());
            }
            if (sigBody != null && sigBody.startsWith("{")) {
                // ★★★ 第 68 轮：完整打印 PikPak 自己发的 captcha/init body，
                // 看它的 meta 里到底有哪些键（服务端校验 meta.VERIFICATION_EMAIL）
                L("SIG_BODY_FULL=" + sigBody);
                try {
                    JSONObject sj = new JSONObject(sigBody);
                    String dev = sj.optString("device_id", "");
                    JSONObject sm = sj.optJSONObject("meta");
                    if (sm != null) {
                        StringBuilder ksb = new StringBuilder();
                        java.util.Iterator<String> it = sm.keys();
                        while (it.hasNext()) {
                            String k = it.next();
                            ksb.append(k).append('=').append(sm.optString(k, "")).append("; ");
                        }
                        L("SIG_META_KEYS=" + ksb.toString());
                    }
                    L("SIG_ACTION=" + sj.optString("action", ""));
                    String ts2 = sm == null ? "" : sm.optString("timestamp", "");
                    String sg2 = sm == null ? "" : sm.optString("captcha_sign", "");
                    if (sg2.startsWith("1.")) sg2 = sg2.substring(2);
                    if (dev.length() > 8 && ts2.length() > 5 && sg2.length() > 20) {
                        mDev = dev; mTs = ts2; mSign = sg2;
                        L("FRESH_SIGN dev=" + dev + " ts=" + ts2 + " sign=" + sg2);
                    }
                } catch (Exception se) { L("sig parse err " + se); }
            }

            // Now hijack that iframe: swap src to the verification-action url
            String txUrlA = fetchTxCaptchaUrl(email);
            if (txUrlA == null) { sError = "captcha/init(verification) failed"; return; }
            L("verification txUrl ready");
            String swapped = value(cdp, -1,
                    "(function(){var fs=[].slice.call(document.querySelectorAll('iframe'));"
                    + "for(var i=0;i<fs.length;i++){var s=fs[i].src||'';"
                    + "if(s.indexOf('txCaptcha')>=0||s.indexOf('turing')>=0){"
                    + "  fs[i].src=" + JSONObject.quote(txUrlA) + ";"
                    + "  return 'swapped:'+fs[i].id;}}"
                    + "return 'no-iframe';})()");
            L("iframe src swap -> " + swapped);

            if (swapped != null && swapped.contains("no-iframe")) {
                // PikPak didn't create one (new email -> no signin challenge). Build it ourselves
                // replicating PikPak's structure AND with event=signup_check in the url.
                String mk2 = eval(cdp, -1,
                        "(function(){try{"
                        + "var old=document.getElementById('__pk_wrap__');if(old)old.remove();"
                        + "var wrap=document.createElement('div');wrap.id='__pk_wrap__';"
                        + "wrap.className='iframe-wrap-area';"
                        + "wrap.style.cssText='position:fixed;left:0;top:0;width:100vw;height:100vh;"
                        + "z-index:2147483647;display:flex;background:#fff';"
                        + "var box=document.createElement('div');box.className='iframe-box';"
                        + "box.style.cssText='position:absolute;left:0;top:0;width:100%;height:100%;display:block';"
                        + "var f=document.createElement('iframe');f.id='__pk_cap__';"
                        + "f.setAttribute('frameborder','0');f.setAttribute('scrolling','auto');"
                        + "f.style.cssText='width:100%;height:100%';"
                        + "f.src=" + JSONObject.quote(txUrlA) + ";"
                        + "box.appendChild(f);wrap.appendChild(box);document.body.appendChild(wrap);"
                        + "return 'self-created';}catch(e){return 'err:'+e;}})()");
                L("self iframe -> " + mk2);
            }
            Thread.sleep(9000);
        } else {
            // ---- Path B: Vue not mounted -> construct captcha/init ourselves ----
            L("Path B: HTTP construct");
            txUrl = fetchTxCaptchaUrl(email);
            if (txUrl == null) { sError = "captcha/init no url"; return; }
            L("txUrl=" + txUrl.substring(0, Math.min(120, txUrl.length())));
            String mk = eval(cdp, -1,
                    "(function(){try{"
                    + "var old=document.getElementById('__pk_wrap__');if(old)old.remove();"
                    + "var wrap=document.createElement('div');wrap.id='__pk_wrap__';"
                    + "wrap.style.cssText='position:fixed;left:0;top:0;width:100vw;height:100vh;"
                    + "z-index:2147483647;display:flex;background:#fff';"
                    + "var box=document.createElement('div');"
                    + "box.style.cssText='position:absolute;left:0;top:0;width:100%;height:100%;display:block';"
                    + "var f=document.createElement('iframe');f.id='__pk_cap__';"
                    + "f.setAttribute('frameborder','0');f.setAttribute('scrolling','auto');"
                    + "f.style.cssText='width:100%;height:100%';"
                    + "f.src=" + JSONObject.quote(txUrl) + ";"
                    + "box.appendChild(f);wrap.appendChild(box);document.body.appendChild(wrap);"
                    + "return 'created';}catch(e){return 'err:'+e;}})()");
            L("iframe -> " + mk);
            Thread.sleep(6000);
        }

        Thread.sleep(6000);

        // Find iframe execution context.
        // 之前 clearEvents() 放在 iframe 创建 + sleep6s 之后 —— executionContextCreated 事件
        // 早就在队列里被清掉了，于是 "no iframe ctx" 失败。不再清；并且每 10 秒重新
        // Runtime.enable 让浏览器把现有 context 再报一遍，等满 60 秒。
        int ctxId = -1;
        for (int i = 0; i < 60 && ctxId < 0; i++) {
            if (i % 10 == 0) { try { cdp.call("Runtime.enable", null); } catch (Throwable ignore) { } }
            java.util.List<JSONObject> evs = cdp.pumpEvents(1000);
            for (JSONObject e : evs) {
                if (!"Runtime.executionContextCreated".equals(e.optString("method"))) continue;
                JSONObject p = e.optJSONObject("params");
                JSONObject ctx = p == null ? null : p.optJSONObject("context");
                if (ctx == null) continue;
                String origin = ctx.optString("origin", "");
                if (origin.contains("user.mypikpak.com") || origin.contains("turing")
                        || origin.contains("captcha") || origin.contains("gtimg")
                        || origin.contains("qcloud")) {
                    ctxId = ctx.optInt("id", -1);
                    L("ctx#" + ctxId + " origin=" + origin);
                    if (ctxId >= 0) break;
                }
            }
        }
        if (ctxId < 0) {
            // 兜底：从 Runtime.evaluate（不指定 context）试一下 iframe 是否同进程可访问
            String probeAll = value(cdp, -1, "String(document.querySelectorAll('iframe').length)");
            L("no iframe ctx; iframes=" + probeAll);
            sError = "no iframe ctx"; return;
        }

        // Wait for checkbox + dump geometry (simple expressions to avoid escaping issues)
        String probe = "";
        for (int i = 0; i < 25; i++) {
            String hasEl = value(cdp, ctxId,
                    "(!!document.querySelector('.tencent-captcha-dy__robot-left-checkBox'))");
            String bodyLen = value(cdp, ctxId, "String(document.body.innerHTML.length)");
            String winSize = value(cdp, ctxId, "window.innerWidth + 'x' + window.innerHeight");
            String rect = value(cdp, ctxId,
                    "(function(){var c=document.querySelector('.tencent-captcha-dy__robot-left-checkBox');"
                    + "if(!c)return 'nil';"
                    + "var r=c.getBoundingClientRect();"
                    + "return Math.round(r.left)+':'+Math.round(r.top)+':'+Math.round(r.width)+':'+Math.round(r.height)+':'+c.offsetWidth;})()");
            String disp = value(cdp, ctxId,
                    "(function(){var c=document.querySelector('.tencent-captcha-dy__robot-left-checkBox');"
                    + "if(!c)return 'nil';var s=getComputedStyle(c);return s.display+'/'+s.visibility+'/'+s.opacity;})()");
            String wrapInfo = value(cdp, ctxId,
                    "(function(){var o=[];"
                    + "var de=document.documentElement, bd=document.body;"
                    + "o.push('de='+de.clientWidth+'x'+de.clientHeight);"
                    + "o.push('bd='+(bd?bd.clientWidth+'x'+bd.clientHeight+' offH='+bd.offsetHeight:'nil'));"
                    + "var c1=document.querySelector('#captcha-container');"
                    + "if(c1){var r1=c1.getBoundingClientRect();o.push('capC='+Math.round(r1.width)+'x'+Math.round(r1.height));}"
                    + "else o.push('capC=nil');"
                    + "var c2=document.querySelector('.tencent-captcha-dy__robot-box');"
                    + "if(c2){var r2=c2.getBoundingClientRect();var s2=getComputedStyle(c2);"
                    + "o.push('robotBox='+Math.round(r2.width)+'x'+Math.round(r2.height)+' pos='+s2.position+' top='+s2.top);}"
                    + "else o.push('robotBox=nil');"
                    + "var c3=document.querySelector('.tencent-captcha-dy__warp')||document.querySelector('.re-captcha');"
                    + "if(c3){var r3=c3.getBoundingClientRect();o.push('warp='+Math.round(r3.width)+'x'+Math.round(r3.height));}"
                    + "else o.push('warp=nil');"
                    + "return o.join(' | ');})()");
            probe = "hasEl=" + hasEl + " bodyLen=" + bodyLen + " win=" + winSize
                    + " rect=" + rect + " disp=" + disp + " | " + wrapInfo;
            L("probe[" + i + "] " + probe);
            if ("true".equals(hasEl) && rect != null && !rect.endsWith(":0")) break;
            Thread.sleep(1000);
        }
String ifrRect = value(cdp, -1,
                "(function(){var f=document.querySelector('#__pk_cap__');"
                + "if(!f)return 'no-iframe';var r=f.getBoundingClientRect();"
                + "return Math.round(r.left)+','+Math.round(r.top)+' '+"
                + "Math.round(r.width)+'x'+Math.round(r.height);})()");
        L("iframeRect " + ifrRect);

        // Dump Tianyu DOM structure to find why #captcha-container is 0x0
        String dom = value(cdp, ctxId,
                "(function(){var o=[];"
                + "function walk(el,d){"
                + "  if(!el||d>6)return;"
                + "  var t=el.tagName; var c=(el.className||'').toString();"
                + "  if(typeof c!=='string')c='';"
                + "  var r=el.getBoundingClientRect(); var s=getComputedStyle(el);"
                + "  var vis=(s.display!=='none'&&s.visibility!=='hidden');"
                + "  if(c.indexOf('tencent')>=0||t==='DIV'&&d<=3||c.indexOf('captcha')>=0){"
                + "    o.push(('  '.repeat(d))+t+'.'+c.slice(0,40)+' ['+Math.round(r.width)+'x'+Math.round(r.height)+'] '+s.display+'/'+s.visibility+'/'+s.opacity);"
                + "  }"
                + "  var ch=el.children; for(var i=0;i<ch.length&&i<6;i++) walk(ch[i],d+1);"
                + "}"
                + "walk(document.body,0);"
                + "return o.slice(0,40).join('\n');})()");
        L("DOM:\n" + dom);

        // Try forcibly expanding hidden containers
        String fix = value(cdp, ctxId,
                "(function(){var out=[];"
                + "['#captcha-container','.tencent-captcha-dy__robot-box','.tencent-captcha-dy__robot-left-wrapper'].forEach(function(sel){"
                + "  var el=document.querySelector(sel); if(!el){out.push(sel+'=nil');return;}"
                + "  var r=el.getBoundingClientRect();"
                + "  if(r.width<2||r.height<2){"
                + "    try{ el.style.display='block'; el.style.visibility='visible'; el.style.opacity='1';"
                + "      if(!el.style.minHeight) el.style.minHeight='200px';"
                + "      if(!el.style.minWidth) el.style.minWidth='250px';"
                + "      el.style.position='relative'; }catch(e){}"
                + "    var r2=el.getBoundingClientRect();"
                + "    out.push(sel+': '+Math.round(r.width)+'x'+Math.round(r.height)+' -> '+Math.round(r2.width)+'x'+Math.round(r2.height));"
                + "  } else { out.push(sel+': already '+Math.round(r.width)+'x'+Math.round(r.height)); }"
                + "});"
                + "return out.join(' | ');})()");
        try { L("mute ctx -> " + value(cdp, ctxId, MUTE_JS)); } catch (Throwable t) { }
        try { L("mute probe -> " + value(cdp, ctxId, MUTE_PROBE)); } catch (Throwable t) { }
        L("forceExpand: " + fix);
        Thread.sleep(1500);

        // Re-check checkbox after force expand
        String cbAfter = value(cdp, ctxId,
                "(function(){var c=document.querySelector('.tencent-captcha-dy__robot-left-checkBox');"
                + "if(!c)return 'nil';var r=c.getBoundingClientRect();"
                + "return Math.round(r.left)+':'+Math.round(r.top)+':'+Math.round(r.width)+':'+Math.round(r.height)+':off='+c.offsetWidth;})()");
        L("checkboxAfterExpand: " + cbAfter);

        // Click checkbox (CDP trusted)
        clickInIframe(cdp, ctxId, ".tencent-captcha-dy__robot-left-checkBox", null);
        Thread.sleep(4000);

        // Dump Tianyu UI state after checkbox click
        Thread.sleep(2000);
        String uiState = value(cdp, ctxId,
                "(function(){var o=[];"
                + "o.push('text='+(document.body.innerText||'').replace(/\\s+/g,' ').slice(0,160));"
                + "var sels=['.tencent-captcha-dy__bubble-text','.tencent-captcha-dy__audio-v2-input',"
                + "'.tencent-captcha-dy__verify-confirm-btn','.tencent-captcha-dy__header-text',"
                + "'.tencent-captcha-dy__full-header-middle','.tencent-captcha-dy__click-type-wrap',"
                + "'.tencent-captcha-dy__warp','audio','canvas','.tencent-captcha-dy__robot-box'];"
                + "sels.forEach(function(s){var els=document.querySelectorAll(s);"
                + "var info=[];for(var i=0;i<els.length&&i<4;i++){var e=els[i];var r=e.getBoundingClientRect();"
                + "var cs=getComputedStyle(e);"
                + "info.push(Math.round(r.left)+','+Math.round(r.top)+' '+Math.round(r.width)+'x'+Math.round(r.height)"
                + "+'/'+cs.display+'/'+cs.visibility+'/'+cs.opacity+'/'+(e.innerText||'').trim().slice(0,18));}"
                + "o.push(s+'['+els.length+']: '+(info.length?info.join(' ; '):'none'));});"
                + "return o.join(' || ');})()");
        L("UI_STATE: " + uiState);

        // Force-show the hidden accessibility bubble, then CDP-click it.
        // Tianyu hides .bubble-text inside a 0-size container; JS can expand it.
        String accFix = value(cdp, ctxId,
                "(function(){var out=[];"
                + "var els=[].slice.call(document.querySelectorAll('.tencent-captcha-dy__bubble-text'));"
                + "for(var i=0;i<els.length;i++){"
                + "  var e=els[i];var t=(e.innerText||'');"
                + "  if(t.indexOf('\u65e0\u969c\u788d')<0)continue;"
                + "  var p1=e.parentElement,p2=p1?p1.parentElement:null,p3=p2?p2.parentElement:null;"
                + "  [e,p1,p2,p3].forEach(function(x){if(!x)return;"
                + "    try{x.style.display='block';x.style.visibility='visible';x.style.opacity='1';"
                // 不要改 position/left/top：一旦 fixed 到 (10,10)，
                // getBoundingClientRect 拿到的就是假坐标，后面 CDP 点的是空气。
                // 只保证可见，保留原布局坐标。
                + "      if(x.style.pointerEvents==='none')x.style.pointerEvents='auto';"
                + "    }catch(err){}});"
                + "  var r=e.getBoundingClientRect();"
                + "  out.push('rect='+Math.round(r.left)+','+Math.round(r.top)+' '+Math.round(r.width)+'x'+Math.round(r.height));"
                + "}"
                + "return out.join(' ; ')||'notfound';})()");
        L("accFix: " + accFix);
        Thread.sleep(1200);

        String accPos2 = value(cdp, ctxId,
                "(function(){var els=[].slice.call(document.querySelectorAll('.tencent-captcha-dy__bubble-text'));"
                + "for(var i=0;i<els.length;i++){var t=(els[i].innerText||'');"
                + "if(t.indexOf('\u65e0\u969c\u788d')>=0){"
                + "var r=els[i].getBoundingClientRect();"
                + "return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2,w:Math.round(r.width),h:Math.round(r.height)});}}"
                + "return '';})()");
        L("accPos2: " + accPos2);

        boolean accClicked = false;
        if (accPos2 != null && accPos2.indexOf("\"x\"") >= 0) {
            double ax = jsonDouble(accPos2, "x"), ay = jsonDouble(accPos2, "y");
            double aw = jsonDouble(accPos2, "w"), ah = jsonDouble(accPos2, "h");
            if (aw > 1 && ah > 1) {
                String offA = value(cdp, -1,
                        "(function(){var fs=[].slice.call(document.querySelectorAll('iframe'));"
                        + "for(var i=0;i<fs.length;i++){var s=fs[i].src||'';"
                        + "if(s.indexOf('txCaptcha')>=0||s.indexOf('turing')>=0){"
                        + "var r=fs[i].getBoundingClientRect();"
                        + "return JSON.stringify({ox:r.left,oy:r.top});}}return '';})()");
                double oxa = 0, oya = 0;
                if (offA != null && offA.indexOf("ox") >= 0) {
                    oxa = jsonDouble(offA, "ox");
                    oya = jsonDouble(offA, "oy");
                }
                L(String.format("clickAccessibility (%.0f,%.0f)+(%.0f,%.0f) size=%.0fx%.0f", ax, ay, oxa, oya, aw, ah));
                try {
                    cdp.clickAt((float) (ax + oxa), (float) (ay + oya));
                    accClicked = true;
                } catch (Exception e2) {
                    L("clickAcc err " + e2);
                }
            } else {
                L("accessibility bubble still 0-size after force-show");
            }
        }
        if (!accClicked) {
            // Last resort: JS click (works for mode switching even though not "trusted")
            String jsAcc = value(cdp, ctxId,
                    "(function(){var els=[].slice.call(document.querySelectorAll('.tencent-captcha-dy__bubble-text'));"
                    + "for(var i=0;i<els.length;i++){var t=(els[i].innerText||'');"
                    + "if(t.indexOf('\u65e0\u969c\u788d')>=0){"
                    + "try{els[i].click();return 'jsclicked';}catch(e){return 'err:'+e;}}}"
                    + "return 'notfound';})()");
            L("accJsClick -> " + jsAcc);
        }
        Thread.sleep(5000);

        String audioSrc = value(cdp, ctxId,
                "(function(){var a=document.querySelector('audio');return a?a.src:'';})()");
        if (audioSrc == null || !audioSrc.startsWith("http")) {
            sError = "no audio: " + audioSrc;
            return;
        }
        L("audio ok");

        File mp3 = new File(sApp.getCacheDir(), "pk_cap.mp3");
        boolean gotAudio = false;
        try {
            // 音频域名 TLS 在本机被断（HttpURLConnection → SSLHandshakeException），
            // 改成在天御 iframe 的同源上下文里 fetch，拿 base64 回来落盘。
            String jsFetch = "(async()=>{try{const r=await fetch(" + JSONObject.quote(audioSrc)
                    + ");const b=await r.arrayBuffer();const u=new Uint8Array(b);let s='';const C=0x8000;"
                    + "for(let i=0;i<u.length;i+=C)s+=String.fromCharCode.apply(null,u.subarray(i,i+C));"
                    + "return btoa(s);}catch(e){return 'ERR:'+e}})()";
            JSONObject ev = new JSONObject();
            ev.put("expression", jsFetch);
            ev.put("awaitPromise", true);
            ev.put("returnByValue", true);
            ev.put("contextId", ctxId);
            String rr = cdp.call("Runtime.evaluate", ev);
            JSONObject ro = new JSONObject(rr).optJSONObject("result");
            String b64 = ro == null ? null : ro.optString("value", null);
            if (b64 != null && !b64.startsWith("ERR") && b64.length() > 1000) {
                byte[] data = android.util.Base64.decode(b64, android.util.Base64.DEFAULT);
                try (FileOutputStream fo2 = new FileOutputStream(mp3)) { fo2.write(data); }
                gotAudio = mp3.length() > 1000;
                L("audio via page fetch bytes=" + mp3.length());
            } else {
                L("page fetch audio fail: " + (b64 == null ? "null" : b64.substring(0, Math.min(120, b64.length()))));
            }
        } catch (Throwable te) { L("page fetch audio ex " + te); }
        if (!gotAudio) httpDownload(audioSrc, mp3);
        L("audioBytes=" + mp3.length());

        String digits;
        try (DigitCnnOnnx cnn = new DigitCnnOnnx(sApp)) {
            float[] pcm = DigitAudioCnn.decodeMp3(mp3);
            int[][] segs = DigitAudioCnn.segment(pcm, DigitAudioCnn.SR);
            DigitAudioCnn fe = new DigitAudioCnn();
            StringBuilder sb = new StringBuilder();
            for (int[] s : segs) {
                if (s[1] - s[0] < 1) continue;
                float[] seg = new float[s[1] - s[0]];
                System.arraycopy(pcm, s[0], seg, 0, seg.length);
                sb.append(cnn.predictDigit(fe.features(DigitAudioCnn.normalizeFixedLength(seg)))[0]);
            }
            digits = sb.toString();
        }
        L("digits=" + digits);
        if (digits.length() < 4) { sError = "digits too short"; return; }

        // Locate the audio digit inputs (simple queries, no complex JS)
        String nInputs = value(cdp, ctxId, "String(document.querySelectorAll('input').length)");
        String nEdit = value(cdp, ctxId, "String(document.querySelectorAll('[contenteditable]').length)");
        String nAudioIn = value(cdp, ctxId, "String(document.querySelectorAll('[class*=audio-v2-input]').length)");
        String nCanvas = value(cdp, ctxId, "String(document.querySelectorAll('canvas').length)");
        L("counts in=" + nInputs + " edit=" + nEdit + " audioIn=" + nAudioIn + " canvas=" + nCanvas);
        String inCls = value(cdp, ctxId,
                "(function(){var a=document.querySelectorAll('input');var o=[];"
                + "for(var i=0;i<a.length&&i<8;i++){o.push((a[i].className||'').toString().slice(0,34));}"
                + "return o.join(' ; ');})()");
        L("inputClasses: " + inCls);
        String htmlSnip = value(cdp, ctxId,
                "(function(){var h=document.body.innerHTML||'';var k=h.indexOf('audio-v2');"
                + "if(k<0)k=h.indexOf('captcha-container');"
                + "return k<0?h.slice(0,300):h.slice(Math.max(0,k-100),k+400);})()");
        L("htmlSnip: " + htmlSnip);

        // Fill digits via CDP typing (Vue-controlled inputs ignore JS value assignment)
        String focusFirst = value(cdp, ctxId,
                "(function(){var a=document.querySelectorAll('.tencent-captcha-dy__audio-v2-input');"
                + "if(!a.length)return 'nil';a[0].focus();a[0].click();"
                + "return (document.activeElement===a[0])?'focused':'nofocus';})()");
        L("digitFocus " + focusFirst);
        Thread.sleep(400);
        int dTyped = typeTextViaCdp(cdp, digits);
        L("digits typed " + dTyped + "/" + digits.length());
        Thread.sleep(700);
        String dVals = value(cdp, ctxId,
                "(function(){var a=document.querySelectorAll('.tencent-captcha-dy__audio-v2-input');var s='';"
                + "for(var i=0;i<a.length;i++)s+=(a[i].value||'?');return s;})()");
        L("digitValues " + dVals);

        // ---- Inject XHR/fetch hooks inside the captcha iframe ----
        // The verify request goes out from the OOPIF, which main-target Network/Fetch cannot see.
        // Hooking inside the iframe's own JS context is the reliable way.
        String hookJs =
                "(function(){try{"
                + "if(window.__PK_HOOK__)return 'already';"
                + "window.__PK_HOOK__=true;window.__PK_VERIFY__=null;window.__PK_SENT__=[];"
                + "function rec(u,d){try{window.__PK_SENT__.push(String(u).slice(0,70));}catch(e){};"
                + "  try{if(String(u).indexOf('verify')>=0){window.__PK_VERIFY__=String(d||'');}}catch(e){}}"
                + "var XO=XMLHttpRequest.prototype.open;"
                + "var XS=XMLHttpRequest.prototype.send;"
                + "XMLHttpRequest.prototype.open=function(m,u){this.__u=u;return XO.apply(this,arguments);};"
                + "XMLHttpRequest.prototype.send=function(){var s=this;"
                + "  this.addEventListener('load',function(){rec(s.__u||'',s.responseText);});"
                + "  return XS.apply(this,arguments);};"
                + "if(window.fetch){var F=window.fetch;window.fetch=function(i,o){"
                + "  var u=(typeof i==='string')?i:((i&&i.url)||'');"
                + "  var p=F.apply(this,arguments);"
                + "  p.then(function(r){try{r.clone().text().then(function(t){rec(u,t);});}catch(e){}});"
                + "  return p;};}"
                + "if(navigator.sendBeacon){var B=navigator.sendBeacon.bind(navigator);"
                + "  navigator.sendBeacon=function(u,d){rec(u,String(d||''));return B(u,d);};}"
                + "return 'hooked';}catch(e){return 'ERR:'+e;}})()";
        String hookRes = value(cdp, ctxId, hookJs);
        L("hookInject -> " + hookRes);

        cdp.clearEvents();
        try { cdp.call("Network.enable", null); } catch (Exception ignored) { }
        clickInIframe(cdp, ctxId, ".tencent-captcha-dy__verify-confirm-btn", null);
        L("clicked confirm");

        // Dump captcha iframe text after confirm (to see pass/fail hint)
        for (int k = 0; k < 6; k++) {
            Thread.sleep(1500);
            String it = value(cdp, ctxId,
                    "(function(){var o=[];"
                    + "o.push('txt='+(document.body?document.body.innerText.replace(/\\s+/g,' ').slice(0,120):''));"
                    + "o.push('verify='+(window.__PK_VERIFY__?String(window.__PK_VERIFY__).slice(0,120):'nil'));"
                    + "o.push('sentN='+(window.__PK_SENT__?window.__PK_SENT__.length:0));"
                    + "if(window.__PK_SENT__&&window.__PK_SENT__.length){o.push('last='+window.__PK_SENT__[window.__PK_SENT__.length-1]);}"
                    + "return o.join(' | ');})()");
            L("afterConfirm[" + k + "] " + it);
            if (it != null && it.contains("verify=") && !it.contains("verify=nil")) break;
        }

        // Poll window.__PK_VERIFY__ inside the captcha iframe
        String ticket = null, randstr = null;
        String verifyRaw = null;
        String redirectToken = null;
        long deadline = System.currentTimeMillis() + 50000;
        while (System.currentTimeMillis() < deadline) {
            Thread.sleep(1200);

            // 关键：天御验证成功后重定向到 redirect_uri?captcha_token=xxx&expires_in=...
            //
            // ⚠ 第 68 轮修复：不能只听 Page.frameNavigated —— xlaccsdk01:// 是自定义
            // scheme，WebView 不认识会跳成 chrome-error://chromewebdata/，
            // 原始 URL 就丢了。必须同时听 Page.frameRequestedNavigation
            // （导航「发起时」触发，带原始 url，不管最终是否成功）。
            java.util.List<JSONObject> pnav = cdp.pumpEvents(300);
            for (JSONObject ev : pnav) {
                String m = ev.optString("method", "");
                boolean isRequested = "Page.frameRequestedNavigation".equals(m);
                boolean isNavigated = "Page.frameNavigated".equals(m);
                if (!isRequested && !isNavigated) continue;
                JSONObject pp = ev.optJSONObject("params");
                String furl;
                if (isRequested) {
                    furl = pp == null ? "" : pp.optString("url", "");
                } else {
                    JSONObject fr = pp == null ? null : pp.optJSONObject("frame");
                    furl = fr == null ? "" : fr.optString("url", "");
                }
                if (furl.length() == 0) continue;
                L((isRequested ? "frameReq " : "frameNav ")
                        + furl.substring(0, Math.min(180, furl.length())));
                if (!furl.contains("captcha_token=") && !furl.startsWith("xlaccsdk01")) continue;
                L("REDIRECT HIT " + furl.substring(0, Math.min(200, furl.length())));
                int ci = furl.indexOf("captcha_token=");
                if (ci >= 0) {
                    String rest = furl.substring(ci + 14);
                    int amp = rest.indexOf('&');
                    String tk = amp > 0 ? rest.substring(0, amp) : rest;
                    // ⚠ 第 68 轮修正：ck0. 前缀不代表「未验证」！
                    // 天御 redirect 带的验证态 token 也是 ck0. 开头。
                    // 只要是从 xlaccsdk01:// redirect URL 里取的，就是验证态。
                    if (tk.length() > 40) {
                        redirectToken = tk;
                        L("REDIRECT_TOKEN len=" + tk.length() + " head=" + tk.substring(0, 20));
                    }
                }
            }

            String v = value(cdp, ctxId,
                    "(function(){if(window.__PK_VERIFY__)return window.__PK_VERIFY__;"
                    + "if(window.__PK_HOOK__)return '@waited';return '@nohook';})()");
            if (v == null) continue;
            if ("@waited".equals(v) || "@nohook".equals(v)) continue;
            verifyRaw = v;
            L("verifyRaw=" + v.substring(0, Math.min(320, v.length())));
            break;
        }

        // 再给 12 秒抓重定向（verify 成功后才会跳）
        if (redirectToken == null) {
            long d2 = System.currentTimeMillis() + 12000;
            while (System.currentTimeMillis() < d2 && redirectToken == null) {
                Thread.sleep(800);
                java.util.List<JSONObject> pnav2 = cdp.pumpEvents(300);
                for (JSONObject ev : pnav2) {
                    String m = ev.optString("method", "");
                    boolean isRequested = "Page.frameRequestedNavigation".equals(m);
                    boolean isNavigated = "Page.frameNavigated".equals(m);
                    if (!isRequested && !isNavigated) continue;
                    JSONObject pp = ev.optJSONObject("params");
                    String furl;
                    if (isRequested) {
                        furl = pp == null ? "" : pp.optString("url", "");
                    } else {
                        JSONObject fr = pp == null ? null : pp.optJSONObject("frame");
                        furl = fr == null ? "" : fr.optString("url", "");
                    }
                    if (furl.length() == 0) continue;
                    L((isRequested ? "frameReq2 " : "frameNav2 ")
                            + furl.substring(0, Math.min(180, furl.length())));
                    if (!furl.contains("captcha_token=") && !furl.startsWith("xlaccsdk01")) continue;
                    L("REDIRECT HIT2 " + furl.substring(0, Math.min(200, furl.length())));
                    int ci = furl.indexOf("captcha_token=");
                    if (ci >= 0) {
                        String rest = furl.substring(ci + 14);
                        int amp = rest.indexOf('&');
                        String tk = amp > 0 ? rest.substring(0, amp) : rest;
                        if (tk.length() > 40) {
                            redirectToken = tk;
                            L("REDIRECT_TOKEN2 len=" + tk.length());
                        }
                    }
                }
            }
        }
        L("redirectToken=" + (redirectToken == null ? "null"
                : redirectToken.substring(0, Math.min(30, redirectToken.length()))));
        if (verifyRaw != null) {
            JSONObject j = extractJson(verifyRaw);
            if (j != null) {
                String ec = j.optString("errorCode", "");
                L("errorCode=" + ec);
                if ("0".equals(ec)) {
                    ticket = j.optString("ticket", "");
                    randstr = j.optString("randstr", "");
                sTicket = ticket;
                sRandstr = randstr;
                sStage = "tianyu_passed";
                if (ticket != null && ticket.length() > 0) {
                    try {
                        // 优先用重定向 URL 里的验证态 token；否则用 captcha/init + body captcha_token
                        String tok = redirectToken != null ? redirectToken : null;
                        if (tok == null) {
                            tok = captchaInitWithTicket(
                                    "POST:/v1/auth/verification", email, ticket, randstr, mInitToken);
                        }
                        L("verifiedToken len=" + (tok == null ? -1 : tok.length())
                                + " source=" + (redirectToken != null ? "redirect" : "captchaVerify"));
                        if (tok != null) {
                            sStage = "token_ready";
                            String vresp = authVerification(email, tok);
                            String vid = null;
                            try {
                                if (vresp != null) {
                                    vid = new JSONObject(vresp).optString("verification_id", "");
                                }
                            } catch (Exception ignored) { }
                            L("verification_id=" + vid);
                            if (Boolean.TRUE.equals(sIsUser)) {
                                // ★ 邮箱已注册 → 直接走 signin，不再 signup
                                sStage = "already_registered";
                                L("邮箱已注册，转 signin 流程");
                                // ticket 是为 POST:/v1/auth/verification 拿的，拿去 init signin 会被
                                // 4001 captcha_required 拒。signin 的 captcha 改走 PkSign 低风险路径：
                                // 新 deviceId + 无 captcha_sign → 367 token（无 url）→ signin 可过。
                                String tok4 = com.coretools.magnet.PkSign.token(
                                        "POST:/v1/auth/signin", email);
                                if (com.coretools.magnet.PkSign.lastDev() != null) {
                                    mDev = com.coretools.magnet.PkSign.lastDev();
                                    L("signin dev <- " + mDev.substring(0, 8) + "...");
                                }
                                String sresp0 = signin(email, sPassword, tok4);
                                L("signin -> " + (sresp0 == null ? "null"
                                        : sresp0.substring(0, Math.min(320, sresp0.length()))));
                                if (sresp0 != null) {
                                    try {
                                        JSONObject jj = new JSONObject(sresp0);
                                        sAccessToken = jj.optString("access_token", null);
                                        sRefreshToken = jj.optString("refresh_token", null);
                                        sUserId = jj.optString("sub", jj.optString("user_id", null));
                                        if (sAccessToken != null && sAccessToken.length() > 0) {
                                            sStage = "signin_ok";
                                            L("SIGNIN_OK user=" + sUserId
                                                    + " tokenLen=" + sAccessToken.length());
                                            persistAccount("signin");   // ★ 接手补丁 A.1
                                        }
                                    } catch (Exception pe) { L("signin parse err " + pe); }
                                }
                            } else if (vid != null && vid.length() > 0) {
                                sStage = "mail_sent";
                                String code = waitForMailCode(email);
                                L("mailCode=" + code);
                                if (code != null) {
                                    sStage = "code_received";
                                    String vt = verificationVerify(vid, code, email, tok);
                                    L("verificationToken len=" + (vt == null ? -1 : vt.length()));
                                    if (vt != null) {
                                        sStage = "verified";
                                        String tok3 = captchaInitWithTicket(
                                                "POST:/v1/auth/signup", email, ticket, randstr);
                                        String sresp = signup(email, sPassword, vt, tok3);
                                        L("signup -> " + (sresp == null ? "null"
                                                : sresp.substring(0, Math.min(320, sresp.length()))));
                                        if (sresp != null) {
                                            try {
                                                JSONObject jj = new JSONObject(sresp);
                                                sAccessToken = jj.optString("access_token", null);
                                                sRefreshToken = jj.optString("refresh_token", null);
                                                sUserId = jj.optString("sub", jj.optString("user_id", null));
                                                if (sAccessToken != null && sAccessToken.length() > 0) {
                                                    sStage = "signup_ok";
                                                    L("SIGNUP_OK user=" + sUserId
                                                            + " tokenLen=" + sAccessToken.length());
                                                    persistAccount("signup");   // ★ 接手补丁 A.1
                                                }
                                            } catch (Exception pe) { L("signup parse err " + pe); }
                                        }
                                    }
                                }
                            }
                        }
                    } catch (Exception ve) {
                        L("signup flow err " + ve);
                    }
                }
                }
            }
        } else {
            L("no __PK_VERIFY__ captured in 40s");
        }

        // Try to read access_token from localStorage directly
        String tk = value(cdp, -1,
                "(function(){var ks=Object.keys(localStorage||{});"
                + "for(var i=0;i<ks.length;i++){if(/access_token/i.test(ks[i])){"
                + "return (localStorage.getItem(ks[i])||'').slice(0,120);}}"
                + "return '';})()");
        if (tk != null && tk.length() > 20) {
            L("FOUND_TOKEN " + tk.substring(0, Math.min(60, tk.length())));
            L("localStorage token len=" + tk.length());
        }
try { cdp.close(); } catch (Exception ignored) { }
    }


    private String fetchTxCaptchaUrl(String email) {
        // user.mypikpak.com 的 TLS 在本机间歇性被断（SSLHandshakeException: connection closed），
        // 一次抖动就 abort 整条天御链 → 重试 4 次。
        for (int attempt = 0; attempt < 4; attempt++) {
            String u = fetchTxCaptchaUrlOnce(email);
            if (u != null) return u;
            // 409 too frequent：短时间重试只会更糟，直接停
            if (System.currentTimeMillis() - sRateLimitedAt < 30000L) return null;
            try { Thread.sleep(1200L + attempt * 1500L); } catch (InterruptedException ignored) { }
        }
        return null;
    }

    private String fetchTxCaptchaUrlOnce(String email) {
        try {
            // ★★★ 第 68 轮决定性修复：完全照抄 PikPak 客户端的 meta 格式！
            //
            // 从 hook 到的真实请求（SIG_BODY_FULL）看，PikPak 发的是：
            //   {"client_id":"...","action":"POST:/v1/auth/signin",
            //    "device_id":"9e85a4a8...","captcha_token":"ck0....",
            //    "meta":{"email":"xxx@outlook.com"}}
            //
            // 关键：meta 里**只有 email**，没有 captcha_sign / client_version /
            // package_name / user_id / timestamp。
            //
            // 之前传了那些多余字段 → token 里内嵌 → 服务端校验
            // meta.VERIFICATION_EMAIL 时读到 map[captcha_sign:...] → 4002。
            JSONObject meta = new JSONObject();
            meta.put("email", email == null ? "" : email);
            JSONObject body = new JSONObject();
            body.put("client_id", CAP_CID);
            body.put("action", "POST:/v1/auth/verification");
            body.put("device_id", curDev());
            body.put("meta", meta);

            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/shield/captcha/init").openConnection(netProxy);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", UA_HTTP);
            c.setRequestProperty("Origin", "https://mypikpak.com");
            c.setRequestProperty("Referer", "https://mypikpak.com/");
            c.setRequestProperty("X-Device-Id", curDev());
            c.setRequestProperty("X-Client-Id", CAP_CID);
            c.setRequestProperty("X-Client-Version", "1.0.0");
            try (OutputStream os = c.getOutputStream()) {
                os.write(body.toString().getBytes("UTF-8"));
            }
            int code = c.getResponseCode();
            InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
            ByteArrayOutputStream bos = new ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = is.read(buf)) > 0) bos.write(buf, 0, n);
            is.close();
            c.disconnect();
            String resp = new String(bos.toByteArray(), "UTF-8");
            if (code == 409 || (resp != null && resp.contains("too frequent"))) {
                sRateLimitedAt = System.currentTimeMillis();
            }
            L("init status=" + code);
            JSONObject j = new JSONObject(resp);
            mInitToken = j.optString("captcha_token", null);
            L("mInitToken len=" + (mInitToken == null ? -1 : mInitToken.length()));
            String u = j.optString("url", null);
            if (u == null) L("init no url, body=" + (resp.length() > 300 ? resp.substring(0, 300) : resp));
            if (u != null) {
                StringBuilder sb2 = new StringBuilder(u);
                if (u.indexOf("redirect_uri=") < 0) sb2.append("&redirect_uri=xlaccsdk01%3A%2F%2Fxbase.cloud%2Fcallback%3Fstate%3Dharbor");
                if (u.indexOf("state=") < 0) sb2.append("&state=getcaptcha" + System.currentTimeMillis());
                if (u.indexOf("countryCode=") < 0) sb2.append("&countryCode=US");
                if (u.indexOf("credittype=") < 0) sb2.append("&credittype=1");
                if (u.indexOf("hl=") < 0) sb2.append("&hl=zh-CN");
                u = sb2.toString();
                L("txUrl enriched: " + u.substring(0, Math.min(200, u.length())));
            }
            return u;
        } catch (Exception e) {
            L("init err " + e);
            return null;
        }
    }

    private String eval(CdpClient c, int ctxId, String js) {
        // CDP 通道不可用时直接用 WebView.evaluateJavascript 兜底。
        // 这台机器上 CdpClient.connect() / websocketHandshake 会抛
        // IOException("Try again")，导致补号永远卡在握手，这里必须能降级。
        if (c == null) return evalByJs(js);
        try {
            String r = ctxId < 0
                    ? c.call("Runtime.evaluate", new JSONObject().put("expression", js)
                        .put("returnByValue", true).put("awaitPromise", true))
                    : c.evalInContext(ctxId, js);
            if (r == null) return evalByJs(js);
            JSONObject o = new JSONObject(r);
            JSONObject res = o.optJSONObject("result");
            return res == null ? evalByJs(js) : res.optString("value", null);
        } catch (Exception e) {
            return evalByJs(js);
        }
    }

    /** 用 WebView 自带的 evaluateJavascript 同步取回结果（CDP 不可用时的兜底）。 */
    private String evalByJs(String js) {
        final WebView wv = sWv;
        if (wv == null) return null;
        final String[] box = new String[1];
        final java.util.concurrent.CountDownLatch latch = new java.util.concurrent.CountDownLatch(1);
        try {
            wv.post(new Runnable() {
                @Override public void run() {
                    try {
                        wv.evaluateJavascript(js, new android.webkit.ValueCallback<String>() {
                            @Override public void onReceiveValue(String v) { box[0] = v; latch.countDown(); }
                        });
                    } catch (Throwable t) { latch.countDown(); }
                }
            });
            if (!latch.await(25, java.util.concurrent.TimeUnit.SECONDS)) { Log.i(TAG, "evalByJs timeout: " + js.substring(0, Math.min(60, js.length()))); return null; }
        } catch (Throwable t) { return null; }
        return box[0];
    }

    private String value(CdpClient c, int ctxId, String js) {
        return unquote(eval(c, ctxId, js));
    }

    private void clickInIframe(CdpClient c, int ctxId, String selector, String textKey) {
        String js;
        if (textKey != null) {
            // accessibility text is Chinese; match by bubble-text class instead
            js = "(function(){var els=document.querySelectorAll('.tencent-captcha-dy__bubble-text');"
                    + "for(var i=0;i<els.length;i++){var t=(els[i].innerText||'');"
                    + "if(t.indexOf('\u65e0\u969c\u788d')>=0){var r=els[i].getBoundingClientRect();"
                    + "return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2});}}"
                    + "return '';})()";
        } else {
            js = "(function(){var el=document.querySelector('" + selector + "');"
                    + "if(!el)return '';var r=el.getBoundingClientRect();"
                    + "return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2});})()";
        }
        String pos = value(c, ctxId, js);
        if (pos == null || pos.indexOf("\"x\"") < 0) {
            L("click target missing: " + (textKey != null ? "accessibility" : selector));
            return;
        }
        double fx = jsonDouble(pos, "x"), fy = jsonDouble(pos, "y");
        String off = value(c, -1,
                "(function(){var fs=[].slice.call(document.querySelectorAll('iframe'));"
                + "var f=null;"
                + "for(var i=0;i<fs.length;i++){var s=fs[i].src||'';"
                + "if(s.indexOf('txCaptcha')>=0||s.indexOf('turing')>=0){f=fs[i];break;}}"
                + "if(!f)f=document.querySelector('#__pk_cap__');"
                + "if(!f)return '';"
                + "var r=f.getBoundingClientRect();"
                + "return JSON.stringify({ox:r.left,oy:r.top});})()");
        double ox = 0, oy = 0;
        if (off != null && off.indexOf("ox") >= 0) {
            ox = jsonDouble(off, "ox");
            oy = jsonDouble(off, "oy");
        }
        L(String.format("click (%.0f,%.0f)+(%.0f,%.0f)", fx, fy, ox, oy));
        try {
            c.clickAt((float) (fx + ox), (float) (fy + oy));
        } catch (Exception e) {
            L("clickAt err " + e);
        }
    }

    /** JS click by exact text (普通 UI 元素不需要 isTrusted). */
    private void jsClickText(CdpClient c, String text) {
        String js = "(function(){var t=" + JSONObject.quote(text) + ";"
                + "var all=[].slice.call(document.querySelectorAll('*')).filter(function(e){"
                + "return (e.innerText||'').trim()===t;"
                + "});"
                + "if(!all.length)return 'notfound';"
                + "var el=all[all.length-1];"
                + "var target=el.closest?el.closest('button,a,[role=button]')||el:el;"
                + "try{target.click();return 'clicked:'+target.tagName;}"
                + "catch(e){return 'err:'+e;}})()";
        L("jsClickText " + text + " -> " + value(c, -1, js));
    }

    /** JS click by selector, optionally inside a given execution context. */
    private void jsClickSelector(CdpClient c, int ctxId, String selector) {
        String js = "(function(){var el=document.querySelector('" + selector + "');"
                + "if(!el)return 'notfound';"
                + "try{el.click();return 'clicked';}catch(e){return 'err:'+e;}})()";
        L("jsClickSelector " + selector + " -> " + value(c, ctxId, js));
    }

    /** 返回元素在指定 context 里的中心坐标（主 frame 坐标）。 */
    private double[] findPos(CdpClient c, int ctxId, String selector) {
        String js = "(function(){var el=document.querySelector('" + selector + "');"
                + "if(!el)return '';var r=el.getBoundingClientRect();"
                + "if(r.width<1||r.height<1)return '';"
                + "return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2});})()";
        String pos = value(c, ctxId, js);
        if (pos == null || pos.indexOf("\"x\"") < 0) return null;
        double x = jsonDouble(pos, "x"), y = jsonDouble(pos, "y");
        if (x <= 0 && y <= 0) return null;
        return new double[]{x, y};
    }

    /** 用 CDP 逐字符打字（Vue 受控组件最可靠）。 */
    private int typeTextViaCdp(CdpClient c, String text) {
        int ok = 0;
        for (int i = 0; i < text.length(); i++) {
            String ch = String.valueOf(text.charAt(i));
            try {
                JSONObject kd = new JSONObject();
                kd.put("type", "keyDown");
                kd.put("text", ch);
                kd.put("unmodifiedText", ch);
                kd.put("key", ch);
                c.call("Input.dispatchKeyEvent", kd);
                JSONObject ku = new JSONObject();
                ku.put("type", "keyUp");
                ku.put("key", ch);
                c.call("Input.dispatchKeyEvent", ku);
                ok++;
            } catch (Exception e) {
                L("type err at " + i + ": " + e);
                break;
            }
        }
        return ok;
    }

    /** captcha/init with Tianyu ticket -> verified captcha_token.
     *  Per APK reverse: CaptchaInitRequest carries captchaToken + redirectUri in the BODY. */
    private String captchaInitWithTicket(String action, String username, String ticket,
                                         String randstr, String prevToken) {
        try {
            // ★ 第 68 轮：meta 只传 email（照抄 PikPak 客户端）
            JSONObject meta = new JSONObject();
            meta.put("email", username == null ? "" : username);

            JSONObject body = new JSONObject();
            body.put("client_id", CAP_CID);
            body.put("action", action);
            body.put("device_id", curDev());
            body.put("meta", meta);
            // 关键：上一次 init 返回的 captcha_token 放请求体
            if (prevToken != null && prevToken.length() > 0) {
                body.put("captcha_token", prevToken);
            }
            // 关键：redirect_uri 也是请求体参数
            body.put("redirect_uri", RV_REDIRECT_URI);
            body.put("ticket", ticket);
            body.put("randstr", randstr);

            String resp = httpPostJson("https://user.mypikpak.com/v1/shield/captcha/init",
                    body.toString(), null);
            L("init(ticket+bodyToken) resp=" + (resp == null ? "null"
                    : resp.substring(0, Math.min(280, resp.length()))));
            if (resp == null) return null;
            JSONObject j = new JSONObject(resp);
            boolean hasUrl = resp.contains("\"url\"");
            L("init(ticket) hasUrl=" + hasUrl);
            String t = j.optString("captcha_token", "");
            if (hasUrl) {
                L("init(ticket) STILL requires captcha -> token len=" + t.length());
                return null;
            }
            return t.length() == 0 ? null : t;
        } catch (Exception e) {
            L("captchaInitWithTicket err " + e);
            return null;
        }
    }

    private String captchaInitWithTicket(String action, String username, String ticket, String randstr) {
        return captchaInitWithTicket(action, username, ticket, randstr, mInitToken);
    }


    /** Exchange Tianyu ticket for a verified state via /v1/shield/captcha/verify. */
    private String captchaVerify(String action, String username, String initToken,
                                 String ticket, String randstr) {
        try {
            JSONObject meta = new JSONObject();
            meta.put("captcha_sign", "1." + curSign());
            meta.put("client_version", CAP_VER);
            meta.put("package_name", CAP_PKG);
            meta.put("user_id", "");
            meta.put("timestamp", curTs());
            meta.put("username", username);
            JSONObject body = new JSONObject();
            body.put("client_id", CAP_CID);
            body.put("action", action);
            body.put("device_id", curDev());
            body.put("captcha_token", initToken);
            body.put("ticket", ticket);
            body.put("randstr", randstr);
            body.put("meta", meta);
            String resp = httpPostJson("https://user.mypikpak.com/v1/shield/captcha/verify",
                    body.toString(), initToken);
            L("captcha/verify resp=" + (resp == null ? "null"
                    : resp.substring(0, Math.min(300, resp.length()))));
            if (resp == null) return null;
            JSONObject j = new JSONObject(resp);
            // 成功时通常会返回新的 captcha_token（验证态）或有 "verified": true
            String t = j.optString("captcha_token", "");
            if (t.length() == 0) t = j.optString("token", "");
            return t.length() == 0 ? null : t;
        } catch (Exception e) {
            L("captchaVerify err " + e);
            return null;
        }
    }

    /** auth/verification: send the signup verification email.
     *  Mirrors SendVerificationCodeRequest (APK 第 2 轮) 并解析 SendVerificationCodeResponse.isUser（第 5 轮）。*/
    private String authVerification(String em, String captchaToken) {
        try {
            JSONObject body = new JSONObject();
            body.put("client_id", CAP_CID);
            body.put("username", em);
            body.put("user_name", em);
            if (em != null && em.indexOf('@') >= 0) {
                body.put("email", em);
                body.put("phone_number", "");
            } else {
                body.put("phone_number", em);
                body.put("email", "");
            }
            body.put("locale", "zh-CN");
            body.put("target", "NOT_USER");      // 注册场景：用户还不存在
            body.put("usage", "REGISTER");       // UsageType.REGISTER
            // ★★★ 第 68 轮关键修复：服务端校验 meta.VERIFICATION_EMAIL！
            // 不传会报：
            //   check meta.VERIFICATION_EMAIL expect <email>, but got map[captcha_sign:..., ...]
            JSONObject vmeta = new JSONObject();
            vmeta.put("VERIFICATION_EMAIL", em);
            body.put("meta", vmeta);
            if (captchaToken != null && captchaToken.length() > 0) {
                body.put("captcha_token", captchaToken);
            }
            L("auth/verification body=" + body.toString().substring(0, Math.min(240, body.length())));
            String resp = httpPostJson("https://user.mypikpak.com/v1/auth/verification",
                    body.toString(), captchaToken);
            if (resp != null) {
                classifyError(resp);
                try {
                    JSONObject j = new JSONObject(resp);
                    // ★ is_user：true=该邮箱已注册
                    if (j.has("is_user")) {
                        sIsUser = j.optBoolean("is_user", false);
                        L("is_user=" + sIsUser + (sIsUser ? " (邮箱已注册, 应走 signin)" : " (可注册)"));
                    }
                    String vid = j.optString("verification_id", "");
                    L("verification_id=" + vid);
                } catch (Exception pe) {
                    L("parse verification resp err " + pe);
                }
            }
            return resp;
        } catch (Exception e) {
            L("authVerification err " + e);
            return null;
        }
    }

    /** 统一错误码分类（第 4/13 轮错误码表）。 */
    private void classifyError(String resp) {
        if (resp == null) return;
        try {
            JSONObject j = new JSONObject(resp);
            String ec = j.optString("error_code", "");
            String err = j.optString("error", "");
            if (ec.length() == 0) return;
            sLastError = ec;
            String advice;
            switch (ec) {
                case "4024":      advice = "IP 受限 → 需换代理 IP，勿重试"; break;
                case "4001":      advice = "缺 captcha_token → 重跑天御"; break;
                case "4002":      advice = "ticket 无效/过期 → 重跑天御"; break;
                case "6":         advice = "账号已存在 → 换邮箱"; break;
                case "7":         advice = "反爬拦截 → 检查 UA (须非 Mozilla)"; break;
                case "10":        advice = "操作太频繁 → 指数退避"; break;
                case "12":        advice = "设备环境被检测 → 检查 Referer/Origin"; break;
                case "4126":      advice = "refresh_token 失效 → 重新登录"; break;
                case "10002003":  advice = "天御验证失败 → 重跑天御"; break;
                case "10002004":  advice = "天御验证取消 → 重跑天御"; break;
                case "10002005":  advice = "captcha_token 失败 → 重跑天御"; break;
                case "10002010":  advice = "验证码错误 → 重新收码"; break;
                case "10002011":  advice = "邮箱/手机格式错 → 检查格式"; break;
                default:          advice = "未知错误";
            }
            L("ERROR code=" + ec + " err=" + err + " → " + advice);
        } catch (Exception ignored) { }
    }


    /** Minimal JSON POST helper (proxy aware). */
    private String httpPostJson(String urlStr, String bodyStr, String captchaToken) {
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(urlStr).openConnection(netProxy);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", UA_HTTP);
            c.setRequestProperty("Origin", "https://mypikpak.com");
            c.setRequestProperty("Referer", "https://mypikpak.com/");
            c.setRequestProperty("X-Device-Id", curDev());
            c.setRequestProperty("X-Client-Id", CAP_CID);
            c.setRequestProperty("X-Client-Version", "1.0.0");
            if (captchaToken != null && captchaToken.length() > 0) {
                c.setRequestProperty("X-Captcha-Token", captchaToken);
            }
            try (OutputStream os = c.getOutputStream()) {
                os.write(bodyStr.getBytes("UTF-8"));
            }
            int code = c.getResponseCode();
            InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
            ByteArrayOutputStream bos = new ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = is.read(buf)) > 0) bos.write(buf, 0, n);
            is.close();
            c.disconnect();
            String r = new String(bos.toByteArray(), "UTF-8");
            L("httpPostJson " + code + " " + r.substring(0, Math.min(200, r.length())));
            return r;
        } catch (Exception e) {
            L("httpPostJson err " + e);
            return null;
        }
    }

    /** Poll temp mailbox for a 6-digit code. */
    /** 邮件正文取 6 位验证码：先按「验证码 / verification code」就近取，再退回第一个 6 位数。 */
    private static final java.util.regex.Pattern CODE_CTX = java.util.regex.Pattern.compile(
            "(?:验证码|校验码|verification\\s*code|code)[^0-9]{0,24}(\\d{6})",
            java.util.regex.Pattern.CASE_INSENSITIVE);
    private static final java.util.regex.Pattern CODE_ANY =
            java.util.regex.Pattern.compile("\\b(\\d{6})\\b");

    private String extractMailCode(String txt) {
        if (txt == null) return null;
        java.util.regex.Matcher c = CODE_CTX.matcher(txt);
        if (c.find()) return c.group(1);
        java.util.regex.Matcher a = CODE_ANY.matcher(txt);
        if (a.find()) return a.group(1);
        return null;
    }

    private String waitForMailCode(String addr) {
        com.coretools.magnet.cred.TempTfMail box = new com.coretools.magnet.cred.TempTfMail(netProxy);
        for (int i = 0; i < 40; i++) {
            try {
                java.util.List<com.coretools.magnet.cred.TempTfMail.Message> msgs = box.getMessages(addr);
                if (msgs != null) {
                    // ★ 接手补丁：优先最新邮件，且优先「验证码」附近的 6 位数字
                    // （正文里的时间戳/订单号也是 6 位，旧逻辑取第一个会串号）
                    for (int k = msgs.size() - 1; k >= 0; k--) {
                        com.coretools.magnet.cred.TempTfMail.Message m = msgs.get(k);
                        String txt = (m.subject == null ? "" : m.subject) + " "
                                + (m.body == null ? "" : m.body);
                        String c = extractMailCode(txt);
                        if (c != null) return c;
                    }
                }
            } catch (Exception e) {
                L("mail poll err " + e);
            }
            try { Thread.sleep(3000); } catch (InterruptedException ignored) { }
        }
        return null;
    }

    /** auth/signin（SignInRequest 8 字段，第 18 轮）。 */
    private String signin(String em, String pwd, String captchaToken) {
        try {
            JSONObject b = new JSONObject();
            b.put("client_id", CAP_CID);
            b.put("client_secret", CAP_SECRET);
            b.put("username", em);
            b.put("password", pwd);
            if (captchaToken != null && captchaToken.length() > 0) {
                b.put("captcha_token", captchaToken);
            }
            String r = httpPostJson("https://user.mypikpak.com/v1/auth/signin",
                    b.toString(), captchaToken);
            if (r != null) classifyError(r);
            return r;
        } catch (Exception e) {
            L("signin err " + e);
            return null;
        }
    }

    /** verification/verify -> verification_token. */
    private String verificationVerify(String vid, String code, String em, String captchaToken) {
        String r = verificationVerifyRaw(vid, code, em, captchaToken);
        // ★ 接手补丁（对应交接包 A.13）：verify 的 username 和 signup 同源，
        // 完整邮箱 36 字符会被 "username must less than 25" 挡掉；命中该错误就用短名重试一次。
        if (r != null && r.indexOf("less than 25") >= 0) {
            String shortName = shortUsername();
            L("verify username too long -> retry with " + shortName);
            r = verificationVerifyRaw(vid, code, shortName, captchaToken);
        }
        if (r == null) return null;
        try {
            return new JSONObject(r).optString("verification_token", null);
        } catch (Exception e) {
            L("verificationVerify parse err " + e);
            return null;
        }
    }

    private String verificationVerifyRaw(String vid, String code, String em, String captchaToken) {
        try {
            JSONObject b = new JSONObject();
            b.put("client_id", CAP_CID);
            b.put("client_secret", CAP_SECRET);
            b.put("verification_id", vid);
            b.put("verification_code", code);
            b.put("username", em);
            if (captchaToken != null && captchaToken.length() > 0) {
                b.put("captcha_token", captchaToken);
            }
            return httpPostJson("https://user.mypikpak.com/v1/auth/verification/verify",
                    b.toString(), captchaToken);
        } catch (Exception e) {
            L("verificationVerify err " + e);
            return null;
        }
    }

    /** signup / verify 共用的短用户名（≤24 字符）。 */
    private String shortUsername() {
        String u = "pk" + Long.toHexString(
                System.currentTimeMillis() ^ (long) (Math.random() * 0xFFFFFF));
        if (u.length() > 24) u = u.substring(0, 24);
        return u;
    }

    /**
     * ★ 接手补丁（对应交接包 A.1）：注册/登录成功后必须落盘，否则 token 只在静态字段里，
     * 进程一死全丢，一次天御成功的配额就白烧了。
     * 三个落点：AccountPool(files/accounts/pikpak_accounts.jsonl)、
     * 独立 new_accounts.jsonl、logcat 一行 POOL_APPEND（run-as 抓不到时兜底）。
     */
    private void persistAccount(String how) {
        if (sAccessToken == null || sAccessToken.length() < 20) {
            L("persistAccount skip: no access_token");
            return;
        }
        try {
            java.text.SimpleDateFormat fmt =
                    new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.US);
            String now = fmt.format(new java.util.Date());
            java.util.LinkedHashMap<String, String> acc = new java.util.LinkedHashMap<String, String>();
            acc.put("email", sEmail == null ? "" : sEmail);
            acc.put("password", sPassword == null ? "" : sPassword);
            acc.put("access_token", sAccessToken);
            acc.put("refresh_token", sRefreshToken == null ? "" : sRefreshToken);
            acc.put("user_id", sUserId == null ? "" : sUserId);
            acc.put("device_id", curDev());
            acc.put("captcha_sign", "1." + curSign());
            acc.put("pair_source", "HeadlessFlow/" + how + "@" + now);
            acc.put("quota_gb", "6.0");
            acc.put("quota_free_gb", "6.0");
            acc.put("verified", "true");
            acc.put("token_valid", "true");
            acc.put("state", "active");
            acc.put("used", "false");
            acc.put("registered_at", now);
            acc.put("refreshed_at", now);
            acc.put("rt_status", "ok");
            acc.put("rt_version", "0");
            acc.put("source", how);

            String json = new JSONObject(acc).toString();
            com.coretools.magnet.cred.AccountPool.append(sApp, "pikpak", acc);

            File f = new File(sApp.getFilesDir(), "pikpak_new_accounts.jsonl");
            FileOutputStream fo = new FileOutputStream(f, true);
            fo.write((json + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();

            L("saved to pool: " + f.getAbsolutePath() + " (" + json.length() + "B)");
            // 别把整行账号 JSON（含 password / access_token / refresh_token）打进 logcat：
            // adb logcat、诊断包导出、旧机 READ_LOGS 应用都能直接拿到整池号
            L("POOL_APPEND " + maskEmail(sEmail) + " token_len=" + (sAccessToken == null ? 0 : sAccessToken.length())
                    + " rt_len=" + (sRefreshToken == null ? 0 : sRefreshToken.length())
                    + " dev=" + shortDev());
        } catch (Throwable t) {
            L("persistAccount err " + t);
        }
    }


    /** auth/signup -> raw JSON. */
    /** auth/signup -> raw JSON. Mirrors cloud.xbase.sdk.auth.model.SignUpRequest. */
    private String signup(String em, String pwd, String verificationToken, String captchaToken) {
        try {
            // ★★★ 第 68 轮修复：username 必须 <= 25 字符！
            // 之前直接塞完整邮箱（36 字符）→ 400 "username must less than 25"
            // verification_id 的 JWT 里已绑定 email，username 只是账号显示名，
            // 用短的随机串即可。
            String uname = shortUsername();
            JSONObject b = new JSONObject();
            b.put("client_id", CAP_CID);
            b.put("client_secret", CAP_SECRET);
            b.put("username", uname);
            b.put("email", em);
            b.put("password", pwd);
            b.put("locale", "zh-CN");
            if (verificationToken != null && verificationToken.length() > 0) {
                b.put("verification_token", verificationToken);
            }
            if (captchaToken != null && captchaToken.length() > 0) {
                b.put("captcha_token", captchaToken);
            }
            L("signup body=" + b.toString().substring(0, Math.min(280, b.length())));
            return httpPostJson("https://user.mypikpak.com/v1/auth/signup",
                    b.toString(), captchaToken);
        } catch (Exception e) {
            L("signup err " + e);
            return null;
        }
    }


    private String findPageTarget() {
        try {
            JSONArray arr = new JSONArray(CdpClient.httpJson("/json"));
            String best = null;
            for (int i = 0; i < arr.length(); i++) {
                JSONObject o = arr.optJSONObject(i);
                if (o == null) continue;
                String ws = o.optString("webSocketDebuggerUrl", "");
                String url = o.optString("url", "");
                if (ws.indexOf("/devtools/page/") < 0) continue;
                if (url.endsWith(".js") || url.indexOf("sw.js") >= 0) continue;
                String path = ws.substring(ws.indexOf("/devtools/page/"));
                if (url.indexOf("mypikpak.com") >= 0) return path;
                if (!url.equals("about:blank")) best = path;
            }
            return best;
        } catch (Throwable t) {
            L("findPageTarget err " + t);
            return null;
        }
    }

    private static JSONObject extractJson(String body) {
        if (body == null) return null;
        try {
            JSONObject w = new JSONObject(body);
            String inner = w.optString("body", null);
            if (inner != null) {
                inner = unquote(inner);
                if (inner != null && inner.trim().startsWith("{")) return new JSONObject(inner);
            }
            if (body.trim().startsWith("{")) return w;
        } catch (Exception ignored) { }
        return null;
    }

    private static String unquote(String s) {
        if (s == null) return null;
        s = s.trim();
        if (s.startsWith("\"") && s.endsWith("\"") && s.length() >= 2) {
            s = s.substring(1, s.length() - 1).replace("\\/", "/").replace("\\\"", "\"");
        }
        return s;
    }

    private static double jsonDouble(String s, String key) {
        try {
            int i = s.indexOf("\"" + key + "\"");
            if (i < 0) return 0;
            int c = s.indexOf(':', i), e = c + 1;
            while (e < s.length()
                    && (Character.isDigit(s.charAt(e)) || s.charAt(e) == '.' || s.charAt(e) == '-')) {
                e++;
            }
            return Double.parseDouble(s.substring(c + 1, e));
        } catch (Exception ex) {
            return 0;
        }
    }

    private void httpDownload(String urlStr, File out) throws Exception {
        Exception last = null;
        for (int attempt = 0; attempt < 3; attempt++) {
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(urlStr).openConnection(netProxy);
                c.setConnectTimeout(20000);
                c.setReadTimeout(40000);
                c.setRequestProperty("User-Agent", UA_HTTP);
                c.setRequestProperty("Referer", "https://user.mypikpak.com/");
                try (InputStream in = c.getInputStream();
                     FileOutputStream fo = new FileOutputStream(out)) {
                    byte[] buf = new byte[8192];
                    int n;
                    while ((n = in.read(buf)) > 0) fo.write(buf, 0, n);
                } finally {
                    c.disconnect();
                }
                if (out.length() > 1000) {
                    L("download ok attempt=" + attempt + " bytes=" + out.length());
                    return;
                }
            } catch (Exception e) {
                last = e;
                L("download attempt " + attempt + " failed: " + e);
                try { Thread.sleep(1500); } catch (InterruptedException ignored) { }
            }
        }
        if (last != null) throw last;
    }
}
