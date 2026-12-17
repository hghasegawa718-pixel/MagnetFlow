package com.coretools.magnet;

import android.util.Log;
import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.Charset;
import java.security.SecureRandom;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * torbox 纯 HTTP 注册（不依赖 WebView / CDP）。
 *
 * <p>流程（每一步都在真机上验证过）：
 * <ol>
 *   <li>GET  https://api.mail.tm/domains        取一个可用临时邮箱域名</li>
 *   <li>POST https://api.mail.tm/accounts       建临时邮箱</li>
 *   <li>POST https://api.mail.tm/token          拿邮箱 JWT</li>
 *   <li>POST https://db.torbox.app/auth/v1/signup        带 apikey 头注册</li>
 *   <li>轮询 https://api.mail.tm/messages       取确认邮件里的 verify token</li>
 *   <li>GET  https://db.torbox.app/auth/v1/verify?token=...&type=signup</li>
 *   <li>POST https://db.torbox.app/auth/v1/token?grant_type=password 拿 access_token</li>
 * </ol>
 *
 * <p>注意：TorboxRegistrar(Context) 那个构造器把 Supabase apikey 传成 null，
 * 调用 signup 必定 401 "No API key found in request"。这里直接带正确的 anon key。
 */
final class TorboxHttpReg {
    private static final String TAG = "TorboxHttpReg";

    /** Supabase 匿名 key（role=anon，ref=bejxftknnkoegtteuzs）。 */
    static final String SUPABASE_ANON =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJlanhmeXRrbm5rb2VndHRldXpzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MjkxMjgzMzAsImV4cCI6MjA0NDcwNDMzMH0.vIQWcZuN6Nx3DnkmsWLK25J8BM3TTA_8Tb4GoK99MqM";

    private static final Charset UTF8 = Charset.forName("UTF-8");
    private static final SecureRandom RND = new SecureRandom();
    private static final Pattern[] VERIFY_TOKS = new Pattern[] {
        // 原始链接
        Pattern.compile("verify\\?token=([A-Za-z0-9_.%-]{20,})"),
        // 整段 URL 编码（%3F = ?，%3D = =），邮件 HTML 里常见
        Pattern.compile("verify%3Ftoken%3D([A-Za-z0-9_.%\\-]{20,})"),
        // 只编码问号
        Pattern.compile("verify%3Ftoken=([A-Za-z0-9_.%\\-]{20,})"),
        // 兜底：任意 token= 后面 40+ 位
        Pattern.compile("token[=:%]3?D?([A-Za-z0-9_.]{40,})"),
    };

    private TorboxHttpReg() { }

