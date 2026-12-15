package com.coretools.magnet;

import android.content.Context;
import android.os.Looper;
import android.util.Log;

import com.coretools.magnet.cred.TempTfMail;

import android.annotation.SuppressLint;
import android.os.Handler;
import android.view.MotionEvent;
import android.view.View;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.webkit.ValueCallback;

import java.util.concurrent.CountDownLatch;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.Charset;
import java.security.SecureRandom;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Seedr 补号（v2）：解决 Turnstile 与激活信两个卡点。
 *
 * 与旧 cred.SeedrRegistrar 的差别：
 * 1. Turnstile：WebView 给真实尺寸 + 去掉 UA 里的 "wv" + 基础 stealth，
 *    渲染后主动 dispatchTouchEvent 点复选框（managed 模式会停在「Verify you are human」等一次点击，
 *    只 render 不点永远拿不到 token）。
 * 2. 激活信：mail.tm 的域名被 Seedr 黑名单拒收，改用 temp.tf 的 @outlook.com plus-alias。
 */
public final class SeedrRefill {
    private static final String TAG = "SeedrTS";

    private static final String API = "https://www.seedr.cc/api/v0.1";
    private static final String SIGNUP_PAGE = "https://www.seedr.cc/auth/pages/signup";
    private static final String ORIGIN = "https://www.seedr.cc";
    private static final String REFERER_SIGNUP = "https://www.seedr.cc/auth/pages/signup";
    private static final String REFERER_HOME = "https://www.seedr.cc/";
    private static final String SITEKEY = "0x4AAAAAAA_AMaPbAL-aEd6c";

    /** 去掉 wv 标记的移动 Chrome UA。 */
    private static final String UA =
            "Mozilla/5.0 (Linux; Android 14; K) AppleWebKit/537.36 "
            + "(KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36";

    private static final Charset UTF8 = Charset.forName("UTF-8");
    private static final Pattern ACT_RE = Pattern.compile("token=([0-9a-f]{16,})");
    private static final String ALNUM =
            "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

    private static final String STEALTH_JS =
            "(function(){"
            + "try{Object.defineProperty(navigator,'webdriver',{get:function(){return undefined;}});}catch(e){}"
            + "try{Object.defineProperty(navigator,'languages',{get:function(){return ['zh-CN','zh','en'];}});}catch(e){}"
            + "try{Object.defineProperty(navigator,'plugins',{get:function(){return [1,2,3,4,5];}});}catch(e){}"
            + "if(!window.chrome){window.chrome={runtime:{},loadTimes:function(){return {};},csi:function(){return {};}};}"
            + "return 'ok';})()";

    private static final String RENDER_JS =
            "(function(){"
            + "window.__TS_TOKEN__='';window.__TS_ERR__='';"
            + "var old=document.getElementById('myTS');if(old)old.remove();"
            + "var d=document.createElement('div');d.id='myTS';"
            + "d.style.cssText='position:fixed;left:8px;top:90px;width:320px;height:80px;z-index:2147483647;background:#fff;';"
            + "document.body.appendChild(d);"
            + "try{window.turnstile.render('#myTS',{sitekey:'" + SITEKEY + "',appearance:'always',theme:'light',"
            + "callback:function(t){window.__TS_TOKEN__=t;},"
            + "'error-callback':function(e){window.__TS_ERR__=String(e);},"
            + "'timeout-callback':function(){window.__TS_ERR__='timeout';}});}catch(e){window.__TS_ERR__=String(e);}"
            + "return 'ok';})()";

    private static final String RECT_JS =
            "(function(){"
            + "var r=null;"
            + "var d=document.getElementById('myTS');"
            + "var f=document.querySelector('#myTS iframe');"
            + "var c=document.querySelector('iframe[src*=\"challenges.cloudflare.com\"]');"
            + "if(c&&c.getBoundingClientRect().height>100){r=c.getBoundingClientRect();}"
            + "else if(f){r=f.getBoundingClientRect();}"
            + "else if(d){r=d.getBoundingClientRect();}"
            + "if(!r)return '';"
            + "return JSON.stringify({x:Math.round(r.left),y:Math.round(r.top),w:Math.round(r.width),h:Math.round(r.height)});})()";

    private SeedrRefill() { }

    /** 跑一次完整注册，成功返回 email/password/uid。必须在后台线程调用。 */
    public static Map<String, String> run(Context ctx) throws Exception {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            throw new IllegalStateException("SeedrRefill.run() 必须在后台线程");
        }
        clearProxy();

