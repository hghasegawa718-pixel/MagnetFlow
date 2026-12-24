package com.coretools.magnet;

import android.content.Context;
import android.util.Log;
import org.json.JSONObject;
import org.json.JSONArray;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.Charset;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Pattern;

/**
 * 线路「试提交」：用 add_torrent 代替直链测速。
 *
 * <p>为什么需要这个：云盘线路在 probe 阶段不给直链，bps 恒为 0，
 * 于是选路只能靠「账号有效」猜，完全违反用户的三条规则：
 * <ol>
 *   <li>死种排除 —— 不知道这个种子在这条线路能不能下</li>
 *   <li>容量排除 —— .torrent 拿不到大小就跳过了</li>
 *   <li>违规排除 —— 不提交就看不到违规响应</li>
 * </ol>
 *
 * <p>提交一次 add_torrent（只提交不下载）就能同时拿到：
 * <ul>
 *   <li>成功 → 非死种（规则①通过）</li>
 *   <li>失败 + 响应含 copyright/DMCA/违规 → 违规排除（规则③）</li>
 *   <li>失败 + 响应含 space/quota/full → 容量排除（规则②兜底）</li>
 *   <li>提交耗时 ms → 速度代理（规则④：越快越优）</li>
 * </ul>
 *
 * <p>注意：提交成功后必须立刻删掉任务，否则云端会真开始下载，白占配额。
 */
final class LineTrial {
    private static final String TAG = "LineTrial";
    private static final Charset UTF8 = Charset.forName("UTF-8");

    /** 违规关键词（大小写不敏感）。 */
    private static final String[] VIOLATION = {
        "copyright", "dmca", "infring", "violation", "banned",
        "违规", "侵权", "禁止", "not allowed", "forbidden",
        "content_blocked", "illegal_content"
    };
    /** 容量关键词。 */
    private static final String[] FULL = {
        "space", "quota", "full", "no space", "exceed",
        "空间不足", "容量不足", "quota_exceeded"
    };

    static final class Result {
        boolean ok;          // 提交成功 = 非死种
        String reason;       // 失败原因
        long ms;             // 提交耗时（速度代理）
        String kind;         // "dead" / "violation" / "full" / "error"
        long bps;            // 直链实测吞吐（0=没测到）
    }

    /** 只隔离测速数据。子线程继承创建时的表，超时后的写入也留在旧表。 */
    private static final RouteRound.ScopedMap<Long> rates = new RouteRound.ScopedMap<>();
    private static final RouteRound.Running runningSpeeds = new RouteRound.Running();
    private static final RouteRound.ScopedMap<Long> measuredAt = new RouteRound.ScopedMap<>();
    static final java.util.Map<String, Long> sLastBps = rates;
    static final java.util.Set<String> sSpeedRunning = runningSpeeds;
    static final java.util.Map<String, Long> sLastBpsAt = measuredAt;

    static void beginSpeeds() {
        rates.begin(); measuredAt.begin(); runningSpeeds.begin();
    }
    static void endSpeeds() {
        rates.end(); measuredAt.end(); runningSpeeds.end();
    }

    public static boolean speedRunning() { return !sSpeedRunning.isEmpty(); }

    public static long lastSpeed(String line) {
        Long v = sLastBps.get(line);
        return v == null ? 0L : v.longValue();
    }

    /** 只返回 sinceMs 之后写入的当前实测 bps（避免上一轮磁力的旧速度污染本轮选路）。 */
    public static long lastSpeedSince(String line, long sinceMs) {
        Long t = sLastBpsAt.get(line);
        if (t == null || t.longValue() < sinceMs) return 0L;
        return lastSpeed(line);
    }

    /** 试提交成功（有 bps 的那个）seedr 账号邮箱：下载阶段优先复用它，避免又轮到一个 413 号 */
    public static volatile String sSeedrBestEmail = "";
    /** pikpak 试提交等云端任务到 COMPLETE 的那个账号邮箱：下载阶段优先复用，避免换个号又提交成 RUNNING */
    public static volatile String sPikpakBestEmail = "";
    static final java.util.Map<String, String> sTok = new java.util.concurrent.ConcurrentHashMap<String, String>();
    static final java.util.Map<String, Long> sTid = new java.util.concurrent.ConcurrentHashMap<String, Long>();

    /** 试提交成功后再做真测速：seedr/torbox 等离线完成→直链→Range 2MB→bps。 */
    static long measureAfterTrial(Context ctx, String line, String magnet, long maxMs) {
        try {
            String tok = sTok.get(line);
            Long tid = sTid.get(line);
            if (tok == null || tid == null) return 0;
            if ("seedr".equals(line)) return measureSeedr(ctx, tok, magnet, tid.longValue(), maxMs);
            if ("torbox".equals(line)) return measureTorbox(ctx, tok, tid.longValue(), maxMs);
        } catch (Throwable t) { Log.w(TAG, "measureAfterTrial " + t); }
        return 0;
    }

    /** seedr：等转存→找最大文件→fetch_file 直链→Range 2MB→删任务。 */
    private static long measureSeedr(Context ctx, String tok, String magnet, long userTorrentId, long maxMs) {
        long bps = 0;
        long deadline = System.currentTimeMillis() + maxMs;
        try {
            Class<?> c = Class.forName("com.coretools.magnet.SeedrV1");
            java.lang.reflect.Method mApi = c.getDeclaredMethod("callApi",
                    String.class, String.class, String.class);
            mApi.setAccessible(true);
            String dn = dnOf(magnet);
            String folderId = null;
            while (System.currentTimeMillis() < deadline && folderId == null) {
                Thread.sleep(3000);
                JSONObject d = (JSONObject) mApi.invoke(null, tok, "list_contents",
                        "content_type=folder&content_id=0");
                JSONArray folders = d == null ? null : d.optJSONArray("folders");
                if (folders == null) continue;
                for (int i = 0; i < folders.length(); i++) {
                    JSONObject f = folders.optJSONObject(i);
                    if (f == null) continue;
                    String nm = f.optString("name", "");
                    if (nm.length() == 0) continue;
                    boolean match = dn != null && dn.length() > 1
                            && (nm.toLowerCase().equals(dn.toLowerCase())
                            || nm.toLowerCase().contains(dn.toLowerCase())
                            || dn.toLowerCase().contains(nm.toLowerCase()));
                    if (match) { folderId = String.valueOf(f.optLong("id", 0)); break; }
                }
            }
            String fileId = null;
            if (folderId != null) {
                java.lang.reflect.Method mf = c.getDeclaredMethod("findLargestFile",
                        String.class, String.class);
                mf.setAccessible(true);
                fileId = (String) mf.invoke(null, tok, folderId);
            }
            if (fileId != null) {
                java.lang.reflect.Method mfetch = c.getDeclaredMethod("fetchFile",
                        String.class, String.class);
                mfetch.setAccessible(true);
                JSONObject info = (JSONObject) mfetch.invoke(null, tok, fileId);
                String url = info == null ? "" : info.optString("url", "");
                if (url.length() > 0) bps = rangeSpeed(url);
            }
        } catch (Throwable t) { Log.w(TAG, "measureSeedr " + t); }
        try {
            postForm("https://www.seedr.cc/oauth_test/resource.php?access_token="
                    + enc(tok) + "&func=delete_torrent",
                    "torrent_id=" + userTorrentId, null);
        } catch (Throwable ignore) { }
        if (bps > 0) {
            try { RouteStats.record(ctx, "seedr", bps, 1000L, true); } catch (Throwable ignore) { }
            sLastBps.put("seedr", bps); sLastBpsAt.put("seedr", System.currentTimeMillis());
        }
        return bps;
    }

    /** torbox：等 cached/完成→requestdl 直链→Range 2MB→删任务。 */
    private static long measureTorbox(Context ctx, String token, long tid, long maxMs) {
        long bps = 0;
        long deadline = System.currentTimeMillis() + maxMs;
        String fileId = null;
        try {
            while (System.currentTimeMillis() < deadline && fileId == null) {
                Thread.sleep(3000);
                Map<String, String> h = new HashMap<String, String>();
                h.put("Authorization", "Bearer " + token);
                String text = getJson("https://api.torbox.app/v1/api/torrents/mylist?id=" + tid
                        + "&bypass_cache=true", h);
                if (text == null) continue;
                JSONObject d = new JSONObject(text).optJSONObject("data");
                if (d == null) continue;
                String st = d.optString("download_state", "");
                double pg = d.optDouble("download_progress", 0);
                boolean ready = "cached".equalsIgnoreCase(st) || "completed".equalsIgnoreCase(st)
                        || "uploading".equalsIgnoreCase(st) || pg >= 1.0;
                if (!ready) continue;
                JSONArray files = d.optJSONArray("files");
                if (files == null) continue;
                long best = -1;
                for (int i = 0; i < files.length(); i++) {
                    JSONObject f = files.optJSONObject(i);
                    if (f == null) continue;
                    String nm = f.optString("name", "").toLowerCase();
                    if (nm.endsWith(".jpg") || nm.endsWith(".png") || nm.endsWith(".nfo")) continue;
                    long sz = f.optLong("size", 0);
                    if (sz > best) { best = sz; fileId = String.valueOf(f.optLong("id", 0)); }
                }
            }
            if (fileId != null) {
                String u = "https://api.torbox.app/v1/api/torrents/requestdl?token="
                        + java.net.URLEncoder.encode(token, "UTF-8") + "&torrent_id=" + tid
                        + "&file_id=" + java.net.URLEncoder.encode(fileId, "UTF-8");
                Map<String, String> h = new HashMap<String, String>();
                h.put("Authorization", "Bearer " + token);
                String text = getJson(u, h);
                if (text != null) {
                    JSONObject o = new JSONObject(text);
                    if (o.optBoolean("success", false)) {
                        String url = o.optString("data", "");
                        if (url.length() > 10) bps = rangeSpeed(url);
                    }
                }
            }
        } catch (Throwable t) { Log.w(TAG, "measureTorbox " + t); }
        try {
            postRaw("https://api.torbox.app/v1/api/torrents/controltorrent",
                    ("{\"torrent_id\":" + tid + ",\"operation\":\"delete\"}").getBytes(UTF8),
                    "application/json", "Bearer " + token, null);
        } catch (Throwable ignore) { }
        if (bps > 0) { try { RouteStats.record(ctx, "torbox", bps, 1000L, true); } catch (Throwable ignore) { } }
        return bps;
    }

    private LineTrial() { }

    /** 对一条线路做试提交。返回 null 表示该线路没有实现试提交。 */
    static Result probe(Context ctx, String line, String magnet) {
        if (ctx == null || line == null || magnet == null) return null;
        // 试提交=真的创建任务，会消耗账号每日次数（pikpak task_daily_create_limit 就是这么来的）。
        // 同一个种子 6 小时内只试一次，避免反复选路把整池号的每日额度打光。
        String ck = null;
        try { ck = line + "|" + PikpakPick.hexOf(magnet); } catch (Throwable ignore) { }
        if (ck != null) {
            Object[] c = TRIAL_CACHE.get(ck);
            if (c != null && System.currentTimeMillis() - ((Long) c[1]) < 6 * 3600_000L) {
                return (Result) c[0];
            }
        }
        Result rr = probe0(ctx, line, magnet);
        if (ck != null && rr != null) {
            TRIAL_CACHE.put(ck, new Object[]{rr, System.currentTimeMillis()});
        }
        return rr;
    }

    private static final java.util.Map<String, Object[]> TRIAL_CACHE =
            new java.util.concurrent.ConcurrentHashMap<String, Object[]>();

    // 账号限流冷却：某号某线路被限流后，今天不再拿它去做试提交（否则把每日次数打光）。
    private static final java.util.Map<String, Long> COOL =
            new java.util.concurrent.ConcurrentHashMap<String, Long>();
    private static boolean coolLoaded;

