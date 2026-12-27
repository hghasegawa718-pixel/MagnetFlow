package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.RandomAccessFile;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * PikPak 云端选文件：提交离线 → 等完成 → 列文件 → 只下勾选的。
 *
 * <p>原 PikpakEngine 只会挑最大那个文件下，这里把整棵文件树摊开给界面选。
 * 设备签名/captcha 复用 PkSign，账号来自 CredentialLoader 的号池。</p>
 */
public final class PikpakPick {
    private static final String TAG = "PkPick";
    private static final String API = "https://api-drive.mypikpak.com";
    /** 桌面客户端标识：和能成功提交离线的 PikpakEngine 对齐。 */
    private static final String CID = "YUMx5nI8ZU8Ap8pm";
    private static final String CVER = "1.0.13.101400";
    private static final String UA_FULL =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
            + "(KHTML, like Gecko) PikPak/2.16.1.5956 Chrome/150.0.7871.250 Electron/43.8.6 Safari/537.36";
    private static final String UA = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak";
    /** 刷新令牌必须用签发它的 APK 客户端（rt 与 client_id 绑定）。 */
    private static final String APK_CID = "YUMx5nI8ZU8Ap8pm";
    private static final String APK_SECRET = "1NIH5R1IEe2pAxZE3hv3uA";
    private static final String APK_UA = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak";

    public static final class Item {
        public String id = "";
        public String name = "";
        public long size = 0;
        public String url = "";
        public String toString() { return name + "  " + human(size); }
    }

    public interface Listener {
        void onStage(String s);
        void onFiles(List<Item> files);
        void onError(String m);
    }

    /**
     * 「不秒传就判死」的执行体：RetryWatch 超时后调用，让 resolve 的等待循环立刻退出。
     * 没有它，云端 90 秒判死只是"我们不理它"，线程还在后台空转。
     */
    private static volatile long cancelAt;
    private static volatile String cancelWhy = "";
    /** 最近一次 resolve 的磁力：download 阶段拿不到 magnet，靠它把违规 key 对齐到 infohash。 */
    private static volatile String lastMagnet = "";

    public static void cancelResolve(String why) {
        cancelAt = System.currentTimeMillis();
        cancelWhy = why == null ? "" : why;   // ← 之前这行丢了，cancelled() 恒 false
        Log.w(TAG, "cancel resolve: " + cancelWhy);
    }

    private static boolean cancelled() {
        if (cancelAt <= 0 || System.currentTimeMillis() - cancelAt >= 120_000L) return false;
        // 只有"这次取消确实针对 pikpak"才生效：别的线路超时不该影响云端解析
        return cancelWhy.indexOf("pikpak") >= 0;
    }

    private PikpakPick() { }

    /** 后台线程：提交离线并等文件列表（最长约 3 分钟）。 */
    public static void resolve(final Context ctx, final String magnet, final Listener l) {
        new Thread(new Runnable() {
            public void run() {
                try {
                    lastMagnet = magnet == null ? "" : magnet;
                    // 新一轮 resolve：清掉上一轮遗留的取消信号（否则 120s 内新起的会被秒杀）
                    cancelAt = 0;
                    cancelWhy = "";
                    String[][] sess = sessions(ctx);
                    if (sess == null || sess.length == 0) { l.onError("pikpak 号池没有可用账号"); return; }
                    // 试提交阶段等到了 PHASE_TYPE_COMPLETE 的那个号，排最前：下载直接复用它云端的已完成任务，
                    // 不再换号重新提交（换号会把刚秒传好的任务变成新任务 RUNNING → 200s 超时）。
                    try {
                        String best0 = com.coretools.magnet.LineTrial.sPikpakBestEmail;
                        if (best0 != null && best0.length() > 0) {
                            java.util.List<String[]> ordP = new java.util.ArrayList<String[]>();
                            for (String[] o : sess) if (best0.equalsIgnoreCase(o.length > 2 ? o[2] : "")) ordP.add(o);
                            for (String[] o : sess) if (!(o.length > 2 && best0.equalsIgnoreCase(o[2]))) ordP.add(o);
                            sess = ordP.toArray(new String[0][]);
                        }
                    } catch (Throwable ignore) { }
                    // 先跨账号找「这个种子已经离线完成」的号，直接复用，别再占一份空间
                    String hex = hexOf(magnet);
                    if (hex.length() == 40) {
                        // 别再对 8 个号各查一次：每次最坏 30s 超时，8 个号就是 4 分钟，
                        // 表现就是「pikpak 任务起不来」。查前两个号足够判「云端已有」。
                        int checked = 0;
                        for (String[] one : sess) {
                            if (checked++ >= 2) break;
                            String doneId = findDoneOn(one[0], hex);
                            if (doneId == null) continue;
                            List<Item> reuse = collect(one[0], PkSign.deviceId(), PkSign.userIdOf(one[0]), doneId);
                            if (!reuse.isEmpty()) {
                                Log.i(TAG, "reuse task " + doneId + " files=" + reuse.size());
                                l.onStage("云端已有这个任务，直接列文件");
                                l.onFiles(reuse);
                                return;
                            }
                        }
                    }
                    // 按剩余空间从大到小排，一个号被日限额/空间不足挡住就换下一个
                    java.util.List<String[]> order = new java.util.ArrayList<String[]>();
                    for (String[] one : sess) order.add(one);
                    java.util.Collections.sort(order, new java.util.Comparator<String[]>() {
                        public int compare(String[] a, String[] b) {
                            long x = 0, y = 0;
                            try { x = Long.parseLong(a[1]); } catch (Throwable ignore) { }
                            try { y = Long.parseLong(b[1]); } catch (Throwable ignore) { }
                            return Long.compare(y, x);
                        }
                    });
                    String lastErr = "";
                    long submitStart = System.currentTimeMillis();
                    for (String[] one : order) {
                        try {
                            List<Item> files = doResolve(one[0], PkSign.deviceId(), one[1], magnet, l,
                                    one.length > 2 ? one[2] : null);
                            if (!files.isEmpty()) {
                                long spent = System.currentTimeMillis() - submitStart;
                                // 秒传判定：10 秒内拿到文件 = 云端本来就有；慢说明这条线吃不下这个种子
                                try { RouteStats.recordSubmit(ctx, "pikpak", spent, true, spent < 10_000L); }
                                catch (Throwable ignore) { }
                                l.onFiles(files);
                                return;
                            }
                            lastErr = "离线完成但没取到文件";
                        } catch (RuntimeException re) {
                            String em = String.valueOf(re.getMessage() == null ? re : re.getMessage());
                            Log.i(TAG, "switch account: " + em);
                            lastErr = em;
                            // 只有「这个号不行」才换号；别的错误直接抛
                            if (em.contains("日限额")) {
                                markQuotaOut(ctx, one.length > 2 ? one[2] : null);
                                continue;
                            }
                            if (em.contains("空间不够") || em.contains("风控")
                                    || em.contains("离线提交失败")) continue;
                            throw re;
                        }
                    }
                    l.onError(order.size() > 1 ? ("所有号都不可用：" + lastErr) : lastErr);
                } catch (Throwable t) {
                    Log.w(TAG, "resolve " + t);
                    // 这里能拿到真实 magnet：违规缓存的 key 才是 infohash，和选路侧 isBlocked 对得上
                    try {
                        String m = String.valueOf(t.getMessage() == null ? t : t.getMessage());
                        RouteViolation.learn(ctx, "pikpak", hexOf(magnet), m);
                    } catch (Throwable ignore) { }
                    l.onError(String.valueOf(t.getMessage() == null ? t : t.getMessage()));
                }
            }
        }, "pk-resolve").start();
    }