        String email = new TempTfMail().createOutlook();
        String pwd = "Seedr" + rnd(12) + "@2026";
        Log.i(TAG, "mailbox=" + email);

        String token = turnstile(ctx);
        if (token == null || token.length() < 10) {
            throw new Exception("Turnstile 没出 token（点复选框后 30s 仍为空）");
        }
        Log.i(TAG, "turnstile token len=" + token.length());

        String uid = register(email, pwd, token);
        activate(email);

        Map<String, String> out = new LinkedHashMap<String, String>();
        out.put("email", email);
        out.put("password", pwd);
        out.put("uid", uid);
        return out;
    }

    // ---------------- Turnstile ----------------

    @SuppressLint("SetJavaScriptEnabled")
    private static String turnstile(final Context ctx) {
        final Handler main = new Handler(Looper.getMainLooper());
        final CountDownLatch made = new CountDownLatch(1);
        final WebView[] ref = new WebView[1];
        main.post(new Runnable() {
            public void run() {
                try {
                    WebView v = new WebView(ctx);
                    WebSettings st = v.getSettings();
                    st.setJavaScriptEnabled(true);
                    st.setDomStorageEnabled(true);
                    st.setDatabaseEnabled(true);
                    st.setUserAgentString(UA);
                    v.setWebViewClient(new WebViewClient());
                    v.measure(View.MeasureSpec.makeMeasureSpec(420, View.MeasureSpec.EXACTLY),
                            View.MeasureSpec.makeMeasureSpec(720, View.MeasureSpec.EXACTLY));
                    v.layout(0, 0, 420, 720);
                    ref[0] = v;
                } catch (Throwable t) { Log.w(TAG, "webview " + t); }
                made.countDown();
            }
        });
        try { made.await(); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
        final WebView v = ref[0];
        if (v == null) return "";
        try {
            load(v, SIGNUP_PAGE);
            js(v, STEALTH_JS);
            boolean loaded = false;
            for (int i = 0; i < 15; i++) {
                String t = js(v, "typeof window.turnstile");
                Log.i(TAG, "load " + i + "=" + t);
                if ("object".equals(t)) { loaded = true; break; }
                sleep(2000);
            }
            if (!loaded) return "";
            js(v, RENDER_JS);
            sleep(2000);
            for (int i = 0; i < 28; i++) {
                String token = js(v, "window.__TS_TOKEN__ || ''");
                if (token != null && token.length() > 10) {
                    Log.i(TAG, "token len=" + token.length());
                    return token;
                }
                if (i % 3 == 2) {
                    String rect = js(v, RECT_JS);
                    int[] xy = parseRect(rect);
                    Log.i(TAG, "i=" + i + " rect=" + rect + " err=" + js(v, "window.__TS_ERR__ || ''"));
                    if (xy != null) {
                        if (xy[3] > 100) tap(v, xy[0] + xy[2] / 2, xy[1] + xy[3] / 2);
                        else tap(v, xy[0] + 30, xy[1] + Math.max(20, xy[3] / 2));
                    }
                }
                sleep(1200);
            }
            Log.w(TAG, "no token err=" + js(v, "window.__TS_ERR__ || ''"));
            return "";
        } catch (Throwable t) {
            Log.w(TAG, "turnstile err " + t);
            return "";
        } finally {
            main.post(new Runnable() { public void run() {
                try { v.stopLoading(); v.destroy(); } catch (Throwable ignore) { }
            }});
        }
    }

    private static void load(final WebView v, final String url) {
        final Handler main = new Handler(Looper.getMainLooper());
        main.post(new Runnable() { public void run() { v.loadUrl(url); } });
        sleep(6000);
    }

    /** evaluateJavascript 的同步包装：主线程求值，后台线程等回调。 */
    private static String js(final WebView v, final String code) {
        final Handler main = new Handler(Looper.getMainLooper());
        final String[] out = new String[]{""};
        final CountDownLatch l = new CountDownLatch(1);
        main.post(new Runnable() {
            public void run() {
                try {
                    v.evaluateJavascript(code, new ValueCallback<String>() {
                        public void onReceiveValue(String value) {
                            out[0] = value;
                            l.countDown();
                        }
                    });
                } catch (Throwable t) { l.countDown(); }
            }
        });
        try { l.await(15, java.util.concurrent.TimeUnit.SECONDS); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
        return unquote(out[0]);
    }

    /** evaluateJavascript 把结果 JSON 编码过（字符串带引号、内部转义）。 */
    private static String unquote(String v) {
        if (v == null) return "";
        String t = v.trim();
        if ("null".equals(t)) return "";
        if (t.startsWith("\"") && t.endsWith("\"") && t.length() >= 2) {
            t = t.substring(1, t.length() - 1);
            t = t.replace("\\\"", "\"").replace("\\n", "\n").replace("\\\\", "\\");
            return t;
        }
        return t;
    }

    /** 真实点一下：把 MotionEvent 喂给 WebView 输入管线（Turnstile 复选框就吃这个）。 */
    private static void tap(final WebView v, final int x, final int y) {
        final Handler main = new Handler(Looper.getMainLooper());
        main.post(new Runnable() {
            public void run() {
                try {
                    long t0 = android.os.SystemClock.uptimeMillis();
                    MotionEvent down = MotionEvent.obtain(t0, t0, MotionEvent.ACTION_DOWN, x, y, 0);
                    MotionEvent move = MotionEvent.obtain(t0, t0 + 45, MotionEvent.ACTION_MOVE, x + 1, y + 1, 0);
                    MotionEvent up = MotionEvent.obtain(t0, t0 + 95, MotionEvent.ACTION_UP, x + 1, y + 1, 0);
                    v.dispatchTouchEvent(down);
                    v.dispatchTouchEvent(move);
                    v.dispatchTouchEvent(up);
                    down.recycle(); move.recycle(); up.recycle();
                    Log.i(TAG, "tap " + x + "," + y);
                } catch (Throwable t) { Log.w(TAG, "tap " + t); }
            }
        });
        sleep(200);
    }

    private static int[] parseRect(String js) {
        if (js == null) return null;
        String t = js.trim();
        if (t.length() < 8 || "null".equals(t) || t.startsWith("\"\"")) return null;
        if (t.startsWith("\"")) t = t.substring(1, t.length() - 1).replace("\\\"", "\"");
        try {
            JSONObject j = new JSONObject(t);
            int w = j.optInt("w");
            if (w <= 0) return null;
            return new int[]{j.optInt("x"), j.optInt("y"), w, j.optInt("h")};
        } catch (Throwable e) { return null; }
    }

    // ---------------- 注册 API ----------------

    private static String register(String email, String pwd, String token) throws Exception {
        Session s = new Session();
        Map<String, String> h = new LinkedHashMap<String, String>();
        h.put("Origin", ORIGIN);
        h.put("Referer", REFERER_SIGNUP);

        get(s, SIGNUP_PAGE, h);

        Resp pt = get(s, API + "/auth/ptok", h);
        String sbvt = pt.json == null ? "" : pt.json.optString("sbvt", "");
        if (sbvt.length() == 0) throw new Exception("取 sbvt 失败 " + (pt.body == null ? "" : cut(pt.body)));

        JSONObject verify = new JSONObject();
        verify.put("username", email);
        verify.put("password", pwd);
        verify.put("optin", "1");
        verify.put("accept_terms", "on");
        verify.put("seedr_sbvt", sbvt);
        verify.put("cf-turnstile-response", token);
        Resp rv = post(s, API + "/auth/create/verify", h, verify.toString());
        if (!ok(rv)) throw new Exception("create/verify " + rv.code + " " + cut(rv.body));

        JSONObject create = new JSONObject();
        create.put("try_login", true);
        Resp rc = post(s, API + "/auth/create", h, create.toString());
        if (!ok(rc)) throw new Exception("create " + rc.code + " " + cut(rc.body));
        String uid = rc.json.optString("user_id", "");
        if (uid.length() == 0) uid = String.valueOf(rc.json.optLong("user_id", 0L));
        return uid;
    }

    private static void activate(String email) throws Exception {
        TempTfMail mail = new TempTfMail();
        TempTfMail.Message m = mail.waitForMessage(email, 180000L, 5000L,
                new java.util.function.Predicate<TempTfMail.Message>() {
                    public boolean test(TempTfMail.Message msg) {
                        String all = (msg.subject == null ? "" : msg.subject) + " "
                                + (msg.body == null ? "" : msg.body);
                        return all.toLowerCase().contains("seedr") || ACT_RE.matcher(all).find();
                    }
                });
        if (m == null) throw new Exception("激活邮件超时（temp.tf outlook）");
        String tok = TempTfMail.extractToken(m.subject, m.body);
        if (tok == null) {
            Matcher mm = ACT_RE.matcher((m.body == null ? "" : m.body) + " " + (m.subject == null ? "" : m.subject));
            if (mm.find()) tok = mm.group(1);
        }
        if (tok == null) throw new Exception("邮件里没解出激活 token");
        Map<String, String> h = new LinkedHashMap<String, String>();
        h.put("Origin", ORIGIN);
        h.put("Referer", REFERER_HOME);
        Resp r = post(new Session(), API + "/auth/activate", h, "{\"token\":\"" + tok + "\"}");
        if (!ok(r)) throw new Exception("activate " + r.code + " " + cut(r.body));
        Log.i(TAG, "activated " + email);
    }

    // ---------------- HTTP ----------------

    private static final class Session {
        final Map<String, String> cookies = new LinkedHashMap<String, String>();

        void collect(HttpURLConnection c) {
            Map<String, List<String>> hdrs = c.getHeaderFields();
            for (Map.Entry<String, List<String>> e : hdrs.entrySet()) {
                if (e.getKey() != null && "Set-Cookie".equalsIgnoreCase(e.getKey())) {
                    for (String v : e.getValue()) {
                        if (v == null) continue;
                        int semi = v.indexOf(';');
                        String nv = semi >= 0 ? v.substring(0, semi) : v;
                        int eq = nv.indexOf('=');
                        if (eq > 0) cookies.put(nv.substring(0, eq).trim(), nv.substring(eq + 1).trim());
                    }
                }
            }
        }

        String header() {
            if (cookies.isEmpty()) return null;
            StringBuilder b = new StringBuilder();
            for (Map.Entry<String, String> e : cookies.entrySet()) {
                if (b.length() > 0) b.append("; ");
                b.append(e.getKey()).append('=').append(e.getValue());
            }
            return b.toString();
        }
    }

    private static final class Resp {
        int code; String body; JSONObject json;
    }

    private static Resp get(Session s, String url, Map<String, String> h) {
        return req(s, "GET", url, h, null);
    }

    private static Resp post(Session s, String url, Map<String, String> h, String body) {
        return req(s, "POST", url, h, body);
    }

    private static Resp req(Session s, String method, String url, Map<String, String> h, String body) {
        Resp r = new Resp();
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
            c.setRequestMethod(method);
            c.setConnectTimeout(20000);
            c.setReadTimeout(30000);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Accept", "application/json, text/plain, */*");
            c.setRequestProperty("Accept-Language", "zh-CN,zh;q=0.9,en;q=0.8");
            if (h != null) for (Map.Entry<String, String> e : h.entrySet()) c.setRequestProperty(e.getKey(), e.getValue());
            String ck = s.header();
            if (ck != null) c.setRequestProperty("Cookie", ck);
            if (body != null) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", "application/json");
                OutputStream o = c.getOutputStream();
                o.write(body.getBytes(UTF8));
                o.flush(); o.close();
            }
            r.code = c.getResponseCode();
            s.collect(c);
            InputStream in = r.code >= 400 ? c.getErrorStream() : c.getInputStream();
            r.body = read(in);
            try { r.json = new JSONObject(r.body); } catch (Throwable ignore) { }
        } catch (Throwable t) {
            r.code = -1;
            r.body = "err " + t;
        } finally {
            if (c != null) c.disconnect();
        }
        return r;
    }

    private static boolean ok(Resp r) {
        if (r == null || r.json == null) return false;
        Object v = r.json.opt("success");
        if (v == null) return false;
        if (v instanceof Boolean) return ((Boolean) v).booleanValue();
        if (v instanceof Number) return ((Number) v).doubleValue() != 0;
        String s = String.valueOf(v);
        return "true".equalsIgnoreCase(s) || "1".equals(s);
    }

    private static String read(InputStream in) {
        if (in == null) return "";
        try {
            ByteArrayOutputStream b = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            return new String(b.toByteArray(), UTF8);
        } catch (Throwable t) { return ""; }
        finally { try { in.close(); } catch (Throwable ignore) { } }
    }

    private static void clearProxy() {
        try {
            System.clearProperty("http.proxyHost"); System.clearProperty("http.proxyPort");
            System.clearProperty("https.proxyHost"); System.clearProperty("https.proxyPort");
        } catch (Throwable ignore) { }
    }

    private static void sleep(long ms) {
        try { Thread.sleep(ms); } catch (InterruptedException e) { Thread.currentThread().interrupt(); }
    }

    private static String rnd(int n) {
        SecureRandom r = new SecureRandom();
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < n; i++) b.append(ALNUM.charAt(r.nextInt(ALNUM.length())));
        return b.toString();
    }

    private static String cut(String s) {
        if (s == null) return "";
        return s.length() > 160 ? s.substring(0, 160) : s;
    }
}
