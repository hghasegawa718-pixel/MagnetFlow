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
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * TorBox 官方 v1 API 实现。
 *
 * <p>原来 TorboxEngine 打的是同一批端点，但 createtorrent 用的是
 * {@code application/x-www-form-urlencoded}；官方要求 {@code multipart/form-data}，
 * 于是每次都在 {"success":false} 上失败，界面只看到"下载失败"。
 *
 * <p>四步已实测通过：
 * <ul>
 *   <li>POST /torrents/createtorrent (multipart: magnet) → torrent_id</li>
 *   <li>GET  /torrents/mylist?id=&bypass_cache=true → state=cached, files[]</li>
 *   <li>GET  /torrents/requestdl?token=&torrent_id=&file_id= → CDN 直链</li>
 *   <li>直链 HTTP 206 + video/mp4 + ftyp</li>
 * </ul>
 */
public final class TorboxV1 {

    private static final String TAG = "CoreTools";
    private static final String API = "https://api.torbox.app/v1/api/";
    private static final String UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            + "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36";

    private static final int CONNECT_MS = 15000;
    private static final int READ_MS = 40000;
    private static final long TRANSFER_TIMEOUT_MS = 10 * 60 * 1000L;
    private static final long POLL_MS = 5000L;

    private TorboxV1() {
    }