    // ---------------- 会话 ----------------

    /** 找一个 token 可用的号，返回 [access_token, device_id]。 */
    /** 公开给 CloudCleanup 用：它原来直接读文件里的旧 token，
     *  401 了也不刷新，于是 "pikpak list err 16 unauthenticated"。 */
    public static String[][] sessionsPublic(Context ctx) {
        return sessions(ctx);
    }

    private static volatile long sessCacheAt = 0L;
    private static volatile String[][] sessCache = null;

    private static String[][] sessions(Context ctx) {
        try {
            if (sessCache != null && System.currentTimeMillis() - sessCacheAt < 60000L) return sessCache;
            // 先读 files/accounts（体检刚刷新落盘的新令牌），再退回 CredentialLoader
            List<Map<String, String>> list = readFilePool(ctx);
            if (list.isEmpty()) {
                Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
                Map<?, ?> pool = (Map<?, ?>) cl.getMethod("loadPool", Context.class).invoke(null, ctx);
                List<?> l0 = (List<?>) pool.get("pikpak");
                if (l0 != null) {
                    list = new ArrayList<Map<String, String>>();
                    for (Object o : l0) {
                        Map<?, ?> mm = (Map<?, ?>) o;
                        Map<String, String> one = new java.util.LinkedHashMap<String, String>();
                        for (Map.Entry<?, ?> e : mm.entrySet()) {
                            one.put(String.valueOf(e.getKey()), String.valueOf(e.getValue()));
                        }
                        list.add(one);
                    }
                }
            }
            if (list.isEmpty()) return null;
            String devSig = PkSign.deviceId();
            Log.i(TAG, "sessions list=" + list.size());
            // 收集所有可用号：复用要跨号找，提交再按剩余空间挑
            java.util.List<String[]> okTok = new java.util.ArrayList<String[]>();
            for (Map<String, String> m : list) {
                String tok = m.get("access_token");
                if (tok == null || tok.length() < 20) continue;
                String cap = PkSign.tokenFor("GET:/drive/v1/about", tok, PkSign.userIdOf(tok));
                Resp r = http("GET", API + "/drive/v1/about?client_id=" + CID, tok, devSig, cap, null);
                if (r == null || r.code == 401) {
                    String fresh = refresh(ctx, m.get("email"), m.get("refresh_token"));
                    if (fresh != null) {
                        tok = fresh;
                        cap = PkSign.tokenFor("GET:/drive/v1/about", tok, PkSign.userIdOf(tok));
                        r = http("GET", API + "/drive/v1/about?client_id=" + CID, tok, devSig, cap, null);
                        if (r != null && r.code == 200) Log.i(TAG, "token refreshed ok");
                    }
                }
                if (r == null || r.code != 200) {
                    Log.i(TAG, "about code=" + (r == null ? -1 : r.code) + " body=" + (r == null ? "" : cut(r.body)));
                    continue;
                }
                long free = freeOf(r.body);
                Log.i(TAG, "about free=" + (free / 1073741824.0) + "G");
                String em = m.get("email");
                if (quotaOutToday(ctx, em)) {
                    Log.i(TAG, "skip quota-out account " + em);
                    continue;
                }
                okTok.add(new String[]{tok, String.valueOf(free), em});
            }
            if (!okTok.isEmpty()) {
                sessCache = okTok.toArray(new String[0][]);
                sessCacheAt = System.currentTimeMillis();
                return sessCache;
            }
        } catch (Throwable t) { Log.w(TAG, "session " + t); }
        return null;
    }

    /**
     * 这个 infohash 是否已在某个号的离线任务里「完成过」——种子活着的正向证据。
     *
     * <p>探测阶段云端引擎不看种子（smali 里形参被覆盖成空串），所以死种判不出来。
     * 这里只查 tasks 列表，不提交、不消耗日限额，命中就直接复用（这也解释了为什么复用率高的种子更该优先选 pikpak）。</p>
     */
    public static boolean hasDoneTask(Context ctx, String magnet) {
        try {
            String hex = hexOf(magnet);
            if (hex.length() != 40) return false;
            String[][] sess = sessions(ctx);
            if (sess == null) return false;
            // 选路路径上不能串行查 8 个号（实测拖到 19 秒）；查前 2 个足够作为正向证据
            int checked = 0;
            for (String[] one : sess) {
                if (checked++ >= 2) break;
                if (findDoneOn(one[0], hex) != null) {
                    Log.i(TAG, "done task exists for " + hex.substring(0, 8));
                    return true;
                }
            }
        } catch (Throwable t) { Log.w(TAG, "hasDoneTask " + t); }
        return false;
    }

    /** 给界面用的「云端还剩多少」文案（不联网失败就返回空串）。 */
    public static String freeText(Context ctx) {
        try {
            String[][] sess = sessions(ctx);
            if (sess == null || sess.length == 0) return "";
            long f = 0;
            for (String[] one : sess) {
                try { f = Math.max(f, Long.parseLong(one[1])); } catch (Throwable ignore) { }
            }
            if (f <= 0) return "空间已满";
            return String.format("%.1f GB", f / 1073741824.0);
        } catch (Throwable t) { return ""; }
    }

    /** 当天额度用完的账号：email → yyyy-MM-dd。次日自动失效。 */
    private static File quotaFile(Context ctx) {
        return new File(ctx.getFilesDir(), "pikpak_quota.json");
    }

