package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.lang.reflect.Method;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 磁力宅 amon 后端下载：引擎只会走明文 pikpak，这里补上 XOR1（逐字节 ^1）解码。
 * 用反射复用引擎的加密请求链，自己拉流并解混淆。
 */
public final class ClzAmon {
    private static final String TAG = "ClzAmon";
    private static final String TEST_MAGNET =
            "magnet:?xt=urn:btih:dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c&dn=Big+Buck+Bunny";

    public static void run(final Context ctx) {
        new Thread(new Runnable() {
            public void run() {
                long t0 = System.currentTimeMillis();
                try {
                    String tok = loadToken(ctx);
                    if (tok == null) { Log.w(TAG, "no token"); return; }
                    Class<?> c = Class.forName("com.coretools.magnet.line.CilizhaiEngine");
                    Object eng = c.getConstructor(java.net.Proxy.class).newInstance(new Object[]{null});
                    Map<String, String> cred = new HashMap<String, String>();
                    cred.put("token", tok);
                    c.getMethod("setCredential", Map.class).invoke(eng, cred);

                    Method req = c.getDeclaredMethod("clzReq", String.class, Map.class);
                    req.setAccessible(true);

                    String btih = "dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c";
                    Map<String, Object> m1 = new LinkedHashMap<String, Object>();
                    m1.put("btih", btih);
                    JSONObject up = (JSONObject) req.invoke(eng, "cloud/up_magnet_520", m1);
                    Log.i(TAG, "up=" + (up == null ? "null" : up.optString("code") + " size=" + up.optLong("filesize")
                            + " name=" + up.optString("filename")));

                    Map<String, Object> m2 = new LinkedHashMap<String, Object>();
                    m2.put("btih", btih); m2.put("path", "/");
                    JSONObject add = (JSONObject) req.invoke(eng, "cloud/add_magnet_5329", m2);
                    String fid = add == null ? "" : add.optString("fid", "");
                    Log.i(TAG, "fid=" + fid + " code=" + (add == null ? "null" : add.optString("code")));
                    if (fid.length() == 0) return;

                    Map<String, Object> m3 = new LinkedHashMap<String, Object>();
                    m3.put("fid", fid);
                    JSONObject pv = (JSONObject) req.invoke(eng, "cloud/play_video", m3);
                    String source = pv == null ? "" : pv.optString("source", "").split(":")[0];
                    String vu = pv == null ? "" : pv.optString("video_url", "");
                    Log.i(TAG, "source=" + source + " url_len=" + vu.length());
                    if (vu.length() == 0) return;

                    File target = new File(ctx.getFilesDir(), "clz_amon.bin");
                    if (target.exists()) target.delete();
                    long got = fetchXor1(vu, target, null);
                    Log.i(TAG, "done bytes=" + got + " file=" + target.length()
                            + " cost=" + (System.currentTimeMillis() - t0) + "ms");

                    Map<String, Object> m4 = new LinkedHashMap<String, Object>();
                    m4.put("fid", fid);
                    req.invoke(eng, "cloud/delete_file", m4);
                    Log.i(TAG, "purged fid");
                } catch (Throwable t) {
                    Throwable r = t;
                    while (r.getCause() != null && r.getCause() != r) r = r.getCause();
                    Log.w(TAG, "FAIL " + r.getClass().getSimpleName() + ": " + r.getMessage());
                }
            }
        }, "clz-amon").start();
    }

    /** 引擎 amon 分支直接调这里：拉流解码 + 清理 fid，返回是否成功。 */
    public static boolean downloadAndPurge(Object engine, String url, File target, Object listener, String fid) {
        long t0 = System.currentTimeMillis();
        try {
            Log.i(TAG, "amon start url_len=" + (url == null ? 0 : url.length())
                    + " target=" + (target == null ? "null" : target.getName()));
            long got = fetchXor1(url, target, listener);
            Log.i(TAG, "amon done bytes=" + got + " file=" + target.length()
                    + " cost=" + (System.currentTimeMillis() - t0) + "ms");
            try {
                Method req = engine.getClass().getDeclaredMethod("clzReq", String.class, Map.class);
                req.setAccessible(true);
                Map<String, Object> m = new LinkedHashMap<String, Object>();
                m.put("fid", fid);
                req.invoke(engine, "cloud/delete_file", m);
                Log.i(TAG, "purged fid=" + fid);
            } catch (Throwable t) { Log.w(TAG, "purge err " + t); }
            return got > 0;
        } catch (Throwable t) {
            Throwable r = t;
            while (r.getCause() != null && r.getCause() != r) r = r.getCause();
            Log.w(TAG, "amon FAIL " + r.getClass().getSimpleName() + ": " + r.getMessage());
            try {
                Method err = listener.getClass().getMethod("onError", String.class);
                err.invoke(listener, "磁力宅 amon 下载失败：" + r.getMessage());
            } catch (Throwable ignore) { }
            return false;
        }
    }

    private static long fetchXor1(String url, File target, Object listener) throws Exception {
        return fetchXor1(url, target, listener, null);
    }

    /** 拉流并把每个字节 ^1 写盘。 */
    private static long fetchXor1(String url, File target, Object listener, Object unused) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        c.setRequestProperty("User-Agent", "Mozilla/5.0");
        c.setConnectTimeout(20000);
        c.setReadTimeout(30000);
        int code = c.getResponseCode();
        long total = c.getContentLengthLong();
        Log.i(TAG, "http=" + code + " contentLength=" + total);
        if (code / 100 != 2) return -1;
        InputStream in = c.getInputStream();
        FileOutputStream out = new FileOutputStream(target);
        byte[] buf = new byte[65536];
        long got = 0, lastLog = 0;
        int n;
        Method prog = null, start = null;
        if (listener != null) {
            try { start = listener.getClass().getMethod("onStart", String.class, File.class, long.class); } catch (Throwable ignore) { }
            try { prog = listener.getClass().getMethod("onProgress", long.class, long.class, double.class); } catch (Throwable ignore) { }
        }
        if (start != null) { try { start.invoke(listener, url, target, total); } catch (Throwable ignore) { } }
        while ((n = in.read(buf)) > 0) {
            for (int i = 0; i < n; i++) buf[i] ^= 1;
            out.write(buf, 0, n);
            got += n;
            if (prog != null) { try { prog.invoke(listener, got, total, 0.0d); } catch (Throwable ignore) { } }
            if (got - lastLog > 4 * 1024 * 1024) { lastLog = got; Log.i(TAG, "got " + got + "B"); }
        }
        out.flush(); out.close(); in.close(); c.disconnect();
        return got;
    }

    private static String loadToken(Context ctx) {
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "accounts/cilizhai_accounts.jsonl");
            if (!f.exists()) return null;
            java.io.BufferedReader br = new java.io.BufferedReader(new java.io.FileReader(f));
            String line;
            while ((line = br.readLine()) != null) {
                line = line.trim();
                if (line.length() == 0) continue;
                int i = line.indexOf("\"token\"");
                if (i < 0) continue;
                int q1 = line.indexOf('"', i + 7);
                int q2 = line.indexOf('"', q1 + 1);
                if (q1 > 0 && q2 > q1) { br.close(); return line.substring(q1 + 1, q2); }
            }
            br.close();
        } catch (Throwable t) { Log.w(TAG, "loadToken " + t); }
        return null;
    }
}
