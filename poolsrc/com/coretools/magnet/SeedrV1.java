package com.coretools.magnet;

import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * Seedr 官方 V1 API 实现。
 *
 * <p>原来 SeedrEngine 打的是 {@code www.seedr.cc/api/v0.1/task}，那是网页前端路由，
 * GET 返回 SPA 的 HTML、POST 返回 401，所以 seedr 从来没成功过。
 *
 * <p>官方 V1 是 {@code /oauth_test/resource.php?access_token=..&func=..}：
 * <ul>
 *   <li>token.php  — username/password/grant_type=password/client_id=seedr_chrome/type=login</li>
 *   <li>func=add_torrent    — torrent_magnet, folder_id</li>
 *   <li>func=list_contents  — content_type=folder, content_id</li>
 *   <li>func=fetch_file     — folder_file_id</li>
 * </ul>
 * 这四步已在真机上逐步验证：登录拿到 40 字符 token、add_torrent 返回 success、
 * list_contents 列到 1.02GB 的 mp4、fetch_file 拿到的直链 HTTP 206 + ftyp。
 */
public final class SeedrV1 {

    /** 29.24：fetch_file 的 name 是 URL 编码（Hell%20Yes...），显示前解码。 */
    private static String dec(String s0) {
        if (s0 == null || s0.length() == 0) return s0 == null ? "" : s0;
        try { return java.net.URLDecoder.decode(s0.replace("+", "%2B"), "UTF-8"); }
        catch (Throwable ignore) { return s0; }
    }

    private static final String TAG = "CoreTools";
    private static final String TOKEN_URL = "https://www.seedr.cc/oauth_test/token.php";
    private static final String API_URL = "https://www.seedr.cc/oauth_test/resource.php";
    private static final String UA =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36";

    private static final int CONNECT_MS = 15000;
    private static final int READ_MS = 30000;
    /** 等云端转存完的时间上限。 */
    private static final long TRANSFER_TIMEOUT_MS = 10 * 60 * 1000L;
    private static final long POLL_MS = 5000L;

    private SeedrV1() {
    }

