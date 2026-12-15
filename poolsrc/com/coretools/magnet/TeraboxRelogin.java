package com.coretools.magnet;

import android.util.Log;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.Charset;
import java.security.MessageDigest;
import java.security.KeyFactory;
import java.security.interfaces.RSAPublicKey;
import java.security.spec.X509EncodedKeySpec;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * terabox 密码登录（passport 接口链，2026-12-15 实测打通到 login 一步）：
 * 登录页拿 pcftoken → getpubkey(AES 解密) → prelogin → login(RSA 加密密码)。
 * <p>实测 login 会返回 errno=460030 errmsg=dragdrop（滑块人机验证），
 * 即密码登录在滑块弹窗下会失败；调用方（PoolMaint）把这类失败当"临时不可用"，
 * 不判死账号、不浪费每日 1 号的注册配额。
 */
final class TeraboxRelogin {
    private static final String TAG = "TbRelogin";
    private static final String UA =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
    private static final Charset UTF8 = Charset.forName("UTF-8");

    private TeraboxRelogin() { }

    static final class Out {
        String ndus;
        String err = "";      // 失败原因（含 dragdrop 等）
    }

    /** 用 email/password 重新登录，返回新 ndus；失败返回 null + err。 */
    static Out login(String email, String password) {
        Out out = new Out();
        try {
            Map<String, String> cookies = new HashMap<String, String>();
            // 1) 登录页：拿 pcftoken + cookie
            String html = get("https://www.terabox.com/wap/outlogin/login", null, cookies);
            String pcftoken = "";
            Matcher m = Pattern.compile("<script>var templateData = (.*?);</script>",
                    Pattern.DOTALL).matcher(html);
            if (m.find()) {
                try {
                    JSONObject td = new JSONObject(m.group(1));
                    pcftoken = td.optString("pcftoken", "");
                } catch (Throwable ignore) { }
            }
            if (pcftoken.length() < 20) { out.err = "拿不到 pcftoken"; return out; }
            Log.i(TAG, "pcftoken=" + pcftoken.substring(0, 12) + "…");

            // 2) getpubkey → AES 解密
            JSONObject gp = getJson("https://www.terabox.com/passport/getpubkey", null, cookies);
            if (gp == null || !"0".equals(String.valueOf(gp.opt("code")))) {
                out.err = "getpubkey " + gp; return out;
            }
            JSONObject gd = gp.optJSONObject("data");
            if (gd == null) { out.err = "getpubkey no data"; return out; }
            String pub = decryptAes(gd.optString("pp1", ""), gd.optString("pp2", ""));
            if (pub == null || !pub.contains("PUBLIC KEY")) { out.err = "pubkey 解密失败"; return out; }
            Log.i(TAG, "pubkey ok");

            // 3) prelogin
            Map<String, String> form = new HashMap<String, String>();
            form.put("client", "web");
            form.put("pass_version", "2.8");
            form.put("clientfrom", "h5");
            form.put("pcftoken", pcftoken);
            form.put("email", email);
            JSONObject pl = postForm("https://www.terabox.com/passport/prelogin", form, cookies);
            if (pl == null || !"0".equals(String.valueOf(pl.opt("code")))) {
                out.err = "prelogin " + pl; return out;
            }
            JSONObject pd = pl.optJSONObject("data");
            if (pd == null) { out.err = "prelogin no data"; return out; }
            String seval = pd.optString("seval", "");
            String random = pd.optString("random", "");
            String timestamp = pd.optString("timestamp", "");
            Log.i(TAG, "prelogin ok seval=" + seval.substring(0, 8) + "…");

            // 4) login
            String encpwd = urlSafe(encryptRsa(password, pub));
            String browserid = cookies.containsKey("browserid") ? cookies.get("browserid") : "";
            String prand = sha1Hex("web-" + seval + "-" + encpwd + "-" + email
                    + "-" + browserid + "-" + random);
            Map<String, String> form2 = new HashMap<String, String>();
            form2.put("client", "web");
            form2.put("pass_version", "2.8");
            form2.put("clientfrom", "h5");
            form2.put("pcftoken", pcftoken);
            form2.put("prand", prand);
            form2.put("email", email);
            form2.put("pwd", encpwd);
            form2.put("seval", seval);
            form2.put("random", random);
            form2.put("timestamp", timestamp);
            String[] lg = postFormRaw("https://www.terabox.com/passport/login", form2, cookies);
            JSONObject lj = null;
            try { lj = new JSONObject(lg[0]); } catch (Throwable ignore) { }
            int errno = lj == null ? -1 : lj.optInt("errno", 0);
            if (lj != null && errno != 0) {
                out.err = "login errno=" + errno + " errmsg=" + lj.optString("errmsg", "");
                return out;
            }
            out.ndus = cookies.get("ndus");
            if (out.ndus == null || out.ndus.length() < 10) {
                out.err = "login 成功但没拿到 ndus";
                return out;
            }
            Log.i(TAG, "relogin ok ndus=" + out.ndus.substring(0, 10) + "…");
            return out;
        } catch (Throwable t) {
            Log.w(TAG, "relogin " + t);
            out.err = String.valueOf(t);
            return out;
        }
    }

