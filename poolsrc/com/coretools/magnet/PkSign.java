package com.coretools.magnet;

import android.util.Log;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.util.UUID;

/**
 * PikPak captcha 动态签名（chained-MD5，全小写）。
 * client_version=2.0.0 + package_name=mypikpak.com 这一组才被服务端接受；
 * 大写 MD5 会 invalid captcha_sign（3），别改。
 */
public final class PkSign {
    private static final String TAG = "PkSign";
    private static final String CID = "YUMx5nI8ZU8Ap8pm";
    private static final String VER = "2.0.0";
    private static final String PKG = "mypikpak.com";
    private static final String UA = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak";
    private static final String[] SALTS = {
            "C9qPpZLN8ucRTaTiUMWYS9cQvWOE", "+r6CQVxjzJV6LCV", "F", "pFJRC",
            "9WXYIDGrwTCz2OiVlgZa90qpECPD6olt", "/750aCr4lm/Sly/c", "RB+DT/gZCrbV", "",
            "CyLsf7hdkIRxRm215hl", "7xHvLi2tOYP0Y92b", "ZGTXXxu8E/MIWaEDB+Sm/", "1UI3",
            "E7fP5Pfijd+7K+t6Tg/NhuLq0eEUVChpJSkrKxpO", "ihtqpG6FMt65+Xk+tWUH2",
            "NhXXU9rg4XXdzo7u5o"
    };

    private static String sDev;
    private static volatile String sLastDev;
    public static volatile String sLastCapUrl = "";
    /** 每个 action 的 captcha_token 分开缓存（action 不同 token 不通用）。 */
    private static final java.util.Map<String, String> sTok = new java.util.HashMap<String, String>();
    private static final java.util.Map<String, Long> sTokTs = new java.util.HashMap<String, Long>();

    /** 持久化 deviceId（cfg 的 pk_device_id）：每轮体检都换随机设备号会被天御判 "review"。 */
    private static String loadPersistedDev() {
        try {
            Class<?> at = Class.forName("android.app.ActivityThread");
            Object app = at.getMethod("currentApplication").invoke(null);
            if (app instanceof android.content.Context) {
                android.content.SharedPreferences sp = ((android.content.Context) app)
                        .getSharedPreferences("cfg", android.content.Context.MODE_PRIVATE);
                String v = sp.getString("pk_device_id", "");
                if (v != null && v.length() == 32) return v;
                String nv = UUID.randomUUID().toString().replace("-", "");
                sp.edit().putString("pk_device_id", nv).apply();
                return nv;
            }
        } catch (Throwable ignore) { }
        return null;
    }

    public static String deviceId() {
        if (sDev == null) {
            sDev = loadPersistedDev();
            if (sDev == null) sDev = UUID.randomUUID().toString().replace("-", "");
        }
        return sDev;
    }

    public static String lastDev() { return sLastDev; }

    public static String sign(String dev, String ts) {
        String r = CID + VER + PKG + dev + ts;
        for (String s : SALTS) r = md5(r + s);
        return "1." + r;
    }

    /** 同 sign()，但用指定的 client_version / package_name（探测服务端接受哪组 meta）。 */
    public static String signMeta(String dev, String ts, String ver, String pkg) {
        String r = CID + ver + pkg + dev + ts;
        for (String s : SALTS) r = md5(r + s);
        return "1." + r;
    }