    /** 注册一个新号；成功返回 map（email/password/access_token/refresh_token），失败抛异常。 */
    static Map<String, String> register() throws Exception {
        // 1 域名
        String domJson = get("https://api.mail.tm/domains?page=1", null);
        // mail.tm 这个端点两种格式都出现过：裸数组 [...]，或 HAL 包装 {"hydra:member":[...]}
        JSONArray members = null;
        String t = domJson.trim();
        if (t.startsWith("[")) {
            members = new JSONArray(t);
        } else {
            members = new JSONObject(t).optJSONArray("hydra:member");
        }
        if (members == null || members.length() == 0) throw new Exception("mail.tm 没有可用域名");
        String domain = members.getJSONObject(0).optString("domain", "");
        if (domain.length() < 3) throw new Exception("mail.tm 域名解析失败");
        Log.i(TAG, "domain=" + domain);

        // 2 建邮箱
        String user = rand(12);
        String addr = user + "@" + domain;
        String pw = "Tb" + rand(14) + "!9";
        JSONObject acc = new JSONObject();
        acc.put("address", addr);
        acc.put("password", pw);
        int c = post("https://api.mail.tm/accounts", acc.toString(), null, null);
        if (c != 200 && c != 201) throw new Exception("mail.tm 建邮箱 HTTP " + c);
        Log.i(TAG, "mailbox=" + addr);

        // 3 邮箱 token
        JSONObject lg = new JSONObject();
        lg.put("address", addr);
        lg.put("password", pw);
        String tkJson = postBody("https://api.mail.tm/token", lg.toString(), null);
        String mailTok = new JSONObject(tkJson).optString("token", "");
        if (mailTok.length() < 20) throw new Exception("mail.tm token 失败");

        // 4 torbox 注册（必须带 apikey）
        Map<String, String> hdr = new HashMap<String, String>();
        hdr.put("apikey", SUPABASE_ANON);
        hdr.put("Authorization", "Bearer " + SUPABASE_ANON);
        JSONObject su = new JSONObject();
        su.put("email", addr);
        su.put("password", pw);
        int sc = post("https://db.torbox.app/auth/v1/signup", su.toString(), hdr, null);
        if (sc != 200 && sc != 201) throw new Exception("torbox signup HTTP " + sc);
        Log.i(TAG, "signup ok");

        // 5 等确认邮件
        String verifyTok = null;
        Map<String, String> mh = new HashMap<String, String>();
        mh.put("Authorization", "Bearer " + mailTok);
        for (int i = 0; i < 24 && verifyTok == null; i++) {
            Thread.sleep(5000);
            String listJson = get("https://api.mail.tm/messages", mh);
            String lt = listJson.trim();
            JSONArray ms;
            try {
                ms = lt.startsWith("[") ? new JSONArray(lt)
                        : new JSONObject(lt).optJSONArray("hydra:member");
            } catch (Throwable pe) {
                Log.w(TAG, "messages parse " + pe + " body=" + lt.substring(0, Math.min(120, lt.length())));
                continue;
            }
            if (ms == null) { Log.w(TAG, "messages null body=" + lt.substring(0, Math.min(120, lt.length()))); continue; }
            if (ms.length() == 0) { if (i % 4 == 0) Log.i(TAG, "poll " + i + " 还没邮件"); continue; }
            String mid = ms.getJSONObject(0).optString("id", "");
            if (mid.length() == 0) continue;
            String one = get("https://api.mail.tm/messages/" + mid, mh);
            Log.i(TAG, "mail " + ms.getJSONObject(0).optString("subject", "?") + " len=" + one.length());
            for (Pattern pat : VERIFY_TOKS) {
                Matcher m = pat.matcher(one);
                if (m.find()) {
                    // 邮件里的链接是 URL 编码的，token 后面会跟 %26type=signup；
                    // 不截断的话 verify 会带上垃圾参数直接 400。
                    verifyTok = m.group(1).split("%26")[0].split("&")[0].split("%")[0];
                    if (verifyTok.length() >= 40) { Log.i(TAG, "token found by " + pat.pattern()); break; }
                    verifyTok = null;
                }
            }
            if (verifyTok == null) {
                int vi = one.indexOf("verify");
                Log.w(TAG, "no token; verify@=" + vi + " ctx="
                        + (vi > 0 ? one.substring(Math.max(0, vi - 40), Math.min(one.length(), vi + 140)) : "n/a"));
            }
        }
        if (verifyTok == null) throw new Exception("12 次轮询没收到确认邮件");

        // 6 验证
        int vc = get2("https://db.torbox.app/auth/v1/verify?token=" + verifyTok + "&type=signup", hdr);
        if (vc != 200) throw new Exception("verify HTTP " + vc);
        Log.i(TAG, "verify ok");

        // 7 登录拿 token
        JSONObject ti = new JSONObject();
        ti.put("email", addr);
        ti.put("password", pw);
        String tokJson = postBody("https://db.torbox.app/auth/v1/token?grant_type=password",
                ti.toString(), hdr);
        JSONObject tj = new JSONObject(tokJson);
        String at = tj.optString("access_token", "");
        String rt = tj.optString("refresh_token", "");
        if (at.length() < 50) throw new Exception("torbox 登录没拿到 access_token");

        Map<String, String> out = new HashMap<String, String>();
        out.put("email", addr);
        out.put("password", pw);
        out.put("access_token", at);
        out.put("refresh_token", rt);
        Log.i(TAG, "registered " + addr + " token=" + at.length());
        return out;
    }

    // ---------- HTTP 基础 ----------

    private static String rand(int n) {
        String cs = "abcdefghijklmnopqrstuvwxyz0123456789";
        StringBuilder b = new StringBuilder(n);
        for (int i = 0; i < n; i++) b.append(cs.charAt(RND.nextInt(cs.length())));
        return b.toString();
    }

    private static String get(String url, Map<String, String> hdr) throws Exception {
        return new String(body("GET", url, null, hdr), UTF8);
    }

    private static int get2(String url, Map<String, String> hdr) throws Exception {
        HttpURLConnection c = open("GET", url, hdr);
        c.setRequestProperty("Content-Type", "application/json");
        int code = c.getResponseCode();
        drain(c); c.disconnect();
        return code;
    }