    // ---------- 加密 ----------

    /** RSA PKCS1：mode=2 = MD5 预处理（hex + 长度），输出标准 base64。 */
    private static String encryptRsa(String message, String pem) throws Exception {
        String md5 = md5Hex(message);
        String m2 = md5 + (md5.length() < 10 ? "0" : "") + md5.length();
        String b64 = pem.replace("-----BEGIN RSA PUBLIC KEY-----", "")
                .replace("-----END RSA PUBLIC KEY-----", "")
                .replace("-----BEGIN PUBLIC KEY-----", "")
                .replace("-----END PUBLIC KEY-----", "")
                .replaceAll("\\s", "");
        byte[] der = android.util.Base64.decode(b64, android.util.Base64.DEFAULT);
        RSAPublicKey key = (RSAPublicKey) KeyFactory.getInstance("RSA")
                .generatePublic(new X509EncodedKeySpec(der));
        Cipher c = Cipher.getInstance("RSA/ECB/PKCS1Padding");
        c.init(Cipher.ENCRYPT_MODE, key);
        return android.util.Base64.encodeToString(c.doFinal(m2.getBytes(UTF8)), android.util.Base64.NO_WRAP);
    }

    /** AES-128-CBC：pp1 = url-safe base64(iv16B + ciphertext)，pp2 = key。 */
    private static String decryptAes(String pp1, String pp2) {
        try {
            String a = pp1.replace('-', '+').replace('_', '/');
            String b = pp2.replace('-', '+').replace('_', '/');
            byte[] raw = android.util.Base64.decode(a, android.util.Base64.DEFAULT);
            byte[] iv = new byte[16];
            byte[] ct = new byte[raw.length - 16];
            System.arraycopy(raw, 0, iv, 0, 16);
            System.arraycopy(raw, 16, ct, 0, ct.length);
            SecretKeySpec key = new SecretKeySpec(b.getBytes(UTF8), "AES");
            Cipher c = Cipher.getInstance("AES/CBC/PKCS5Padding");
            c.init(Cipher.DECRYPT_MODE, key, new IvParameterSpec(iv));
            return new String(c.doFinal(ct), UTF8);
        } catch (Throwable t) {
            Log.w(TAG, "decryptAes " + t);
            return null;
        }
    }

    private static String urlSafe(String b64) {
        return b64.replace('+', '-').replace('/', '_');
    }

    private static String md5Hex(String s) {
        try {
            MessageDigest d = MessageDigest.getInstance("MD5");
            byte[] h = d.digest(s.getBytes(UTF8));
            StringBuilder sb = new StringBuilder();
            for (byte x : h) sb.append(String.format("%02x", x & 0xff));
            return sb.toString();
        } catch (Throwable t) { return ""; }
    }