    /** 用指定 ver/pkg 现场换一张新鲜 captcha_token（不缓存，供 signin 变体探测）。 */
    public static synchronized String tokenWithMeta(String action, String username,
                                                    String ver, String pkg) {
        try {
            long now = System.currentTimeMillis();
            String act = action == null ? "POST:/v1/auth/signin" : action;
            String dev = deviceId();
            String ts = String.valueOf(now);
            JSONObject meta = new JSONObject();
            meta.put("captcha_sign", signMeta(dev, ts, ver, pkg));
            meta.put("client_version", ver);
            meta.put("package_name", pkg);
            meta.put("user_id", "");
            meta.put("timestamp", ts);
            meta.put("username", username == null ? "" : username);
            JSONObject body = new JSONObject();
            body.put("client_id", CID);
            body.put("action", act);
            body.put("device_id", dev);
            body.put("meta", meta);
            body.put("redirect_uri", "xlaccsdk01://xbase.cloud/callback?state=harbor");
            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/shield/captcha/init").openConnection();
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("X-Client-Id", CID);
            c.setRequestProperty("X-Device-Id", dev);
            OutputStream os = c.getOutputStream();
            os.write(body.toString().getBytes("UTF-8"));
            os.flush(); os.close();
            int code = c.getResponseCode();
            String resp = read(c, code);
            c.disconnect();
            if (code != 200) { Log.w(TAG, "captcha/init(meta) " + code + " " + cut(resp)); return null; }
            String tok = new JSONObject(resp).optString("captcha_token", "");
            return tok.length() > 20 ? tok : null;
        } catch (Throwable t) { Log.w(TAG, "tokenWithMeta " + t); return null; }
    }