    private static synchronized void loadCool(Context ctx) {
        if (coolLoaded) return;
        coolLoaded = true;
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "trial_cool.json");
            if (!f.exists()) return;
            java.io.FileInputStream in = new java.io.FileInputStream(f);
            byte[] b = new byte[(int) Math.min(f.length(), 512 * 1024)];
            int n = in.read(b); in.close();
            JSONObject j = new JSONObject(new String(b, 0, Math.max(0, n), "UTF-8"));
            java.util.Iterator<String> it = j.keys();
            long now = System.currentTimeMillis();
            while (it.hasNext()) {
                String k = it.next(); long e = j.optLong(k, 0);
                if (e > now) COOL.put(k, e);
            }
        } catch (Throwable ignore) { }
    }
    private static String tk(String line, String tok) {
        return line + "|" + Integer.toHexString((tok == null ? "" : tok).hashCode());
    }
    /** 供体检/展示用：该号在该线路是否处于限流冷却。 */
    public static boolean cooled(Context ctx, String line, String tok) { return isCool(ctx, line, tok); }

    /** 该账号是否在体检黑名单里（denylist_<line>.jsonl 第一列 key）。试提交不该拿黑名单号当探测号。 */
    private static boolean denied(Context ctx, String line, String key) {
        if (key == null || key.length() == 0) return false;
        try {
            java.io.File f = new java.io.File(new java.io.File(ctx.getFilesDir(), "accounts"),
                    "denylist_" + line + ".jsonl");
            if (!f.exists()) return false;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String ln;
            while ((ln = br.readLine()) != null) {
                int t = ln.indexOf('\t');
                String k = t >= 0 ? ln.substring(0, t) : ln;
                if (k.equals(key)) { br.close(); return true; }
            }
            br.close();
        } catch (Throwable ignore) { }
        return false;
    }

    private static boolean isCool(Context ctx, String line, String tok) {
        loadCool(ctx);
        Long e = COOL.get(tk(line, tok));
        return e != null && e > System.currentTimeMillis();
    }
    private static void markCool(Context ctx, String line, String tok) {
        try {
            loadCool(ctx);
            long e = System.currentTimeMillis() + 12 * 3600_000L;   // 冷却 12 小时
            COOL.put(tk(line, tok), e);
            JSONObject j = new JSONObject();
            for (java.util.Map.Entry<String, Long> en : COOL.entrySet()) j.put(en.getKey(), en.getValue());
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    new java.io.File(ctx.getFilesDir(), "trial_cool.json"));
            fo.write(j.toString().getBytes("UTF-8")); fo.close();
        } catch (Throwable ignore) { }
    }

    private static Result probe0(Context ctx, String line, String magnet) {
        try {
            if ("seedr".equals(line))    return seedr(ctx, magnet);
            if ("torbox".equals(line))   return torbox(ctx, magnet);
            if ("pikpak".equals(line))   return pikpak(ctx, magnet);
            if ("terabox".equals(line))  return terabox(ctx, magnet);
            if ("xunlei".equals(line))   return xunlei(ctx, magnet);
            if ("cilizhai".equals(line)) return cilizhai(ctx, magnet);
        } catch (Throwable t) {
            Log.w(TAG, line + " trial " + t);
            Result r = new Result(); r.kind = "error"; r.reason = String.valueOf(t); return r;
        }
        return null;
    }

    // ---------- seedr ----------
    private static Result seedr(Context ctx, String magnet) throws Exception {
        // 账号轮换：之前只用第一个号，某个号 queue_full/空间满 → 直接判 seedr 无号可用，
        // 但 poolstatus 还显示 4/4。改为逐个号试，queue_full 换下一个。
        java.util.List<String[]> accs = new java.util.ArrayList<String[]>();
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "accounts/seedr_accounts.jsonl");
            if (f.exists()) {
                java.io.BufferedReader br = new java.io.BufferedReader(
                        new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                String ln;
                while ((ln = br.readLine()) != null) {
                    ln = ln.trim();
                    if (ln.length() < 2) continue;
                    try {
                        JSONObject o = new JSONObject(ln);
                        String em = o.optString("email", o.optString("username", ""));
                        String pw = o.optString("password", o.optString("pass", ""));
                        String tk = o.optString("token", o.optString("access_token", ""));
                        if (em.length() > 0 || tk.length() > 10) accs.add(new String[]{em, pw, tk});
                    } catch (Throwable ignore) { }
                }
                br.close();
            }
        } catch (Throwable ignore) { }
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            java.util.Map<?, ?> pool = (java.util.Map<?, ?>) cl.getMethod("loadPool", Context.class)
                    .invoke(null, ctx);
            java.util.List<?> sr = pool == null ? null : (java.util.List<?>) pool.get("seedr");
            if (sr != null) for (Object o : sr) {
                if (!(o instanceof java.util.Map)) continue;
                java.util.Map<?, ?> mm = (java.util.Map<?, ?>) o;
                String em = String.valueOf(mm.get("username") == null ? mm.get("email") : mm.get("username"));
                String pw = String.valueOf(mm.get("password"));
                String tk = mm.get("token") == null ? "" : String.valueOf(mm.get("token"));
                accs.add(new String[]{em, pw, tk});
            }
        } catch (Throwable ignore) { }
        if (accs.isEmpty()) return null;
        Result last = null;
        boolean purged = false;
        for (int ai = 0; ai < accs.size() && ai < 6; ai++) {
            String[] acc = accs.get(ai);
            String tok = acc[2];
            if (tok == null || tok.length() < 10) {
                try {
                    Class<?> c = Class.forName("com.coretools.magnet.SeedrV1");
                    java.lang.reflect.Method m = c.getDeclaredMethod("login", String.class, String.class);
                    m.setAccessible(true);
                    tok = (String) m.invoke(null, acc[0], acc[1]);
                } catch (Throwable t) { Log.w(TAG, "seedr login " + t); }
            }
            if (tok == null || tok.length() < 10) continue;
            Result r = new Result(); long t0 = System.currentTimeMillis();
            String body = "torrent_magnet=" + enc(magnet) + "&folder_id=0";
            String resp = postForm("https://www.seedr.cc/oauth_test/resource.php?access_token="
                    + enc(tok) + "&func=add_torrent", body, null);
            r.ms = System.currentTimeMillis() - t0;
            android.util.Log.i("LineTrial", "seedr[" + ai + "] resp="
                    + (resp == null ? "null" : resp.substring(0, Math.min(300, resp.length()))));
            if (resp == null) { r.kind = "error"; r.reason = "no resp"; last = r; continue; }
            JSONObject j = new JSONObject(resp);
            long id = j.optLong("user_torrent_id", -1);
            JSONObject wt = j.optJSONObject("wt");
            if (id <= 0 && wt != null) id = wt.optLong("id", -1);
            String rp = j.optString("reason_phrase", "");
            boolean noSpace = rp.toLowerCase().contains("wishlist")
                    || rp.toLowerCase().contains("not_enough_space")
                    || rp.toLowerCase().contains("no_space");
            r.ok = id > 0 && !noSpace && (j.optBoolean("success", false) || wt != null);
            if (r.ok) {
                sTok.put("seedr", tok);
                sTid.put("seedr", id);
                sSeedrBestEmail = acc[0] == null ? "" : acc[0];
                try { speedProbeSeedr(ctx, tok, magnet, id); } catch (Throwable ignore) { }
                return r;
            }
            if (noSpace) {
                // queue_full_added_to_wishlist 已经把任务塞进 wishlist（wt.id）——不删会越积越多，
                // 队列永久满（实测 4 个号各挂 1 个 running 任务，sweep 只清终态清不掉）。
                try {
                    JSONObject wt0 = j.optJSONObject("wt");
                    long wid = wt0 == null ? 0 : wt0.optLong("id", 0);
                    if (wid > 0) postForm("https://www.seedr.cc/oauth_test/resource.php?access_token="
                            + enc(tok) + "&func=delete_torrent", "torrent_id=" + wid, null);
                } catch (Throwable ignore) { }
                boolean spaceFull = rp.toLowerCase().contains("not_enough_space")
                        || rp.toLowerCase().contains("no_space");
                // 号里旧任务占着空间（不是这个种子太大）：先清 seedr 云端旧任务/文件，再重试一次
                if (!purged) {
                    purged = true;
                    try { com.coretools.magnet.SeedrPurge.purgeAll(ctx); } catch (Throwable ignore) { }
                    try {
                        String resp3 = postForm("https://www.seedr.cc/oauth_test/resource.php?access_token="
                                + enc(tok) + "&func=add_torrent", body, null);
                        if (resp3 != null) {
                            JSONObject j3 = new JSONObject(resp3);
                            long id3 = j3.optLong("user_torrent_id", -1);
                            JSONObject wt3 = j3.optJSONObject("wt");
                            if (id3 <= 0 && wt3 != null) id3 = wt3.optLong("id", -1);
                            String rp3 = String.valueOf(j3.optString("reason_phrase", "")).toLowerCase();
                            boolean ns3 = rp3.contains("wishlist") || rp3.contains("not_enough_space") || rp3.contains("no_space");
                            if (id3 > 0 && !ns3 && (j3.optBoolean("success", false) || wt3 != null)) {
                                r.ok = true;
                                sTok.put("seedr", tok);
                                sTid.put("seedr", id3);
                                sSeedrBestEmail = acc[0] == null ? "" : acc[0];
                                try { speedProbeSeedr(ctx, tok, magnet, id3); } catch (Throwable ignore) { }
                                return r;
                            }
                        }
                    } catch (Throwable ignore) { }
                }
                // wishlist/queue_full 也让容量类目承接，别再归 temp 后显示成“无号可用”
                r.kind = "full";
                r.reason = (spaceFull ? "账号空间不足(" : "账号队列/空间满(") + rp + ")，非死种";
                if (tok != null) markCool(ctx, "seedr", tok);
            } else classify(r, resp);
            last = r;
        }
        return last;
    }

    /** seedr 试提交成功后异步测速：等转存→找最大文件→fetch_file 直链→Range 2MB→bps→删 torrent。 */
    private static void speedProbeSeedr(final Context ctx, final String tok,
            final String magnet, final long userTorrentId) {
        new Thread(new Runnable() {
            public void run() {
                try {
                    Class<?> c = Class.forName("com.coretools.magnet.SeedrV1");
                    java.lang.reflect.Method mh = c.getDeclaredMethod("hashOf", String.class);
                    mh.setAccessible(true);
                    String hash = (String) mh.invoke(null, magnet);
                    // 自己轮询 90 秒（SeedrV1.waitForFolder 是 10 分钟，会把 2GB 账号占死 → 413）
                    java.lang.reflect.Method mApi = c.getDeclaredMethod("callApi",
                            String.class, String.class, String.class);
                    mApi.setAccessible(true);
                    String folderId = null;
                    long deadline = System.currentTimeMillis() + 90000L;
                    while (System.currentTimeMillis() < deadline && folderId == null) {
                        Thread.sleep(5000);
                        JSONObject d = (JSONObject) mApi.invoke(null, tok, "list_contents",
                                "content_type=folder&content_id=0");
                        if (d == null) continue;
                        JSONArray folders = d.optJSONArray("folders");
                        if (folders == null) continue;
                        for (int i = 0; i < folders.length(); i++) {
                            JSONObject f = folders.optJSONObject(i);
                            if (f == null) continue;
                            String nm = f.optString("name", "");
                            if (nm.length() == 0) continue;
                            boolean match = nm.equalsIgnoreCase(hash) || nm.toLowerCase().contains(hash);
                            if (!match) {
                                // seedr 的 folder 名是种子标题（不是 infohash）→ 用 magnet 的 dn 来匹配
                                String dn = dnOf(magnet);
                                if (dn != null && dn.length() > 1) {
                                    String nl = nm.toLowerCase(), tl = dn.toLowerCase();
                                    match = nl.equals(tl) || nl.contains(tl) || tl.contains(nl);
                                }
                            }
                            if (match) {
                                folderId = String.valueOf(f.optLong("id", 0));
                                break;
                            }
                        }
                    }
                    String fileId = null;
                    if (folderId != null) {
                        java.lang.reflect.Method mf = c.getDeclaredMethod("findLargestFile",
                                String.class, String.class);
                        mf.setAccessible(true);
                        fileId = (String) mf.invoke(null, tok, folderId);
                    }
                    String url = "";
                    if (fileId != null) {
                        java.lang.reflect.Method mfetch = c.getDeclaredMethod("fetchFile",
                                String.class, String.class);
                        mfetch.setAccessible(true);
                        JSONObject info = (JSONObject) mfetch.invoke(null, tok, fileId);
                        if (info != null) url = info.optString("url", "");
                    }
                    long bps = url.length() > 0 ? rangeSpeed(url) : 0L;
                    if (bps > 0) {
                        RouteStats.record(ctx, "seedr", bps, 1000L, true);
                        android.util.Log.i("LineTrial", "seedr speed bps=" + bps);
                    } else {
                        android.util.Log.i("LineTrial", "seedr speed probe no link/no data");
                    }
                } catch (Throwable t) {
                    android.util.Log.w("LineTrial", "speedProbeSeedr " + t);
                } finally {
                    try { postForm("https://www.seedr.cc/oauth_test/resource.php?access_token="
                            + enc(tok) + "&func=delete_torrent",
                            "torrent_id=" + userTorrentId, null); } catch (Throwable ignore) { }
                }
            }
        }, "sd-speed").start();
    }

    // ---------- torbox ----------
    /** 多号轮换：免费层每号每日加种配额极低（一次后 429 COOLDOWN），
     *  429/冷却(temp) 换下一个号；BAD_TOKEN 先 refresh 再重试，还不行换号。 */
    private static Result torbox(Context ctx, String magnet) throws Exception {
        java.util.List<java.util.Map<String, String>> accs = readAccounts(ctx, "torbox_accounts.jsonl");
        if (accs.isEmpty()) return null;
        Result last = null;
        for (java.util.Map<String, String> a : accs) {
            String at = a.get("access_token");
            if (at == null || at.length() < 10) continue;
            if (denied(ctx, "torbox", a.get("email"))) continue;   // 黑名单号不当探测号
            if (isCool(ctx, "torbox", at)) continue;   // 限流冷却中的号不碰
            Result r = tryTorbox(ctx, magnet, at);
            if (r != null && "auth".equals(r.kind)) {
                // token 过期/失效：先用 refresh_token 续期再试一次
                try {
                    if (TorboxHttpReg.refresh(a)) {
                        String nat = a.get("access_token");
                        if (ctx != null && nat != null && nat.length() > 20) {
                            TokenStore.save(ctx, "torbox", a.get("email"), nat, a.get("refresh_token"));
                        }
                        Log.i("LineTrial", "torbox auth -> refresh 重试 " + mask(a.get("email")));
                        r = tryTorbox(ctx, magnet, nat);
                    }
                } catch (Throwable t) { Log.w("LineTrial", "torbox refresh " + t); }
            }
            if (r == null) continue;
            last = r;
            // torbox 服务端："No settings row for this auth_id" —— 这个号在 torbox 数据里
            // 没有 settings 行（账号注册不完整/被清了），是废号：拉黑+删掉，让体检补号。
            if ("badacct".equals(r.kind)) {
                try { com.coretools.magnet.PoolMaint.dropBadAccount(ctx, "torbox", String.valueOf(a.get("email"))); }
                catch (Throwable ignore) { }
                continue;
            }
            if ("temp".equals(r.kind)) { markCool(ctx, "torbox", at); continue; }   // 换下一个号，别整条线判“无号可用”
            if (r.ok || "dead".equals(r.kind) || "violation".equals(r.kind)
                    || "full".equals(r.kind)) return r;
            Log.i("LineTrial", "torbox " + r.kind + "(" + r.reason + ") -> 换下一个号");
        }
        return last;
    }

    private static String mask(String email) {
        if (email == null || email.length() < 6) return "?";
        return email.substring(0, 3) + "…" + email.substring(email.indexOf('@'));
    }

    /** 读账号文件整行（email/password/access_token/refresh_token 全字段）。 */
    private static java.util.List<java.util.Map<String, String>> readAccounts(Context ctx, String file) {
        java.util.List<java.util.Map<String, String>> out = new java.util.ArrayList<java.util.Map<String, String>>();
        try {
            java.io.File f = new java.io.File(new java.io.File(ctx.getFilesDir(), "accounts"), file);
            if (!f.exists()) return out;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String ln;
            while ((ln = br.readLine()) != null) {
                ln = ln.trim();
                if (ln.length() < 2 || ln.charAt(0) != '{') continue;
                try {
                    org.json.JSONObject o = new org.json.JSONObject(ln);
                    java.util.Map<String, String> m = new java.util.HashMap<String, String>();
                    java.util.Iterator<String> it = o.keys();
                    while (it.hasNext()) {
                        String k = it.next();
                        m.put(k, String.valueOf(o.opt(k)));
                    }
                    out.add(m);
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable ignore) { }
        return out;
    }

    private static Result tryTorbox(Context ctx, String magnet, String at) throws Exception {
        Result r = new Result(); long t0 = System.currentTimeMillis();
        String boundary = "----dsh" + System.nanoTime();
        StringBuilder sb = new StringBuilder();
        sb.append("--").append(boundary).append("\r\n");
        sb.append("Content-Disposition: form-data; name=\"magnet\"\r\n\r\n");
        sb.append(magnet).append("\r\n");
        sb.append("--").append(boundary).append("--\r\n");
        byte[] body = sb.toString().getBytes(UTF8);
        String resp = postRaw("https://api.torbox.app/v1/api/torrents/createtorrent", body,
                "multipart/form-data; boundary=" + boundary, "Bearer " + at, null);
        r.ms = System.currentTimeMillis() - t0;
        android.util.Log.i("LineTrial", "torbox resp=" + (resp == null ? "null" : resp.substring(0, Math.min(200, resp.length()))));
        if (resp == null) { r.kind = "error"; r.reason = "no resp"; return r; }
        JSONObject j = new JSONObject(resp);
        r.ok = j.optBoolean("success", false) && j.optJSONObject("data") != null;
        if (r.ok) {
            long tid = j.optJSONObject("data").optLong("torrent_id", j.optJSONObject("data").optLong("id", -1));
            if (tid > 0) {
                sTok.put("torbox", at);
                sTid.put("torbox", tid);
                try { speedProbeTorbox(ctx, at, tid); } catch (Throwable ignore) { }
            }
        } else {
            // 服务端说这个 auth_id 没有 settings 行 = 该号废了（不是限流）。
            // 之前 classify 把整段截成 60 字，调用方看不到 "No settings row"。
            if (resp.contains("No settings row for this auth_id")) {
                r.kind = "badacct";
                r.reason = "torbox 账号无 settings 行（废号）";
                return r;
            }
            classify(r, resp);
        }
        return r;
    }

    /** torbox 试提交成功后异步测速：等 cached/已完成 → requestdl 直链 → Range 2MB → bps → 删任务。 */
    private static void speedProbeTorbox(final Context ctx, final String token, final long tid) {
        new Thread(new Runnable() {
            public void run() {
                try {
                    String fileId = null;
                    long deadline = System.currentTimeMillis() + 60000L;
                    while (System.currentTimeMillis() < deadline && fileId == null) {
                        Thread.sleep(5000);
                        Map<String, String> h = new HashMap<String, String>();
                        h.put("Authorization", "Bearer " + token);
                        String text = getJson("https://api.torbox.app/v1/api/torrents/mylist?id=" + tid
                                + "&bypass_cache=true", h);
                        if (text == null) continue;
                        JSONObject d = new JSONObject(text).optJSONObject("data");
                        if (d == null) continue;
                        String st = d.optString("download_state", "");
                        double pg = d.optDouble("download_progress", 0);
                        boolean stalled = st.toLowerCase().contains("stalled")
                                || st.toLowerCase().contains("no seeds")
                                || st.toLowerCase().contains("no_seed");
                        // no seeds/stalled 的任务不能贡献测速 bps；否则缓存/旧直链会让它在选路里
                        // 显示“最快”，但真正重新 createtorrent 时又卡住。
                        if (stalled) {
                            android.util.Log.w("LineTrial", "torbox speed skip state=" + st + " (no seeds)");
                            sLastBps.remove("torbox"); sLastBpsAt.remove("torbox");
                            continue;
                        }
                        boolean ready = "cached".equalsIgnoreCase(st) || "completed".equalsIgnoreCase(st)
                                || "uploading".equalsIgnoreCase(st) || pg >= 1.0;
                        if (!ready) continue;
                        JSONArray files = d.optJSONArray("files");
                        if (files == null) continue;
                        long best = -1;
                        for (int i = 0; i < files.length(); i++) {
                            JSONObject f = files.optJSONObject(i);
                            if (f == null) continue;
                            String nm = f.optString("name", "").toLowerCase();
                            if (nm.endsWith(".jpg") || nm.endsWith(".png") || nm.endsWith(".nfo")) continue;
                            long sz = f.optLong("size", 0);
                            if (sz > best) { best = sz; fileId = String.valueOf(f.optLong("id", 0)); }
                        }
                    }
                    if (fileId != null) {
                        String u = "https://api.torbox.app/v1/api/torrents/requestdl?token="
                                + java.net.URLEncoder.encode(token, "UTF-8") + "&torrent_id=" + tid
                                + "&file_id=" + java.net.URLEncoder.encode(fileId, "UTF-8");
                        Map<String, String> h = new HashMap<String, String>();
                        h.put("Authorization", "Bearer " + token);
                        String text = getJson(u, h);
                        String url = "";
                        if (text != null) {
                            JSONObject o = new JSONObject(text);
                            if (o.optBoolean("success", false)) url = o.optString("data", "");
                        }
                        long bps = url.length() > 10 ? rangeSpeed(url) : 0L;
                        if (bps > 0) {
                            RouteStats.record(ctx, "torbox", bps, 1000L, true);
                            sLastBps.put("torbox", bps); sLastBpsAt.put("torbox", System.currentTimeMillis());   // 选路 note 的「直链实测 x MB/s」靠 lastSpeed 读这张表
                            android.util.Log.i("LineTrial", "torbox speed bps=" + bps);
                        } else {
                            android.util.Log.i("LineTrial", "torbox speed probe no link/no data");
                        }
                    } else {
                        android.util.Log.i("LineTrial", "torbox speed probe: not ready in 60s");
                    }
                    try { postRaw("https://api.torbox.app/v1/api/torrents/controltorrent",
                            ("{\"torrent_id\":" + tid + ",\"operation\":\"delete\"}").getBytes(UTF8),
                            "application/json", "Bearer " + token, null); } catch (Throwable ignore) { }
                } catch (Throwable t) { android.util.Log.w("LineTrial", "speedProbeTorbox " + t); }
            }
        }, "tb-speed").start();
    }

    // ---------- pikpak ----------
    /** 解 JWT 的 aud（判断 Web/PC profile）。 */
    private static String audOf(String jwt) {
        try {
            String[] ps = jwt.split("\\.");
            if (ps.length < 2) return null;
            String p = ps[1];
            while (p.length() % 4 != 0) p += "=";
            byte[] raw = android.util.Base64.decode(p, android.util.Base64.URL_SAFE);
            return new JSONObject(new String(raw, "UTF-8")).optString("aud", null);
        } catch (Throwable t) { return null; }
    }

    private static Result pikpak(Context ctx, String magnet) throws Exception {
        java.util.List<java.util.Map<String, String>> accs = readAccounts(ctx, "pikpak_accounts.jsonl");
        if (accs.isEmpty()) return null;
        // 逐个号试：第 1 个号日限额用完/冷却时直接判整条线“无号可用”是误报
        //（池里还有 3 个可用号）。现在限流/失效的号冷却掉，换下一个继续试。
        // 29.19：去掉“最多 4 个号”的上限——号池 15 个/usable 8，前 4 个正好全被限额/失效时
        // 会误报“无号可用”（截图 17:14 就是这样）。全部试完才落“无号可用”结论。
        Result last = null;
        int tried = 0;
        for (java.util.Map<String, String> a : accs) {
            String t = a.get("access_token");
            if (t == null || t.length() < 10) continue;
            if (denied(ctx, "pikpak", a.get("email"))) continue;
            if (isCool(ctx, "pikpak", t)) continue;
            tried++;
            Result r = pikpakOne(ctx, t, magnet);
            if (r == null) continue;
            if (r.ok) {
                sPikpakBestEmail = a.get("email") == null ? "" : a.get("email");
                return r;
            }
            last = r;
            if ("temp".equals(r.kind) && r.reason != null && r.reason.contains("未完成")) {
                return r;   // 种子级：云端没缓存，换号也一样，别每个号各等 30 秒
            }
            if ("temp".equals(r.kind) || "auth".equals(r.kind)
                    || ("full".equals(r.kind) && r.reason != null && r.reason.contains("space"))) {
                if ("auth".equals(r.kind)) {
                    // access_token 失效 ≠ 号死：先 refresh 换新 token 重试一次。
                    // rt 一次性，refresh 成功必须立即写回池（PoolMaint.saveTokens），
                    // 否则选路每次都“账号失效”，而体检下一轮才换新，用户看到的就是无号可用。
                    try {
                        JSONObject rf = PoolMaint.pkRefresh(a);
                        if (rf != null && rf.optString("access_token", "").length() > 20) {
                            PoolMaint.saveTokens(ctx, "pikpak", String.valueOf(a.get("email")), rf,
                                    a.get("password"));
                            Result r2 = pikpakOne(ctx, rf.optString("access_token"), magnet);
                            if (r2 != null && r2.ok) {
                                sPikpakBestEmail = a.get("email") == null ? "" : a.get("email");
                                return r2;
                            }
                        }
                    } catch (Throwable ignore) { }
                }
                // 每日离线额度用完 → 记 quotaOut：体检会把它当不可用（界面与选路一致）
                if (r.reason != null && r.reason.contains("task_daily_create_limit")) {
                    try { PikpakPick.markQuotaOut(ctx, String.valueOf(a.get("email"))); } catch (Throwable ignore) { }
                }
                markCool(ctx, "pikpak", t);
                Log.i(TAG, "pikpak 探测号 " + mask(String.valueOf(a.get("email")))
                        + " " + r.kind + "(" + r.reason + ") → 换下一个号");
                continue;
            }
            return r;   // dead/violation 是种子级结论，不用换号
        }
        if (last == null) {
            Result r = new Result(); r.kind = "temp"; r.reason = "探测号全部冷却/失效";
            return r;
        }
        return last;
    }

    private static Result pikpakOne(Context ctx, String tok, String magnet) throws Exception {
        Result r = new Result(); long t0 = System.currentTimeMillis();
        JSONObject b = new JSONObject();
        b.put("kind", "drive#file");
        b.put("upload_type", "UPLOAD_TYPE_URL");
        JSONObject u = new JSONObject();
        u.put("url", magnet);
        // 官方安卓客户端选文件时在 url.files 里传种子内文件索引（String 数组）；
        // 不传=空数组=整包，服务端按整包占容量（6GB 免费号放不下 11.2GB）。
        try {
            int[] pkPick = com.coretools.magnet.Settings.selectedFiles();
            if (pkPick != null && pkPick.length > 0) {
                org.json.JSONArray pfa = new org.json.JSONArray();
                for (int pi = 0; pi < pkPick.length; pi++) pfa.put(String.valueOf(pkPick[pi] - 1));
                u.put("files", pfa);
                android.util.Log.i("PikpakPick", "url.files=" + pfa.toString());
            }
        } catch (Throwable ignore) { }
        b.put("url", u);
        b.put("folder_type", "DOWNLOAD");
        b.put("parent_id", "");
        String aud = audOf(tok);
        boolean pc = aud != null && aud.contains("YvtoWO6GNHiuCl7x");
        String cid = pc ? "YvtoWO6GNHiuCl7x" : "YUMx5nI8ZU8Ap8pm";
        String dev = pc ? PkSign.deviceId() : PkSign.deviceId();
        Map<String, String> hdr = new HashMap<String, String>();
        hdr.put("Authorization", "Bearer " + tok);
        String cap;
        if (pc) {
            cap = PoolMaint.pkCaptchaPc("POST:/drive/v1/files", dev, PkSign.userIdOf(tok));
            hdr.put("X-Client-Id", cid);
            hdr.put("X-Client-Version", "2.16.1.5956");
            hdr.put("X-Protocol-Version", "301");
            hdr.put("User-Agent", PoolMaint.PC_UA);
        } else {
            String uid = PkSign.userIdOf(tok);
            cap = PkSign.tokenFor("POST:/drive/v1/files", tok, uid);
            if (uid != null && uid.length() > 0) hdr.put("X-User-Id", uid);
        }
        if (cap != null) hdr.put("X-Captcha-Token", cap);
        if (dev != null && dev.length() > 0) hdr.put("X-Device-Id", dev);
        String resp = postJson("https://api-drive.mypikpak.com/drive/v1/files?client_id=" + cid,
                b.toString(), null, hdr);
        r.ms = System.currentTimeMillis() - t0;
        android.util.Log.i("LineTrial", "pikpak aud=" + aud + " pc=" + pc + " cap="
                + (cap == null ? -1 : cap.length()) + " resp="
                + (resp == null ? "null" : resp.substring(0, Math.min(140, resp.length()))));
        if (resp == null) { r.kind = "error"; r.reason = "no resp"; return r; }
        JSONObject j = new JSONObject(resp);
        r.ok = j.optString("id", "").length() > 0 || j.optJSONObject("task") != null;
        if (!r.ok) classify(r, resp);
        if (r.ok) {
            // ★ 受理成功 ≠ 能下载。必须等云端任务真到 PHASE_TYPE_COMPLETE 才算试提交通过；
            // 实测 e7f547 这类：受理很快回 OK，但离线任务永远 RUNNING/ERROR → 下不了，不能再报 OK。
            try {
                JSONObject tj = j.optJSONObject("task");
                String taskId = tj == null ? "" : tj.optString("id", "");
                if (taskId.length() == 0) taskId = j.optString("id", "");
                boolean complete = false;
                String taskErrMsg = "";
                boolean taskErrored = false;
                // 用户要求：pikpak 试提交等 COMPLETE 固定 30s（不放宽，冷种转存等不到就换线）。
                long ddl = System.currentTimeMillis() + 30000L;
                while (System.currentTimeMillis() < ddl && !complete && !taskErrored) {
                    Thread.sleep(3000);
                    String capT = pc ? PoolMaint.pkCaptchaPc("GET:/drive/v1/tasks", dev, PkSign.userIdOf(tok))
                            : PkSign.tokenFor("GET:/drive/v1/tasks", tok, PkSign.userIdOf(tok));
                    Map<String, String> th = new HashMap<String, String>(hdr);
                    if (capT != null) th.put("X-Captcha-Token", capT);
                    String lb = getJson("https://api-drive.mypikpak.com/drive/v1/tasks?type=offline&limit=100"
                            + "&with=reference_resource&client_id=" + cid, th);
                    if (lb == null) continue;
                    JSONArray ts = new JSONObject(lb).optJSONArray("tasks");
                    if (ts == null) continue;
                    for (int i = 0; i < ts.length(); i++) {
                        JSONObject t = ts.optJSONObject(i);
                        if (t == null || !taskId.equals(t.optString("id", ""))) continue;
                        String ph = t.optString("phase", "");
                        if ("PHASE_TYPE_COMPLETE".equals(ph)) complete = true;
                        else if ("PHASE_TYPE_ERROR".equals(ph)) {
                            // 29.63：离线任务 ERROR 就别等满 30s。实测 6GB 免费号空间不足时
                            // message="Storage space is not enough"，之前被误写成「30s 未完成」。
                            taskErrored = true;
                            taskErrMsg = t.optString("message", "");
                        }
                    }
                }
                if (!complete) {
                    if (taskErrored) {
                        android.util.Log.i("LineTrial", "pikpak 试提交 ERROR msg=" + taskErrMsg);
                        if (taskErrMsg.toLowerCase().contains("space") || taskErrMsg.contains("空间")) {
                            r.ok = false; r.kind = "full"; r.reason = "pikpak 空间不足（免费号 6GB 已满，先清云端或换号）";
                        } else {
                            r.ok = false; r.kind = "temp"; r.reason = "pikpak 离线失败："
                                    + (taskErrMsg.length() > 0 ? taskErrMsg : "未知");
                        }
                    } else {
                        android.util.Log.i("LineTrial", "pikpak 试提交: 任务 30s 未完成 → 不算 OK task=" + taskId);
                        r.ok = false; r.kind = "temp"; r.reason = "离线任务 30s 未完成（云端没缓存/在解析）";
                    }
                }
            } catch (Throwable tt) { android.util.Log.w("LineTrial", "pikpak complete-wait " + tt); }
        }
        if (r.ok) {
            try {
                JSONObject t = j.optJSONObject("task");
                String tid = t == null ? "" : t.optString("id", "");
                if (tid.length() > 0) {
                    // 正确回收配额：DELETE /drive/v1/tasks?task_ids=..&delete_files=true
                    // (files:batchDelete 要的是 FILE id；传 task.id 不生效 → 6GB 一直占着)
                    String du = "https://api-drive.mypikpak.com/drive/v1/tasks?task_ids="
                            + java.net.URLEncoder.encode(tid, "UTF-8")
                            + "&delete_files=true&client_id=" + cid;
                    Map<String, String> dh = new HashMap<String, String>(hdr);
                    String dcap;
                    if (pc) {
                        dcap = PoolMaint.pkCaptchaPc("DELETE:/drive/v1/tasks", dev, PkSign.userIdOf(tok));
                    } else {
                        dcap = PkSign.tokenFor("DELETE:/drive/v1/tasks", tok, PkSign.userIdOf(tok));
                    }
                    if (dcap != null) dh.put("X-Captcha-Token", dcap);
                    // 不再立刻删：先异步等任务完成→取直链→Range 2MB 测真实 bps（规则④）
                    // → RouteStats 写 histBps → 再 delete_files=true 释放配额。
                    speedProbePikpak(ctx, tok, dev, cid, pc, hdr, tid, PkSign.userIdOf(tok));
                }
            } catch (Throwable ignore) { }
        }
        return r;
    }

    /** TeraBox 试提交：反射复用 TeraboxEngine 的 add_task（/rest/2.0/services/cloud_dl）。 */
    /** terabox 池：files/accounts/terabox_accounts.jsonl 的 STATE 旧号在前（报告：只有
     *  有历史落盘记录的号才真的落盘，assets 里的新注册号 status=5/result=0 不落盘），
     *  再拼 CredentialLoader 的。 */
    private static java.util.List<Object> teraboxPool(Context ctx) {
        java.util.List<Object> out = new java.util.ArrayList<Object>();
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "accounts/terabox_accounts.jsonl");
            if (f.exists()) {
                java.io.BufferedReader br = new java.io.BufferedReader(
                        new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                String ln;
                while ((ln = br.readLine()) != null) {
                    ln = ln.trim();
                    if (ln.length() < 2) continue;
                    try {
                        org.json.JSONObject o = new org.json.JSONObject(ln);
                        java.util.Map<String, String> m = new java.util.HashMap<String, String>();
                        java.util.Iterator<String> it = o.keys();
                        while (it.hasNext()) { String k = it.next(); m.put(k, String.valueOf(o.opt(k))); }
                        out.add(m);
                    } catch (Throwable ignore) { }
                }
                br.close();
            }
        } catch (Throwable ignore) { }
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            java.util.Map<?, ?> pool = (java.util.Map<?, ?>) cl.getMethod("loadPool", Context.class).invoke(null, ctx);
            java.util.List<?> p = pool == null ? null : (java.util.List<?>) pool.get("terabox");
            if (p != null) out.addAll(p);
        } catch (Throwable ignore) { }
        return out;
    }

    private static Result terabox(Context ctx, String magnet) throws Exception {
        java.util.List<?> tbPool = teraboxPool(ctx);
        android.util.Log.i("LineTrial", "terabox trial pool=" + (tbPool == null ? -1 : tbPool.size()));
        if (tbPool == null || tbPool.isEmpty()) return null;
        Class<?> c = Class.forName("com.coretools.magnet.line.TeraboxEngine");
        Result last = null;
        int n = Math.min(tbPool.size(), 4);   // 最多试 4 个号（冷却的跳过）
        for (int ci = 0; ci < n; ci++) {
            // 之前这里用 String.valueOf(整个账号 map) 当冷却 key，和 markCool 时也不一致 →
            // 4 个号全被判冷却、试提交直接 return null（从没测过速）。不再 skip，逐个试。
            Result r = new Result(); long t0 = System.currentTimeMillis();
            try {
                Object engine = c.getConstructor().newInstance();
                c.getMethod("setCredentialPool", java.util.List.class).invoke(engine, tbPool);
                java.lang.reflect.Method apply = c.getDeclaredMethod("applyCred", int.class);
                apply.setAccessible(true);
                Object applied = apply.invoke(engine, ci);
                if (!Boolean.TRUE.equals(applied)) continue;
                // 试提交 = add_task 拿到 task_id 就 OK（之前报告：磁力离线免费号要等 status=5 落盘
                // 几分钟，选路里不能等；真正下载再等落盘）。query_magnetinfo 先确认能解析。
                java.lang.reflect.Method common = c.getDeclaredMethod("common");
                common.setAccessible(true);
                java.util.Map<String, String> q = (java.util.Map<String, String>) common.invoke(engine);
                java.lang.reflect.Method postForm = c.getDeclaredMethod("postForm", String.class,
                        java.util.Map.class, java.util.Map.class);
                postForm.setAccessible(true);
                java.util.Map<String, String> form = new java.util.LinkedHashMap<String, String>();
                form.put("method", "add_task");
                form.put("type", "4");
                form.put("task_from", "1");
                form.put("source_url", magnet);
                form.put("selected_idx", "1");
                form.put("save_path", "/Remote Upload");
                form.put("timeout", "86400000");
                Object resp = postForm.invoke(engine, "/rest/2.0/services/cloud_dl", q, form);
                r.ms = System.currentTimeMillis() - t0;
                java.lang.reflect.Field fb = resp.getClass().getDeclaredField("body");
                fb.setAccessible(true);
                String body = String.valueOf(fb.get(resp));
                JSONObject j = new JSONObject(body);
                r.ok = j.optLong("task_id", 0) > 0 || j.optInt("errno", j.optInt("error_code", -1)) == 0;
                if (!r.ok) classify(r, body);
            } catch (Throwable t) {
                r.kind = "error"; r.reason = String.valueOf(t);
            }
            if (r.ok) {
                speedProbeTerabox(ctx, magnet);
                return r;
            }
            last = r;
            // 不再 markCool（key 不稳定，上一版把 4 个号全冷却了）
        }
        return last;
    }

    /** terabox 试提交成功后异步测速：复用 TeraboxEngine.resolve() 拿 dlink → Range 2MB → bps。 */
    private static void speedProbeTerabox(final Context ctx, final String magnet) {
        new Thread(new Runnable() {
            public void run() {
                sSpeedRunning.add("terabox");
                SubmitLog.log("terabox speed probe start");
                try {
                    java.util.List<?> tbPool = teraboxPool(ctx);
                    if (tbPool == null || tbPool.isEmpty()) { SubmitLog.log("terabox speed probe: pool empty"); return; }
                    Class<?> c = Class.forName("com.coretools.magnet.line.TeraboxEngine");
                    Object engine = c.getConstructor().newInstance();
                    c.getMethod("setCredentialPool", java.util.List.class).invoke(engine, tbPool);
                    java.lang.reflect.Method apply = c.getDeclaredMethod("applyCred", int.class);
                    apply.setAccessible(true);
                    java.lang.reflect.Method mres = c.getDeclaredMethod("resolve", String.class);
                    mres.setAccessible(true);
                    java.util.List<?> files = null;
                    // 先测已有文件的下载层 bps（报告：terabox 下载层可用）——不等磁力离线
                    try {
                        apply.invoke(engine, 0);
                        java.lang.reflect.Method mwalk0 = c.getDeclaredMethod("walk", String.class, int.class);
                        mwalk0.setAccessible(true);
                        java.util.List<?> all0 = (java.util.List<?>) mwalk0.invoke(engine, "/", 0);
                        int tried0 = 0;
                        if (all0 != null) {
                            for (Object o : all0) {
                                if (tried0 >= 12) break;
                                tried0++;
                                java.lang.reflect.Field fp0 = o.getClass().getDeclaredField("path");
                                fp0.setAccessible(true);
                                String p0 = String.valueOf(fp0.get(o));
                                java.lang.reflect.Method gd0 = c.getDeclaredMethod("getDlink", String.class);
                                gd0.setAccessible(true);
                                String dl0 = (String) gd0.invoke(engine, p0);
                                if (dl0 != null && dl0.length() > 10) {
                                    String nd0 = "";
                                    try {
                                        java.lang.reflect.Field fn0 = c.getDeclaredField("ndus");
                                        fn0.setAccessible(true);
                                        nd0 = String.valueOf(fn0.get(engine));
                                    } catch (Throwable ignore) { }
                                    long bps0 = rangeSpeedTbx(dl0, nd0);
                                    if (bps0 > 0) {
                                        // 这是账号里别的旧文件的速度，不是本种子的实测 → 不记 sLastBps/RouteStats（否则选路把它当本种子速度）
                                        SubmitLog.log("terabox speed bps(已有文件)=" + bps0 + "（他文件，不计本种子）");
                                        break;
                                    }
                                }
                            }
                        }
                    } catch (Throwable t0) { SubmitLog.log("terabox speed quick ex " + t0); }
                    // C324：status=5 异步中要等几分钟，300s 前不下结论（90s 太短，会误判）
                    // 但 8 个号各等 300s 会把选路拖 40 分钟：第 1 个号（旧号）等 300s，其余 30s。
                    try {
                        Class.forName("com.coretools.magnet.line.TeraboxEngine")
                                .getField("SHORT_TIMEOUT_MS").setLong(null, 300000L);
                    } catch (Throwable ignore) { }
                    // 账号轮换：第一个号的今日离线配额用完（status=1 一直不走到 5），逐个号试
                    for (int ci = 0; ci < tbPool.size(); ci++) {
                        try {
                            try {
                                Class.forName("com.coretools.magnet.line.TeraboxEngine")
                                        .getField("SHORT_TIMEOUT_MS").setLong(null, ci == 0 ? 300000L : 30000L);
                            } catch (Throwable ignore) { }
                            apply.invoke(engine, ci);
                            files = (java.util.List<?>) mres.invoke(engine, magnet);
                            SubmitLog.log("terabox resolve acct=" + ci + " n=" + (files == null ? -1 : files.size()));
                            if (files != null && !files.isEmpty()) break;
                        } catch (Throwable e) {
                            SubmitLog.log("terabox resolve acct ex " + ci + " " + e);
                        }
                    }
                    try {
                        Class.forName("com.coretools.magnet.line.TeraboxEngine")
                                .getField("SHORT_TIMEOUT_MS").setLong(null, 0L);
                    } catch (Throwable ignore) { }
                    // 报告：terabox 下载层可用（旧号云盘里有历史落盘文件）；磁力离线拿不到文件时，
                    // 用旧号云盘里的已有文件测一次 dlink+Range 的 bps，选路才有速度证据。
                    boolean anyFile = files != null && !files.isEmpty();
                    if (!anyFile) {
                        try {
                            apply.invoke(engine, 0);
                            java.lang.reflect.Method mwalk = c.getDeclaredMethod("walk", String.class, int.class);
                            mwalk.setAccessible(true);
                            java.util.List<?> all = (java.util.List<?>) mwalk.invoke(engine, "/", 0);
                            int tried = 0;
                            if (all != null) {
                                for (Object o : all) {
                                    if (tried >= 12) break;
                                    tried++;
                                    java.lang.reflect.Field fp = o.getClass().getDeclaredField("path");
                                    fp.setAccessible(true);
                                    String p = String.valueOf(fp.get(o));
                                    java.lang.reflect.Method gd = c.getDeclaredMethod("getDlink", String.class);
                                    gd.setAccessible(true);
                                    String dl = (String) gd.invoke(engine, p);
                                    if (dl != null && dl.length() > 10) {
                                        String nd2 = "";
                                        try {
                                            java.lang.reflect.Field fn2 = c.getDeclaredField("ndus");
                                            fn2.setAccessible(true);
                                            nd2 = String.valueOf(fn2.get(engine));
                                        } catch (Throwable ignore) { }
                                        long bps2 = rangeSpeedTbx(dl, nd2);
                                        if (bps2 > 0) {
                                            SubmitLog.log("terabox speed bps(已有文件)=" + bps2 + "（他文件，不计本种子）");
                                            break;
                                        }
                                    }
                                }
                            }
                        } catch (Throwable t2) {
                            SubmitLog.log("terabox speed 已有文件 ex " + t2);
                        }
                    }
                    SubmitLog.log("terabox resolve n=" + (files == null ? -1 : files.size()));
                    if (files != null && !files.isEmpty()) {
                        // 取最大的那个文件（files.get(0) 可能是 140 字节的 .srt，rangeSpeed 的
                        // 256KB 门槛会直接判 0 → “no link/no data”）。按 size 选最大。
                        Object f = files.get(0);
                        long bestSz = -1;
                        for (Object fo : files) {
                            try {
                                java.lang.reflect.Field fs0 = fo.getClass().getDeclaredField("size");
                                fs0.setAccessible(true);
                                long sz = fs0.getLong(fo);
                                if (sz > bestSz) { bestSz = sz; f = fo; }
                            } catch (Throwable ignore) { }
                        }
                        java.lang.reflect.Field fd = f.getClass().getDeclaredField("dlink");
                        fd.setAccessible(true);
                        String dlink = (String) fd.get(f);
                        String nd3 = "";
                        try {
                            java.lang.reflect.Field fn3 = c.getDeclaredField("ndus");
                            fn3.setAccessible(true);
                            nd3 = String.valueOf(fn3.get(engine));
                        } catch (Throwable ignore) { }
                        long bps = dlink != null && dlink.length() > 10 ? rangeSpeedTbx(dlink, nd3) : 0L;
                        if (bps > 0) {
                            sLastBps.put("terabox", bps); sLastBpsAt.put("terabox", System.currentTimeMillis());
                            RouteStats.record(ctx, "terabox", bps, 1000L, true);
                            android.util.Log.i("LineTrial", "terabox speed bps=" + bps);
                        } else {
                            android.util.Log.i("LineTrial", "terabox speed probe no link/no data");
                            SubmitLog.log("terabox speed probe no link (dlink=" + (dlink == null ? -1 : dlink.length()) + ")");
                        }
                    } else {
                        android.util.Log.i("LineTrial", "terabox speed probe: resolve empty");
                    }
                } catch (Throwable t) {
                    android.util.Log.w("LineTrial", "speedProbeTerabox " + t);
                    SubmitLog.log("terabox speed probe ex " + t);
                } finally {
                    sSpeedRunning.remove("terabox");
                }
            }
        }, "tbx-speed").start();
    }

    // ---------- cilizhai ----------
    /**
     * 磁力宅种子级试提交：调 cloud/up_magnet_520 预检（不真正入库，不占容量）。
     * 返回 filename/filesize 或 fast_transfer → 非死种；否则按关键词 classify。
     */
    private static Result cilizhai(Context ctx, String magnet) throws Exception {
        String h = com.coretools.magnet.PikpakPick.hexOf(magnet);
        if (h == null || h.length() != 40) return null;
        java.util.List<String> toks = allTokens(ctx, "cilizhai_accounts.jsonl", "token");
        if (toks.isEmpty()) return null;
        Result last = null;
        boolean anyCooled = false;
        // ★ 以前这里 `i < 1` 只用池里第 1 个 token 试提交：那个号早就过期（E_INVALID_TOKEN）时，
        //   磁力宅就永远被“试提交失败”淘汰，而体检用别的号又报 token 有效。
        //   现在逐个号试，冷却中的号跳过、失败的换下一个。
        for (int i = 0; i < toks.size(); i++) {
            if (isCool(ctx, "cilizhai", toks.get(i))) {
                anyCooled = true;
                continue;
            }
            Result r = new Result(); long t0 = System.currentTimeMillis();
            long seedSz = 0;
            try {
                org.json.JSONObject pre = com.coretools.magnet.CilizhaiV1.callPublic(toks.get(i),
                        "cloud/up_magnet_520", new String[]{"btih", h, "source", ""});
                r.ms = System.currentTimeMillis() - t0;
                if (pre == null) { r.kind = "error"; r.reason = "no resp"; }
                else if (String.valueOf(pre.optString("code", "")).contains("E_OFFLINE_STATUS_PROMPT")) {
                    // 报告 §92/§218：冷门种子秒传库有文件但没激活，转存/播放要等回源几十小时
                    r.ok = false; r.kind = "inactive"; r.reason = "冷门未激活(E_OFFLINE_STATUS_PROMPT)";
                }
                else if (pre.optString("filename", "").length() > 0 || pre.optLong("filesize", 0) > 0) {
                    r.ok = true;
                    seedSz = pre.optLong("filesize", 0);
                    // 再验一步：play_video 才暴露 E_OFFLINE_STATUS_PROMPT（冷门未激活，等回源几十小时）
                    try {
                        JSONObject add = com.coretools.magnet.CilizhaiV1.callPublic(toks.get(i),
                                "cloud/add_magnet_5329", new String[]{"btih", h, "path", "/"});
                        long f = add == null ? 0 : add.optLong("fid", 0);
                        if (f > 0) {
                            JSONObject pv = com.coretools.magnet.CilizhaiV1.callPublic(toks.get(i),
                                    "cloud/play_video", new String[]{"fid", String.valueOf(f)});
                            String pc = pv == null ? "" : String.valueOf(pv.optString("code", ""));
                            if (pc.contains("E_OFFLINE_STATUS_PROMPT")) {
                                r.ok = false; r.kind = "inactive";
                                r.reason = "冷门未激活(play_video E_OFFLINE_STATUS_PROMPT)";
                            }
                            // 试提交只为探活，验完就删云端目录；否则每次选路都留一份
                            // （实测残留“三人娘(1..3)”，名字与种子 dn 不同，按名字清理匹配不到）
                            try {
                                java.lang.reflect.Method mp = com.coretools.magnet.CilizhaiV1.class
                                        .getDeclaredMethod("purgeFid", String.class, long.class);
                                mp.setAccessible(true);
                                mp.invoke(null, toks.get(i), f);
                            } catch (Throwable ignore2) { }
                        }
                    } catch (Throwable ignore) { }
                } else {
                    String code0 = pre.optString("code", "");
                    String prompt0 = pre.optString("prompt", "");
                    if (code0.contains("E_PARSING_VIDEO_LIST")) {
                        // 29.58：实测磁力宅对“被举报屏蔽”的链接也回 E_PARSING_VIDEO_LIST，
                        // prompt="抱歉，该链接由于被举报已被屏蔽！"（web_api/app_api、up_magnet/add_magnet 都一样）。
                        // 旧代码只看 code 就写“zip/非视频/解析中”→ 误判。这里按 prompt 区分。
                        if (prompt0.contains("举报") || prompt0.contains("屏蔽")) {
                            // 29.60：雷达上线路名 already 是 cilizhai，reason 里再带“磁力宅：”既重复又撑爆标签。
                            r.kind = "violation"; r.reason = "链接被举报屏蔽（" + prompt0 + "）";
                        } else {
                            r.kind = "temp"; r.reason = "视频列表解析失败（E_PARSING_VIDEO_LIST"
                                    + (prompt0.length() > 0 ? "：" + prompt0 : "") + "）";
                        }
                    } else {
                        classify(r, pre.toString());
                    }
                }
            } catch (Throwable t) { r.kind = "error"; r.reason = String.valueOf(t); }
            if (r.ok) {
                speedProbeCilizhai(ctx, toks.get(i), h, seedSz);
                return r;
            }
            last = r;
            if ("temp".equals(r.kind) && r.reason != null && r.reason.contains("解析不了")) {
                // 这个号有效、种子还在解析 → 立即返回；别再拿后面的旧号去试，
                // 否则最后一个 E_INVALID_TOKEN 会把结论盖成“试提交失败[死种]”
                return r;
            }
            // “视频列表解析中”只是种子还在解析，不是限流 → 不能把 token 冷却 12 小时
            // （mg146 把它归 temp 后这里 markCool，结果雷达显示磁力宅 0 可用）
            String rr = r.reason == null ? "" : r.reason;
            if ("temp".equals(r.kind) && !rr.contains("解析不了")) markCool(ctx, "cilizhai", toks.get(i));
        }
        if (last == null) {
            Result cr = new Result(); cr.kind = "temp";
            cr.reason = anyCooled ? "探测号冷却中" : "无探测号";
            return cr;
        }
        return last;
    }

    /** cilizhai 试提交成功后异步测速：add_magnet_5329 拿 fid → tryDownloadAction/highResUri 直链 → Range 2MB。 */
    private static void speedProbeCilizhai(final Context ctx, final String tok, final String btih,
            final long seedSize) {
        new Thread(new Runnable() {
            public void run() {
                sSpeedRunning.add("cilizhai");
                long fid = 0;
                try {
                    JSONObject add = com.coretools.magnet.CilizhaiV1.callPublic(tok,
                            "cloud/add_magnet_5329", new String[]{"btih", btih, "path", "/"});
                    fid = add == null ? 0 : add.optLong("fid", 0);
                    android.util.Log.i("LineTrial", "cilizhai speed add fid=" + fid);
                    if (fid > 0) {
                        Class<?> c = Class.forName("com.coretools.magnet.CilizhaiV1");
                        java.lang.reflect.Method m = c.getDeclaredMethod("tryDownloadAction",
                                String.class, long.class);
                        m.setAccessible(true);
                        String url = (String) m.invoke(null, tok, fid);
                        if (url == null || url.length() < 10) {
                            java.lang.reflect.Method m2 = c.getDeclaredMethod("highResUri",
                                    String.class, long.class);
                            m2.setAccessible(true);
                            url = (String) m2.invoke(null, tok, fid);
                        }
                        if (url != null && url.length() > 10) {
                            try {
                                java.lang.reflect.Method mp = Class.forName(
                                        "com.coretools.magnet.CilizhaiV1").getDeclaredMethod(
                                        "probeLength", String.class, java.net.Proxy.class);
                                mp.setAccessible(true);
                                long len = ((Long) mp.invoke(null, url, null)).longValue();
                                SubmitLog.log("clz pick probeLen=" + len + " urlLen=" + url.length());
                                // 实测：某条种子种子 71,797,435 但磁力宅给的直链只有 13,940,698（低清版）
                                // → 下载阶段会被拒收换线。探测这里也别报速度，不然选路被它骗。
                                if (seedSize > 0 && len > 0 && len + 1024 < seedSize) {
                                    SubmitLog.log("clz pick 低清版 len=" + len + " < seed=" + seedSize + " → 不算速度");
                                    url = "";
                                }
                            } catch (Throwable t0) { SubmitLog.log("clz pick probeLen ex " + t0); }
                        }
                        long bps = url != null && url.length() > 10 ? rangeSpeed(url) : 0L;
                        if (bps > 0) {
                            try { com.coretools.magnet.CilizhaiV1.rememberProbe(btih, fid, url); } catch (Throwable ignore) { }
                            sLastBps.put("cilizhai", bps); sLastBpsAt.put("cilizhai", System.currentTimeMillis());
                            RouteStats.record(ctx, "cilizhai", bps, 1000L, true);
                            android.util.Log.i("LineTrial", "cilizhai speed bps=" + bps);
                        } else {
                            android.util.Log.i("LineTrial", "cilizhai speed probe no link/no data");
                        }
                    }
                } catch (Throwable t) {
                    android.util.Log.w("LineTrial", "speedProbeCilizhai " + t);
                } finally {
                    if (fid > 0) {
                        try {
                            Class<?> c2 = Class.forName("com.coretools.magnet.CilizhaiV1");
                            java.lang.reflect.Method mp = c2.getDeclaredMethod("purgeFid",
                                    String.class, long.class);
                            mp.setAccessible(true);
                            mp.invoke(null, tok, fid);
                            // 29.30：文件已删，测速记下的 probeUrl 不能再给下载复用
                            try {
                                java.lang.reflect.Method cp = c2.getDeclaredMethod("clearProbe",
                                        String.class);
                                cp.setAccessible(true);
                                cp.invoke(null, btih);
                            } catch (Throwable ignore) { }
                        } catch (Throwable ignore) { }
                    }
                }
            }
        }, "clz-speed").start();
    }

    // ---------- xunlei ----------
    /**
     * 迅雷种子级试提交：createBtMagnetTask 建任务并轮询 ~10 秒。
     * 拿到元数据(mFileSize)/字节(mDownloadSize)/status==2 → 非死种；
     * err 非 0 或 status 3/4 → 死种；10 秒内没结论 → temp（保留，不判死）。
     */
    private static Result xunlei(Context ctx, String magnet) throws Exception {
        Class<?> c = Class.forName("com.coretools.magnet.line.XunleiEngine");
        java.lang.reflect.Method init = c.getDeclaredMethod("ensureInit", Context.class);
        init.setAccessible(true);
        Object okObj = init.invoke(null, ctx);
        Log.i("LineTrial", "xunlei trial called init=" + okObj);
        if (!Boolean.TRUE.equals(okObj)) return null;
        java.lang.reflect.Field fl = c.getDeclaredField("loaderCtx");
        fl.setAccessible(true);
        com.xunlei.downloadlib.XLLoader loader =
                (com.xunlei.downloadlib.XLLoader) fl.get(null);
        if (loader == null) loader = new com.xunlei.downloadlib.XLLoader();

        Result r = new Result(); long t0 = System.currentTimeMillis();
        String dir = new java.io.File(ctx.getFilesDir(), "xtrial").getAbsolutePath();
        new java.io.File(dir).mkdirs();
        // 29.68：记录开始前的 xtrial 文件快照，用来找本次新生出的 .torrent
        //（29.67 实测：new File(dir, fn) 常常不是元数据的落盘名 → 找不到 → 没起 BT 任务，
        //  120s 探测窗口空转，还是显示旧文案）
        final java.util.Set<String> beforeNames = new java.util.HashSet<String>();
        try {
            java.io.File[] fs0 = new java.io.File(dir).listFiles();
            if (fs0 != null) for (java.io.File f0 : fs0) beforeNames.add(f0.getName());
        } catch (Throwable ignore) { }
        String fn = "xtrial_" + (System.currentTimeMillis() % 1000000L);
        com.xunlei.downloadlib.parameter.GetTaskId id =
                new com.xunlei.downloadlib.parameter.GetTaskId();
        int code = loader.createBtMagnetTask(magnet, dir, fn, id);
        Log.i("LineTrial", "xunlei createBtMagnetTask code=" + code);
        r.ms = System.currentTimeMillis() - t0;
        if (code != 0 && code != 0x2328) {
            r.kind = "dead"; r.reason = "xunlei createBtMagnetTask code=" + code;
            return r;
        }
        long tid = id.getTaskId();
        if (tid <= 0) { r.kind = "dead"; r.reason = "xunlei taskId invalid"; return r; }
        loader.startTask(tid, false);
        com.xunlei.downloadlib.parameter.XLTaskInfo info =
                new com.xunlei.downloadlib.parameter.XLTaskInfo();
        boolean alive = false; int st = 0; int err = 0;
        // 29.66：phase1 只等到 .torrent 落盘（createBtMagnetTask 只下元数据，不是内容）。
        java.io.File torFile = new java.io.File(dir, fn);
        for (int i = 0; i < 25; i++) {
            int q = loader.getTaskInfo(tid, 0, info);
            st = info.mTaskStatus; err = info.mErrorCode;
            if (err != 0) break;
            if (info.mFileSize > 0 && info.mDownloadSize > info.mFileSize) { alive = true; break; }
            if (torFile.exists() && torFile.length() > 100) break;   // 元数据到位 → 去起 BT
            if (st == 3 || st == 4) break;
            Thread.sleep(1200);
        }
        try { loader.stopTask(tid); loader.releaseTask(tid); } catch (Throwable ignore) { }
        r.ms = System.currentTimeMillis() - t0;

        // 29.66：关键修复。老代码到这就结束 → 永远只有 .torrent 元数据、0 内容字节
        // （123 轮选路全部“0 内容字节”被误杀、从未被选中）。迅雷真正下载内容是
        // createBtTask(torrent, dir, 144 管道)：照 XunleiEngine.download 的做法真起 BT
        // 任务并探测内容字节增量，才知道有没有速度。
        long btBytes = 0; long btTestMs = 0;
        if (!alive && (err == 0) && st != 3 && st != 4) {
            if (!torFile.exists() || torFile.length() < 100) {
                // 兜底：找本次新建、>100 字节的文件（.torrent 落盘名未必等于 fn）
                java.io.File[] fs = new java.io.File(dir).listFiles();
                if (fs != null) for (java.io.File f : fs) {
                    if (f.isFile() && f.length() > 100 && !beforeNames.contains(f.getName())) { torFile = f; break; }
                }
            }
            Log.i("LineTrial", "xunlei torFile? " + torFile.getAbsolutePath()
                    + " exists=" + torFile.exists() + " len=" + torFile.length());
            if (torFile.exists() && torFile.length() > 100) {
                // 29.84：照薄荷实测调用序列（XLLoader frida hook）：
                // createBtTask(tor,dir,3,1,1) -> deselectBtSubTask -> setTaskLxState(t,0,1)
                // -> setDownloadTaskOrigin -> setOriginUserAgent -> startTask -> setAccelerateToken
                try {
                    Class<?> th = Class.forName("com.xunlei.downloadlib.XLTaskHelper");
                    try {
                        Object r0 = th.getMethod("init", android.content.Context.class).invoke(null, ctx);
                        Log.i("LineTrial", "xunlei XLTaskHelper.init -> " + r0);
                    } catch (Throwable t4) { Log.i("LineTrial", "xunlei XLTaskHelper.init err " + t4); }

                    com.xunlei.downloadlib.parameter.GetTaskId id2 =
                            new com.xunlei.downloadlib.parameter.GetTaskId();
                    int r2 = loader.createBtTask(torFile.getAbsolutePath(), dir, 3, 1, 1, id2);
                    long tid2 = id2.getTaskId();
                    Log.i("LineTrial", "xunlei createBtTask(3,1,1) code=" + r2 + " tid=" + tid2);
                    if ((r2 == 0 || r2 == 0x2328) && tid2 > 0) {
                        int bigSel = 0;
                        try {
                            Class<?> bic = Class.forName("com.xunlei.downloadlib.parameter.BtIndexSet");
                            Object bi = bic.newInstance();
                            java.lang.reflect.Field fld = bic.getField("mIndexSet");
                            int[] excl = new int[]{0, 2};
                            try {
                                byte[] rawT = TorrentFile.readAll(new java.io.FileInputStream(torFile));
                                TorrentFile.Info tfi = TorrentFile.parse(rawT);
                                int nf = tfi.files.size();
                                if (nf > 0) {
                                    int big = 0; long bs = -1;
                                    for (int i = 0; i < nf; i++) {
                                        long sz = tfi.files.get(i).size;
                                        if (sz > bs) { bs = sz; big = i; }
                                    }
                                    int[] ex = new int[Math.max(0, nf - 1)];
                                    int kk = 0;
                                    for (int i = 0; i < nf; i++) if (i != big) ex[kk++] = i;
                                    excl = ex;
                                    bigSel = big;
                                    Log.i("LineTrial", "xunlei pick largest idx=" + big + " size=" + bs + " of " + nf);
                                }
                            } catch (Throwable t7) { Log.i("LineTrial", "xunlei torrent parse err " + t7); }
                            fld.set(bi, excl);
                            Object dr = loader.getClass().getMethod("deselectBtSubTask",
                                    long.class, bic).invoke(loader, tid2, bi);
                            Log.i("LineTrial", "xunlei deselectBtSubTask -> " + dr);
                        } catch (Throwable t6) { Log.i("LineTrial", "xunlei deselect err " + t6); }
                        try {
                            Log.i("LineTrial", "xunlei setTaskLxState -> "
                                    + loader.getClass().getMethod("setTaskLxState", long.class, int.class, int.class)
                                    .invoke(loader, tid2, 0, 1));
                        } catch (Throwable t6) { Log.i("LineTrial", "xunlei setTaskLxState err " + t6); }
                        try {
                            Log.i("LineTrial", "xunlei setDownloadTaskOrigin -> "
                                    + loader.getClass().getMethod("setDownloadTaskOrigin", long.class, String.class)
                                    .invoke(loader, tid2, "manual/manual_newtask(bt)"));
                        } catch (Throwable t6) { Log.i("LineTrial", "xunlei setDownloadTaskOrigin err " + t6); }
                        try {
                            Log.i("LineTrial", "xunlei setOriginUserAgent -> "
                                    + loader.getClass().getMethod("setOriginUserAgent", long.class, String.class)
                                    .invoke(loader, tid2, "uTorrent/3000(25756)"));
                        } catch (Throwable t6) { Log.i("LineTrial", "xunlei setOriginUserAgent err " + t6); }
                        int stt = loader.startTask(tid2, false);
                        Log.i("LineTrial", "xunlei startTask -> " + stt);
                        // 30.04：试用加速也接到 LineTrial 的迅雷试提交里（有 gcid/cid 映射时）
                        try {
                            String hx = "";
                            int bi2 = magnet.toLowerCase().indexOf("btih:");
                            if (bi2 >= 0) hx = magnet.substring(bi2 + 5, Math.min(magnet.length(), bi2 + 45)).toUpperCase();
                            String[] mp = com.coretools.magnet.line.XunleiTrial.lookup(ctx, hx);
                            if (mp != null) {
                                String tk = com.coretools.magnet.line.XunleiTrial.token(ctx, mp[2], hx,
                                        Integer.parseInt(mp[4]), Long.parseLong(mp[3]), mp[0], mp[1]);
                                if (tk != null) com.coretools.magnet.line.XunleiTrial.apply(loader, tid2, tk);
                            } else {
                                int ix0 = bigSel;
                                String[] fp = com.coretools.magnet.line.WkFingerprint.fetch(ctx, hx, ix0);
                                if (fp != null) {
                                    String nmFp = com.coretools.magnet.LiveTask.name != null
                                            ? com.coretools.magnet.LiveTask.name : hx;
                                    String tk = com.coretools.magnet.line.XunleiTrial.token(ctx, nmFp, hx,
                                            ix0 + 1, Long.parseLong(fp[2]), fp[0], fp[1]);
                                    if (tk != null) com.coretools.magnet.line.XunleiTrial.apply(loader, tid2, tk);
                                } else {
                                    Log.i("LineTrial", "xunlei trial no gcid map for " + hx);
                                }
                            }
                        } catch (Throwable t8) { Log.i("LineTrial", "xunlei trial token err " + t8); }


                        com.xunlei.downloadlib.parameter.XLTaskInfo i2 =
                                new com.xunlei.downloadlib.parameter.XLTaskInfo();
                        long t1 = System.currentTimeMillis();
                        long lastD = -1;
                        for (int k = 0; k < 100; k++) {
                            loader.getTaskInfo(tid2, 0, i2);
                            long d = i2.mDownloadSize;
                            if (k % 10 == 0) Log.i("LineTrial", "xunlei bt probe k=" + k
                                    + " st=" + i2.mTaskStatus + " err=" + i2.mErrorCode
                                    + " d=" + d + " fs=" + i2.mFileSize);
                            if (d > 0 && d != lastD) {
                                lastD = d;
                                if (k >= 1 || d > 65536) {
                                    btBytes = d; btTestMs = System.currentTimeMillis() - t1;
                                    if (btTestMs >= 3000L) { alive = true; break; }
                                }
                            }
                            if (i2.mTaskStatus == 3 || i2.mTaskStatus == 4 || i2.mErrorCode != 0) {
                                Log.i("LineTrial", "xunlei bt probe st=" + i2.mTaskStatus
                                        + " err=" + i2.mErrorCode + " d=" + i2.mDownloadSize);
                                break;
                            }
                            Thread.sleep(1200);
                        }
                        try { loader.stopTask(tid2); } catch (Throwable ignore) { }
                        try { loader.releaseTask(tid2); } catch (Throwable ignore) { }
                    }
                } catch (Throwable t3) {
                    Log.i("LineTrial", "xunlei bt seq err " + t3);
                }
            }
        }
        try {
            Log.i("LineTrial", "xunlei trial report st=" + st + " err=" + err
                    + " mDownloadSize=" + info.mDownloadSize + " mFileSize=" + info.mFileSize
                    + " createCode=" + code + " tid=" + tid + " ms=" + r.ms
                    + " btBytes=" + btBytes + " alive=" + alive);
        } catch (Throwable ignore) { }
        // 试提交探测留下的文件清掉（.torrent/部分内容），别把 xtrial 越堆越大
        try {
            java.io.File[] fs = new java.io.File(dir).listFiles();
            if (fs != null) for (java.io.File f : fs) {
                if (f.isFile() && f.getName().startsWith("xtrial_")
                        && System.currentTimeMillis() - f.lastModified() < 10 * 60_000L) {
                    if (f.getName().startsWith(fn)) f.delete();
                }
            }
        } catch (Throwable ignore) { }
        if (alive) {
            r.ok = true;
            if (btBytes > 0 && btTestMs > 0) {
                r.bps = btBytes * 1000L / Math.max(1L, btTestMs);
            } else {
                try {
                    long dl = info.mDownloadSize;
                    long fs = info.mFileSize;
                    if (dl > 0 && dl > fs) r.bps = dl * 1000L / Math.max(1L, r.ms);
                } catch (Throwable ignore) { }
            }
        } else if (err != 0 || st == 3 || st == 4) {
            r.kind = "dead"; r.reason = "xunlei status=" + st + " err=" + err
                    + " dl=" + info.mDownloadSize + " size=" + info.mFileSize;
        } else if (btBytes > 0) {
            r.kind = "temp"; r.reason = "迅雷 BT 已起但 30s 字节不足（已收 " + btBytes + " 字节）";
        } else {
            r.kind = "temp";
            r.reason = (torFile.exists() && torFile.length() > 100)
                    ? "迅雷拿到元数据但 BT 任务 30s 无内容字节"
                    : (info.mDownloadSize > 0
                            ? "迅雷 30s 只拿到元数据、0 内容字节（无速度）"
                            : "xunlei 30s 未见元数据");
        }
        return r;
    }

    // ---------- 分类 ----------
    private static void classify(Result r, String resp) {
        String low = resp.toLowerCase();
        // 29.59：磁力宅的 prompt 会写明被举报/屏蔽（即使 code 是 E_INVALID_BTIH/E_PARSING_VIDEO_LIST），
        // 归类 violation，不能掉进 dead。居云 app 错误码表 E_INVALID_BTIH 的文案就是这句。
        if (resp.contains("被举报") || resp.contains("已被屏蔽")) {
            r.kind = "violation";
            // 短原因放雷达（线路名已显示，不再带“磁力宅：”前缀，也不塞整段 JSON）
            r.reason = "链接被举报屏蔽";
            return;
        }
        // token 过期/无效 ≠ 死种，单独归 auth，不污染死种记录
        if (low.contains("bad_token") || low.contains("unauthorized")
                || low.contains("unauthenticated") || low.contains("invalid_grant")
                || low.contains("token_expired") || low.contains("token expired")
                || low.contains("invalid_token") || low.contains("e_invalid_token")
                || low.contains("e_unlogin_user") || low.contains("e_invalid_access_token")
                || low.contains("e_account_disabled")) {
            r.kind = "auth";
            r.reason = "账号失效: " + resp.substring(0, Math.min(60, resp.length()));
            return;
        }
        for (String k : VIOLATION) {
            if (low.contains(k)) { r.kind = "violation"; r.reason = "违规: " + k; return; }
        }
        for (String k : FULL) {
            if (low.contains(k)) { r.kind = "full"; r.reason = "容量: " + k; return; }
        }
        // TeraBox 36001 / "Param error" 是接口参数层面的错，不等于种子死活
        // （同一磁力有时 OK、有时 36001）→ 不能直接判死种
        if (low.contains("\"error_code\":36001") || low.contains("param error")) {
            r.kind = "temp";
            r.reason = "接口 Param error(36001)";
            return;
        }
        // 36028 Magnet cannot be parsed：terabox 对相当多磁力就是解析不了（新磁力几乎必中），
        // 不代表种子是死种 → 归 temp，别把整条 terabox 线以“死种”名义丢掉
        if (low.contains("36028") || low.contains("magnet cannot be parsed")) {
            r.kind = "temp";
            r.reason = "磁力解析失败(36028 Magnet cannot be parsed)";
            return;
        }
        // 29.59：对照磁力宅居云 app 的错误码表（Api.smali），下面这些码原来会掉进 dead：
        //   E_PARSING_BTIH=解析失败请换链接  E_GETTING_VIDEO_URL=资源转码中  E_INVALID_BTIH=参数/链接无效
        //   E_TRIAL_DOWNLOAD_RESTRICTED / E_APPLY_PRIVATE_LINK / E_LIMITED_FILE_SIZE / E_FILE_LOCK
        //   E_INVALID_FID / E_INVALID_FILENAME / E_DST_EXISTS / E_FILE_PATH_TOO_LONG
        // 都是暂时/参数/文件层错误，不是“死种”，归 temp。
        String[] tempCodes = {"e_parsing_btih", "e_getting_video_url", "e_invalid_btih",
                "e_trial_download_restricted", "e_apply_private_link", "e_limited_file_size",
                "e_file_lock", "e_invalid_fid", "e_invalid_filename", "e_dst_exists",
                "e_file_path_too_long", "e_invalid_play_id", "e_invalid_preview"};
        for (String k : tempCodes) {
            if (low.contains(k)) { r.kind = "temp"; r.reason = "暂时不可用: " + k; return; }
        }
        // E_NON_COMPLIANT（不合规）也是违规，不是死种
        if (low.contains("e_non_compliant") || low.contains("non_compliant")) {
            r.kind = "violation"; r.reason = "违规: non_compliant"; return;
        }
        // 限流/冷却/每日限额 ≠ 死种 —— 只是暂时不可用，线路仍应可选
        if (low.contains("cooldown") || low.contains("limit") || low.contains("too many")
                || low.contains("rate") || low.contains("try again later")) {
            r.kind = "temp";
            r.reason = "限流/冷却: " + resp.substring(0, Math.min(60, resp.length()));
            return;
        }
        r.kind = "dead"; r.reason = "提交失败: " + resp.substring(0, Math.min(80, resp.length()));
    }

    // ---------- HTTP ----------
    private static java.util.List<String> allTokens(Context ctx, String file, String key) {
        java.util.List<String> out = new java.util.ArrayList<String>();
        try {
            java.io.File f = new java.io.File(new java.io.File(ctx.getFilesDir(), "accounts"), file);
            if (!f.exists()) return out;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String ln;
            while ((ln = br.readLine()) != null) {
                if (ln.trim().length() == 0) continue;
                try {
                    String t = new JSONObject(ln).optString(key, "");
                    if (t != null && t.length() > 10) out.add(t);
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable ignore) { }
        return out;
    }

    private static String firstToken(Context ctx, String file, String key) {
        try {
            java.io.File f = new java.io.File(new java.io.File(ctx.getFilesDir(), "accounts"), file);
            if (!f.exists()) return null;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String ln;
            while ((ln = br.readLine()) != null) {
                if (ln.trim().length() == 0) continue;
                try {
                    String t = new JSONObject(ln).optString(key, "");
                    if (t != null && t.length() > 10) { br.close(); return t; }
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable ignore) { }
        return null;
    }

    private static String enc(String s) {
        try { return java.net.URLEncoder.encode(s, "UTF-8"); } catch (Throwable t) { return s; }
    }

    private static String postForm(String url, String body, String auth) throws Exception {
        return postRaw(url, body.getBytes(UTF8), "application/x-www-form-urlencoded", auth, null);
    }

    private static String postJson(String url, String json, String auth) throws Exception {
        return postRaw(url, json.getBytes(UTF8), "application/json", auth, null);
    }

    private static String postJson(String url, String json, String auth,
                                   Map<String, String> extra) throws Exception {
        return postRaw(url, json.getBytes(UTF8), "application/json", auth, extra);
    }

    private static String getJson(String url, Map<String, String> hdr) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
        c.setRequestMethod("GET");
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        c.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 14)");
        if (hdr != null) for (Map.Entry<String, String> e : hdr.entrySet())
            c.setRequestProperty(e.getKey(), e.getValue());
        int code = c.getResponseCode();
        InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
        ByteArrayOutputStream bo = new ByteArrayOutputStream();
        if (in != null) {
            byte[] buf = new byte[8192]; int n;
            while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
            in.close();
        }
        c.disconnect();
        return code == 200 ? new String(bo.toByteArray(), UTF8) : null;
    }

    /** 取 magnet 的 dn（URL 解码后），seedr folder 名是它。 */
    private static String dnOf(String magnet) {
        try {
            int i = magnet.indexOf("dn=");
            if (i < 0) return null;
            int j = magnet.indexOf('&', i);
            String dn = j > 0 ? magnet.substring(i + 3, j) : magnet.substring(i + 3);
            return java.net.URLDecoder.decode(dn, "UTF-8");
        } catch (Throwable t) { return null; }
    }

    /** 从直链 Range 拉 2MB 计时 → bps。 */
    private static long rangeSpeed(String url) {
        // 直连优先（hosts 里有真实 IP 的域名走这条）；不通再走本地 Clash 代理。
        // torbox 的 CDN 域名 tb-cdn.pw 不在 hosts，Fake-IP 直连解析失败 → 必须走代理。
        long bps = rangeSpeedVia(url, java.net.Proxy.NO_PROXY);
        if (bps > 0) return bps;
        return rangeSpeedVia(url, new java.net.Proxy(java.net.Proxy.Type.HTTP,
                new java.net.InetSocketAddress("127.0.0.1", 7890)));
    }

    /** TeraBox 直链测速（按 zip 报告）：UA 与取 dlink 时一致 + Cookie ndus;PANWEB=1 + 跟随 302。 */
    private static long rangeSpeedTbx(String url, String ndus) {
        try {
            java.net.HttpURLConnection c = (java.net.HttpURLConnection)
                    new java.net.URL(url).openConnection(java.net.Proxy.NO_PROXY);
            c.setInstanceFollowRedirects(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("Range", "bytes=0-12582911");
            c.setRequestProperty("User-Agent",
                    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36");
            if (ndus != null && ndus.length() > 0) {
                c.setRequestProperty("Cookie", "ndus=" + ndus + "; PANWEB=1");
            }
            int code = c.getResponseCode();
            if (code != 200 && code != 206) return 0L;
            InputStream in = c.getInputStream();
            long t0 = System.currentTimeMillis();
            long warmEnd = t0 + 1000L;
            long gotWarm = 0; boolean warmed = false;
            byte[] buf = new byte[16384];
            long got = 0; int n;
            while (got < 12582912L && System.currentTimeMillis() - t0 < 5000L) {
                if (!warmed && System.currentTimeMillis() >= warmEnd) { warmed = true; gotWarm = got; }
                n = in.read(buf);
                if (n <= 0) break;
                got += n;
            }
            in.close();
            long e = System.currentTimeMillis();
            if (warmed && e - warmEnd >= 300L) {
                long bytes = got - gotWarm;
                if (bytes < 262144L) return 0L;
                return bytes * 1000L / Math.max(1L, e - warmEnd);
            }
            if (got < 262144L) return 0L;
            return got * 1000L / Math.max(1L, e - t0);
        } catch (Throwable t) {
            return 0L;
        }
    }

    private static long rangeSpeedVia(String url, java.net.Proxy proxy) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection(proxy);
            c.setRequestMethod("GET");
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("Range", "bytes=0-12582911");
            c.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 14)");
            InputStream in = c.getInputStream();
            long t0 = System.currentTimeMillis();   // 拿到响应头才开始计时，TTFB 不算速度
            long warmEnd = t0 + 1000L;              // 前 1 秒预热（TCP 慢启动）不计入稳态
            long gotWarm = 0; boolean warmed = false;
            byte[] buf = new byte[16384];
            long got = 0; int n;
            while (got < 12582912L && System.currentTimeMillis() - t0 < 5000L) {
                if (!warmed && System.currentTimeMillis() >= warmEnd) { warmed = true; gotWarm = got; }
                n = in.read(buf);
                if (n <= 0) break;
                got += n;
            }
            in.close();
            long e = System.currentTimeMillis();
            if (warmed && e - warmEnd >= 300L) {
                long bytes = got - gotWarm;
                if (bytes < 262144L) return 0L;
                return bytes * 1000L / Math.max(1L, e - warmEnd);
            }
            if (got < 262144L) return 0L;
            return got * 1000L / Math.max(1L, e - t0);
        } catch (Throwable t) { return 0L; }
        finally { if (c != null) try { c.disconnect(); } catch (Throwable ignore) { } }
    }

    /** 试提交成功后异步：等任务完成 → 直链 → 2MB 测 bps → RouteStats → 删任务释放配额。 */
    /** 29.29：选路后如果没选 pikpak，把试提交创建的那个 task（连同文件）按 id 删掉。 */
    public static void cleanupPikpakTrial(Context ctx) {
        Long t = sTid.get("pikpak");
        String tok = sTok.get("pikpak");
        if (t == null || t <= 0 || tok == null || tok.length() < 10) return;
        try {
            String cid = sPkCid == null || sPkCid.length() == 0 ? "YUMx5nI8ZU8Ap8pm" : sPkCid;
            String dev = sPkDev;
            boolean pc = sPkPc;
            String uid = PkSign.userIdOf(tok);
            String du = "https://api-drive.mypikpak.com/drive/v1/tasks?task_ids=" + t
                    + "&delete_files=true&client_id=" + cid;
            Map<String, String> hdr = new HashMap<String, String>();
            hdr.put("Authorization", "Bearer " + tok);
            hdr.put("X-Client-Id", cid);
            if (pc) {
                hdr.put("X-Client-Version", "2.16.1.5956");
                hdr.put("X-Protocol-Version", "301");
                hdr.put("User-Agent", PoolMaint.PC_UA);
            } else if (uid != null && uid.length() > 0) {
                hdr.put("X-User-Id", uid);
            }
            if (dev != null && dev.length() > 0) hdr.put("X-Device-Id", dev);
            String cap = pc ? PoolMaint.pkCaptchaPc("DELETE:/drive/v1/tasks", dev, uid)
                    : PkSign.tokenFor("DELETE:/drive/v1/tasks", tok, uid);
            if (cap != null) hdr.put("X-Captcha-Token", cap);
            pikDelete(du, hdr);
            // 29.32：删 task(delete_files=true) 实测文件仍留在 My Pack → 再按 fileId batchDelete 文件
            String fid2 = sPkFileId;
            if (fid2 != null && fid2.length() > 5) {
                try {
                    // 29.64：batchTrash 只进回收站仍占配额，改 batchDelete 永久删
                    String dcap2 = pc ? PoolMaint.pkCaptchaPc("POST:/drive/v1/files:batchDelete", dev, uid)
                            : PkSign.tokenFor("POST:/drive/v1/files:batchDelete", tok, uid);
                    Map<String, String> bh = new HashMap<String, String>(hdr);
                    if (dcap2 != null) bh.put("X-Captcha-Token", dcap2);
                    bh.put("Content-Type", "application/json");
                    String body2 = "{\"ids\":[\"" + fid2 + "\"]}";
                    java.net.HttpURLConnection c2 = (java.net.HttpURLConnection) new java.net.URL(
                            "https://api-drive.mypikpak.com/drive/v1/files:batchDelete").openConnection();
                    c2.setRequestMethod("POST"); c2.setConnectTimeout(15000); c2.setReadTimeout(20000);
                    c2.setDoOutput(true);
                    for (Map.Entry<String, String> e : bh.entrySet()) c2.setRequestProperty(e.getKey(), e.getValue());
                    java.io.OutputStream os2 = c2.getOutputStream();
                    os2.write(body2.getBytes("UTF-8")); os2.flush(); os2.close();
                    int cc = c2.getResponseCode();
                    android.util.Log.i("LineTrial", "pikpak 试提交文件已删 fileId=" + fid2 + " code=" + cc);
                } catch (Throwable t2) {
                    android.util.Log.w("LineTrial", "pikpak batchDelete file " + t2);
                }
            }
            sPkFileId = "";
            android.util.Log.i("LineTrial", "pikpak 试提交任务已删 id=" + t + " (picked!=pikpak)");
        } catch (Throwable tt) {
            android.util.Log.w("LineTrial", "pikpak cleanupTrial " + tt);
        } finally {
            sTid.remove("pikpak"); sTok.remove("pikpak");
        }
    }

    // 29.29：PikPak 试提交留下的 task/file 要能在选路后被按 id 删掉（按名删不可靠：dn≠文件名）。
    static volatile String sPkDev = "", sPkCid = "YUMx5nI8ZU8Ap8pm";
    static volatile boolean sPkPc = false;
    /** 29.32：PikPak 试提交完成后的 fileId。删 task(delete_files=true) 实测文件还在 → 还要按 fileId 删文件。 */
    static volatile String sPkFileId = "";

    private static void speedProbePikpak(final Context ctx, final String tok, final String dev,
            final String cid, final boolean pc, final Map<String, String> hdr,
            final String tid, final String uid) {
        try {
            sTok.put("pikpak", tok);
            sTid.put("pikpak", Long.parseLong(tid));
            sPkDev = dev; sPkCid = cid; sPkPc = pc;
        } catch (Throwable ignore) { }
        new Thread(new Runnable() {
            public void run() {
                sSpeedRunning.add("pikpak");
                try {
                    String fileId = "";
                    long deadline = System.currentTimeMillis() + 60000L;
                    while (System.currentTimeMillis() < deadline && fileId.length() == 0) {
                        Thread.sleep(3000);
                        String capT = pc ? PoolMaint.pkCaptchaPc("GET:/drive/v1/tasks", dev, uid)
                                : PkSign.tokenFor("GET:/drive/v1/tasks", tok, uid);
                        Map<String, String> th = new HashMap<String, String>(hdr);
                        if (capT != null) th.put("X-Captcha-Token", capT);
                        String body = getJson("https://api-drive.mypikpak.com/drive/v1/tasks?type=offline&limit=100"
                                + "&with=reference_resource&client_id=" + cid, th);
                        if (body == null) continue;
                        JSONObject j = new JSONObject(body);
                        JSONArray ts = j.optJSONArray("tasks");
                        if (ts == null) continue;
                        for (int i = 0; i < ts.length(); i++) {
                            JSONObject t = ts.optJSONObject(i);
                            if (t == null || !tid.equals(t.optString("id", ""))) continue;
                            if ("PHASE_TYPE_COMPLETE".equals(t.optString("phase", ""))) {
                                fileId = t.optString("file_id", "");
                                if (fileId.length() == 0 && t.optJSONObject("file") != null)
                                    fileId = t.optJSONObject("file").optString("id", "");
                            }
                            break;
                        }
                    }
                    if (fileId.length() > 0) {
                        try { sPkFileId = fileId; } catch (Throwable ignore) { }
                        String capF = pc ? PoolMaint.pkCaptchaPc("GET:/drive/v1/files", dev, uid)
                                : PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
                        Map<String, String> fh = new HashMap<String, String>(hdr);
                        if (capF != null) fh.put("X-Captcha-Token", capF);
                        String fb = getJson("https://api-drive.mypikpak.com/drive/v1/files/" + fileId
                                + "?usage=FETCH&_magic=2021&client_id=" + cid, fh);
                        String url = "";
                        if (fb != null) {
                            JSONObject fo = new JSONObject(fb);
                            JSONArray medias = fo.optJSONArray("medias");
                            if (medias != null && medias.length() > 0) {
                                JSONObject m0 = medias.optJSONObject(0);
                                JSONObject link = m0 == null ? null : m0.optJSONObject("link");
                                if (link != null) url = link.optString("url", "");
                            }
                            if (url.length() == 0) url = fo.optString("web_content_link", "");
                        }
                        if (url.length() == 0) {
                            // 多文件种子：file_id 常是 folder，得展开子文件才有直链
                            // 直接复用 PikpakPick.collect（它处理 folder→children→medias.link.url）
                            try {
                                Class<?> pk = Class.forName("com.coretools.magnet.PikpakPick");
                                java.lang.reflect.Method m = pk.getDeclaredMethod("collect",
                                        String.class, String.class, String.class, String.class);
                                m.setAccessible(true);
                                java.util.List<?> items = (java.util.List<?>) m.invoke(null, tok, dev, uid, fileId);
                                if (items != null) for (Object it : items) {
                                    String u = (String) it.getClass().getField("url").get(it);
                                    if (u != null && u.length() > 0) { url = u; break; }
                                }
                            } catch (Throwable ignore) { }
                        }
                        android.util.Log.i("LineTrial", "pikpak fileinfo has=" + (fb != null)
                                + " len=" + (fb == null ? -1 : fb.length()) + " urlLen=" + url.length());
                        long bps = url.length() > 0 ? rangeSpeed(url) : 0L;
                        if (bps > 0) {
                            sLastBps.put("pikpak", bps); sLastBpsAt.put("pikpak", System.currentTimeMillis());
                            RouteStats.record(ctx, "pikpak", bps, 1000L, true);
                            android.util.Log.i("LineTrial", "pikpak speed bps=" + bps);
                        } else {
                            android.util.Log.i("LineTrial", "pikpak speed probe no link/no data");
                        }
                    } else {
                        android.util.Log.i("LineTrial", "pikpak speed probe: task not complete in 60s");
                    }
                    // ★ 测完不再 delete_files=true：那份 COMPLETE 的文件就是测速用的那份，
                    // 删掉的话实际下载只能重新提交一个新离线任务（实测那条卡 PHASE_TYPE_RUNNING 200s 落不了盘）。
                    // 保留任务/文件，下载 resolve 直接复用同一个 task/file_id，测速结果才对得上实际下载。
                    android.util.Log.i("LineTrial", "pikpak speed: keep task " + tid + " for download (no delete)");
                } catch (Throwable t) {
                    android.util.Log.w("LineTrial", "speedProbePikpak " + t);
                } finally {
                    sSpeedRunning.remove("pikpak");
                }
            }
        }, "pk-speed").start();
    }

    /** DELETE 请求（PikPak 删除离线任务用，delete_files=true 才连文件删、释放配额）。 */
    private static void pikDelete(String url, Map<String, String> hdr) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
        c.setRequestMethod("DELETE");
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        c.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 14)");
        if (hdr != null) for (Map.Entry<String, String> e : hdr.entrySet())
            c.setRequestProperty(e.getKey(), e.getValue());
        int code = c.getResponseCode();
        InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
        ByteArrayOutputStream bo = new ByteArrayOutputStream();
        if (in != null) {
            byte[] buf = new byte[4096]; int n;
            while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
            in.close();
        }
        c.disconnect();
        String body = new String(bo.toByteArray(), UTF8);
        android.util.Log.i("LineTrial", "pikpak deleteTask code=" + code + " body="
                + (body.length() > 120 ? body.substring(0, 120) : body));
    }

    private static String postRaw(String url, byte[] body, String ct, String auth,
                                  Map<String, String> extra) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
        c.setRequestMethod("POST");
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        c.setDoOutput(true);
        c.setRequestProperty("Content-Type", ct);
        c.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 14)");
        if (auth != null) c.setRequestProperty("Authorization", auth);
        if (extra != null) for (Map.Entry<String, String> e : extra.entrySet())
            c.setRequestProperty(e.getKey(), e.getValue());
        OutputStream o = c.getOutputStream();
        o.write(body); o.flush(); o.close();
        InputStream in = c.getResponseCode() >= 400 ? c.getErrorStream() : c.getInputStream();
        ByteArrayOutputStream bo = new ByteArrayOutputStream();
        if (in != null) {
            byte[] buf = new byte[8192]; int n;
            while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
            in.close();
        }
        c.disconnect();
        return bo.size() == 0 ? null : new String(bo.toByteArray(), UTF8);
    }
}