    private static String sha1Hex(String s) {
        try {
            MessageDigest d = MessageDigest.getInstance("SHA-1");
            byte[] h = d.digest(s.getBytes(UTF8));
            StringBuilder sb = new StringBuilder();
            for (byte x : h) sb.append(String.format("%02x", x & 0xff));
            return sb.toString();
        } catch (Throwable t) { return ""; }
    }

    // ---------- HTTP ----------

    private static String get(String url, Map<String, String> hdr, Map<String, String> cookies)
            throws Exception {
        HttpURLConnection c = open("GET", url, hdr, cookies, null);
        int code = c.getResponseCode();
        InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
        String body = readAll(in);
        collect(c, cookies);
        c.disconnect();
        return body;
    }

    private static JSONObject getJson(String url, Map<String, String> hdr,
                                      Map<String, String> cookies) throws Exception {
        String s = get(url, hdr, cookies);
        try { return new JSONObject(s); } catch (Throwable t) { return null; }
    }

    private static JSONObject postForm(String url, Map<String, String> form,
                                       Map<String, String> cookies) throws Exception {
        String[] r = postFormRaw(url, form, cookies);
        try { return new JSONObject(r[0]); } catch (Throwable t) { return null; }
    }

    private static String[] postFormRaw(String url, Map<String, String> form,
                                        Map<String, String> cookies) throws Exception {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : form.entrySet()) {
            if (sb.length() > 0) sb.append('&');
            sb.append(URLEncoder.encode(e.getKey(), "UTF-8")).append('=')
              .append(URLEncoder.encode(e.getValue() == null ? "" : e.getValue(), "UTF-8"));
        }
        HttpURLConnection c = open("POST", url,
                new HashMap<String, String>() {{
                    put("Content-Type", "application/x-www-form-urlencoded");
                }}, cookies, sb.toString().getBytes(UTF8));
        int code = c.getResponseCode();
        InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
        String body = readAll(in);
        collect(c, cookies);
        c.disconnect();
        return new String[]{body, String.valueOf(code)};
    }

    private static HttpURLConnection open(String method, String url, Map<String, String> hdr,
                                          Map<String, String> cookies, byte[] body) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
        c.setRequestMethod(method);
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        c.setRequestProperty("User-Agent", UA);
        c.setRequestProperty("Accept", "application/json, text/plain, */*");
        if (cookies != null && !cookies.isEmpty()) {
            StringBuilder ck = new StringBuilder();
            for (Map.Entry<String, String> e : cookies.entrySet()) {
                if (ck.length() > 0) ck.append("; ");
                ck.append(e.getKey()).append('=').append(e.getValue());
            }
            c.setRequestProperty("Cookie", ck.toString());
        }
        if (hdr != null) for (Map.Entry<String, String> e : hdr.entrySet())
            c.setRequestProperty(e.getKey(), e.getValue());
        if (body != null) {
            c.setDoOutput(true);
            OutputStream o = c.getOutputStream();
            o.write(body);
            o.flush();
            o.close();
        }
        return c;
    }

    /** 把响应里的 Set-Cookie 收进 cookie 表（ndus/browserid 等）。 */
    private static void collect(HttpURLConnection c, Map<String, String> cookies) {
        try {
            for (Map.Entry<String, java.util.List<String>> e : c.getHeaderFields().entrySet()) {
                if (e.getKey() == null || !"set-cookie".equalsIgnoreCase(e.getKey())) continue;
                for (String v : e.getValue()) {
                    if (v == null) continue;
                    String pair = v.split(";")[0];
                    int i = pair.indexOf('=');
                    if (i > 0) cookies.put(pair.substring(0, i), pair.substring(i + 1));
                }
            }
        } catch (Throwable ignore) { }
    }

    private static String readAll(InputStream in) throws Exception {
        if (in == null) return "";
        ByteArrayOutputStream bo = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
        in.close();
        return bo.toString("UTF-8");
    }
}