    private static String md5(String s) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] d = md.digest(s.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte b : d) sb.append(String.format("%02x", b & 0xff));
            return sb.toString();
        } catch (Throwable t) { return ""; }
    }

    /** 取 captcha_token（5 分钟缓存）。失败返回 null。 */
    public static synchronized String token(String action) { return token(action, ""); }

    /** captcha meta 里 username 必须与 signin 的账号一致，否则 signin 400。 */
    public static synchronized String token(String action, final String username) {
        long now = System.currentTimeMillis();
        final String act = action == null ? "POST:/v1/auth/signin" : action;
        // 缓存 key 必须含 username：captcha 与 meta.username 绑定，
        // 用空 username 的旧缓存去 signin 别的账号 → 4002 meta.username。
        String ckey = act + "|u=" + (username == null ? "" : username);
        boolean isSignin = act.contains("signin");
        // signin 的 captcha_token 是一次性的：复用到第二次 signin 就 4002 captcha_invalid。
        // 之前按 5 分钟缓存，第一次失败后的重试/下一轮分支拿的是同一个旧 token → 全部 4002。
        if (!isSignin) {
            String cached = sTok.get(ckey);
            Long ts0 = sTokTs.get(ckey);
            if (cached != null && ts0 != null && now - ts0 < 5 * 60 * 1000L) return cached;
        }
        try {
            // 报告实测（注册流程打通）：风控标记挂在 deviceId 上——全新 deviceId + 不传 captcha_sign
            // 会拿低风险 token，signin 直接 200；旧/固定 deviceId 会被判 review→4002。
            String dev;
            if (isSignin) {
                dev = UUID.randomUUID().toString().replace("-", "");
                sLastDev = dev;
            } else {
                dev = deviceId();
            }
            // 对照报告 try_new_dev.py（signin 成功的实测脚本）：
            //   client_version=undefined、package_name=drive.mypikpak.com、
            //   timestamp=1796723984813（固定值）、无 captcha_sign
            String ts = isSignin ? "1796723984813" : String.valueOf(now);
            JSONObject meta = new JSONObject();
            if (!isSignin) meta.put("captcha_sign", sign(dev, ts));
            meta.put("client_version", isSignin ? "undefined" : VER);
            meta.put("package_name", isSignin ? "drive.mypikpak.com" : PKG);
            meta.put("user_id", "");
            meta.put("timestamp", ts);
            meta.put("username", username == null ? "" : username);

            JSONObject body = new JSONObject();
            body.put("client_id", CID);
            body.put("action", act);
            body.put("device_id", dev);
            body.put("meta", meta);
            body.put("redirect_uri", "xlaccsdk01://xbase.cloud/callback?state=harbor");

            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/shield/captcha/init").openConnection();
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("X-Client-Id", CID);
            c.setRequestProperty("X-Client-Version", "1.0.0");
            c.setRequestProperty("X-Device-Id", dev);
            OutputStream os = c.getOutputStream();
            os.write(body.toString().getBytes("UTF-8"));
            os.flush(); os.close();
            int code = c.getResponseCode();
            String resp = read(c, code);
            c.disconnect();
            if (code != 200) { Log.w(TAG, "captcha/init " + code + " " + cut(resp)); return null; }
            JSONObject rj = new JSONObject(resp);
            String tok = rj.optString("captcha_token", "");
            sLastCapUrl = rj.optString("url", "");
            if (tok.length() > 20) {
                if (!isSignin) { sTok.put(ckey, tok); sTokTs.put(ckey, now); }
                return tok;
            }
        } catch (Throwable t) { Log.w(TAG, "token err " + t); }
        return null;
    }

    /**
     * drive 接口用的 captcha_token：必须带账号 Bearer + meta.user_id，
     * 否则 user.mypikpak.com 会给一个「看起来正常」的 token，但 api-drive 一律判 captcha_invalid。
     */
    public static synchronized String tokenFor(String action, String access, String uid) {
        final String act = action == null ? "POST:/drive/v1/files" : action;
        String key = act + "|" + (access == null ? 0 : access.hashCode());
        Long ts0 = sTokTs.get(key);
        if (ts0 != null && System.currentTimeMillis() - ts0 < 5 * 60 * 1000L) return sTok.get(key);
        try {
            String dev = deviceId();
            String ts = String.valueOf(System.currentTimeMillis());
            JSONObject meta = new JSONObject();
            meta.put("captcha_sign", sign(dev, ts));
            meta.put("client_version", VER);
            meta.put("package_name", PKG);
            meta.put("user_id", uid == null ? "" : uid);
            meta.put("timestamp", ts);

            JSONObject body = new JSONObject();
            body.put("action", act);
            body.put("captcha_token", "");
            body.put("client_id", CID);
            body.put("device_id", dev);
            body.put("meta", meta);
            body.put("redirect_uri", "ttps://api.mypikpak.com/v1/auth/callback");

            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/shield/captcha/init?client_id=" + CID).openConnection();
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Authorization", "Bearer " + access);
            c.setRequestProperty("X-Device-Id", dev);
            OutputStream os = c.getOutputStream();
            os.write(body.toString().getBytes("UTF-8"));
            os.flush(); os.close();
            int code = c.getResponseCode();
            String resp = read(c, code);
            c.disconnect();
            if (code != 200) { Log.w(TAG, "captcha/init(drive) " + code + " " + cut(resp)); return null; }
            String tok = new JSONObject(resp).optString("captcha_token", "");
            if (tok.length() > 20) { sTok.put(key, tok); sTokTs.put(key, System.currentTimeMillis()); return tok; }
        } catch (Throwable t) { Log.w(TAG, "tokenFor err " + t); }
        return null;
    }

    /** 从 access_token(JWT) 里取 sub 当 user_id。 */
    public static String userIdOf(String access) {
        try {
            String[] parts = access.split("\\.");
            if (parts.length < 2) return "";
            String p = parts[1];
            byte[] d = android.util.Base64.decode(p, android.util.Base64.URL_SAFE | android.util.Base64.NO_PADDING);
            return new JSONObject(new String(d, "UTF-8")).optString("sub", "");
        } catch (Throwable t) { return ""; }
    }

    static String read(HttpURLConnection c, int code) {
        try {
            InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (is == null) return "";
            ByteArrayOutputStream bo = new ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = is.read(b)) > 0) bo.write(b, 0, n);
            is.close();
            return new String(bo.toByteArray(), "UTF-8");
        } catch (Throwable t) { return ""; }
    }

    static String cut(String s) { return s == null ? "" : s.substring(0, Math.min(140, s.length())); }
}
