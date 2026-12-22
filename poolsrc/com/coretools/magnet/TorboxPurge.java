package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * torbox 彻底删除：Supabase 登录换新 token → 列 torrents → 按名字匹配 → controltorrent delete。
 *
 * <p>实测（2026-12-13）：
 * <pre>
 * POST https://bejxfytknnkoegtteuzs.supabase.co/auth/v1/token?grant_type=password
 *      {email,password} + apikey → access_token(913)
 * GET  /v1/api/torrents/mylist          -> 200
 * POST /v1/api/torrents/controltorrent  {"torrent_id":N,"operation":"delete"}
 *      -> 200 {"detail":"Torrent deleted successfully."}
 * 删后 mylist -> []   ✅
 * </pre>
 *
 * <p>顺带解决了 token 过期问题：torbox 的 access_token 是 1 小时有效的 Supabase JWT，
 * 以前过期 46 小时还报「有效」，现在这里直接重新登录换新的。
 */
public final class TorboxPurge {

    private static final String TAG = "CloudPurge";
    private static final String SUPABASE =
            "https://bejxfytknnkoegtteuzs.supabase.co/auth/v1/token?grant_type=password";
    /** 从 APK 里挖出来的 anon key（role=anon）。 */
    private static final String ANON =
            "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJlanhmeXRr"
            + "bm5rb2VndHRldXpzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MjkxMjgzMzAsImV4cCI6MjA0NDcwNDMzMH0"
            + ".vIQWcZuN6Nx3DnkmsWLK25J8BM3TTA_8Tb4GoK99MqM";
    private static final String API = "https://api.torbox.app/v1/api";

    private TorboxPurge() {
    }

    public static int purgeByName(Context ctx, String name) {
        if (name == null || name.length() < 2) return 0;
        List<Map<String, String>> accs = accounts(ctx);
        int totalAcc = 0;
        for (Map<String, String> a : accs) {
            String tok = login(a.get("email"), a.get("password"));
            if (tok == null) continue;
            try {
                String list = http(API + "/torrents/mylist?bypass_cache=true", "GET", null, tok, null);
                if (list == null || !list.contains("\"success\":true")) continue;
                JSONArray arr = new JSONObject(list).optJSONArray("data");
                if (arr == null) continue;
                int n = 0;
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject t = arr.optJSONObject(i);
                    if (t == null) continue;
                    String nm = t.optString("name", "");
                    long id = t.optLong("id", 0);
                    if (nm.length() == 0 || id <= 0) continue;
                    boolean hit0 = nm.contains(name) || name.contains(stripExt(nm));
                    if (!hit0) {
                        String n1 = CloudPurge.alnum(nm), n2 = CloudPurge.alnum(name);
                        hit0 = n1.length() > 0 && n2.length() > 0 && (n1.contains(n2) || n2.contains(n1));
                    }
                    if (!hit0) continue;
                    JSONObject body = new JSONObject();
                    body.put("torrent_id", id);
                    body.put("operation", "delete");
                    String r = http(API + "/torrents/controltorrent", "POST",
                            body.toString(), tok, null);
                    boolean ok = r != null && r.contains("\"success\":true");
                    Log.i(TAG, "torbox 删 torrent " + id + " (" + nm + ") ok=" + ok);
                    if (ok) n++;
                }
                if (n > 0) totalAcc += n;
            } catch (Throwable t) {
                Log.w(TAG, "torbox purge " + t);
            }
        }
        return totalAcc;
    }

    /** Supabase 密码登录，返回 access_token。 */
    private static String login(String email, String pw) {
        if (email == null || pw == null) return null;
        try {
            JSONObject b = new JSONObject();
            b.put("email", email);
            b.put("password", pw);
            String r = http(SUPABASE, "POST", b.toString(), null, ANON);
            if (r == null) return null;
            String at = new JSONObject(r).optString("access_token", "");
            return at.length() > 100 ? at : null;
        } catch (Throwable t) {
            Log.w(TAG, "torbox login " + t);
            return null;
        }
    }

    private static String http(String url, String method, String json, String bearer, String apikey) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestMethod(method);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setRequestProperty("User-Agent", "Mozilla/5.0");
            c.setRequestProperty("Accept", "application/json");
            if (bearer != null) c.setRequestProperty("Authorization", "Bearer " + bearer);
            if (apikey != null) c.setRequestProperty("apikey", apikey);
            if (json != null) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", "application/json");
                OutputStream os = c.getOutputStream();
                os.write(json.getBytes("UTF-8"));
                os.flush();
                os.close();
            }
            int code = c.getResponseCode();
            InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (in == null) return null;
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = in.read(b)) > 0) bo.write(b, 0, n);
            in.close();
            c.disconnect();
            return new String(bo.toByteArray(), "UTF-8");
        } catch (Throwable t) {
            if (c != null) c.disconnect();
            return null;
        }
    }

    private static String stripExt(String n) {
        int i = n.lastIndexOf('.');
        return i > 0 ? n.substring(0, i) : n;
    }

    private static List<Map<String, String>> accounts(Context ctx) {
        List<Map<String, String>> out = new ArrayList<Map<String, String>>();
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), "torbox_accounts.jsonl");
            if (!f.exists()) return out;
            BufferedReader br = new BufferedReader(new InputStreamReader(
                    new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (!s.startsWith("{")) continue;
                JSONObject o = new JSONObject(s);
                Map<String, String> m = new HashMap<String, String>();
                java.util.Iterator<String> it = o.keys();
                while (it.hasNext()) {
                    String k = it.next();
                    m.put(k, String.valueOf(o.opt(k)));
                }
                out.add(m);
            }
            br.close();
        } catch (Throwable t) {
            Log.w(TAG, "torbox accounts " + t);
        }
        return out;
    }
}
