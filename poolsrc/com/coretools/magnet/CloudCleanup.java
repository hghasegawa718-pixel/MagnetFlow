package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/** 云端残留清理：下载完把各线路云端的文件/任务删掉，别把号池空间吃光。 */
public final class CloudCleanup {
    private static final String TAG = "CloudCleanup";
    private static final String UA = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak";
    /** 只删超过这个时长的对象，避免和正在跑的下载抢文件。 */
    private static final long MIN_AGE_MS = 5 * 60 * 1000L;

    /** 最近一次清理结果（写 cleanup.json 给界面看）。 */
    static final JSONObject LAST = new JSONObject();

    private static void saveLast(Context ctx) {
        try {
            LAST.put("ts", System.currentTimeMillis());
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    new java.io.File(ctx.getFilesDir(), "cleanup.json"), false);
            fo.write(LAST.toString().getBytes("UTF-8"));
            fo.flush();
            fo.close();
        } catch (Throwable ignore) { }
    }

    public static void run(final Context ctx) {
        // 兜底清理想在下载/探测进行中跑会误删正在用的云端文件 → 有任务在跑就跳过，下轮再来。
        if (LiveTask.anyActive()) { Log.i(TAG, "skip: task running"); return; }
        new Thread(new Runnable() {
            public void run() {
                if (LiveTask.anyActive()) { Log.i(TAG, "skip: task running"); return; }
                try { torbox(ctx); } catch (Throwable t) { Log.w(TAG, "torbox " + t); }
                saveLast(ctx);
                if (LiveTask.anyActive()) return;
                try { pikpak(ctx); } catch (Throwable t) { Log.w(TAG, "pikpak " + t); }
                saveLast(ctx);
                if (LiveTask.anyActive()) return;
                try { terabox(ctx); } catch (Throwable t) { Log.w(TAG, "terabox " + t); }
                saveLast(ctx);
                if (LiveTask.anyActive()) return;
                try {
                    int n = SeedrPurge.purgeAll(ctx);
                    LAST.put("seedr", n);
                } catch (Throwable t) { Log.w(TAG, "seedr " + t); }
                saveLast(ctx);
                // 29.27：用户明确磁力宅也要自动清（刚下的文件 finish 时 CloudPurge 就删，这里兜底清旧残留）
                try { cilizhai(ctx); } catch (Throwable t) { Log.w(TAG, "cilizhai " + t); }
                saveLast(ctx);
                try {
                    LAST.put("ts", System.currentTimeMillis());
                    java.io.FileOutputStream fo = new java.io.FileOutputStream(
                            new java.io.File(ctx.getFilesDir(), "cleanup.json"), false);
                    fo.write(LAST.toString().getBytes("UTF-8"));
                    fo.flush();
                    fo.close();
                } catch (Throwable ignore) { }
                Log.i(TAG, "=== done ===");
            }
        }, "cloud-cleanup").start();
    }

    // ---------------- torbox ----------------
    private static void torbox(Context ctx) throws Exception {
        List<JSONObject> accs = readPool(ctx, "torbox");
        int removed = 0;
        for (JSONObject a : accs) {
            String tok = a.optString("access_token");
            if (tok.length() < 10) continue;
            String list = req("GET", "https://api.torbox.app/v1/api/torrents/mylist?bypass_cache=true", tok, null);
            if (list == null) continue;
            JSONObject j = new JSONObject(list);
            JSONArray data = j.optJSONArray("data");
            if (data == null) continue;
            for (int i = 0; i < data.length(); i++) {
                JSONObject t = data.optJSONObject(i);
                if (t == null) continue;
                long id = t.optLong("id", 0);
                if (id <= 0) continue;
                String created = t.optString("created_at", "");
                if (!oldEnough(created)) continue;
                JSONObject body = new JSONObject();
                body.put("torrent_id", id);
                body.put("operation", "delete");
                String r = req("POST", "https://api.torbox.app/v1/api/torrents/controltorrent", tok, body.toString());
                boolean ok = r != null && r.contains("\"success\":true");
                Log.i(TAG, "torbox del id=" + id + " ok=" + ok);
                if (ok) removed++;
            }
        }
        try { LAST.put("torbox", removed); } catch (Throwable ignore) { }
        Log.i(TAG, "torbox removed=" + removed);
    }

    // ---------------- pikpak ----------------
    private static final String PK_DEV = "43edbe5f0e774d20a6658710b23ea5b4";

    /** drive 接口的 captcha_token 必须带账号 Bearer + user_id，否则一律 captcha_invalid。 */
    private static String pkCaptcha(String tok, String action) {
        return PkSign.tokenFor(action, tok, PkSign.userIdOf(tok));
    }

    private static void pikpak(Context ctx) throws Exception {
        // ★ 有下载在跑（live.json 在）就不能清 pikpak 云盘文件：
        // 试提交测速保留的 COMPLETE 任务/文件就是即将被实际下载复用的那一份，
        // MIN_AGE 只有 5 分钟，清理一跑就把它删了 → 下载又得重新提交 → 卡 PHASE_TYPE_RUNNING。
        if (new java.io.File(ctx.getFilesDir(), "live.json").exists()) {
            Log.i(TAG, "pikpak cleanup skip: live.json exists (download in progress)");
            return;
        }
        // 先让 PikpakPick 把 token 刷一遍（它带 refresh 自愈），
        // 否则这里拿着过期 token 只会刷 "err 16 unauthenticated"。
        try { PikpakPick.sessionsPublic(ctx); } catch (Throwable ignore) { }
        List<JSONObject> accs = readPool(ctx, "pikpak");
        int removed = 0;

        for (JSONObject a : accs) {
            String tok = a.optString("access_token");
            String dev = a.optString("device_id");
            if (tok.length() < 20) continue;
            String list = pkReq("GET", "https://api-drive.mypikpak.com/drive/v1/files?limit=100&parent_id="
                    + "&client_id=YUMx5nI8ZU8Ap8pm", tok, dev,
                    pkCaptcha(tok, "GET:/drive/v1/files"), null);
            if (list == null) continue;
            JSONObject j = new JSONObject(list);
            if (j.has("error_code")) {
                Log.w(TAG, "pikpak list err " + j.optString("error_code") + " " + j.optString("error"));
                continue;
            }
            JSONArray files = j.optJSONArray("files");
            if (files == null || files.length() == 0) continue;
            List<String> ids = new ArrayList<String>();
            for (int i = 0; i < files.length(); i++) {
                JSONObject f = files.optJSONObject(i);
                if (f == null) continue;
                if (!oldEnough(f.optString("created_time"))) continue;
                String id = f.optString("id");
                if (id.length() > 0) ids.add(id);
            }
            if (ids.isEmpty()) continue;
            JSONObject body = new JSONObject();
            body.put("ids", new JSONArray(ids));
            String r = pkReq("POST", "https://api-drive.mypikpak.com/drive/v1/files:batchDelete", tok, dev,
                    pkCaptcha(tok, "POST:/drive/v1/files:batchDelete"), body.toString());
            boolean ok = r != null && !r.contains("\"error_code\"");
            // batchDelete 是彻底删除，不是进回收站。原来打 "trash" 会误导排查。
            Log.i(TAG, "pikpak del " + ids.size() + " -> batchDelete ok=" + ok + " resp=" + cut(r));
            if (ok) removed += ids.size();

            // 顺手清空目录：离线任务和测试留下的空文件夹会一直堆在根目录
            try {
                String root = pkReq("GET", "https://api-drive.mypikpak.com/drive/v1/files?limit=100&parent_id="
                        + "&client_id=YUMx5nI8ZU8Ap8pm", tok, dev,
                        pkCaptcha(tok, "GET:/drive/v1/files"), null);
                JSONArray rs = root == null ? null : new JSONObject(root).optJSONArray("files");
                for (int i = 0; rs != null && i < rs.length(); i++) {
                    JSONObject f = rs.optJSONObject(i);
                    if (f == null || !"drive#folder".equals(f.optString("kind"))) continue;
                    String nm = f.optString("name");
                    if ("My Pack".equals(nm)) continue;
                    String fid = f.optString("id");
                    String kids = pkReq("GET", "https://api-drive.mypikpak.com/drive/v1/files?parent_id=" + fid
                            + "&limit=10&client_id=YUMx5nI8ZU8Ap8pm", tok, dev,
                            pkCaptcha(tok, "GET:/drive/v1/files"), null);
                    boolean empty = kids != null && kids.replace(" ", "").contains("\"files\":[]");
                    if (!empty && !nm.startsWith("zz_audit_")) continue;
                    String rd = pkReq("DELETE", "https://api-drive.mypikpak.com/drive/v1/files/" + fid
                            + "?delete_permanently=true&client_id=YUMx5nI8ZU8Ap8pm", tok, dev,
                            pkCaptcha(tok, "DELETE:/drive/v1/files"), null);
                    Log.i(TAG, "pikpak rmdir " + nm + " ok=" + (rd != null && !rd.contains("error_code")));
                }
            } catch (Throwable ignore) { }
        }
        try { LAST.put("pikpak", removed); } catch (Throwable ignore) { }
        Log.i(TAG, "pikpak removed=" + removed);
    }

    // ---------------- terabox ----------------
    private static void terabox(Context ctx) throws Exception {
        // 试提交/测速还在用云盘里的离线文件：此期间清盘会把刚落的文件删掉 →
        // speedProbe 的 findMatches 一直=0（实测 purged=4 后 resolve empty）。
        try {
            if (com.coretools.magnet.LineTrial.sSpeedRunning.contains("terabox")) {
                Log.i(TAG, "terabox 测速/试提交进行中，跳过清理");
                return;
            }
        } catch (Throwable ignore) { }
        List<JSONObject> accs = readPool(ctx, "terabox");
        int removed = 0, purged = 0, blocked = 0;
        for (JSONObject a : accs) {
            String ndus = a.optString("ndus");
            if (ndus.length() < 10) continue;
            String[] sess = tbSession(ndus);
            String browserId = sess[0], jsTok = sess[1];
            if (jsTok == null || jsTok.length() < 10) { Log.w(TAG, "terabox 拿不到 jsToken，跳过"); blocked++; continue; }

            // 递归收集：根目录 + 子目录（残留常藏在 /Remote Upload/xxx 里）
            List<String> dirs = new ArrayList<String>();
            List<String> files = new ArrayList<String>();
            dirs.add("/");
            for (int i = 0; i < dirs.size() && i < 40; i++) {
                String dir = dirs.get(i);
                String list = tbList(ndus, dir);
                Log.i(TAG, "terabox list dir=" + dir + " resp=" + cut(list));
                if (list == null || !list.contains("\"errno\":0")) continue;
                try {
                    JSONArray arr = new JSONObject(list).optJSONArray("list");
                    if (arr == null) continue;
                    for (int k = 0; k < arr.length(); k++) {
                        JSONObject f = arr.optJSONObject(k);
                        if (f == null) continue;
                        String p = f.optString("path", "");
                        if (p.length() == 0) continue;
                        if (f.optInt("isdir", 0) != 0) dirs.add(p);
                        else {
                            long ct = f.optLong("local_ctime", 0);
                            if (ct > 0 && System.currentTimeMillis() - ct * 1000L < MIN_AGE_MS) continue; // 刚下的别动
                            files.add(p);
                        }
                    }
                } catch (Throwable t) { Log.w(TAG, "terabox parse " + t); }
            }

            int del = deletePaths(ndus, browserId, jsTok, files);
            removed += del;
            Log.i(TAG, "terabox 目录=" + dirs.size() + " 文件=" + files.size() + " 删除成功=" + del);

            String clr = tbGet("https://www.terabox.com/api/recycle/clear?async=1", ndus);
            boolean okc = clr != null && clr.contains("\"errno\":0");
            Log.i(TAG, "terabox 清空回收站 ok=" + okc + " resp=" + cut(clr));
            if (okc) purged++;
        }
        try { LAST.put("terabox", removed); LAST.put("purged", purged); } catch (Throwable ignore) { }
        Log.i(TAG, "terabox removed=" + removed + " blocked=" + blocked + " purged=" + purged);
    }

    /** 按路径批量删除，50 个一批。 */
    public static int deletePaths(String ndus, String browserId, String jsTok, List<String> paths) {
        int ok = 0;
        for (int i = 0; i < paths.size(); i += 50) {
            List<String> chunk = paths.subList(i, Math.min(paths.size(), i + 50));
            StringBuilder fl = new StringBuilder("[");
            for (int k = 0; k < chunk.size(); k++) {
                if (k > 0) fl.append(',');
                fl.append('"').append(chunk.get(k).replace("\\", "\\\\").replace("\"", "\\\"")).append('"');
            }
            fl.append(']');
            String dp = "00" + System.currentTimeMillis() + (1000 + (int) (Math.random() * 8999));
            String url = "https://www.1024terabox.com/api/filemanager?opera=delete&app_id=250528"
                    + "&jsToken=" + URLEncoder.encode(jsTok) + "&dp-logid=" + dp;
            String r = tbDelete(url, ndus, browserId, fl.toString());
            boolean done = r != null && r.contains("\"errno\":0");
            Log.i(TAG, "terabox del " + chunk.size() + " ok=" + done + " resp=" + cut(r));
            if (done) ok += chunk.size();
        }
        return ok;
    }

    public static String tbList(String ndus, String dir) {
        try {
            String url = "https://www.terabox.com/api/list?dir=" + URLEncoder.encode(dir, "UTF-8").replace("+", "%20")
                    + "&num=500&page=1&web=1&app_id=250528&channel=chunlei&clienttype=0";
            return tbGet(url, ndus);
        } catch (Throwable t) { return null; }
    }

    // ---------------- 工具 ----------------
    private static boolean oldEnough(String ts) {
        if (ts == null || ts.length() == 0) return true;
        // ISO/常见日期串（如 2026-12-15T13:46:00Z / 2026-12-15 13:46:00）先按日期解析，
        // 否则 strip 数字会得到 14 位"毫秒"→被当成未来时间，永远删不掉（torbox 残留就是这样留下来的）。
        if (ts.indexOf('-') > 0) {
            String[] fmts = {"yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd HH:mm:ss",
                    "yyyy-MM-dd'T'HH:mm:ss.SSS", "yyyy-MM-dd'T'HH:mm:ss'Z'"};
            for (String f : fmts) {
                try {
                    java.text.SimpleDateFormat df = new java.text.SimpleDateFormat(f,
                            java.util.Locale.US);
                    df.setTimeZone(java.util.TimeZone.getTimeZone("UTC"));
                    java.util.Date d = df.parse(ts.replace("Z", "").replace("+00:00", ""));
                    if (d != null && d.getTime() > 0) {
                        return System.currentTimeMillis() - d.getTime() > MIN_AGE_MS;
                    }
                } catch (Throwable ignore) { }
            }
        }
        long v = 0;
        try { v = Long.parseLong(ts.replaceAll("[^0-9]", "")); } catch (Throwable t) { return true; }
        if (v <= 0) return true;
        if (v < 100000000000L) v *= 1000L;   // 秒 → 毫秒
        return System.currentTimeMillis() - v > MIN_AGE_MS;
    }

    private static List<JSONObject> readPool(Context ctx, String line) {
        List<JSONObject> out = new ArrayList<JSONObject>();
        // pikpak：只读 files/accounts/pikpak_accounts.jsonl 里的新鲜号。
        // CredentialLoader 合并了 assets 的老号，token 已过期 → 清一色 16 unauthenticated
        // （LineTrial 用文件里的号提交则正常）。
        if ("pikpak".equals(line)) {
            try {
                File f = new File(new File(ctx.getFilesDir(), "accounts"), "pikpak_accounts.jsonl");
                if (f.exists()) {
                    BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
                    String s;
                    while ((s = br.readLine()) != null) {
                        s = s.trim();
                        if (s.length() == 0) continue;
                        try { out.add(new JSONObject(s)); } catch (Throwable ignore) { }
                    }
                    br.close();
                }
            } catch (Throwable t) { Log.w(TAG, "readPool pikpak " + t); }
            return out;
        }
        // 先走 CredentialLoader（assets + files 合并，assets 里的老号也要清）
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            Map<?, ?> pool = (Map<?, ?>) cl.getMethod("loadPool", Context.class).invoke(null, ctx);
            List<?> l = (List<?>) pool.get(line);
            if (l != null) {
                for (Object o : l) {
                    Map<?, ?> m = (Map<?, ?>) o;
                    JSONObject j = new JSONObject();
                    for (Map.Entry<?, ?> e : m.entrySet()) {
                        j.put(String.valueOf(e.getKey()), e.getValue() == null ? "" : String.valueOf(e.getValue()));
                    }
                    out.add(j);
                }
            }
            if (!out.isEmpty()) return out;
        } catch (Throwable t) { Log.w(TAG, "loadPool " + line + " " + t); }
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), line + "_accounts.jsonl");
            if (!f.exists()) return out;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (s.length() == 0) continue;
                try { out.add(new JSONObject(s)); } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable t) { Log.w(TAG, "readPool " + t); }
        return out;
    }

    private static String req(String method, String url, String token, String body) {
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestMethod(method);
            c.setRequestProperty("Authorization", "Bearer " + token);
            c.setRequestProperty("User-Agent", UA);
            if (body != null) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", "application/json");
                OutputStream os = c.getOutputStream();
                os.write(body.getBytes("UTF-8"));
                os.flush(); os.close();
            }
            int code = c.getResponseCode();
            java.io.InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (is == null) return null;
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = is.read(b)) > 0) bo.write(b, 0, n);
            is.close();
            return new String(bo.toByteArray(), "UTF-8");
        } catch (Throwable t) { Log.w(TAG, "req " + method + " " + t); return null; }
    }

    /** pikpak drive 接口：需要 X-Device-Id；body 里带 captcha 由引擎侧处理，这里只做清理。 */
    private static String pkReq(String method, String url, String token, String dev, String cap, String body) {
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestMethod(method);
            c.setRequestProperty("Authorization", "Bearer " + token);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("X-Device-Id", PkSign.deviceId());
            // 与 LineTrial.pikpak 一致的 web profile 头；缺 X-User-Id → captcha 校验不过（16 unauthenticated）
            String uid = PkSign.userIdOf(token);
            if (uid != null && uid.length() > 0) c.setRequestProperty("X-User-Id", uid);
            if (cap != null) c.setRequestProperty("X-Captcha-Token", cap);
            // 与 PikpakPick.http 一致的全套客户端头；只带 Authorization/X-Device-Id 会 16 unauthenticated
            c.setRequestProperty("X-Client-Id", "YUMx5nI8ZU8Ap8pm");
            c.setRequestProperty("X-Client-Version", "1.0.13.101400");
            c.setRequestProperty("X-Device-Name", "2510DRK44C");
            c.setRequestProperty("X-Device-Model", "2510DRK44C");
            c.setRequestProperty("X-Provider-Name", "NONE");
            c.setRequestProperty("X-Platform-Version", "1");
            c.setRequestProperty("X-Os-Version", "Windows 10");
            c.setRequestProperty("X-Sdk-Version", "8.1.4");
            c.setRequestProperty("X-Protocol-Version", "301");
            c.setRequestProperty("X-System-Language", "zh-CN");
            c.setRequestProperty("X-Net-Work-Type", "NONE");
            c.setRequestProperty("Referer", "https://mypikpak.com");
            c.setRequestProperty("Origin", "https://mypikpak.com");
            c.setRequestProperty("Accept", "*/*");
            if (body != null) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", "application/json");
                OutputStream os = c.getOutputStream();
                os.write(body.getBytes("UTF-8"));
                os.flush(); os.close();
            }
            int code = c.getResponseCode();
            java.io.InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (is == null) return null;
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = is.read(b)) > 0) bo.write(b, 0, n);
            is.close();
            return new String(bo.toByteArray(), "UTF-8");
        } catch (Throwable t) { Log.w(TAG, "pkReq " + t); return null; }
    }

    /** /main 里取 jsToken + 下发 browserid（filemanager 校验用）。 */
    private static String[] tbSession(String ndus) {
        String html = "", browserId = "";
        try {
            HttpURLConnection c = (HttpURLConnection) new URL("https://www.terabox.com/main").openConnection();
            c.setConnectTimeout(8000); c.setReadTimeout(10000);
            c.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36");
            c.setRequestProperty("Cookie", "ndus=" + ndus);
            int code = c.getResponseCode();
            for (Map.Entry<String, List<String>> e : c.getHeaderFields().entrySet()) {
                if (e.getKey() != null && "Set-Cookie".equalsIgnoreCase(e.getKey())) {
                    for (String v : e.getValue()) {
                        if (v != null && v.startsWith("browserid=")) {
                            int semi = v.indexOf(';');
                            browserId = v.substring("browserid=".length(), semi > 0 ? semi : v.length());
                        }
                    }
                }
            }
            InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            html = read0(in);
        } catch (Throwable t) { Log.w(TAG, "tbSession " + t); }
        // 实测：页面里 jsToken 是 URL 编码的 fn%28%22<HEX>%22%29，
        // 原来只认全十六进制且 %22 没闭合，遇到带 % 的串就抓不到。
        // 这里按实测可用的三条正则依次试，并打印长度方便排查。
        Log.i(TAG, "tbSession html len=" + (html == null ? 0 : html.length()));
        String js = rx(html, "fn%28%22([^%\"]{16,})%22%29");
        if (js == null) js = rx(html, "fn%28%22([0-9A-Fa-f]{16,})");
        if (js == null) {
            try {
                String plain = java.net.URLDecoder.decode(html, "UTF-8");
                js = rx(plain, "fn\\(\\\"([^\"\\]{16,})\\\"\\)");
            } catch (Throwable ignore) { }
        }
        Log.i(TAG, "tbSession jsToken len=" + (js == null ? -1 : js.length()));
        // add_task 还要 bdstoken（/main 页里 "bdstoken":"<hex>"）。之前没抓 → Param error 36001。
        String bd = rx(html, "\"bdstoken\"\\s*:\\s*\"([0-9a-fA-F]{16,})\"");
        if (bd == null) {
            try {
                String plain2 = java.net.URLDecoder.decode(html, "UTF-8");
                bd = rx(plain2, "\"bdstoken\"\\s*:\\s*\"([0-9a-fA-F]{16,})\"");
            } catch (Throwable ignore) { }
        }
        Log.i(TAG, "tbSession bdstoken len=" + (bd == null ? -1 : bd.length()));
        return new String[]{browserId, js == null ? "" : js, bd == null ? "" : bd};
    }

    private static String tbDelete(String url, String ndus, String browserId, String filelistJson) {
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestMethod("POST");
            c.setConnectTimeout(8000); c.setReadTimeout(10000);
            c.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36");
            c.setRequestProperty("Cookie", "ndus=" + ndus
                    + (browserId == null || browserId.length() == 0 ? "" : "; browserid=" + browserId));
            c.setRequestProperty("Referer", "https://www.1024terabox.com/main");
            c.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
            c.setDoOutput(true);
            OutputStream o = c.getOutputStream();
            o.write(("filelist=" + filelistJson).getBytes("UTF-8"));
            o.flush(); o.close();
            int code = c.getResponseCode();
            InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            return read0(in);
        } catch (Throwable t) { return "err " + t; }
    }

    private static String read0(InputStream in) {
        if (in == null) return "";
        try {
            java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            in.close();
            return new String(b.toByteArray(), "UTF-8");
        } catch (Throwable t) { return ""; }
    }

    private static String rx(String src, String pattern) {
        if (src == null) return null;
        try {
            java.util.regex.Matcher m = java.util.regex.Pattern.compile(pattern).matcher(src);
            return m.find() ? m.group(1) : null;
        } catch (Throwable t) { return null; }
    }

    public static String tbGet(String url, String ndus) {
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestProperty("User-Agent", "netdisk;P2SP;3.0.1.6;android-android;10.0;");
            c.setRequestProperty("Cookie", "ndus=" + ndus);
            c.setRequestProperty("Referer", "https://www.terabox.com/main");
            int code = c.getResponseCode();
            java.io.InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (is == null) return null;
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = is.read(b)) > 0) bo.write(b, 0, n);
            is.close();
            return new String(bo.toByteArray(), "UTF-8");
        } catch (Throwable t) { Log.w(TAG, "tbGet " + t); return null; }
    }

    private static String cut(String s) { return s == null ? "null" : s.substring(0, Math.min(120, s.length())); }

    // ---------------- cilizhai ----------------

    /**
     * 磁力宅云端清空。
     *
     * <p>免费号 100GB 配额，每次 add_magnet 都建一个私有 fid 指向全局库，
     * 不在下载后删掉就会一路积累到 E_INSUFFICIENT_SPACE。
     * delete_file 是硬删除（实测 get_files_h5 里立刻消失，不进回收站）。
     */
    private static void cilizhai(Context ctx) throws Exception {
        // 用 CilizhaiPurge 的号源（files 优先，assets 仅兜底），
        // 不再走 readPool —— 那会把 assets 里那条早就过期的 4bface6545…
        // 也一起遍历，每次必然 E_INVALID_TOKEN，blocked 永远 >0，
        // 面板上看起来「磁力宅一直清不掉」，实际有效号是通的。
        java.util.List<JSONObject> accs = readPool(ctx, "cilizhai");
        int removed = 0, blocked = 0;
        Log.i(TAG, "cilizhai 读到 " + accs.size() + " 个号");
        for (JSONObject a : accs) {
            String tok = a.optString("token", "");
            Log.i(TAG, "cilizhai 用 token=" + (tok.length() > 10 ? tok.substring(0, 10) + "…" : tok)
                    + " source=" + a.optString("source", "-"));
            if (tok.length() < 10) { blocked++; continue; }
            int n = CilizhaiV1.purgeOld(tok, MIN_AGE_MS);
            // purgeOld 返回「删掉的文件数」，返回 0 表示云端本来就干净，
            // 不等于这个号不可用。只有抛异常才算 blocked。
            removed += n;
        }
        LAST.put("cilizhai_removed", removed);
        LAST.put("cilizhai_blocked", blocked);
        Log.i(TAG, "cilizhai removed=" + removed + " blocked=" + blocked);
    }
}