    public static boolean run(Object engine, String magnet, File target,
                              com.coretools.magnet.engine.DownloadListener listener) {
        try {
            List<String> tokens = allTokens(engine);
            if (tokens.isEmpty()) {
                Log.w(TAG, "[torbox-v1] 号池里没有 token");
                return false;
            }
            // 实测：池里 64 个 token 前面 32 个都是 BAD_TOKEN/COOLDOWN，要翻到 #32 才有可用号。
            // 把上次可用的提前、上次失败的排后，避免每次下载都空转 30 多次请求。
            loadTokCache();   // 进程重启后从 SharedPreferences 恢复 good/bad
            try {
                if (sGoodToken != null && tokens.remove(sGoodToken)) tokens.add(0, sGoodToken);
                java.util.List<String> ok = new java.util.ArrayList<String>();
                for (String tt : tokens) if (!sBadTokens.contains(tt)) ok.add(tt);
                for (String tt : tokens) if (sBadTokens.contains(tt)) ok.add(tt);
                tokens = ok;
            } catch (Throwable ignore) { }
            // 号池第一个常常是失效的旧号（BAD_TOKEN），要逐个试到能用的为止，
            // 否则永远卡在第一个死号上。
            String token = null;
            long torrentId = -1;
            for (int i = 0; i < tokens.size() && torrentId <= 0; i++) {
                String t = tokens.get(i);
                Log.i(TAG, "[torbox-v1] 尝试 token#" + i + " " + t.substring(0, 10) + "...");
                torrentId = createTorrent(t, magnet);
                if (torrentId > 0) {
                    token = t;
                    sGoodToken = t;
                    sBadTokens.remove(t);
                    saveTokCache();
                    Log.i(TAG, "[torbox-v1] token#" + i + " 可用");
                } else {
                    sBadTokens.add(t);
                    saveTokCache();
                }
            }
            if (torrentId <= 0) {
                Log.w(TAG, "[torbox-v1] 所有 token 都失败");
                return false;
            }
            Log.i(TAG, "[torbox-v1] torrent_id=" + torrentId);

            JSONObject info = waitCached(token, magnet, torrentId);
            if (info == null) {
                Log.w(TAG, "[torbox-v1] 等缓存超时");
                return false;
            }
            String name = info.optString("name", "");
            long size = info.optLong("size", 0);
            Log.i(TAG, "[torbox-v1] 就绪 name=" + name + " size=" + size);

            JSONArray files = info.optJSONArray("files");
            if (files == null || files.length() == 0) {
                Log.w(TAG, "[torbox-v1] 没有可下文件");
                return false;
            }
            // 选文件：Settings.selectedFiles()（1-based）；null=整包（按最大文件）。
            int[] picks = Settings.selectedFiles();
            java.util.List<JSONObject> chosen = new java.util.ArrayList<JSONObject>();
            if (picks == null) {
                String bid = biggestFileId(files);
                if (bid == null) {
                    Log.w(TAG, "[torbox-v1] 没有可下文件");
                    return false;
                }
                for (int i = 0; i < files.length(); i++) {
                    JSONObject f = files.optJSONObject(i);
                    if (f != null && bid.equals(String.valueOf(f.optLong("id", 0)))) {
                        chosen.add(f);
                        break;
                    }
                }
            } else {
                for (int p : picks) {
                    if (p >= 1 && p <= files.length()) {
                        JSONObject f = files.optJSONObject(p - 1);
                        if (f != null) chosen.add(f);
                    }
                }
                if (chosen.isEmpty()) {
                    Log.w(TAG, "[torbox-v1] 选中文件不在种子内 picks=" + Settings.selIdxStatic);
                    return false;
                }
            }

            // 显示名：单文件=文件名，多文件=种子名·N 个文件（完成列表能区分任务）
            String dispName = name;
            if (chosen.size() == 1) {
                String fn = chosen.get(0).optString("name", "");
                if (fn.length() > 0) {
                    int sl = fn.lastIndexOf('/');
                    dispName = sl >= 0 ? fn.substring(sl + 1) : fn;
                }
            } else {
                dispName = name + " · " + chosen.size() + " 个文件";
            }
            if (dispName.length() > 0 && target != null) {
                TaskStore.noteName(target.getName(), dispName);
            }
            LiveTask.setName(dispName);

            // 单文件：保持原行为（直链写 target 文件）
            if (chosen.size() == 1) {
                JSONObject f = chosen.get(0);
                String fid = String.valueOf(f.optLong("id", 0));
                long fsz = f.optLong("size", 0);
                String url = requestDl(token, torrentId, fid);
                if (url == null) {
                    Log.w(TAG, "[torbox-v1] requestdl 失败");
                    return false;
                }
                Log.i(TAG, "[torbox-v1] 直链就绪 len=" + url.length() + " 单文件 " + f.optString("name"));
                com.coretools.magnet.engine.SocketDownloader sd =
                        new com.coretools.magnet.engine.SocketDownloader(proxyOf(engine));
                return sd.download(url, target, fsz, 10, listener);
            }

            // 多文件：target 当目录，逐个 requestdl + 下载，进度/字节汇总
            File dir = target;
            if (dir.exists() && !dir.isDirectory()) dir.delete();
            if (!dir.exists() && !dir.mkdirs()) {
                Log.w(TAG, "[torbox-v1] 建目录失败 " + dir);
                return false;
            }
            long totalAll = 0;
            for (JSONObject f : chosen) totalAll += f.optLong("size", 0);
            final long totalAllF = totalAll;
            if (listener != null) listener.onStart(dir.getName(), dir, totalAllF);
            final long[] doneAll = {0L};
            for (int i = 0; i < chosen.size(); i++) {
                final JSONObject f = chosen.get(i);
                String fid = String.valueOf(f.optLong("id", 0));
                String fname = f.optString("name", "file_" + i);
                long fsz = f.optLong("size", 0);
                String url = requestDl(token, torrentId, fid);
                if (url == null) {
                    if (listener != null) listener.onError("[torbox-v1] requestdl 失败 " + fname);
                    return false;
                }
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
                    public void onDone(File t, long b) {
                        acc[0] = b;
                    }
                    public void onError(String e) {
                        if (listener != null) listener.onError("[torbox-v1] " + f.optString("name") + ": " + e);
                    }
                };
                Log.i(TAG, "[torbox-v1] 多文件 " + (i + 1) + "/" + chosen.size()
                        + " " + fname + " " + fsz);
                com.coretools.magnet.engine.SocketDownloader sd =
                        new com.coretools.magnet.engine.SocketDownloader(proxyOf(engine));
                if (!sd.download(url, sub, fsz, 10, subL)) {
                    if (listener != null) listener.onError("[torbox-v1] 文件下载失败 " + fname);
                    return false;
                }
                doneAll[0] = base + acc[0];
            }
            try { TaskStore.addFiles(LiveTask.appCtx, "torbox", dir, 0); } catch (Throwable ignore) { }
            if (listener != null) listener.onDone(dir, doneAll[0]);
            return true;
        } catch (Throwable t) {
            Log.w(TAG, "[torbox-v1] 异常 " + t);
            return false;
        }
    }

    private static String sanitizeName(String n) {
        if (n == null) return "file";
        String s = n.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
        return s.length() == 0 ? "file" : s;
    }

    @SuppressWarnings("unchecked")
    /** 上次可用的 token / 上次失败的 token（进程内）——省掉每次翻 30 多个死号。 */
    private static volatile String sGoodToken = null;
    private static final java.util.Set<String> sBadTokens =
            java.util.Collections.newSetFromMap(new java.util.concurrent.ConcurrentHashMap<String, Boolean>());

    private static android.content.SharedPreferences tokPrefs() {
        try {
            android.content.Context c = com.coretools.magnet.LiveTask.appCtx;
            if (c == null) return null;
            return c.getSharedPreferences("torbox_tokcache", 0);
        } catch (Throwable t) { return null; }
    }

    /** 进程重启后恢复：上次可用的 token + 上次失败的 token 列表。 */
    private static void loadTokCache() {
        try {
            android.content.SharedPreferences sp = tokPrefs();
            if (sp == null) return;
            if (sGoodToken == null) {
                String g = sp.getString("good", "");
                if (g != null && g.length() > 40) sGoodToken = g;
            }
            String bad = sp.getString("bad", "");
            if (bad != null && bad.length() > 0) {
                for (String b : bad.split("\n")) if (b != null && b.length() > 40) sBadTokens.add(b);
            }
        } catch (Throwable ignore) { }
    }

    private static void saveTokCache() {
        try {
            android.content.SharedPreferences sp = tokPrefs();
            if (sp == null) return;
            StringBuilder sb = new StringBuilder();
            for (String b : sBadTokens) {
                if (b == null || b.length() < 40) continue;
                if (sb.length() > 0) sb.append('\n');
                sb.append(b);
            }
            sp.edit().putString("good", sGoodToken == null ? "" : sGoodToken)
                    .putString("bad", sb.toString()).apply();
        } catch (Throwable ignore) { }
    }

    private static List<String> allTokens(Object engine) {
        java.util.List<String> out = new java.util.ArrayList<String>();
        // 29.30：试提交遇到 BAD_TOKEN 会 refresh 并写回 accounts/torbox_accounts.jsonl，
        // 但 engine.credPool 是任务开始时加载的旧快照 → 下载阶段仍拿旧 token 全 401。
        // 这里先读文件最新 token，再并 engine 的池子。
        try {
            android.content.Context c0 = com.coretools.magnet.LiveTask.appCtx;
            if (c0 != null) {
                java.io.File f0 = new java.io.File(new java.io.File(c0.getFilesDir(), "accounts"),
                        "torbox_accounts.jsonl");
                if (f0.exists()) {
                    java.io.BufferedReader br0 = new java.io.BufferedReader(
                            new java.io.InputStreamReader(new java.io.FileInputStream(f0), "UTF-8"));
                    String ln0;
                    while ((ln0 = br0.readLine()) != null) {
                        ln0 = ln0.trim();
                        if (!ln0.startsWith("{")) continue;
                        try {
                            String t0 = new org.json.JSONObject(ln0).optString("access_token", "");
                            if (t0.length() > 40 && !out.contains(t0)) out.add(t0);
                        } catch (Throwable ignore) { }
                    }
                    br0.close();
                }
            }
        } catch (Throwable ignore) { }
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("credPool");
            f.setAccessible(true);
            Object pool = f.get(engine);
            if (!(pool instanceof List)) return out;
            for (Object o : (List<Object>) pool) {
                if (!(o instanceof Map)) continue;
                String t = (String) ((Map<String, String>) o).get("access_token");
                if (t != null && t.length() > 40 && !out.contains(t)) out.add(t);
            }
        } catch (Throwable t) {
            Log.w(TAG, "[torbox-v1] 读 credPool " + t);
        }
        return out;
    }

    @SuppressWarnings("unchecked")
    private static String pickToken(Object engine) {
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("credPool");
            f.setAccessible(true);
            Object pool = f.get(engine);
            if (!(pool instanceof List)) return null;
            for (Object o : (List<Object>) pool) {
                if (!(o instanceof Map)) continue;
                String t = (String) ((Map<String, String>) o).get("access_token");
                if (t != null && t.length() > 40) return t;
            }
        } catch (Throwable t) {
            Log.w(TAG, "[torbox-v1] 读 credPool " + t);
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

    /** 关键差异：必须 multipart/form-data，否则服务端一律返回 success:false。 */
    private static long createTorrent(String token, String magnet) {
        HttpURLConnection c = null;
        try {
            String boundary = "----coretools" + UUID.randomUUID().toString().replace("-", "");
            StringBuilder sb = new StringBuilder();
            sb.append("--").append(boundary).append("\r\n")
                    .append("Content-Disposition: form-data; name=\"magnet\"\r\n\r\n")
                    .append(magnet).append("\r\n");
            sb.append("--").append(boundary).append("\r\n")
                    .append("Content-Disposition: form-data; name=\"seed\"\r\n\r\n1\r\n");
            sb.append("--").append(boundary).append("\r\n")
                    .append("Content-Disposition: form-data; name=\"allow_zip\"\r\n\r\nfalse\r\n");
            sb.append("--").append(boundary).append("--\r\n");

            c = (HttpURLConnection) new URL(API + "torrents/createtorrent").openConnection();
            c.setConnectTimeout(CONNECT_MS);
            c.setReadTimeout(READ_MS);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setRequestProperty("Authorization", "Bearer " + token);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Accept", "application/json");
            c.setRequestProperty("Content-Type", "multipart/form-data; boundary=" + boundary);
            OutputStream os = c.getOutputStream();
            os.write(sb.toString().getBytes("UTF-8"));
            os.close();

            int code = c.getResponseCode();
            String text = readAll(code >= 400 ? c.getErrorStream() : c.getInputStream());
            Log.i(TAG, "[torbox-v1] createtorrent " + code + " " + cut(text, 180));
            if (code != 200) return -1;
            JSONObject d = new JSONObject(text);
            if (!d.optBoolean("success", false)) return -1;
            JSONObject data = d.optJSONObject("data");
            return data == null ? -1 : data.optLong("torrent_id", -1);
        } catch (Throwable t) {
            Log.w(TAG, "[torbox-v1] createTorrent " + t);
            return -1;
        } finally {
            if (c != null) { HttpAbort.unregister(c); }
        }
    }

    private static JSONObject waitCached(String token, String magnet, long torrentId) {
        long deadline = System.currentTimeMillis() + TRANSFER_TIMEOUT_MS;
        int notFound = 0;
        int stalled = 0;
        int checking = 0;
        long curId = torrentId;
        while (System.currentTimeMillis() < deadline) {
            if (LiveTask.cancelled()) {
                Log.i(TAG, "[torbox-v1] 用户取消，停止等待");
                return null;
            }
            try {
                String u = API + "torrents/mylist?id=" + curId + "&bypass_cache=true";
                String text = get(u, token);
                if (text != null) {
                    JSONObject d = new JSONObject(text);
                    JSONObject data = d.optJSONObject("data");
                    boolean nf = "ITEM_NOT_FOUND".equals(d.optString("error", ""));
                    if (data != null && !nf) {
                        notFound = 0;
                        String state = data.optString("download_state", "");
                        String progress = data.optString("download_progress", "");
                        long sz = data.optLong("size", 0);
                        Log.i(TAG, "[torbox-v1] poll state=" + state
                                + " progress=" + progress + " size=" + sz);
                        // 转存期间把云端状态透给任务卡：用户看到“准备中”会以为卡死，
                        // 实际是 torbox 云端在转存冷种（metaDL/checking/downloading）。
                        try {
                            LiveTask.s_stage("torbox 云端转存中 · " + state);
                        } catch (Throwable ignore) { }
                        // picked 后长期 stalled(no seeds) 时原逻辑会等满 10 分钟，用户看到“卡死”。
                        // 连续 12 次（约 60s）无做种就明确失败，让 RetryPlan/失败卡继续处理。
                        if ("checking".equalsIgnoreCase(state)) {
                            checking++;
                            if (checking >= 24) {
                                Log.w(TAG, "[torbox-v1] checking 120s 未就绪，放弃等待");
                                RetryPlan.noteFailure("torbox checking 120s 未就绪");
                                return null;
                            }
                        } else {
                            checking = 0;
                        }
                        if ("stalled".equalsIgnoreCase(state)
                                || "stalled (no seeds)".equalsIgnoreCase(state)) {
                            stalled++;
                            if (stalled >= 12) {
                                Log.w(TAG, "[torbox-v1] stalled/no seeds 60s，放弃等待");
                                RetryPlan.noteFailure("torbox stalled/no seeds");
                                return null;
                            }
                        } else {
                            stalled = 0;
                        }
                        if ("cached".equalsIgnoreCase(state)
                                || "completed".equalsIgnoreCase(state)
                                || "uploading".equalsIgnoreCase(state)
                                || (data.optDouble("download_progress", 0) >= 1.0 && sz > 0)) {
                            return data;
                        }
                    } else if (nf) {
                        notFound++;
                        if (notFound >= 12) {
                            // 60s 还查不到：torbox 对同 hash 重复提交有时不建 mylist 条目，
                            // 重新 createtorrent 拿新 id 再等（免费号配额内）。
                            Log.w(TAG, "[torbox-v1] mylist 连续 404，重新提交任务");
                            notFound = 0;
                            long nid = createTorrent(token, magnet);
                            if (nid <= 0) return null;
                            curId = nid;
                            Log.i(TAG, "[torbox-v1] 重提交 torrent_id=" + nid);
                        }
                    }
                }
            } catch (Throwable t) {
                Log.w(TAG, "[torbox-v1] poll " + t);
            }
            try {
                Thread.sleep(POLL_MS);
            } catch (InterruptedException e) {
                return null;
            }
        }
        return null;
    }

    private static String biggestFileId(JSONArray files) {
        if (files == null || files.length() == 0) return null;
        long best = -1;
        String bestId = null;
        for (int i = 0; i < files.length(); i++) {
            JSONObject f = files.optJSONObject(i);
            if (f == null) continue;
            String nm = f.optString("name", "").toLowerCase();
            if (nm.endsWith(".jpg") || nm.endsWith(".png") || nm.endsWith(".nfo")) continue;
            long sz = f.optLong("size", 0);
            if (sz > best) {
                best = sz;
                bestId = String.valueOf(f.optLong("id", 0));
            }
        }
        return bestId;
    }

    private static String requestDl(String token, long torrentId, String fileId) {
        try {
            String u = API + "torrents/requestdl?token=" + enc(token)
                    + "&torrent_id=" + torrentId + "&file_id=" + enc(fileId);
            String text = get(u, token);
            if (text == null) return null;
            JSONObject d = new JSONObject(text);
            if (!d.optBoolean("success", false)) {
                Log.w(TAG, "[torbox-v1] requestdl 未成功 " + cut(text, 160));
                return null;
            }
            String data = d.optString("data", "");
            return data.length() > 10 ? data : null;
        } catch (Throwable t) {
            Log.w(TAG, "[torbox-v1] requestDl " + t);
            return null;
        }
    }

    private static String get(String url, String token) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection();
            HttpAbort.register(c);
            c.setConnectTimeout(CONNECT_MS);
            c.setReadTimeout(READ_MS);
            c.setRequestProperty("Authorization", "Bearer " + token);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Accept", "application/json");
            int code = c.getResponseCode();
            String text = readAll(code >= 400 ? c.getErrorStream() : c.getInputStream());
            if (code != 200) {
                Log.w(TAG, "[torbox-v1] GET " + code + " " + cut(url, 80)
                        + " body=" + cut(text, 140));
                return null;
            }
            return text;
        } catch (Throwable t) {
            Log.w(TAG, "[torbox-v1] GET " + t);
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