    private static int post(String url, String json, Map<String, String> hdr, String extra) throws Exception {
        HttpURLConnection c = open("POST", url, hdr);
        c.setRequestProperty("Content-Type", "application/json");
        c.setDoOutput(true);
        OutputStream o = c.getOutputStream();
        o.write(json.getBytes(UTF8)); o.flush(); o.close();
        int code = c.getResponseCode();
        drain(c); c.disconnect();
        return code;
    }

    /**
     * 用 refresh_token 换新 access_token（Supabase 端点）。
     * 成功会把新 token 写回 map（调用方负责持久化），返回 true。
     * access_token 有效期只有 1 小时，PoolMaint 每个 tick 都要走这里续期。
     */
    /** refresh_token 也不行时，用 email+password 重新登录（supabase password grant）。 */
    public static boolean relogin(Map<String, String> a) {
        String em = a == null ? null : a.get("email");
        String pw = a == null ? null : a.get("password");
        if (em == null || em.length() < 5 || pw == null || pw.length() < 6) return false;
        try {
            Map<String, String> hdr = new HashMap<String, String>();
            hdr.put("apikey", SUPABASE_ANON);
            hdr.put("Content-Type", "application/json");
            String resp = postBody("https://db.torbox.app/auth/v1/token?grant_type=password",
                    new JSONObject().put("email", em).put("password", pw).toString(), hdr);
            JSONObject j = new JSONObject(resp);
            String nat = j.optString("access_token", "");
            if (nat == null || nat.length() < 20) return false;
            a.put("access_token", nat);
            String nrt = j.optString("refresh_token", "");
            if (nrt != null && nrt.length() > 20) a.put("refresh_token", nrt);
            return true;
        } catch (Throwable t) {
            return false;
        }
    }

    public static boolean refresh(Map<String, String> a) {
        String rt = a == null ? null : a.get("refresh_token");
        if (rt == null || rt.length() < 10) return false;
        try {
            Map<String, String> hdr = new HashMap<String, String>();
            hdr.put("apikey", SUPABASE_ANON);
            hdr.put("Content-Type", "application/json");
            String resp = postBody("https://db.torbox.app/auth/v1/token?grant_type=refresh_token",
                    new JSONObject().put("refresh_token", rt).toString(), hdr);
            JSONObject j = new JSONObject(resp);
            String nat = j.optString("access_token", "");
            if (nat == null || nat.length() < 20) return false;
            a.put("access_token", nat);
            String nrt = j.optString("refresh_token", "");
            if (nrt != null && nrt.length() > 20) a.put("refresh_token", nrt);
            return true;
        } catch (Throwable t) {
            return false;
        }
    }

    private static String postBody(String url, String json, Map<String, String> hdr) throws Exception {
        return new String(body("POST", url, json, hdr), UTF8);
    }

    private static HttpURLConnection open(String m, String url, Map<String, String> hdr) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
        c.setRequestMethod(m);
        c.setConnectTimeout(20000);
        c.setReadTimeout(25000);
        c.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 14)");
        c.setRequestProperty("Accept", "application/json");
        if (hdr != null) for (Map.Entry<String, String> e : hdr.entrySet())
            c.setRequestProperty(e.getKey(), e.getValue());
        return c;
    }

    private static byte[] body(String m, String url, String json, Map<String, String> hdr) throws Exception {
        HttpURLConnection c = open(m, url, hdr);
        if (json != null) {
            c.setRequestProperty("Content-Type", "application/json");
            c.setDoOutput(true);
            OutputStream o = c.getOutputStream();
            o.write(json.getBytes(UTF8)); o.flush(); o.close();
        }
        InputStream in = c.getResponseCode() >= 400 ? c.getErrorStream() : c.getInputStream();
        ByteArrayOutputStream bo = new ByteArrayOutputStream();
        if (in != null) {
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
            in.close();
        }
        c.disconnect();
        return bo.toByteArray();
    }

    private static void drain(HttpURLConnection c) {
        try {
            InputStream in = c.getResponseCode() >= 400 ? c.getErrorStream() : c.getInputStream();
            if (in != null) { byte[] b = new byte[2048]; while (in.read(b) > 0) { } in.close(); }
        } catch (Throwable ignore) { }
    }
}
