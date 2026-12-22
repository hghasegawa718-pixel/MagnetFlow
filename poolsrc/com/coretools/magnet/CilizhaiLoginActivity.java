package com.coretools.magnet;

import android.app.Activity;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.text.InputType;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.net.http.SslError;
import android.webkit.CookieManager;
import android.webkit.ValueCallback;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.SslErrorHandler;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.lang.reflect.Method;
import java.util.HashMap;
import java.util.Map;

/**
 * 磁力宅登录：手动在浏览器里登录，登录后一键抓取 token 存进号池。
 * 两种入口：① 页面已登录 → 自动扫 cookie/localStorage；② 直接粘贴 token。
 */
public final class CilizhaiLoginActivity extends Activity {
    private static final String TAG = "ClzLogin";
    private static final String HOME = "http://pc.miao2021.cn/#/auth/login";

    private WebView wv;
    private EditText input;
    private TextView status;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);

        LinearLayout bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.HORIZONTAL);
        bar.setPadding(12, 8, 12, 8);
        final EditText urlIn = new EditText(this);
        urlIn.setText(HOME);
        urlIn.setSingleLine(true);
        urlIn.setInputType(InputType.TYPE_TEXT_VARIATION_URI);
        bar.addView(urlIn, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        Button go = new Button(this);
        go.setText("打开");
        bar.addView(go);

        wv = new WebView(this);
        WebSettings s = wv.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setUserAgentString("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36");
        s.setUseWideViewPort(true);
        s.setLoadWithOverviewMode(true);
        s.setSupportZoom(true);
        s.setBuiltInZoomControls(true);
        s.setDisplayZoomControls(false);
        CookieManager.getInstance().setAcceptCookie(true);
        // 关键：页面是 http://pc.miao2021.cn，会 302 到 https；证书链有问题时
        // 空 WebViewClient 的 onReceivedSslError 默认 cancel，表现为整块 WebView 黑屏。
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        wv.setWebViewClient(new WebViewClient() {
            @Override public void onReceivedSslError(WebView v, SslErrorHandler h, android.net.http.SslError e) {
                Log.w(TAG, "ssl error " + e.getUrl() + " -> proceed");
                h.proceed();
            }
            @Override public void onReceivedError(WebView v, int code, String desc, String url) {
                Log.w(TAG, "load error " + code + " " + desc + " " + url);
            }
            @Override public void onPageFinished(WebView v, String url) {
                Log.i(TAG, "pageFinished " + url);
            }
        });
        root.addView(bar);
        root.addView(wv, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setPadding(16, 16, 16, 8);
        input = new EditText(this);
        input.setHint("登录后点抓取；也可直接粘贴 token");
        input.setInputType(InputType.TYPE_CLASS_TEXT);
        row.addView(input, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        Button grab = new Button(this);
        grab.setText("抓取");
        row.addView(grab);
        Button scan = new Button(this);
        scan.setText("列链接");
        row.addView(scan);
        root.addView(row);

        LinearLayout form = new LinearLayout(this);
        form.setOrientation(LinearLayout.HORIZONTAL);
        form.setPadding(12, 0, 12, 4);
        final EditText phone = new EditText(this);
        phone.setHint("手机号");
        phone.setSingleLine(true);
        phone.setInputType(InputType.TYPE_CLASS_PHONE);
        form.addView(phone, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        final EditText pwd = new EditText(this);
        pwd.setHint("密码");
        pwd.setSingleLine(true);
        pwd.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        form.addView(pwd, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        Button fill = new Button(this);
        fill.setText("填入");
        form.addView(fill);
        root.addView(form);

        LinearLayout ops2 = new LinearLayout(this);
        ops2.setOrientation(LinearLayout.HORIZONTAL);
        ops2.setPadding(12, 0, 12, 4);
        Button doLogin = new Button(this);
        doLogin.setText("点登录");
        ops2.addView(doLogin);
        Button up = new Button(this);
        up.setText("↑");
        ops2.addView(up);
        Button down = new Button(this);
        down.setText("↓");
        ops2.addView(down);
        Button left = new Button(this);
        left.setText("←");
        ops2.addView(left);
        Button right = new Button(this);
        right.setText("→");
        ops2.addView(right);
        Button zo = new Button(this);
        zo.setText("－");
        ops2.addView(zo);
        Button zi = new Button(this);
        zi.setText("＋");
        ops2.addView(zi);
        root.addView(ops2);

        status = new TextView(this);
        status.setPadding(16, 4, 16, 4);
        status.setText("先在页面上登录，登录成功后点「抓取」");
        root.addView(status);

        LinearLayout ops = new LinearLayout(this);
        ops.setOrientation(LinearLayout.HORIZONTAL);
        ops.setGravity(Gravity.END);
        ops.setPadding(16, 0, 16, 16);
        Button save = new Button(this);
        save.setText("保存并校验");
        ops.addView(save);
        Button close = new Button(this);
        close.setText("关闭");
        ops.addView(close);
        root.addView(ops);

        setContentView(root);
        wv.loadUrl(HOME);
        scan.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                String js = "(function(){var o=[];var n=document.querySelectorAll('a,button');"
                        + "for(var i=0;i<n.length&&i<60;i++){var e=n[i];var t=(e.innerText||e.textContent||'').trim().slice(0,12);"
                        + "var h=e.getAttribute('href')||e.getAttribute('data-href')||'';"
                        + "if(t||h)o.push(t+'@'+h)}return o.join(' | ')})()";
                wv.evaluateJavascript(js, new ValueCallback<String>() {
                    public void onReceiveValue(String v) {
                        String t = v == null ? "" : v.replace("\\u003c","<").replace("\\u003e",">");
                        status.setText(t.length() > 600 ? t.substring(0, 600) : t);
                        Log.i(TAG, "links " + t);
                    }
                });
            }
        });
        final float[] zoomLv = {1f};
        fill.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                String ph = phone.getText().toString().trim();
                String pw = pwd.getText().toString();
                String js = "(function(){var es=document.querySelectorAll('input');var out='n='+es.length;"
                        + "for(var i=0;i<es.length;i++){var e=es[i];var ty=(e.type||'').toLowerCase();"
                        + "var v = ty==='password' ? " + jsStr(pw) + " : (" + jsStr(ph) + "||null);"
                        + "if(v===null)continue;var d=Object.getOwnPropertyDescriptor(e.constructor.prototype,'value');"
                        + "try{if(d&&d.set)d.set.call(e,v);else e.value=v}catch(x){e.value=v}"
                        + "e.dispatchEvent(new Event('input',{bubbles:true}));e.dispatchEvent(new Event('change',{bubbles:true}));"
                        + "out+=' '+ty+'='+v.length}return out})()";
                wv.evaluateJavascript(js, new ValueCallback<String>() {
                    public void onReceiveValue(String r) { status.setText("填入: " + r); }
                });
            }
        });
        doLogin.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                String js = "(function(){var n=document.querySelectorAll('button,a,div,span');"
                        + "for(var i=0;i<n.length;i++){var t=(n[i].innerText||'').trim();"
                        + "if(t&&t.length<=8&&(t.indexOf('登录')>=0||t.indexOf('登 录')>=0)){n[i].click();return 'clicked:'+t}}"
                        + "return 'notfound'})()";
                wv.evaluateJavascript(js, new ValueCallback<String>() {
                    public void onReceiveValue(String r) { status.setText("点登录: " + r); }
                });
            }
        });
        final WebView wvv = wv;
        up.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { wvv.evaluateJavascript("window.scrollBy(0,-400);document.documentElement.scrollTop-=400", null); }
        });
        down.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { wvv.evaluateJavascript("window.scrollBy(0,400);document.documentElement.scrollTop+=400", null); }
        });
        left.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { wvv.evaluateJavascript("window.scrollBy(-300,0)", null); }
        });
        right.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { wvv.evaluateJavascript("window.scrollBy(300,0)", null); }
        });
        zo.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                zoomLv[0] = Math.max(0.4f, zoomLv[0] - 0.15f);
                wvv.evaluateJavascript("document.body.style.zoom='" + zoomLv[0] + "';document.documentElement.style.zoom='" + zoomLv[0] + "'", null);
                status.setText("缩放 " + Math.round(zoomLv[0] * 100) + "%");
            }
        });
        zi.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                zoomLv[0] = Math.min(2.0f, zoomLv[0] + 0.15f);
                wvv.evaluateJavascript("document.body.style.zoom='" + zoomLv[0] + "';document.documentElement.style.zoom='" + zoomLv[0] + "'", null);
                status.setText("缩放 " + Math.round(zoomLv[0] * 100) + "%");
            }
        });
        go.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                String u = urlIn.getText().toString().trim();
                if (u.length() == 0) return;
                if (!u.startsWith("http")) u = "https://" + u;
                status.setText("打开 " + u);
                wv.loadUrl(u);
            }
        });

        grab.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { grabToken(); }
        });
        save.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                String t = input.getText().toString().trim();
                if (t.length() < 8) { toast("token 太短"); return; }
                saveAndVerify(t);
            }
        });
        close.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { finish(); }
        });
    }

    private void grabToken() {
        String js = "(function(){var o={};"
                + "try{o.cookie=document.cookie||''}catch(e){o.cookie=''}"
                + "try{var l={};for(var i=0;i<localStorage.length;i++){var k=localStorage.key(i);l[k]=localStorage.getItem(k)}o.ls=l}catch(e){o.ls={}}"
                + "try{var s={};for(var i=0;i<sessionStorage.length;i++){var k=sessionStorage.key(i);s[k]=sessionStorage.getItem(k)}o.ss=s}catch(e){o.ss={}}"
                + "return JSON.stringify(o)})()";
        wv.evaluateJavascript(js, new ValueCallback<String>() {
            public void onReceiveValue(String v) {
                String cookie = CookieManager.getInstance().getCookie(HOME);
                // 把抓到的原始数据完整打进 logcat，先看清网页里到底有什么键。
                Log.i(TAG, "[cilizhai] grab raw=" + (v == null ? "null" : v));
                Log.i(TAG, "[cilizhai] grab cookie=" + cookie);
                java.io.File dump = new java.io.File(getFilesDir(), "cilizhai_grab.txt");
                try {
                    java.io.FileOutputStream fo = new java.io.FileOutputStream(dump, false);
                    fo.write(("RAW=" + v + "\nCOOKIE=" + cookie + "\n").getBytes("UTF-8"));
                    fo.flush(); fo.close();
                } catch (Throwable ignore) { }
                String tok = extract(v, cookie);
                if (tok == null) { status.setText("没抓到 token：确认已经登录，或直接把 token 粘到上面"); return; }
                input.setText(tok);
                // ★ token 和 device_id 是绑定的（签名 device_id/token/timestamp）。
                //   只抓 token 不抓 device_id，API 会一直 E_INVALID_TOKEN。
                String dev = extractDevice(v, cookie);
                if (dev != null) {
                    saveDeviceId(dev);
                    status.setText("抓到 token（" + tok.length() + " 字符）+ device_id（"
                            + dev.substring(0, 8) + "…），点保存并校验");
                } else {
                    status.setText("抓到 token（" + tok.length()
                            + " 字符），但没抓到 device_id —— 校验可能失败");
                }
            }
        });
    }

    /** 从 cookie + localStorage JSON 里挖 token。 */
    private static String extract(String jsJson, String cookie) {
        try {
            String all = (jsJson == null ? "" : jsJson) + "|" + (cookie == null ? "" : cookie);
            all = all.replace("\\\"", "\"");
            java.util.regex.Matcher m = java.util.regex.Pattern
                    .compile("(?i)token[\"']?\\s*[:=]\\s*[\"']?([A-Za-z0-9_\\-\\.]{16,})").matcher(all);
            if (m.find()) return m.group(1);
            m = java.util.regex.Pattern.compile("\\b([A-Za-z0-9]{32})\\b").matcher(all);
            if (m.find()) return m.group(1);
        } catch (Throwable t) { Log.w(TAG, "extract " + t); }
        return null;
    }

    /** 从 cookie + localStorage 里挖 device_id（大写 UUID 或 32 位 hex）。 */
    private static String extractDevice(String jsJson, String cookie) {
        try {
            String all = (jsJson == null ? "" : jsJson) + "|" + (cookie == null ? "" : cookie);
            all = all.replace("\\\"", "\"");
            java.util.regex.Matcher m = java.util.regex.Pattern.compile(
                    "(?i)(?:device_?id|deviceId|device_uuid|devid)[\"']?\\s*[:=]\\s*[\"']?"
                    + "([A-Za-z0-9_\\-]{16,})").matcher(all);
            if (m.find()) return m.group(1);
            m = java.util.regex.Pattern.compile(
                    "\\b([0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12})\\b").matcher(all);
            if (m.find()) return m.group(1);
        } catch (Throwable t) { Log.w(TAG, "extractDevice " + t); }
        return null;
    }

    private void saveDeviceId(String dev) {
        try {
            java.io.File f = new java.io.File(getFilesDir(), "cilizhai_device_id.txt");
            java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
            fo.write(dev.getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "[cilizhai] device_id 已保存 " + dev.substring(0, 8) + "…");
        } catch (Throwable t) { Log.w(TAG, "saveDeviceId " + t); }
    }

    private void saveAndVerify(final String token) {
        status.setText("校验中…");
        new Thread(new Runnable() {
            public void run() {
                String result;
                try {
                    Class<?> c = Class.forName("com.coretools.magnet.line.CilizhaiEngine");
                    Object eng = c.getConstructor(java.net.Proxy.class).newInstance(new Object[]{null});
                    Map<String, String> cred = new HashMap<String, String>();
                    cred.put("token", token);
                    Method set = c.getMethod("setCredential", Map.class);
                    set.invoke(eng, cred);
                    Method probe = c.getMethod("probe", String.class);
                    Object p = probe.invoke(eng, new Object[]{null});
                    Object detail = p.getClass().getField("detail").get(p);
                    result = detail == null ? "探测无返回" : String.valueOf(detail);
                } catch (Throwable t) {
                    result = "校验异常 " + t.getClass().getSimpleName();
                }
                final boolean ok = result != null && (result.contains("有效") || result.contains("空间"));
                try {
                    File f = new File(getFilesDir(), "accounts");
                    f.mkdirs();
                    JSONObject o = new JSONObject();
                    o.put("token", token);
                    o.put("line", "cilizhai");
                    o.put("saved_at", new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss",
                            java.util.Locale.US).format(new java.util.Date()));
                    // 原来用 append=false 覆盖写：每次保存都会把号池里其他 cilizhai 号清掉。
                    // 改成按 token 去重后追加。
                    File acc = new File(f, "cilizhai_accounts.jsonl");
                    java.util.List<String> rows = new java.util.ArrayList<String>();
                    boolean dup = false;
                    if (acc.exists()) {
                        java.io.BufferedReader br = new java.io.BufferedReader(
                                new java.io.InputStreamReader(new java.io.FileInputStream(acc), "UTF-8"));
                        String ln;
                        while ((ln = br.readLine()) != null) {
                            if (ln.trim().length() == 0) continue;
                            rows.add(ln);
                            if (ln.contains(token)) dup = true;
                        }
                        br.close();
                    }
                    // ★ 新登录拿到的 token 放最前面：选路/体检都是按池子顺序用第一个，
                    //   以前是 append 到末尾 → 先用的永远是最老的那个（早已 E_INVALID_TOKEN）。
                    if (dup) {
                        for (int ri = rows.size() - 1; ri >= 0; ri--) {
                            if (rows.get(ri).contains(token)) rows.remove(ri);
                        }
                    }
                    rows.add(0, o.toString());
                    FileOutputStream fo = new FileOutputStream(acc, false);
                    for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
                    fo.flush();
                    fo.close();
                    // ★ 双写 accounts/cilizhai_token.txt：下载/探测链
                    //   （MagnetRouter.engineOf → CredentialLoader.loadPool）只读这个 txt，
                    //   只写 jsonl 会出现「账号页显示已保存、选路/下载却报无 token 不给下」。
                    //   txt 存最新 token（覆盖），jsonl 保留历史列表。
                    try {
                        File txt = new File(f, "cilizhai_token.txt");
                        FileOutputStream to = new FileOutputStream(txt, false);
                        to.write(token.getBytes("UTF-8"));
                        to.flush();
                        to.close();
                    } catch (Throwable t) { Log.w(TAG, "txt save " + t); }
                    // 关键：保存后立刻重跑体检，否则 poolstatus.json 还是旧值，界面显示 0/1。
                    try {
                        com.coretools.magnet.PoolMaint.runAll(
                                getApplicationContext(), false);
                    } catch (Throwable t) { Log.w(TAG, "poolmaint " + t); }
                } catch (Throwable t) {
                    Log.w(TAG, "save " + t);
                }
                final String r = result;
                new Handler(Looper.getMainLooper()).post(new Runnable() {
                    public void run() {
                        status.setText((ok ? "✅ 已保存：" : "⚠ 已保存（校验未通过）：") + r);
                        toast(ok ? "token 已保存" : "已保存，但校验未通过");
                    }
                });
            }
        }, "clz-verify").start();
    }

    private static String jsStr(String v) {
        if (v == null) return "null";
        String e = v.replace("\\", "\\\\").replace("'", "\\'").replace("\n", "");
        return "'" + e + "'";
    }

    private void toast(String s) { Toast.makeText(this, s, Toast.LENGTH_SHORT).show(); }
}