    /**
     * 走完整条链路：登录 → 加磁力 → 等转存 → 列文件 → 拿直链 → 下载。
     *
     * @param engine   SeedrEngine 实例，用来反射读 credPool
     * @param magnet   磁力链接
     * @param target   本地目标文件
     * @param listener 进度回调
     */
    public static boolean run(Object engine, String magnet, File target,
                              com.coretools.magnet.engine.DownloadListener listener) {
        try {
            // 账号轮换：以前只用第一个号，那个号 add_torrent 413（容量满）就整条失败；
            // 4 个号里换个有空位的就能下。逐号尝试，成功即用。
            java.util.List<String[]> creds = listCreds(engine);
            if (creds.isEmpty()) {
                Log.w(TAG, "[seedr-v1] 号池里没有可用账号");
                return false;
            }
            String token = null;
            long torrentId = -1;
            for (String[] cred : creds) {
                Log.i(TAG, "[seedr-v1] 尝试账号 " + cred[0]);
                String tk = login(cred[0], cred[1]);
                if (tk == null) { Log.w(TAG, "[seedr-v1] 登录失败 " + cred[0]); continue; }
                Log.i(TAG, "[seedr-v1] 登录成功 token=" + tk.substring(0, 8) + "...");
                long id = addTorrent(tk, magnet);
                Log.i(TAG, "[seedr-v1] add_torrent id=" + id);
                if (id > 0) { token = tk; torrentId = id; break; }
                Log.w(TAG, "[seedr-v1] 这个号 add_torrent 失败（413 容量满等），换下一个号");
            }
            if (torrentId <= 0) {
                Log.w(TAG, "[seedr-v1] 所有号 add_torrent 都失败，立即交给 RetryPlan 换线");
                return false;
            }
            String hash = hashOf(magnet);

            String folderId = waitForFolder(token, magnet, hash);
            if (folderId == null) {
                Log.w(TAG, "[seedr-v1] 等转存超时");
                return false;
            }
            Log.i(TAG, "[seedr-v1] 云端文件夹=" + folderId);

            // 实测：seedr 刚建好文件夹时里面常常只有那个 262KB 的 BitComet padding 文件，
            // 其它文件还在云转存；此时选文件必然挑到 padding 文件。等出现非 padding 文件再选。
            try {
                long wdl = System.currentTimeMillis() + 180000L;
                while (System.currentTimeMillis() < wdl) {
                    org.json.JSONArray fs = listFiles(token, folderId);
                    boolean hasReal = false;
                    if (fs != null) for (int i = 0; i < fs.length(); i++) {
                        org.json.JSONObject f = fs.optJSONObject(i);
                        if (f == null) continue;
                        String fn0 = f.optString("name", "");
                        if (fn0.length() > 0 && !fn0.contains("padding_file")) { hasReal = true; break; }
                    }
                    if (hasReal) break;
                    Thread.sleep(5000);
                }
            } catch (Throwable ignore) { }
            String fileId = findLargestFile(token, folderId);
            if (fileId == null) {
                Log.w(TAG, "[seedr-v1] 文件夹里没有文件");
                return false;
            }

            // 选文件：null=整包（最大文件，跳过封面图）
            int[] picks = Settings.selectedFiles();
            if (picks == null) {
                JSONObject info = fetchFile(token, fileId);
                if (info == null) {
                    Log.w(TAG, "[seedr-v1] fetch_file 失败");
                    return false;
                }
                String url = info.optString("url", "");
                String name = dec(info.optString("name", ""));
                if (url.length() == 0) {
                    Log.w(TAG, "[seedr-v1] 直链为空");
                    return false;
                }
                Log.i(TAG, "[seedr-v1] 直链就绪 " + name + " len=" + url.length());
                if (name.length() > 0 && target != null) {
                    TaskStore.noteName(target.getName(), name);
                }
                com.coretools.magnet.LiveTask.setName(name);
                com.coretools.magnet.engine.SocketDownloader sd =
                        new com.coretools.magnet.engine.SocketDownloader(proxyOf(engine));
                long size = info.optLong("size", 0);
                return sd.download(url, target, size, 10, listener);
            }

            // 多文件：按选中序号过滤文件夹内的文件
            org.json.JSONArray all = listFiles(token, folderId);
            if (all == null || all.length() == 0) {
                Log.w(TAG, "[seedr-v1] 列文件失败");
                return false;
            }
            java.util.List<org.json.JSONObject> chosen = new java.util.ArrayList<org.json.JSONObject>();
            // 按名字优先匹配：预览列表顺序 ≠ seedr 文件夹内文件顺序，按序号会选错文件（实测选到 BitComet padding 文件）
            try {
                String sn = Settings.selectedNames(LiveTask.appCtx);
                if (sn != null && sn.length() > 0) {
                    java.util.Set<String> want = new java.util.HashSet<String>();
                    java.util.Set<Long> wantSz = new java.util.HashSet<Long>();
                    for (String ln : sn.split("\n")) {
                        String[] parts = ln.split("\t");
                        String nm = parts[0].trim();
                        if (nm.length() > 0) want.add(nm);
                        if (parts.length > 1) {
                            try { wantSz.add(Long.parseLong(parts[1].trim())); } catch (Throwable ignore) { }
                        }
                    }
                    for (int i = 0; i < all.length(); i++) {
                        org.json.JSONObject f = all.optJSONObject(i);
                        if (f == null) continue;
                        String fn = f.optString("name", "");
                        int sl = fn.lastIndexOf('/');
                        String base = sl >= 0 ? fn.substring(sl + 1) : fn;
                        if (want.contains(fn) || want.contains(base)) chosen.add(f);
                    }
                    if (chosen.isEmpty() && !wantSz.isEmpty()) {
                        // 名字对不上（seedr 名字可能被改过/带路径）→ 用大小匹配兜底
                        for (int i = 0; i < all.length(); i++) {
                            org.json.JSONObject f = all.optJSONObject(i);
                            if (f != null && wantSz.contains(f.optLong("size", -1))) chosen.add(f);
                        }
                    }
                    if (chosen.isEmpty()) {
                        StringBuilder dbg = new StringBuilder();
                        for (int i = 0; i < all.length() && i < 5; i++) {
                            org.json.JSONObject f = all.optJSONObject(i);
                            if (f != null) dbg.append("[seedr name=").append(f.optString("name", ""))
                                    .append(" sz=").append(f.optLong("size", 0)).append("] ");
                        }
                        Log.w(TAG, "[seedr-v1] 名字/大小都没匹配到，回退序号；样本=" + dbg);
                    } else Log.i(TAG, "[seedr-v1] 匹配选中 " + chosen.size() + " 个文件");
                }
            } catch (Throwable ignore) { }
            if (chosen.isEmpty()) for (int p : picks) {
                if (p >= 1 && p <= all.length()) {
                    org.json.JSONObject f = all.optJSONObject(p - 1);
                    if (f != null) chosen.add(f);
                }
            }
            if (chosen.isEmpty()) {
                Log.w(TAG, "[seedr-v1] 选中文件不在种子内 picks=" + Settings.selIdxStatic);
                return false;
            }
            if (chosen.size() == 1) {
                org.json.JSONObject f = chosen.get(0);
                JSONObject info = fetchFile(token, String.valueOf(f.optLong("id", 0)));
                if (info == null) {
                    Log.w(TAG, "[seedr-v1] fetch_file 失败");
                    return false;
                }
                String url = info.optString("url", "");
                String name = dec(info.optString("name", ""));
                if (url.length() == 0) {
                    Log.w(TAG, "[seedr-v1] 直链为空");
                    return false;
                }
                if (name.length() > 0 && target != null) {
                    TaskStore.noteName(target.getName(), name);
                }
                com.coretools.magnet.LiveTask.setName(name);
                com.coretools.magnet.engine.SocketDownloader sd =
                        new com.coretools.magnet.engine.SocketDownloader(proxyOf(engine));
                return sd.download(url, target, info.optLong("size", 0), 10, listener);
            }

            // ≥2 个文件：target 当目录
            File dir = target;
            if (dir.exists() && !dir.isDirectory()) dir.delete();
            if (!dir.exists() && !dir.mkdirs()) {
                Log.w(TAG, "[seedr-v1] 建目录失败 " + dir);
                return false;
            }
            com.coretools.magnet.LiveTask.setName(chosen.size() + " \u4e2a\u6587\u4ef6");
            long totalAll = 0;
            for (org.json.JSONObject f : chosen) totalAll += f.optLong("size", 0);
            final long totalAllF = totalAll;
            if (listener != null) listener.onStart(dec(dir.getName()), dir, totalAllF);
            final long[] doneAll = {0L};
            for (int i = 0; i < chosen.size(); i++) {
                final org.json.JSONObject f = chosen.get(i);
                JSONObject info = fetchFile(token, String.valueOf(f.optLong("id", 0)));
                if (info == null || info.optString("url", "").length() == 0) {
                    if (listener != null) listener.onError("[seedr-v1] fetch_file 失败 " + f.optString("name"));
                    return false;
                }
                final String url = info.optString("url");
                String fname = f.optString("name", "file_" + i);
                long fsz = f.optLong("size", 0);
                File sub = Settings.subPath(dir, fname);
                final long base = doneAll[0];
                final long[] acc = {0L};
                com.coretools.magnet.engine.DownloadListener subL =
                        new com.coretools.magnet.engine.DownloadListener() {
                    public void onStart(String line, File t, long s) { }
                    public void onProgress(long d, long t, double bps) {
                        acc[0] = d;
                        if (listener != null) listener.onProgress(base + d, totalAllF, bps);
                    }
                    public void onDone(File t, long b) { acc[0] = b; }
                    public void onError(String e) {
                        if (listener != null) listener.onError("[seedr-v1] " + f.optString("name") + ": " + e);
                    }
                };
                Log.i(TAG, "[seedr-v1] 多文件 " + (i + 1) + "/" + chosen.size() + " " + fname);
                com.coretools.magnet.engine.SocketDownloader sd =
                        new com.coretools.magnet.engine.SocketDownloader(proxyOf(engine));
                if (!sd.download(url, sub, fsz, 10, subL)) {
                    if (listener != null) listener.onError("[seedr-v1] 文件下载失败 " + fname);
                    return false;
                }
                doneAll[0] = base + acc[0];
            }
            try { TaskStore.addFiles(LiveTask.appCtx, "seedr", dir, 0); } catch (Throwable ignore) { }
            if (listener != null) listener.onDone(dir, doneAll[0]);
            return true;
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] 异常 " + t);
            return false;
        }
    }

    private static String sanitizeName(String n) {
        if (n == null) return "file";
        String s = n.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
        return s.length() == 0 ? "file" : s;
    }

    /** 列出文件夹内全部文件（list_contents）。 */
    private static org.json.JSONArray listFiles(String token, String folderId) {
        try {
            JSONObject d = callApi(token, "list_contents",
                    "content_type=folder&content_id=" + enc(folderId));
            if (d == null) return null;
            return d.optJSONArray("files");
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] listFiles " + t);
            return null;
        }
    }

    /** 读 credPool 全部 seedr 账号（轮换用）。 */
    @SuppressWarnings("unchecked")
    private static java.util.List<String[]> listCreds(Object engine) {
        java.util.List<String[]> out = new java.util.ArrayList<String[]>();
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("credPool");
            f.setAccessible(true);
            Object pool = f.get(engine);
            if (!(pool instanceof List)) return out;
            for (Object o : (List<Object>) pool) {
                if (!(o instanceof Map)) continue;
                Map<String, String> m = (Map<String, String>) o;
                String email = m.get("email");
                String pwd = m.get("password");
                if (email != null && pwd != null && email.contains("@")) out.add(new String[]{email, pwd});
            }
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] 读 credPool 失败 " + t);
        }
        // 优先用试提交测速成功（有 bps）的那个号，避免下载又从 413 号开始轮
        try {
            String best = com.coretools.magnet.LineTrial.sSeedrBestEmail;
            if (best != null && best.length() > 0) {
                java.util.List<String[]> ordered = new java.util.ArrayList<String[]>();
                for (String[] c : out) if (best.equalsIgnoreCase(c[0])) ordered.add(c);
                for (String[] c : out) if (!best.equalsIgnoreCase(c[0])) ordered.add(c);
                out = ordered;
            }
        } catch (Throwable ignore) { }
        return out;
    }

    /** 从 SeedrEngine.credPool 里挑第一个带 email/password 的账号。 */
    @SuppressWarnings("unchecked")
    private static String[] pickCred(Object engine) {
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("credPool");
            f.setAccessible(true);
            Object pool = f.get(engine);
            if (!(pool instanceof List)) return null;
            List<Object> list = (List<Object>) pool;
            for (Object o : list) {
                if (!(o instanceof Map)) continue;
                Map<String, String> m = (Map<String, String>) o;
                String email = m.get("email");
                String pwd = m.get("password");
                if (email != null && pwd != null && email.contains("@")) {
                    return new String[]{email, pwd};
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] 读 credPool 失败 " + t);
        }
        return null;
    }

    private static java.net.Proxy proxyOf(Object engine) {
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("proxy");
            f.setAccessible(true);
            return (java.net.Proxy) f.get(engine);
        } catch (Throwable ignore) {
            return null;
        }
    }

    private static String login(String email, String pwd) {
        try {
            String body = "username=" + enc(email)
                    + "&password=" + enc(pwd)
                    + "&grant_type=password&client_id=seedr_chrome&type=login";
            JSONObject d = post(TOKEN_URL, body, null);
            if (d == null) return null;
            String t = d.optString("access_token", "");
            return t.length() > 0 ? t : null;
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] login " + t);
            return null;
        }
    }

    private static long addTorrent(String token, String magnet) {
        try {
            String body = "torrent_magnet=" + enc(magnet) + "&folder_id=0";
            JSONObject d = callApi(token, "add_torrent", body);
            if (d == null) return -1;
            if (!d.optBoolean("success", false)) {
                Log.w(TAG, "[seedr-v1] add_torrent 未成功 " + d);
            }
            return d.optLong("user_torrent_id", -1);
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] addTorrent " + t);
            return -1;
        }
    }

    /** 轮询根目录，找名字等于 infohash 或标题的文件夹。 */
    private static String waitForFolder(String token, String magnet, String hash) {
        long deadline = System.currentTimeMillis() + TRANSFER_TIMEOUT_MS;
        // seedr 云端文件夹名是磁力 dn（种子名），不是 40 位 infohash。
        // 以前只按 hash 匹配 → 永远等不到 → 10 分钟超时“没落盘”。
        String dn = "";
        try {
            int di = magnet == null ? -1 : magnet.indexOf("dn=");
            if (di >= 0) {
                dn = magnet.substring(di + 3);
                int amp = dn.indexOf('&');
                if (amp > 0) dn = dn.substring(0, amp);
                dn = java.net.URLDecoder.decode(dn, "UTF-8");
            }
        } catch (Throwable ignore) { }
        while (System.currentTimeMillis() < deadline) {
            if (com.coretools.magnet.LiveTask.cancelled()) {
                Log.i(TAG, "[seedr-v1] 用户取消，停止等待");
                return null;
            }
            try {
                JSONObject d = callApi(token, "list_contents",
                        "content_type=folder&content_id=0");
                if (d != null) {
                    JSONArray folders = d.optJSONArray("folders");
                    if (folders != null) {
                        for (int i = 0; i < folders.length(); i++) {
                            JSONObject f = folders.optJSONObject(i);
                            if (f == null) continue;
                            String nm = f.optString("name", "");
                            long sz = f.optLong("size", 0);
                            if (nm.length() == 0 || sz <= 0) continue;
                            boolean hit = nm.equalsIgnoreCase(hash) || nm.toLowerCase().contains(hash);
                            if (!hit && dn != null && dn.length() > 1) {
                                hit = nm.equalsIgnoreCase(dn) || nm.toLowerCase().contains(dn.toLowerCase());
                            }
                            if (hit) {
                                Log.i(TAG, "[seedr-v1] 云端文件夹命中 " + nm + " id=" + f.optLong("id", 0));
                                return String.valueOf(f.optLong("id", 0));
                            }
                        }
                    }
                }
            } catch (Throwable t) {
                Log.w(TAG, "[seedr-v1] poll " + t);
            }
            try {
                Thread.sleep(POLL_MS);
            } catch (InterruptedException e) {
                return null;
            }
        }
        return null;
    }

    private static String findLargestFile(String token, String folderId) {
        try {
            JSONObject d = callApi(token, "list_contents",
                    "content_type=folder&content_id=" + enc(folderId));
            if (d == null) return null;
            JSONArray files = d.optJSONArray("files");
            if (files == null || files.length() == 0) return null;
            long best = -1;
            String bestId = null;
            for (int i = 0; i < files.length(); i++) {
                JSONObject f = files.optJSONObject(i);
                if (f == null) continue;
                long sz = f.optLong("size", 0);
                String nm = f.optString("name", "");
                if (nm.toLowerCase().endsWith(".jpg") || nm.toLowerCase().endsWith(".png")) {
                    continue;   // 跳过封面图
                }
                if (nm.contains("padding_file")) {
                    continue;   // 跳过 BitComet 占位文件（262KB，会抢成最大文件）
                }
                if (sz > best) {
                    best = sz;
                    bestId = String.valueOf(f.optLong("id", 0));
                }
            }
            return bestId;
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] findLargestFile " + t);
            return null;
        }
    }

    private static JSONObject fetchFile(String token, String fileId) {
        try {
            return callApi(token, "fetch_file", "folder_file_id=" + enc(fileId));
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] fetchFile " + t);
            return null;
        }
    }

    private static JSONObject callApi(String token, String func, String body) {
        String url = API_URL + "?access_token=" + enc(token) + "&func=" + func;
        return post(url, body, null);
    }

    private static JSONObject post(String url, String body, Map<String, String> extra) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection();
            HttpAbort.register(c);
            c.setConnectTimeout(CONNECT_MS);
            c.setReadTimeout(READ_MS);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Content-Type",
                    "application/x-www-form-urlencoded; charset=UTF-8");
            c.setRequestProperty("Accept", "application/json, text/plain, */*");
            c.setRequestProperty("Referer", "https://www.seedr.cc/files");
            if (extra != null) {
                for (Map.Entry<String, String> e : extra.entrySet()) {
                    c.setRequestProperty(e.getKey(), e.getValue());
                }
            }
            OutputStream os = c.getOutputStream();
            os.write(body.getBytes("UTF-8"));
            os.close();
            int code = c.getResponseCode();
            InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            String text = readAll(in);
            if (code != 200) {
                Log.w(TAG, "[seedr-v1] HTTP " + code + " " + url
                        + " body=" + cut(text, 160));
                return null;
            }
            return new JSONObject(text);
        } catch (Throwable t) {
            Log.w(TAG, "[seedr-v1] post " + url + " -> " + t);
            return null;
        } finally {
            if (c != null) { HttpAbort.unregister(c); }
        }
    }

    private static String readAll(InputStream in) throws Exception {
        if (in == null) return "";
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        int total = 0;
        while ((n = in.read(buf)) > 0) {
            bos.write(buf, 0, n);
            total += n;
            if (total > 512 * 1024) break;
        }
        in.close();
        return new String(bos.toByteArray(), "UTF-8");
    }

    private static String hashOf(String magnet) {
        if (magnet == null) return "";
        int i = magnet.toLowerCase().indexOf("btih:");
        if (i < 0) return "";
        String h = magnet.substring(i + 5);
        int amp = h.indexOf('&');
        if (amp > 0) h = h.substring(0, amp);
        return h.toLowerCase();
    }

    private static String enc(String s) {
        try {
            return URLEncoder.encode(s == null ? "" : s, "UTF-8");
        } catch (Throwable t) {
            return "";
        }
    }

    private static String cut(String s, int n) {
        if (s == null) return "";
        return s.length() <= n ? s : s.substring(0, n);
    }
}
