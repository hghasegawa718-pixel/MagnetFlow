package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;

/**
 * TorBox 云端离线：提交磁力 → 等完成 → 取直链。用于给「智能选线路」补第三条可测线路。
 *
 * <p>API 很简单：POST /v1/api/torrents/createtorrent（form: magnet=…），
 * GET /v1/api/torrents/mylist 看进度，GET /v1/api/torrents/requestdl 拿直链。</p>
 */
public final class TorboxPick {
    private static final String TAG = "TbPick";
    private static final String API = "https://api.torbox.app/v1/api";

    public static final class Item {
        public String name = "";
        public long size;
        public String url = "";
    }

    private TorboxPick() { }

    /** 号池里第一个 token 可用的 torbox 账号。 */
    private static String token(Context ctx) {
        try {
            java.io.File f = new java.io.File(new java.io.File(ctx.getFilesDir(), "accounts"),
                    "torbox_accounts.jsonl");
            if (!f.exists()) return null;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String line;
            while ((line = br.readLine()) != null) {
                if (line.trim().length() == 0) continue;
                try {
                    JSONObject o = new JSONObject(line);
                    String t = o.optString("access_token", "");
                    if (t.length() > 10) { br.close(); return t; }
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable t) { Log.w(TAG, "token " + t); }
        return null;
    }

    /** 提交磁力并等到拿到文件直链；失败抛异常。 */
    public static List<Item> resolve(Context ctx, String magnet, long waitMs) throws Exception {
        String tok = token(ctx);
        if (tok == null) throw new RuntimeException("torbox 号池没有可用账号");

        String body = "magnet=" + java.net.URLEncoder.encode(magnet, "UTF-8");
        Resp r = req("POST", API + "/torrents/createtorrent", tok, body, true);
        Log.i(TAG, "create code=" + r.code + " " + cut(r.body));
        if (r.code != 200) throw new RuntimeException("torbox 提交失败 code=" + r.code);

        long deadline = System.currentTimeMillis() + waitMs;
        long id = 0;
        while (System.currentTimeMillis() < deadline) {
            Resp list = req("GET", API + "/torrents/mylist?bypass_cache=true", tok, null, false);
            if (list.code == 200) {
                JSONArray data = new JSONObject(list.body).optJSONArray("data");
                if (data != null) for (int i = 0; i < data.length(); i++) {
                    JSONObject t = data.optJSONObject(i);
                    if (t == null) continue;
                    String hash = t.optString("hash", "").toLowerCase();
                    String mh = PikpakPick.hexOf(magnet);
                    if (mh.length() == 40 && !mh.equals(hash)) continue;
                    id = t.optLong("id", 0);
                    String state = t.optString("download_state", "");
                    if (id > 0 && ("completed".equals(state) || t.optBoolean("download_finished"))) {
                        return files(tok, id);
                    }
                }
            }
            Thread.sleep(4000);
        }
        if (id > 0) return files(tok, id);   // 超时也试着取一次
        throw new RuntimeException("torbox 等不到完成");
    }

    private static List<Item> files(String tok, long id) throws Exception {
        List<Item> out = new ArrayList<Item>();
        Resp r = req("GET", API + "/torrents/mylist?id=" + id + "&bypass_cache=true", tok, null, false);
        if (r.code != 200) return out;
        JSONObject j = new JSONObject(r.body);
        JSONArray arr = j.optJSONArray("data");
        JSONObject t = arr != null && arr.length() > 0 ? arr.optJSONObject(0) : j.optJSONObject("data");
        if (t == null) return out;
        JSONArray fs = t.optJSONArray("files");
        if (fs == null) return out;
        for (int i = 0; i < fs.length(); i++) {
            JSONObject f = fs.optJSONObject(i);
            if (f == null) continue;
            Item it = new Item();
            it.name = f.optString("name", f.optString("short_name", "file"));
            it.size = f.optLong("size", 0);
            long fid = f.optLong("id", i);
            Resp dl = req("GET", API + "/torrents/requestdl?token=" + tok + "&torrent_id=" + id
                    + "&file_id=" + fid + "&zip_link=false", tok, null, false);
            if (dl.code == 200) {
                try { it.url = new JSONObject(dl.body).optString("data", ""); } catch (Throwable ignore) { }
            }
            out.add(it);
        }
        return out;
    }

    private static void purge(String tok, long id) {
        try {
            JSONObject b = new JSONObject();
            b.put("torrent_id", id);
            b.put("operation", "delete");
            req("POST", API + "/torrents/controltorrent", tok, b.toString(), false);
        } catch (Throwable ignore) { }
    }

    private static final class Resp {
        int code;
        String body;
    }

    private static Resp req(String method, String url, String tok, String body, boolean form) {
        Resp out = new Resp();
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestMethod(method);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setRequestProperty("Authorization", "Bearer " + tok);
            c.setRequestProperty("User-Agent", "CoreTools/1.0");
            if (body != null) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", form
                        ? "application/x-www-form-urlencoded" : "application/json");
                OutputStream os = c.getOutputStream();
                os.write(body.getBytes("UTF-8"));
                os.flush(); os.close();
            }
            out.code = c.getResponseCode();
            InputStream is = out.code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (is == null) { out.body = ""; return out; }
            ByteArrayOutputStream bo = new ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = is.read(b)) > 0) bo.write(b, 0, n);
            is.close();
            out.body = new String(bo.toByteArray(), "UTF-8");
            c.disconnect();
        } catch (Throwable t) {
            out.code = -1;
            out.body = String.valueOf(t);
        }
        return out;
    }

    private static String cut(String s) {
        if (s == null) return "";
        return s.length() > 160 ? s.substring(0, 160) : s;
    }
}