    private static String today() {
        return new java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US).format(new java.util.Date());
    }

    static synchronized void markQuotaOut(Context ctx, String email) {
        if (email == null || email.length() == 0) return;
        try {
            JSONObject j = new JSONObject();
            File f = quotaFile(ctx);
            if (f.exists()) {
                java.io.BufferedReader br = new java.io.BufferedReader(
                        new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                StringBuilder sb = new StringBuilder();
                String line;
                while ((line = br.readLine()) != null) sb.append(line);
                br.close();
                try { j = new JSONObject(sb.toString()); } catch (Throwable ignore) { }
            }
            j.put(email, today());
            java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
            fo.write(j.toString().getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "quota out marked: " + email);
        } catch (Throwable t) { Log.w(TAG, "markQuotaOut " + t); }
    }

    static synchronized boolean quotaOutToday(Context ctx, String email) {
        try {
            File f = quotaFile(ctx);
            if (!f.exists()) return false;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) sb.append(line);
            br.close();
            return today().equals(new JSONObject(sb.toString()).optString(email, ""));
        } catch (Throwable t) { return false; }
    }

    /** 今天因额度用完被跳过的号数（给界面看）。 */
    public static int quotaOutCount(Context ctx) {
        try {
            File f = quotaFile(ctx);
            if (!f.exists()) return 0;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) sb.append(line);
            br.close();
            JSONObject j = new JSONObject(sb.toString());
            int n = 0;
            java.util.Iterator<String> it = j.keys();
            while (it.hasNext()) if (today().equals(j.optString(it.next(), ""))) n++;
            return n;
        } catch (Throwable t) { return 0; }
    }

    /** 从 drive#about 里算剩余空间（limit - usage）。 */
    private static long freeOf(String body) {
        try {
            JSONObject q = new JSONObject(body).optJSONObject("quota");
            if (q == null) return 0;
            long lim = Long.parseLong(q.optString("limit", "0"));
            long use = Long.parseLong(q.optString("usage", "0"));
            long free = lim - use;
            return free > 0 ? free : 0;
        } catch (Throwable t) { return 0; }
    }

    /** 直接解析 files/accounts/pikpak_accounts.jsonl（无缓存，拿到刚刷新过的令牌）。 */
    private static List<Map<String, String>> readFilePool(Context ctx) {
        List<Map<String, String>> out = new ArrayList<Map<String, String>>();
        try {
            java.io.File f = new java.io.File(new java.io.File(ctx.getFilesDir(), "accounts"), "pikpak_accounts.jsonl");
            if (!f.exists()) return out;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String line;
            while ((line = br.readLine()) != null) {
                if (line.trim().length() == 0) continue;
                try {
                    JSONObject o = new JSONObject(line);
                    Map<String, String> m = new java.util.LinkedHashMap<String, String>();
                    for (String k : new String[]{"email", "access_token", "refresh_token", "device_id"}) {
                        m.put(k, o.optString(k, ""));
                    }
                    out.add(m);
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable t) { Log.w(TAG, "readFilePool " + t); }
        return out;
    }

    /**
     * 已确认 refresh_token 失效的账号。
     * 失效后每次请求都重试会刷屏（实测 6 条 invalid_grant），
     * 这里记住一次，本次进程内不再重试；由号码池维护负责补号。
     */
    private static final java.util.Set<String> DEAD_ACCOUNTS =
            java.util.Collections.synchronizedSet(new java.util.HashSet<String>());

    /**
     * POST /v1/auth/token（refresh_token 换 access_token，用 APK 客户端）。
     *
     * <p>PikPak 的 refresh_token 是**旋转式**的：每刷新一次，旧的立即失效。
     * 之前这里没有锁，两个调用同时拿着同一个旧 rt 去刷，必有一个被判
     * invalid_grant —— 账号就是这么被我们自己刷死的。
     * 现在串行化，并且刷新前重新读文件里最新的 rt。
     */
    private static final Object RT_LOCK = new Object();

    private static String refresh(Context ctx, String email, String rt) {
        if (rt == null || rt.length() < 20) return null;
        if (email != null && DEAD_ACCOUNTS.contains(email)) return null;
        synchronized (RT_LOCK) {
            try {
                String latest = com.coretools.magnet.TokenStore.latestRefresh(ctx, "pikpak", email);
                if (latest != null && latest.length() > 20) rt = latest;
            } catch (Throwable ignore) { }
            return refreshLocked(ctx, email, rt);
        }
    }

    /** 从号池文件里按 email 拿密码（refresh_token 死后密码重登用）。 */
    private static String passwordOf(Context ctx, String email) {
        if (email == null || email.length() < 3) return null;
        try {
            List<Map<String, String>> list = readFilePool(ctx);
            for (Map<String, String> m : list) {
                if (email.equals(m.get("email"))) return m.get("password");
            }
        } catch (Throwable ignore) { }
        return null;
    }

    private static String refreshLocked(Context ctx, String email, String rt) {
        try {
            JSONObject b = new JSONObject();
            b.put("client_id", APK_CID);
            b.put("client_secret", APK_SECRET);
            b.put("grant_type", "refresh_token");
            b.put("refresh_token", rt);
            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/auth/token").openConnection(java.net.Proxy.NO_PROXY);
            c.setRequestMethod("POST");
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setDoOutput(true);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", APK_UA);
            c.setRequestProperty("X-Client-Id", APK_CID);
            c.setRequestProperty("X-Client-Version", "1.0.0");
            OutputStream o = c.getOutputStream();
            o.write(b.toString().getBytes("UTF-8"));
            o.flush(); o.close();
            int code = c.getResponseCode();
            String body = read(code >= 400 ? c.getErrorStream() : c.getInputStream());
            c.disconnect();
            if (code != 200) {
                if (code == 400 || code == 401) {
                    // 旋转式 refresh_token 已经失效：有密码就用 password signin 救回来
                    try {
                        String pwd = passwordOf(ctx, email);
                        if (pwd != null && pwd.length() >= 6) {
                            JSONObject sj = PoolMaint.pkSigninPwd(email, pwd);
                            if (sj != null && sj.optString("access_token", "").length() > 20) {
                                PoolMaint.saveTokens(ctx, "pikpak", email, sj, pwd);
                                Log.i(TAG, "refresh 失效 → password signin 成功，已换新 token: " + email);
                                return sj.optString("access_token");
                            }
                        }
                    } catch (Throwable ignore) { }
                    if (email != null && DEAD_ACCOUNTS.add(email)) {
                        Log.w(TAG, "refresh " + code + " 账号 refresh_token 失效，已标记不再重试: "
                                + email);
                        // 必须写回文件：pikpakAlive() 靠 token_valid 判断活号数量，
                        // 不改文件就会一直以为还有 9 个活号，永远不触发补号。
                        try {
                            com.coretools.magnet.TokenStore.markInvalid(ctx, "pikpak", email);
                        } catch (Throwable ignore) { }
                    }
                } else {
                    Log.w(TAG, "refresh " + code + " " + cut(body));
                }
                return null;
            }
            JSONObject j = new JSONObject(body);
            String at = j.optString("access_token", "");
            if (at.length() < 20) return null;
            TokenStore.save(ctx, "pikpak", email, at, j.optString("refresh_token", ""));
            return at;
        } catch (Throwable t) { Log.w(TAG, "refresh err " + t); return null; }
    }

    // ---------------- 离线 + 列文件 ----------------

    private static List<Item> doResolve(String tok, String dev, String freeStr, String magnet,
                                          Listener l, String email) throws Exception {
        List<Item> out = new ArrayList<Item>();
        JSONObject body = new JSONObject();
        body.put("kind", "drive#file");
        body.put("upload_type", "UPLOAD_TYPE_URL");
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
        body.put("url", u);
        body.put("folder_type", "DOWNLOAD");
        body.put("parent_id", "");

        String uid = PkSign.userIdOf(tok);
        String act = "POST:/drive/v1/files";
        Resp add = null;
        for (int attempt = 0; attempt < 2; attempt++) {
            String cap = PkSign.tokenFor(act, tok, uid);
            Resp r = http("POST", API + "/drive/v1/files?client_id=" + CID, tok, dev, cap, body.toString());
            Log.i(TAG, "offline add action=" + act + " cap=" + (cap == null ? 0 : cap.length())
                    + " code=" + r.code + " body=" + cut(r.body));
            add = r;
            if (r.code == 200) break;
            // 401 unauthenticated：sessions() 里 about 刚验证过是 200，
            // 但 create 前 token 会被 refresh_token 轮换顶掉（并发刷新）。
            // 这里再刷一次，用新 token 重试，不要直接把号判死。
            if (r.code == 401 && attempt == 0 && email != null) {
                String fresh = refresh(com.coretools.magnet.LiveTask.appCtx, email, null);
                if (fresh != null && fresh.length() > 20) {
                    tok = fresh;
                    Log.i(TAG, "401 后刷新 token 重试 " + email);
                    continue;
                }
            }
            if (!r.body.contains("captcha_invalid")) break;   // 不是 captcha 问题就别浪费次数
        }
        if (add == null || add.code != 200) {
            String why = add == null ? "" : add.body;
            if (why.contains("captcha_invalid"))
                throw new RuntimeException("pikpak 要求人机验证（风控），这条线路提不了离线：换 terabox，或勾「只下选中」用本地 BT");
            if (why.contains("task_daily_create_limit")) {
                throw new RuntimeException("日限额用尽（换号）");
            }
            if (why.contains("file_space_not_enough")) {
                long f = 0;
                try { f = Long.parseLong(freeStr); } catch (Throwable ignore) { }
                throw new RuntimeException(String.format("pikpak 云端空间不够：这个号只剩 %.1f GB，免费号总共 6 GB。先清云端，或换条线路",
                        f / 1073741824.0));
            }
            throw new RuntimeException("离线提交失败 code=" + (add == null ? -1 : add.code));
        }
        l.onStage("已提交离线任务，等待云端解析…");

        long deadline = System.currentTimeMillis() + 240000L;
        String rootId = null;
        int tick = 0;
        while (System.currentTimeMillis() < deadline) {
            if (cancelled()) {
                Log.w(TAG, "resolve aborted (不秒传，已判死)");
                throw new RuntimeException("不秒传：云端解析超时，这条线路判死");
            }
            String capT = PkSign.tokenFor("GET:/drive/v1/tasks", tok, uid);
            Resp t = http("GET", API + "/drive/v1/tasks?type=offline&limit=100&with=reference_resource"
                    + "&client_id=" + CID, tok, dev, capT, null);
            if (t != null && t.code == 200) {
                rootId = findTask(t.body, magnet);
                if (rootId != null) break;
                if (tick++ % 2 == 0) Log.i(TAG, "tasks " + summary(t.body));
            } else {
                Log.i(TAG, "tasks code=" + (t == null ? -1 : t.code) + " body=" + cut(t == null ? "" : t.body));
                if (t != null && t.code == 401 && email != null) {
                    // access_token 在等待期间被轮换/失效：刷新后续用，别让整轮解析因 401 空转
                    String fresh = refresh(com.coretools.magnet.LiveTask.appCtx, email, null);
                    if (fresh != null && fresh.length() > 20) {
                        tok = fresh;
                        uid = PkSign.userIdOf(tok);
                        Log.i(TAG, "tasks 401 → refresh token 重试 " + email);
                        continue;
                    }
                }
                if (t != null && t.body != null && t.body.contains("captcha_invalid"))
                    throw new RuntimeException("pikpak 查询任务时也被风控（captcha_invalid），已停止等待");
            }
            // 29.37：取消响应慢（读超时 20s + 一次 sleep 3s 才回到循环头的 cancelled 检查）→ 拆成小步
            for (int zz = 0; zz < 10; zz++) {
                if (cancelled()) throw new RuntimeException("已取消（等待云端解析中）");
                Thread.sleep(300);
            }
            l.onStage("云端解析中…");
        }
        if (rootId == null) return out;

        return collect(tok, dev, uid, rootId);
    }

    /** 把一个云端任务/文件夹展开成可下载的文件列表。 */
    /**
     * 云端列表可能没列全（实测：离线任务刚完成时 collect 到 1 个 jpeg，
     * 十几分钟后再 collect 是 15 个，选中的 mp4 才出现）。
     * 条目数 < 预览时的 sel_total 就等 2s 重拉，最多 5 次。
     */
    private static List<Item> collect(String tok, String dev, String uid, String rootId) {
        List<Item> out = collectRaw(tok, dev, uid, rootId);
        // 只有本次按名字选了文件（sel_names 非空）才等“列表凑够 sel_total”。
        // 否则 sel_total 是上一个别的任务的陈旧值（实测 10），而这个种子云端实际只有 4 个文件，
        // 会永远 “云端列表不全 4/10” 重拉 5 次 → 下载一直 0 B。
        int want = 0;
        try {
            int[] pkSel2 = Settings.selectedFiles();
            if (pkSel2 != null && pkSel2.length > 0) want = pkSel2.length;   // url.files 生效后云端只有选中文件
            else if (Settings.selectedNames(null).length() > 0) want = Settings.selectedTotal();
        } catch (Throwable ignore) { }
        int tries = 0;
        while (want > 0 && out.size() < want && tries < 5) {
            tries++;
            Log.i(TAG, "[collect] 云端列表不全 " + out.size() + "/" + want
                    + "，2s 后重拉 #" + tries);
            try { Thread.sleep(2000); } catch (InterruptedException ie) {
                Thread.currentThread().interrupt(); break;
            }
            out = collectRaw(tok, dev, uid, rootId);
        }
        if (want > 0 && out.size() < want)
            Log.w(TAG, "[collect] 重拉后仍不全 " + out.size() + "/" + want + "（按现有条目匹配）");
        return out;
    }

    private static List<Item> collectRaw(String tok, String dev, String uid, String rootId) {
        List<Item> out = new ArrayList<Item>();
        List<String> ids = new ArrayList<String>();
        String capF = PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
        Resp info = http("GET", API + "/drive/v1/files/" + rootId + "?usage=FETCH&_magic=2021&client_id=" + CID,
                tok, dev, capF, null);
        String kind = "drive#file";
        if (info != null && info.code == 200) {
            try { kind = new JSONObject(info.body).optString("kind", "drive#file"); } catch (Throwable ignore) { }
        }
        if ("drive#folder".equals(kind)) {
            Resp kids = http("GET", API + "/drive/v1/files?parent_id=" + rootId + "&limit=100&client_id=" + CID,
                    tok, dev, PkSign.tokenFor("GET:/drive/v1/files", tok, uid), null);
            if (kids != null && kids.code == 200) {
                try {
                    JSONArray arr = new JSONObject(kids.body).optJSONArray("files");
                    if (arr != null) for (int i = 0; i < arr.length(); i++) {
                        JSONObject k = arr.optJSONObject(i);
                        if (k != null && "drive#file".equals(k.optString("kind", ""))) {
                            String fid = k.optString("id", "");
                            if (fid.length() > 0) ids.add(fid);
                        }
                    }
                } catch (Throwable ignore) { }
            }
        }
        if (ids.isEmpty()) ids.add(rootId);
        // 诊断：云端这个任务的根是 file 还是 folder、folder 下有多少子文件
        try {
            StringBuilder dbg = new StringBuilder();
            for (String x : ids) dbg.append(x).append(',');
            Log.i(TAG, "[collect] root=" + rootId + " kind=" + kind + " ids=" + ids.size()
                    + " ids=" + dbg);
        } catch (Throwable ignore) { }

        for (String fid : ids) {
            Resp fl = http("GET", API + "/drive/v1/files/" + fid + "?usage=FETCH&_magic=2021&client_id=" + CID,
                    tok, dev, PkSign.tokenFor("GET:/drive/v1/files", tok, uid), null);
            if (fl == null || fl.code != 200) continue;
            try {
                JSONObject o = new JSONObject(fl.body);
                Item it = new Item();
                it.id = fid;
                it.name = o.optString("name", fid);
                it.size = o.optLong("size", 0);
                JSONArray medias = o.optJSONArray("medias");
                if (medias != null && medias.length() > 0) {
                    JSONObject m0 = medias.optJSONObject(0);
                    if (m0 != null) {
                        JSONObject link = m0.optJSONObject("link");
                        if (link != null) it.url = link.optString("url", "");
                    }
                }
                if (it.url.length() == 0) it.url = o.optString("web_content_link", "");
                if (it.url.length() > 0) out.add(it);
                else Log.i(TAG, "[collect] 跳过无直链的项 name=" + it.name
                        + " size=" + it.size + " id=" + it.id);
            } catch (Throwable ignore) { }
        }
        try {
            StringBuilder nb = new StringBuilder();
            for (Item it : out) nb.append(it.name).append("=").append(it.size).append(" | ");
            Log.i(TAG, "[collect] items=" + out.size() + " " + nb);
        } catch (Throwable ignore) { }
        return out;
    }

    /** tasks 概要：条数 + 每条 phase / file_id / params.url 前 60 字。 */
    private static String summary(String body) {
        try {
            JSONArray tasks = new JSONObject(body).optJSONArray("tasks");
            if (tasks == null) return "no tasks field: " + cut(body);
            StringBuilder b = new StringBuilder("n=" + tasks.length());
            for (int i = 0; i < Math.min(tasks.length(), 3); i++) {
                JSONObject t = tasks.optJSONObject(i);
                if (t == null) continue;
                JSONObject p = t.optJSONObject("params");
                b.append(" [").append(t.optString("phase", "?"))
                        .append(" id=").append(t.optString("file_id", ""))
                        .append(" url=").append(p == null ? "" : cut(p.optString("url", "")))
                        .append("]");
            }
            return b.toString();
        } catch (Throwable t) { return "parse err " + cut(body); }
    }

    private static String cut(String s) {
        if (s == null) return "";
        return s.length() > 200 ? s.substring(0, 200) : s;
    }

    /** magnet 里的 infohash（40 位小写 hex），取不到回空串。 */
    public static String hexOf(String magnet) {
        try {
            if (magnet == null) return "";
            int i = magnet.toLowerCase().indexOf("btih:");
            if (i < 0) return "";
            String h = magnet.substring(i + 5);
            int cut = h.indexOf('&');
            if (cut > 0) h = h.substring(0, cut);
            h = h.trim();
            if (h.length() == 40) return h.toLowerCase();
            if (h.length() == 32) return base32Hex(h);
            return "";
        } catch (Throwable t) { return ""; }
    }

    /** base32(RFC4648, 无填充) → 40 位 hex。 */
    private static String base32Hex(String s) {
        final String A = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
        StringBuilder bits = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            int v = A.indexOf(Character.toUpperCase(s.charAt(i)));
            if (v < 0) return "";
            bits.append(String.format("%5s", Integer.toBinaryString(v)).replace(' ', '0'));
        }
        StringBuilder hex = new StringBuilder();
        for (int i = 0; i + 4 <= bits.length(); i += 4) {
            hex.append(Integer.toHexString(Integer.parseInt(bits.substring(i, i + 4), 2)));
        }
        return hex.length() >= 40 ? hex.substring(0, 40) : "";
    }

    /** 在某个账号上找已完成的同种子任务，返回 file_id。 */
    private static String findDoneOn(String tok, String hex) {
        try {
            String cap = PkSign.tokenFor("GET:/drive/v1/tasks", tok, PkSign.userIdOf(tok));
            // 这里是「有没有已完成任务」的预检查，不该阻塞主流程：用 8s 短超时，
            // 慢/超时就当没有，直接进入真正的提交。
            Resp r = httpQuick("GET", API + "/drive/v1/tasks?type=offline&limit=100&with=reference_resource"
                    + "&client_id=" + CID, tok, PkSign.deviceId(), cap, null, 8000);
            if (r == null || r.code != 200) return null;
            String fid = findDoneTask(r.body, hex);
            if (fid == null) return null;
            // 29.62：任务表里 COMPLETE ≠ 文件还在。试提交残留/被删过的文件会留下
            // “已完成”任务记录 → 选路误判“可直接复用”，选中后下载才失败。
            // 这里再验一次 file 本身存在；查询失败保守按存在处理（不因网络抖动误杀）。
            if (!fileExists(tok, fid)) return null;
            return fid;
        } catch (Throwable t) { return null; }
    }

    /** file 详情接口 200 = 文件还在。失败保守返回 true（网络问题不当成文件没了）。 */
    private static boolean fileExists(String tok, String fid) {
        try {
            String cap = PkSign.tokenFor("GET:/drive/v1/files/" + fid, tok, PkSign.userIdOf(tok));
            Resp r = httpQuick("GET", API + "/drive/v1/files/" + fid + "?client_id=" + CID,
                    tok, PkSign.deviceId(), cap, null, 8000);
            return !(r == null || r.code != 200);
        } catch (Throwable t) { return true; }
    }

    /** 找已完成且 infohash 匹配的任务（只认同一个种子，别拿别的任务凑数）。 */
    private static String findDoneTask(String body, String hex) {
        try {
            JSONArray tasks = new JSONObject(body).optJSONArray("tasks");
            if (tasks == null) return null;
            for (int i = 0; i < tasks.length(); i++) {
                JSONObject tk = tasks.optJSONObject(i);
                if (tk == null || !"PHASE_TYPE_COMPLETE".equals(tk.optString("phase", ""))) continue;
                String fid = tk.optString("file_id", "");
                if (fid.length() == 0 && tk.optJSONObject("file") != null) {
                    fid = tk.optJSONObject("file").optString("id", "");
                }
                if (fid.length() == 0) continue;
                JSONObject params = tk.optJSONObject("params");
                String url = params == null ? "" : params.optString("url", "");
                if (hex.equals(hexOf(url))) return fid;
            }
            return null;
        } catch (Throwable t) { return null; }
    }

    private static String findTask(String body, String magnet) {
        try {
            JSONArray tasks = new JSONObject(body).optJSONArray("tasks");
            if (tasks == null) return null;
            String hex = hexOf(magnet);
            for (int i = 0; i < tasks.length(); i++) {
                JSONObject tk = tasks.optJSONObject(i);
                if (tk == null || !"PHASE_TYPE_COMPLETE".equals(tk.optString("phase", ""))) continue;
                String fid = tk.optString("file_id", "");
                if (fid.length() == 0 && tk.optJSONObject("file") != null) {
                    fid = tk.optJSONObject("file").optString("id", "");
                }
                if (fid.length() == 0) continue;
                JSONObject params = tk.optJSONObject("params");
                String url = params == null ? "" : params.optString("url", "");
                if (hex.length() == 40 && hex.equals(hexOf(url))) return fid;
            }
            return null;
        } catch (Throwable t) { return null; }
    }

    /** 把最近 20 分钟内新建的云端文件删掉（测试/临时下载用，免费号只有 6GB）。 */
    /**
     * 按文件名删云端那一份（下载完成 / 取消时用）。
     * PikPak 的 files:batchDelete 是彻底删，不进回收站。
     */
    public static int purgeByName(Context ctx, String name) {
        if (name == null || name.length() < 2) return 0;
        Context c = (ctx != null) ? ctx : com.coretools.magnet.LiveTask.appCtx;
        if (c == null) return 0;
        int removed = 0;
        try {
            String[][] sess = sessions(c);
            if (sess == null) return 0;
            for (String[] one : sess) {
                String tok = one[0];
                String uid = PkSign.userIdOf(tok);
                String cap = PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
                JSONArray ids = new JSONArray();
                // 递归两层：云端文件常在 My Pack/<片名>/ 下面，
                // 只查根目录会一个都匹配不到（实测就是这样删 0 个）。
                java.util.ArrayDeque<String> dirs = new java.util.ArrayDeque<String>();
                dirs.add("");
                int depth = 0;
                while (!dirs.isEmpty() && depth < 3) {
                    int n = dirs.size();
                    for (int q = 0; q < n; q++) {
                        String parent = dirs.poll();
                        String c2 = PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
                        Resp r = http("GET", API + "/drive/v1/files?limit=100&parent_id="
                                + (parent == null ? "" : parent) + "&client_id=" + CID,
                                tok, PkSign.deviceId(), c2, null);
                        if (r == null || r.code != 200) continue;
                        JSONArray arr = new JSONObject(r.body).optJSONArray("files");
                        if (arr == null) continue;
                        for (int i = 0; i < arr.length(); i++) {
                            JSONObject f = arr.optJSONObject(i);
                            if (f == null) continue;
                            String nm = f.optString("name", "");
                            String id = f.optString("id", "");
                            boolean isDir = "drive#folder".equals(f.optString("kind", ""));
                            if (id.length() == 0) continue;
                            // 29.44：实测 4 个号里 batchTrash 报 ok=true 但条目仍在 —— 因为之前对文件
                            // 传的是 parent_id（多数就是 My Pack 系统目录，删不动）。改成：文件/文件夹
                            // 命中就用自身的 id（跟手动清残留时用的 id 一样，手动这样能清掉）。
                            boolean nameHit = nm.length() > 0
                                    && (nm.contains(name) || name.contains(stripExtOf(nm))
                                        || normAlnum(nm).contains(normAlnum(name))
                                        || normAlnum(name).contains(normAlnum(nm)));
                            if (isDir) {
                                if (nameHit) ids.put(id);
                                dirs.add(id);
                                continue;
                            }
                            if (nameHit) ids.put(id);
                        }
                    }
                    depth++;
                }
                if (ids.length() == 0) continue;
                JSONObject body = new JSONObject();
                body.put("ids", ids);
                // 29.64：29.43 曾改成 batchTrash——但实测 batchTrash 只移回收站，回收站仍占
                // 6GB 配额（usage_in_trash 涨到 5GB+，号池全满 → 1.9GB 种子离线任务
                // "Storage space is not enough"）。29.44 已把 ids 从 parent_id 换成文件自身 id，
                // 那时的 batchDelete"报 ok 但文件仍在"根因是传错 id。这里改回 batchDelete 永久删。
                String dcap = PkSign.tokenFor("POST:/drive/v1/files:batchDelete", tok, uid);
                Resp d = http("POST", API + "/drive/v1/files:batchDelete",
                        tok, PkSign.deviceId(), dcap, body.toString());
                boolean ok = d != null && !d.body.contains("\"error_code\"");
                Log.i(TAG, "purgeByName " + ids.length() + " ok=" + ok
                        + " resp=" + (d == null ? "-" : d.body.substring(0, Math.min(80, d.body.length()))));
                if (ok) removed += ids.length();
            }
        } catch (Throwable t) {
            Log.w(TAG, "purgeByName " + t);
        }
        return removed;
    }

    private static String normAlnum(String s) {
        if (s == null) return "";
        // 29.48：PikPak 重名会自动加 "(1)"（实测 Safety.Last...H264(1).AAC-RARBG.mp4），
        // 与 dn / 选名对不上 → 归一化前先去掉 "(数字)"。
        s = s.replaceAll("\\(\\d+\\)", "");
        StringBuilder b = new StringBuilder();
        String t = s.toLowerCase(java.util.Locale.ROOT);
        for (int i = 0; i < t.length(); i++) {
            char ch = t.charAt(i);
            if ((ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9')) b.append(ch);
        }
        return b.toString();
    }

    private static String stripExtOf(String n) {
        int i = n.lastIndexOf('.');
        return i > 0 ? n.substring(0, i) : n;
    }

    public static void purgeRecent(Context ctx) {
        try {
            String[][] sess = sessions(ctx);
            if (sess == null) return;
            long cut = System.currentTimeMillis() - 20 * 60 * 1000L;
            for (String[] one : sess) {
                String tok = one[0];
                String uid = PkSign.userIdOf(tok);
                String dev = PkSign.deviceId();
                String cap = PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
                Resp root = http("GET", API + "/drive/v1/files?limit=100&parent_id=&client_id=" + CID, tok, dev, cap, null);
                if (root == null || root.code != 200) continue;
                List<String> parents = new ArrayList<String>();
                try {
                    JSONArray arr = new JSONObject(root.body).optJSONArray("files");
                    if (arr != null) for (int i = 0; i < arr.length(); i++) {
                        JSONObject f = arr.optJSONObject(i);
                        if (f == null) continue;
                        if ("drive#folder".equals(f.optString("kind"))) parents.add(f.optString("id"));
                        else if (recent(f, cut)) parents.add("FILE:" + f.optString("id"));
                    }
                } catch (Throwable ignore) { }
                for (String pid : parents) {
                    if (pid.startsWith("FILE:")) { delOne(tok, uid, pid.substring(5)); continue; }
                    String cap2 = PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
                    Resp kids = http("GET", API + "/drive/v1/files?parent_id=" + pid + "&limit=100&client_id=" + CID,
                            tok, dev, cap2, null);
                    if (kids == null || kids.code != 200) continue;
                    try {
                        JSONArray arr = new JSONObject(kids.body).optJSONArray("files");
                        if (arr != null) for (int i = 0; i < arr.length(); i++) {
                            JSONObject k = arr.optJSONObject(i);
                            if (k != null && "drive#file".equals(k.optString("kind")) && recent(k, cut))
                                delOne(tok, uid, k.optString("id"));
                        }
                    } catch (Throwable ignore) { }
                }
                Log.i(TAG, "purge recent done");
            }
        } catch (Throwable t) { Log.w(TAG, "purgeRecent " + t); }
    }

    private static boolean recent(JSONObject f, long cut) {
        try {
            String ct = f.optString("created_time", "");
            if (ct.length() < 19) return false;
            java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US);
            return fmt.parse(ct.substring(0, 19)).getTime() > cut;
        } catch (Throwable t) { return false; }
    }

    private static void delOne(String tok, String uid, String fid) {
        try {
            String cap = PkSign.tokenFor("POST:/drive/v1/files:batchDelete", tok, uid);
            JSONObject b = new JSONObject();
            JSONArray ids = new JSONArray();
            ids.put(fid);
            b.put("ids", ids);
            Resp r = http("POST", API + "/drive/v1/files:batchDelete", tok, PkSign.deviceId(), cap, b.toString());
            Log.i(TAG, "purge " + fid + " code=" + (r == null ? -1 : r.code));
        } catch (Throwable ignore) { }
    }

    // ---------------- 下载选中文件 ----------------    // ---------------- 下载选中文件 ----------------

    public interface Dl {
        void onProgress(String name, long done, long total);
        void onDone(File dir);
        void onError(String m);
    }

    /** 逐个下（每个文件 3 线程 Range），下完通知。 */
    /** 从下载项里推导违规缓存 key（download 拿不到 magnet）。 */
    static final class DlHash {
        static String of(List<Item> files) {
            try {
                if (files == null || files.isEmpty()) return "";
                Item it = files.get(0);
                return it == null ? "" : (it.id == null ? "" : it.id);
            } catch (Throwable t) { return ""; }
        }
    }

    public static void download(final android.content.Context ctx, final List<Item> files, final File dir, final Dl l) {
        if (!Net.allowedNow(ctx)) {
            LiveTask.finish();
            l.onError("已开启「仅 Wi-Fi 下载」，当前是移动网络");
            TaskStore.addFailed(ctx, "pikpak", "云端选文件", "仅 Wi-Fi 限制");
            return;
        }
        new Thread(new Runnable() {
            public void run() {
                try {
                    if (!dir.exists()) dir.mkdirs();
                    long dlStart = System.currentTimeMillis();
                    LiveTask.start(files.size() + " 个文件");
                    for (Item it : files) {
                        if (LiveTask.cancelled()) {
                            TaskStore.addFailed(ctx, "pikpak", it.name, "已取消");
                            LiveTask.finish();
                            l.onError("已取消");
                            return;
                        }
                        File out = new File(dir, safe(it.name));
                        if (out.exists() && it.size > 0 && out.length() == it.size) continue;
                        fetch(ctx, it, out, l);
                        // 单个大文件下到一半按取消：线程已在块循环里退出，这里收尾并删半截文件
                        if (LiveTask.cancelled()) {
                            try { out.delete(); } catch (Throwable ignore) { }
                            TaskStore.addFailed(ctx, "pikpak", it.name, "已取消");
                            LiveTask.finish();
                            l.onError("已取消");
                            return;
                        }
                    }
                    LiveTask.finish();
                    ProgressNotifier.stop(ctx);
                    // 记一笔历史吞吐，选路下次就能按真实速度排云端线路
                    try {
                        long totalB = 0;
                        if (dir != null && dir.listFiles() != null) {
                            for (File f : dir.listFiles()) totalB += f.length();
                        }
                        RouteStats.record(ctx, "pikpak", totalB,
                                Math.max(1, System.currentTimeMillis() - dlStart), true);
                    } catch (Throwable ignore) { }
                    TaskStore.add(ctx, "pikpak", PubMove.moveAll(ctx, dir));
                    l.onDone(dir);
                } catch (Throwable t) {
                    Log.w(TAG, "dl " + t);
                    String em = String.valueOf(t.getMessage() == null ? t : t.getMessage());
                    // 违规是资源级属性，只有失败信息里才能看到；记下来下次直接跳过这条线
                    try {
                        // key 必须是 infohash，和选路侧的 isBlocked 对齐（原来用 file id，永远命不中）
                        // 用 resolve 时记下的 magnet 算 infohash，和选路侧 isBlocked 对齐
                        RouteViolation.learn(ctx, "pikpak", hexOf(lastMagnet), em);
                    } catch (Throwable ignore) { }
                    LiveTask.finish();
                    ProgressNotifier.stop(ctx);
                    l.onError(em);
                }
            }
        }, "pk-dl").start();
    }

    /** 直链过期/失效后按 file_id 重新拿直链：下载断连/403 时调用，别死磕旧 url（会无限重下）。 */
    public static String refreshUrl(final android.content.Context ctx, final String fileId) {
        try {
            if (fileId == null || fileId.length() == 0) return null;
            String[][] sess = sessions(ctx);
            if (sess == null || sess.length == 0) return null;
            for (String[] s : sess) {
                String tok = s.length > 0 ? s[0] : null;
                if (tok == null || tok.length() < 20) continue;
                String uid = PkSign.userIdOf(tok);
                String cap = PkSign.tokenFor("GET:/drive/v1/files", tok, uid);
                Resp r = http("GET", API + "/drive/v1/files/"
                        + java.net.URLEncoder.encode(fileId, "UTF-8")
                        + "?usage=FETCH&_magic=2021&client_id=" + CID, tok,
                        s.length > 1 ? s[1] : PkSign.deviceId(), cap, null);
                if (r == null || r.code != 200 || r.body == null) continue;
                org.json.JSONObject fo = new org.json.JSONObject(r.body);
                org.json.JSONArray medias = fo.optJSONArray("medias");
                if (medias != null && medias.length() > 0) {
                    org.json.JSONObject m0 = medias.optJSONObject(0);
                    org.json.JSONObject link = m0 == null ? null : m0.optJSONObject("link");
                    if (link != null) {
                        String u = link.optString("url", "");
                        if (u.length() > 0) return u;
                    }
                }
                String wcl = fo.optString("web_content_link", "");
                if (wcl.length() > 0) return wcl;
            }
        } catch (Throwable t) { Log.w(TAG, "refreshUrl " + t); }
        return null;
    }

    private static void fetch(final android.content.Context ctx, final Item it, final File out, Dl l) throws Exception {
        long size = it.size;
        // 实测（SpeedLab，同一官方直链，10s）：
        //   1 线程 0.84MB/s → 3 线程 2.52 → 4 线程 3.36 → 6 线程 4.69 → 8 线程 5.03（拐点）→ 12 线程 4.80（反降）
        // 单流被运营商限速 ~838KB/s，加到 8 条连接刚好吃满；每段也要够长（<16MB 会饿死线程）
        // 实测补充（SpeedLab.duel，各 100MB）：3 线程 4.18MB/s，8 线程只有 3.42MB/s——
        // 8 线程时每段 12.5MB，线程很快撞段尾干等，连接开销还摊进去了。
        // 所以按「每段至少 32MB」定线程数，而不是无脑加：
        long segMin = size >= (64L << 20) ? (32L << 20) : (8L << 20);
        int threads = (int) Math.max(1, Math.min(8, size / segMin));
        long part = size / threads + 1;
        java.util.List<long[]> segs = new java.util.ArrayList<long[]>();
        for (int i = 0; i < threads; i++) {
            long s0 = i * part, e0 = Math.min(size - 1, s0 + part - 1);
            if (s0 > e0) break;
            segs.add(new long[]{s0, e0, 0});
        }
        // ---- 断点续传：每段已下字节记在 out.seg（进程被杀/重启后接着下，不从头来）----
        final java.io.File segFile = new java.io.File(out.getPath() + ".seg");
        boolean resumed = false;
        if (out.exists() && out.length() > 0 && segFile.exists()) {
            try {
                java.io.FileInputStream si = new java.io.FileInputStream(segFile);
                java.io.ByteArrayOutputStream sb0 = new java.io.ByteArrayOutputStream();
                byte[] b0 = new byte[8192]; int n0;
                while ((n0 = si.read(b0)) > 0) sb0.write(b0, 0, n0);
                si.close();
                org.json.JSONObject jo = new org.json.JSONObject(sb0.toString("UTF-8"));
                if (jo.optLong("size", -1) == size) {
                    org.json.JSONArray ja = jo.optJSONArray("segs");
                    if (ja != null && ja.length() == segs.size()) {
                        for (int i = 0; i < segs.size(); i++) {
                            org.json.JSONArray a = ja.optJSONArray(i);
                            long len = segs.get(i)[1] - segs.get(i)[0] + 1;
                            long d0 = a == null ? 0 : a.optLong(2, 0);
                            if (d0 < 0 || d0 > len) d0 = 0;
                            segs.get(i)[2] = d0;
                        }
                        resumed = true;
                    }
                }
            } catch (Throwable ignore) { }
        }
        if (!resumed) {
            for (long[] sg : segs) sg[2] = 0;
            RandomAccessFile raf = new RandomAccessFile(out, "rw");
            try { raf.setLength(0); } catch (Throwable ignore) { }
            raf.close();
        }
        final java.util.List<long[]> fsegs = segs;
        final long fsize = size;
        final String[] err = new String[1];
        saveSeg(segFile, fsize, fsegs);
        List<Thread> ts = new ArrayList<Thread>();
        for (int i = 0; i < segs.size(); i++) {
            final int segIdx = i;
            Thread t = new Thread(new Runnable() {
                public void run() {
                    try {
                        long[] sg = fsegs.get(segIdx);
                        final long start, end;
                        synchronized (fsegs) { start = sg[0] + sg[2]; end = sg[1]; }
                        if (start > end) return;   // 这一段上次已下完
                        HttpURLConnection c = (HttpURLConnection) new URL(it.url).openConnection();
                        c.setRequestProperty("User-Agent", UA);
                        c.setRequestProperty("Range", "bytes=" + start + "-" + end);
                        c.setConnectTimeout(20000);
                        c.setReadTimeout(60000);
                        int code = c.getResponseCode();
                        if (code != 206) {
                            err[0] = "服务器不支持分段下载（HTTP " + code + "）";
                            try { c.disconnect(); } catch (Throwable ignore) { }
                            return;
                        }
                        InputStream in = c.getInputStream();
                        RandomAccessFile f = new RandomAccessFile(out, "rw");
                        f.seek(start);
                        byte[] buf = new byte[65536];
                        long pos = start;
                        long lastSave = System.currentTimeMillis();
                        int n;
                        while ((n = in.read(buf)) > 0) {
                            if (LiveTask.cancelled()) {
                                try { f.close(); } catch (Throwable ignore) { }
                                try { in.close(); } catch (Throwable ignore) { }
                                try { c.disconnect(); } catch (Throwable ignore) { }
                                return;
                            }
                            if (pos + n > end + 1) n = (int) (end + 1 - pos);   // 别写过界
                            if (n <= 0) break;
                            f.write(buf, 0, n);
                            pos += n;
                            long totalNow;
                            synchronized (fsegs) {
                                sg[2] += n;
                                totalNow = 0;
                                for (long[] x : fsegs) totalNow += x[2];
                            }
                            LiveTask.progress(it.name, totalNow, fsize, 0);
                            ProgressNotifier.update(ctx, it.name, totalNow, fsize);
                            l.onProgress(it.name, totalNow, fsize);
                            long now = System.currentTimeMillis();
                            if (now - lastSave > 1000L) { lastSave = now; saveSeg(segFile, fsize, fsegs); }
                        }
                        f.close();
                        in.close();
                        c.disconnect();
                    } catch (Throwable e) {
                        err[0] = String.valueOf(e.getMessage() == null ? e : e.getMessage());
                    }
                }
            });
            ts.add(t);
            t.start();
        }
        for (Thread t : ts) t.join();
        if (err[0] != null) throw new Exception(err[0]);
        if (size > 0 && out.length() != size) throw new Exception("大小不一致 " + out.length() + "/" + size);
        try { segFile.delete(); } catch (Throwable ignore) { }
    }

    /** 存分段的已下字节（.seg），原子替换写入；进程被杀后可续。 */
    private static void saveSeg(java.io.File f, long size, java.util.List<long[]> segs) {
        synchronized (segs) {
            try {
                org.json.JSONObject o = new org.json.JSONObject();
                o.put("size", size);
                org.json.JSONArray ja = new org.json.JSONArray();
                for (long[] sg : segs) {
                    org.json.JSONArray a = new org.json.JSONArray();
                    a.put(sg[0]); a.put(sg[1]); a.put(sg[2]);
                    ja.put(a);
                }
                o.put("segs", ja);
                byte[] b = o.toString().getBytes("UTF-8");
                java.io.File tmp = new java.io.File(f.getPath() + ".tmp");
                java.io.FileOutputStream fo = new java.io.FileOutputStream(tmp);
                fo.write(b); fo.flush(); fo.close();
                tmp.renameTo(f);
            } catch (Throwable ignore) { }
        }
    }

    private static String safe(String name) {
        String n = name == null ? "file" : name.replace('/', '_').replace('\\', '_');
        return n.length() > 120 ? n.substring(n.length() - 120) : n;
    }

    // ---------------- HTTP ----------------

    private static final class Resp {
        int code;
        String body;
    }

    /** 同 http，但可指定超时；用于不该拖慢主流程的预检查。 */
    private static Resp httpQuick(String method, String url, String tok, String dev,
                                   String cap, String body, int timeoutMs) {
        Resp r = new Resp();
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
            c.setRequestMethod(method);
            c.setConnectTimeout(Math.min(timeoutMs, 8000));
            c.setReadTimeout(timeoutMs);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Authorization", "Bearer " + tok);
            c.setRequestProperty("X-Client-Id", CID);
            c.setRequestProperty("X-Client-Version", CVER);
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
            if (dev != null && dev.length() > 0) c.setRequestProperty("X-Device-Id", dev);
            if (cap != null && cap.length() > 0) c.setRequestProperty("X-Captcha-Token", cap);
            int code = c.getResponseCode();
            r.code = code;
            java.io.InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            r.body = read(in);
            c.disconnect();
        } catch (Throwable t) {
            r.code = -1;
            r.body = "err " + t;
        }
        return r;
    }

    private static Resp http(String method, String url, String tok, String dev, String cap, String body) {
        Resp r = new Resp();
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection(java.net.Proxy.NO_PROXY);
            c.setRequestMethod(method);
            c.setConnectTimeout(20000);
            c.setReadTimeout(30000);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Authorization", "Bearer " + tok);
            c.setRequestProperty("X-Client-Id", CID);
            c.setRequestProperty("X-Client-Version", CVER);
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
            if (dev != null && dev.length() > 0) c.setRequestProperty("X-Device-Id", dev);
            if (cap != null && cap.length() > 0) c.setRequestProperty("X-Captcha-Token", cap);
            if (body != null) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", "application/json");
                OutputStream o = c.getOutputStream();
                o.write(body.getBytes("UTF-8"));
                o.flush(); o.close();
            }
            r.code = c.getResponseCode();
            InputStream in = r.code >= 400 ? c.getErrorStream() : c.getInputStream();
            r.body = read(in);
        } catch (Throwable t) {
            r.code = -1;
            r.body = "err " + t;
        } finally { if (c != null) c.disconnect(); }
        return r;
    }

    private static String read(InputStream in) {
        if (in == null) return "";
        try {
            ByteArrayOutputStream b = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            in.close();
            return new String(b.toByteArray(), "UTF-8");
        } catch (Throwable t) { return ""; }
    }

    public static String human(long b) {
        if (b >= 1L << 30) return String.format("%.2f GB", b / 1073741824.0);
        if (b >= 1L << 20) return String.format("%.1f MB", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + " KB";
        return b + " B";
    }
}
