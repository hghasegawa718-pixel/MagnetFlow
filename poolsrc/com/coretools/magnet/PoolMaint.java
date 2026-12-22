package com.coretools.magnet;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.util.Log;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.util.HashMap;
import java.io.InputStreamReader;
import java.io.BufferedReader;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.lang.reflect.Constructor;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.net.HttpURLConnection;
import java.net.InetSocketAddress;
import java.net.Proxy;
import java.net.URL;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 号池维护：体检 + 清死号 + 补号，四条线路统一。
 * - pikpak：captcha/init 用「签名绑定的 device」取 token，再查 about（修掉 code=9 误报）
 * - terabox：/api/quota 探活
 * - torbox：/v1/api/user/me 探活
 * - seedr：密码登录探活；VPN 下不做 Turnstile 注册
 */
public final class PoolMaint {
    private static final String TAG = "PoolMaint";
    private static final String[] LINES = {"pikpak", "terabox", "torbox", "seedr", "cilizhai"};
    /** torbox 的 Supabase 匿名 key（role=anon，ref=bejxftknnkoegtteuzs）。注册接口必须带。 */
    private static final String TORBOX_SUPABASE_ANON =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJlanhmeXRrbm5rb2VndHRldXpzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MjkxMjgzMzAsImV4cCI6MjA0NDcwNDMzMH0.vIQWcZuN6Nx3DnkmsWLK25J8BM3TTA_8Tb4GoK99MqM";
    /** 原设计：pikpak 维持 8 个号，6GB 免费额度用完就轮换下一个。 */
    private static int target(String line) {
        if ("pikpak".equals(line)) {
            // 目标可调：pikpak 风控严的时候别硬补到 8
            return sCtx == null ? 4 : Settings.pikpakTarget(sCtx);
        }
        if ("terabox".equals(line)) return 4;
        if ("seedr".equals(line)) return 4;
        if ("cilizhai".equals(line)) return 1;
        if ("torbox".equals(line)) return 12;  // 免费层每号每日加种配额极低，轮换池要大
        return 2;
    }

    // pikpak 体检常量（签名与 device 强绑定）
    private static final String PK_CLIENT = "YUMx5nI8ZU8Ap8pm";
    private static final String PK_SIGN_DEV = "43edbe5f0e774d20a6658710b23ea5b4";
    private static final String PK_SIGN = "1.a4b9a26a72d72163ca96fe89051ff0eb";
    private static final String PK_SIGN_TS = "1796723984813";   // 占位，实际用动态值
    private static final String PK_UA = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak";
    // PC 桌面客户端 UA：MainWindow + Electron 串。纯浏览器 UA 会被反爬 403 error_code:7。
    static final String PC_UA =
            "MainWindow Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) PikPak/2.16.1.5956 Chrome/150.0.7871.250 "
                    + "Electron/43.8.6 Safari/537.36";

    private static volatile boolean sRegionBlocked;
    /** 本轮被跳过的线路（网络不通/区域受限），写进状态给界面看。 */
    private static final java.util.LinkedHashMap<String, String> SKIPPED = new java.util.LinkedHashMap<String, String>();
    private static volatile Context sCtx;
    private static final StringBuilder BUF = new StringBuilder();
    private static final java.util.LinkedHashMap<String, String> STATUS = new java.util.LinkedHashMap<String, String>();
    /** 一轮只取一次 captcha_token（按账号重复取会被判 error_code=10 太频繁）。 */
    private static String sCap;
    private static long sCapTs;
    private static long sCapBlockedUntil;
    private static final long CAP_TTL = 5 * 60 * 1000L;
    private static final long CAP_BLOCK = 10 * 60 * 1000L;
    private static final java.util.concurrent.atomic.AtomicBoolean RUNNING = new java.util.concurrent.atomic.AtomicBoolean();

    /** 给自检用的只读快照。 */
    public static java.util.Map<String, String> statusSnapshot(Context ctx) {
        java.util.LinkedHashMap<String, String> out = new java.util.LinkedHashMap<String, String>();
        try {
            File f = new File(ctx.getFilesDir(), "poolstatus.json");
            if (f.exists()) {
                byte[] b = new byte[(int) f.length()];
                java.io.FileInputStream in = new java.io.FileInputStream(f);
                int n = in.read(b);
                in.close();
                org.json.JSONObject o = new org.json.JSONObject(new String(b, 0, n, "UTF-8"));
                java.util.Iterator<String> it = o.keys();
                while (it.hasNext()) {
                    String k = it.next();
                    out.put(k, o.optString(k, ""));
                }
            }
        } catch (Throwable ignore) { }
        return out;
    }

    public static boolean isRunning() {
        return RUNNING.get();
    }

    /** refill=false 只体检+清死号；true 再补号。 */
    public static void runAll(final Context ctx, final boolean mayRefill) {
        runAll(ctx, mayRefill, null);
    }

    /** true 表示已接收，回调在本轮收尾后执行一次；false 表示没有启动，不回调。 */
    public static boolean runAll(final Context ctx, final boolean mayRefill, final Runnable onComplete) {
        if (ctx == null || !RUNNING.compareAndSet(false, true)) return false;
        try {
            final Context app = ctx.getApplicationContext();
            new Thread(new Runnable() {
                public void run() {
                    try {
                        runCycle(app, mayRefill);
                    } catch (Throwable t) {
                        Log.w(TAG, "cycle failed: " + t.getClass().getSimpleName());
                    } finally {
                        RUNNING.set(false);
                        if (onComplete != null) {
                            try { onComplete.run(); }
                            catch (Throwable t) { Log.w(TAG, "completion callback failed"); }
                        }
                    }
                }
            }, "pool-maint").start();
            return true;
        } catch (Throwable t) {
            RUNNING.set(false);
            Log.w(TAG, "start failed: " + t.getClass().getSimpleName());
            return false;
        }
    }

    private static void runCycle(final Context ctx, boolean mayRefill) {
        BUF.setLength(0);
        STATUS.clear();
        final boolean refill = mayRefill && Settings.autoRefill(ctx);
        sCtx = ctx.getApplicationContext();
        for (String l : LINES) {
            String key = "cilizhai".equals(l) ? "token" : "email";
            int rm = TokenStore.dedupe(ctx, l, key);
            if (rm > 0) log("dedupe " + l + ": 去掉 " + rm + " 条重复");
        }
        SKIPPED.clear();
        pruneOldBaks(ctx);
        sHeadlessTries = 0;
        android.os.PowerManager.WakeLock wl = null;
        try {
            try {
                android.os.PowerManager pm = (android.os.PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
                wl = pm.newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "magnetflow:poolmaint");
                wl.setReferenceCounted(false);
                wl.acquire(3 * 60 * 60 * 1000L);
            } catch (Throwable ignore) { }
            try {
                Thread warm = new Thread(new Runnable() {
                    public void run() { pkCaptcha(); }
                }, "cap-warm");
                warm.start();
                for (String line : LINES) doLine(ctx, line, refill);
            } catch (Throwable t) {
                log("FATAL " + root(t));
            } finally {
                dump(ctx);
                if (Settings.autoClean(ctx)) {
                    try { CloudCleanup.run(ctx); } catch (Throwable t) { log("cleanup " + t); }
                } else log("cleanup: 已关闭（设置里可开）");
                log("=== DONE ===");
            }
        } finally {
            try { if (wl != null && wl.isHeld()) wl.release(); } catch (Throwable ignore) { }
        }
    }

    private static void doLine(Context ctx, String line, boolean refill) {
        List<Map<String, String>> all = load(ctx, line);
        List<Map<String, String>> pool = new ArrayList<Map<String, String>>(all);
        java.util.Set<String> deny = denyLoad(ctx, line);
        int before = pool.size();
        List<Map<String, String>> live = new ArrayList<Map<String, String>>();
        boolean tokenKey = "cilizhai".equals(line);
        for (Map<String, String> a : pool) {
            String key = tokenKey ? String.valueOf(a.get("token")) : String.valueOf(a.get("email"));
            if (deny.contains(key)) continue;
            live.add(a);
        }
        pool = live;
        // 被 denylist 的号别永久沉底：pikpak/torbox 有密码就每轮试着重登 2 个，救回来放回池子
        int revived = 0;
        if (("pikpak".equals(line) || "torbox".equals(line)) && before > pool.size()) {
            for (Map<String, String> a : all) {
                if (revived >= 4) break;
                String rk = String.valueOf(a.get("email"));
                if (!deny.contains(rk)) continue;
                String rpwd = String.valueOf(a.get("password"));
                if (rpwd == null || rpwd.length() < 6) continue;
                boolean got = false;
                try {
                    if ("pikpak".equals(line)) {
                        JSONObject sj = pkSigninPwd(rk, rpwd);
                        if (sj != null && sj.optString("access_token", "").length() > 20) {
                            saveTokens(ctx, "pikpak", rk, sj, a.get("password"));
                            got = true;
                        }
                    } else {
                        if (com.coretools.magnet.TorboxHttpReg.relogin(a)) {
                            TokenStore.save(ctx, "torbox", rk,
                                    a.get("access_token"), a.get("refresh_token"));
                            got = true;
                        }
                    }
                } catch (Throwable ignore) { }
                if (got) {
                    denyRemove(ctx, line, rk);
                    pool.add(a);
                    revived++;
                    log("  revive+ " + mask(rk));
                }
            }
        }
        log("--- " + line + " pool=" + before + " denied=" + (before - pool.size() - revived)
                + " revived=" + revived + " check=" + pool.size());
        if (pool.isEmpty()) {
            if (refill) {
                int need = target(line);
                for (int i = 0; i < need && i < 3; i++) if (!refill(ctx, line)) break;
            }
            STATUS.put(line, "0|" + target(line) + "|" + before + "|0");
            return;
        }
        List<Map<String, String>> dead = new ArrayList<Map<String, String>>();
        sRegionBlocked = false;
        int ok = 0, exhausted = 0, usable = 0, unknown = 0, cooled = 0;
        for (Map<String, String> a : pool) {
            String email = mask(a.get("email"));
            // 限流冷却中的号：体检直接跳过（不重复打接口），按可用计入，不判死。
            String tk0 = a.get("access_token");
            if (tk0 == null) tk0 = a.get("token");
            if (tk0 == null) tk0 = a.get("cookie");
            if (tk0 != null && com.coretools.magnet.LineTrial.cooled(ctx, line, tk0)) {
                ok++; cooled++;   // 号有效但今天限流冷却：不计入“可用/暖号”
                log("  " + email + " COOL 限流冷却中，跳过（不计可用，触发补号）");
                continue;
            }
            // pikpak 每日离线次数（task_daily_create_limit）用完 = 今天这个号废了：
            // 之前只当“账号有效”计入可用，永远不触发补号，任务只能退到 bt。
            if ("pikpak".equals(line)) {
                boolean qout = false;
                try { qout = com.coretools.magnet.PikpakPick.quotaOutToday(ctx, String.valueOf(a.get("email"))); } catch (Throwable ignore) { }
                if (qout) {
                    ok++; cooled++;
                    log("  " + email + " QUOTA 今日离线次数用完，不计可用（触发补号）");
                    continue;
                }
            }
            Res r = check(ctx, line, a);
            if (line.equals("pikpak")) { try { Thread.sleep(900); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); } }
            // 二次确认：一次 false 可能只是限流/抖动（seedr 曾因此整池被误杀）
            if (!r.ok && !r.unknown) {
                try { Thread.sleep(3000); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
                Res again = check(ctx, line, a);
                if (again.ok || again.unknown) {
                    r = again;
                } else {
                    r.note = r.note + "（二次确认仍失败）";
                }
            }
            if (r.ok) {
                ok++;
                if (r.freeGb >= 0 && r.freeGb < 1.0) { exhausted++; log("  " + email + " OK-额度用尽 " + r.note); }
                else { usable++; log("  " + email + " OK " + r.note); }
            } else if (r.unknown) {
                unknown++;
                log("  " + email + " UNKNOWN " + r.note);
            } else {
                dead.add(a);
                log("  " + email + " DEAD " + r.note);
            }
        }
        int tgt = target(line);
        // 超出目标就裁掉多余的号（优先裁 assets 里最旧的，备份后生效）
        // 不再因为“超出目标”就把号拉黑/裁掉：账号本来就难补，留着当备胎更划算
        // （以前这行会把 torbox 这类多出来的号直接 denyAdd → 用户看到“号全没了”）
        if (usable > tgt) usable = tgt;
        log("  => ok=" + ok + " usable=" + usable + " cooled=" + cooled
                + " exhausted=" + exhausted + " dead=" + dead.size()
                + " total=" + pool.size() + " target=" + tgt);
        boolean netDown = usable == 0 && ok == 0 && dead.isEmpty() && unknown == pool.size();
        // unknown 升级：连续 3 轮"一条都没登进去"就不再当网络问题，明确告诉用户
        if (usable == 0 && ok == 0 && unknown > 0) {
            int streak = unknownStreak(ctx, line) + 1;
            setUnknownStreak(ctx, line, streak);
            log("  unknown streak " + line + " = " + streak + "/3");
            if (streak >= 3) {
                Alert.once(ctx, "unk_" + line, line + " 连续 " + streak + " 轮登不进去",
                        "可能密码失效或被风控，已暂停重试；换号或稍后手动体检", MainActivityCls);
                netDown = false;   // 不再伪装成网络故障去冻结面板
            }
        } else if (usable > 0) {
            setUnknownStreak(ctx, line, 0);
        }
        if ("cilizhai".equals(line) && !dead.isEmpty()) {
            Alert.once(ctx, "clz_dead", "磁力宅 token 失效，点这里重新登录",
                    "取到新 token 后磁力宅线路自动恢复", "com.coretools.magnet.CilizhaiLoginActivity");
        }
        if ("pikpak".equals(line) && usable == 0 && dead.isEmpty() && !netDown) {
            Alert.once(ctx, "pk_empty", "pikpak 没有可用账号",
                    "补号被风控卡住时可以把目标数调小，或稍后自动重试");
        }
        if ("cilizhai".equals(line) && usable > 0) {
            try {
                ctx.getSharedPreferences("poolmaint", 0).edit()
                        .putLong("clz_ok_at", System.currentTimeMillis()).apply();
            } catch (Throwable ignore) { }
        }
        for (Map<String, String> d : dead) {
            String key = tokenKey ? String.valueOf(d.get("token")) : String.valueOf(d.get("email"));
            if (key != null && key.length() >= 5 && !"?".equals(key)) denyAdd(ctx, line, key);
        }
        if (!dead.isEmpty()) prune(ctx, line, dead);
        // 按原设计补到目标数量（pikpak 8 个），一次最多补 3 个，避免触发风控
        if (refill) {
            if (netDown) {
                log("  refill " + line + ": SKIP 网络不通（先开 VPN，别浪费注册次数）");
            } else if (sRegionBlocked) {
                log("  refill " + line + ": SKIP 区域受限（这批号没坏，是当前网络打不开，别白跑注册）");
            } else {
                // 主动探测目标域：VPN 用「规则模式」时，规则没覆盖到的域名会直连，
                // 体检结果可能是“部分号正常”，netDown 就不会触发，补号照样白跑并触发风控。
                String why = unreachable(line);
                if (why != null) {
                    log("  refill " + line + ": SKIP 目标域不可达（" + why + "）——先确认 VPN 覆盖这个域名");
                    SKIPPED.put(line, "域不可达");
                } else {
                    int need = target(line) - usable;
                    for (int i = 0; i < need && i < 3; i++) {
                        if (!refill(ctx, line)) break;
                        usable++;
                    }
                }
            }
        }
        // 状态与体检记录必须在补号之后写：之前 STATUS 先写、refill 后补，
        // 补号成功的号不计入 usable → poolstatus 显示 0 → 选路 poolOk 判“无号可用”。
        HealthReport.record(ctx, line, ok, usable, dead.size(), pool.size(),
                sRegionBlocked ? "区域受限" : (netDown ? "网络不通" : ""));
        if (sRegionBlocked && usable == 0) {
            log("  status kept (区域受限，不清零)");
            SKIPPED.put(line, "区域受限");
        } else if (netDown) {
            log("  status kept (网络不通/未开 VPN，本轮跳过，不是号坏)");
            SKIPPED.put(line, "网络不通");
        } else {
            STATUS.put(line, usable + "|" + tgt + "|" + before + "|" + dead.size());
        }
    }

    /**
     * 补号前的目标域探测。返回 null 表示可达，否则返回原因。
     *
     * <p>为什么要单独探：VPN 规则模式下只有列表里的域名走代理，
     * 没覆盖的会直连。这时候体检可能仍有部分号能过（比如缓存 token），
     * netDown 不会触发，于是补号照样打，白白消耗注册次数还招风控。
     */
    private static String unreachable(String line) {
        String url;
        if ("pikpak".equals(line)) {
            url = "https://api-drive.mypikpak.com/drive/v1/about";
        } else if ("terabox".equals(line)) {
            url = "https://www.terabox.com/api/list?dir=/&start=0&limit=1&web=1&app_id=250528";
        } else if ("seedr".equals(line)) {
            url = "https://www.seedr.cc/api/v0.1/account/settings";
        } else if ("torbox".equals(line)) {
            url = "https://bejxfytknnkoegtteuzs.supabase.co/auth/v1/health";
        } else if ("cilizhai".equals(line)) {
            url = "https://web.miao2021.cn/web_api/";
        } else {
            return null;
        }
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection();
            c.setConnectTimeout(8000);
            c.setReadTimeout(8000);
            c.setRequestProperty("User-Agent", "Mozilla/5.0");
            int code = c.getResponseCode();
            c.disconnect();
            // 401/403/400 都说明网络通了，只是没带凭据
            if (code >= 200 && code < 500) return null;
            return "http=" + code;
        } catch (Throwable t) {
            if (c != null) c.disconnect();
            return t.getClass().getSimpleName();
        }
    }

    // ================= 体检 =================

    static final class Res {
        boolean ok, unknown;
        double freeGb = -1;   // -1 = 未知
        String note = "";
    }

    private static Res check(Context ctx, String line, Map<String, String> a) {
        Res r = new Res();
        try {
            Res rr = null;
            if (line.equals("pikpak")) rr = checkPikpak(ctx, a);
            else if (line.equals("torbox")) rr = checkTorbox(a);
            else if (line.equals("terabox")) rr = checkTerabox(a);
            else if (line.equals("seedr")) rr = checkSeedr(a);
            else if (line.equals("cilizhai")) rr = checkCilizhai(a);
            if (rr != null) {
                try {
                    String tk = a.get("access_token");
                    if (tk == null) tk = a.get("token");
                    if (tk == null) tk = a.get("cookie");
                    if (tk != null && com.coretools.magnet.LineTrial.cooled(ctx, line, tk)) {
                        rr.note = (rr.note == null ? "" : rr.note) + " [试提交限流冷却中]";
                    }
                } catch (Throwable ignore) { }
            }
            return rr;
        } catch (Throwable t) {
            r.unknown = true;
            r.note = "err " + root(t);
        }
        return r;
    }


    /** 用这个 access_token 查一次 about 的 quota，填 freeGb 并在 note 里显示 free。 */
    private static void fillQuota(Res r, Map<String, String> a, String at) {
        for (int qa = 0; qa < 2; qa++) {
            fillQuotaOnce(r, a, at);
            if (r != null && r.freeGb > 0) return;
            try { Thread.sleep(1500); } catch (Throwable ignore) { }
        }
    }

    private static void fillQuotaOnce(Res r, Map<String, String> a, String at) {
        try {
            if (r == null || a == null || at == null || at.length() < 20) return;
            String cid = a.get("client_id");
            boolean pc = cid != null && cid.contains("YvtoWO6GNHiuCl7x");
            String dev = a.get("device_id");
            Http h;
            if (pc) {
                if (dev == null || dev.length() != 32) { dev = pcDeviceId(); a.put("device_id", dev); }
                String cap = pkCaptchaPc("GET:https://api-drive.mypikpak.com/drive/v1/about", dev,
                        com.coretools.magnet.PkSign.userIdOf(at));
                h = cap == null ? null
                        : get0Pc("https://api-drive.mypikpak.com/drive/v1/about", at, cap, dev);
            } else {
                String cap = pkCaptcha("GET:https://api-drive.mypikpak.com/drive/v1/about");
                h = cap == null ? null : get0("https://api-drive.mypikpak.com/drive/v1/about", at, cap);
            }
            if (h == null || h.code != 200) return;
            JSONObject q = new JSONObject(h.body).optJSONObject("quota");
            long lim = q == null ? 0 : parseLong(q.optString("limit"));
            long use = q == null ? 0 : parseLong(q.optString("usage"));
            r.freeGb = (lim - use) / 1024.0 / 1024.0 / 1024.0;
            r.note = (r.note == null ? "" : r.note)
                    + String.format(java.util.Locale.US, " free=%.1fG", r.freeGb);
        } catch (Throwable ignore) { }
    }


    /** 调试入口：拿池里第一个 pikpak 号跑一次 headless signin，看天御流程走到哪。 */
    public static void debugHeadless(final Context ctx) {
        new Thread(new Runnable() {
            public void run() {
                try {
                    java.util.List<Map<String, String>> pool = load(ctx, "pikpak");
                    if (pool.isEmpty()) { headlessLog("debugHeadless: pool empty"); return; }
                    String em = String.valueOf(pool.get(0).get("email"));
                    String pw = String.valueOf(pool.get(0).get("password"));
                    sHeadlessTries = 0;
                    JSONObject r = headlessSignin(ctx, em, pw);
                    headlessLog("debugHeadless result: " + r.toString().substring(0, Math.min(200, r.toString().length())));
                } catch (Throwable t) { headlessLog("debugHeadless err " + t); }
            }
        }, "headless-debug").start();
    }

    /** WebView 过天御验证码后 signin（之前实现过、用于已注册邮箱转 signin 的那条链）。 */
    static int sHeadlessTries = 0;

    private static void headlessLog(String s) {
        try {
            if (sCtx == null) return;
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    new java.io.File(sCtx.getFilesDir(), "headless_signin.log"), true);
            fo.write((new java.text.SimpleDateFormat("HH:mm:ss", java.util.Locale.US).format(new java.util.Date())
                    + " " + s + "\n").getBytes("UTF-8"));
            fo.close();
        } catch (Throwable ignore) { }
    }

    private static JSONObject headlessSignin(Context ctx, String email, String pwd) {
        JSONObject o = new JSONObject();
        try {
            if (ctx == null) ctx = sCtx;
            if (sHeadlessTries >= 1) { o.put("error", "skip(limit)"); return o; }
            sHeadlessTries++;
            String dev = PkSign.deviceId();
            String ts = String.valueOf(System.currentTimeMillis());
            String sg = PkSign.sign(dev, ts);
            HeadlessFlow.start(ctx, null, email, dev, ts, sg);
            boolean ok = HeadlessFlow.sDone.await(180, java.util.concurrent.TimeUnit.SECONDS);
            String sl = HeadlessFlow.sLog;
            if (sl != null && sl.length() > 600) sl = sl.substring(sl.length() - 600);
            headlessLog(email.substring(0, Math.min(3, email.length())) + " ok=" + ok
                    + " stage=" + HeadlessFlow.sStage + " err=" + HeadlessFlow.sLastError
                    + " tokLen=" + (HeadlessFlow.sAccessToken == null ? -1 : HeadlessFlow.sAccessToken.length())
                    + " log=" + (sl == null ? "" : sl.replace("\n", " | ")));
            if (ok && HeadlessFlow.sAccessToken != null && HeadlessFlow.sAccessToken.length() > 20) {
                o.put("access_token", HeadlessFlow.sAccessToken);
                if (HeadlessFlow.sRefreshToken != null) o.put("refresh_token", HeadlessFlow.sRefreshToken);
                if (HeadlessFlow.sUserId != null) o.put("sub", HeadlessFlow.sUserId);
                return o;
            }
            o.put("error", "headless_fail stage=" + HeadlessFlow.sStage + " err=" + HeadlessFlow.sLastError);
        } catch (Throwable t) { try { o.put("error", "headless_ex " + t); } catch (Throwable ignore) { } }
        return o;
    }

    private static Res checkPikpak(Context ctx, Map<String, String> a) throws Exception {
        Res r = new Res();
        String email = String.valueOf(a.get("email"));
        boolean ownedInFile = fileHasEmail(ctx, "pikpak", email);

        if (ownedInFile) {
            // 快速路径：access_token 还没过期就先用它查 about，
            // 不再每轮都 refresh/signin（这两个都要 captcha，多号同轮容易触发风控）
            String atFast = a.get("access_token");
            if (atFast != null && atFast.length() > 20
                    && !com.coretools.magnet.JwtCheck.expired(atFast)) {
                String cidF = a.get("client_id");
                boolean pcF = cidF != null && cidF.contains("YvtoWO6GNHiuCl7x");
                String devF = a.get("device_id");
                if (pcF && (devF == null || devF.length() != 32)) {
                    devF = pcDeviceId();
                    a.put("device_id", devF);
                }
                Http hF;
                if (pcF) {
                    String capF = pkCaptchaPc("GET:https://api-drive.mypikpak.com/drive/v1/about",
                            devF, com.coretools.magnet.PkSign.userIdOf(atFast));
                    hF = capF == null ? null
                            : get0Pc("https://api-drive.mypikpak.com/drive/v1/about", atFast, capF, devF);
                } else {
                    String capF = pkCaptcha("GET:https://api-drive.mypikpak.com/drive/v1/about");
                    hF = capF == null ? null
                            : get0("https://api-drive.mypikpak.com/drive/v1/about", atFast, capF);
                }
                if (hF != null && hF.code == 200) {
                    r.ok = true;
                    r.note = "about=200 (token 未过期，直接查)";
                    try {
                        JSONObject q = new JSONObject(hF.body).optJSONObject("quota");
                        long lim = q == null ? 0 : parseLong(q.optString("limit"));
                        long use = q == null ? 0 : parseLong(q.optString("usage"));
                        r.freeGb = (lim - use) / 1024.0 / 1024.0 / 1024.0;
                        r.note += String.format(java.util.Locale.US, " free=%.1fG", r.freeGb);
                    } catch (Throwable ignore) { }
                    return r;
                }
                if (hF == null) {
                    r.unknown = true;
                    r.note = "captcha不可用(限流)，token 未过期，下轮再查";
                    return r;
                }
            }
            // 文件里的号：可以轮换并回写
            JSONObject rf = pkRefresh(a);
            if (rf != null && rf.optString("access_token", "").length() > 20) {
                // ★ 必须先验证再判活。
                // 原来的顺序是先 r.ok=true 再打 about，about 返回 401 也不回滚，
                // 于是「refresh 给了个 token」被当成「这个号能用」——
                // 账号早废了，体检还报 free=6.0G，dead 恒为 0，永远不补号。
                String at2 = rf.optString("access_token");
                // 关键：refresh_token 是一次性的，refresh 成功后必须立刻持久化，
                // 否则 about 验证失败（如 captcha 抖动）时新 rt 就丢了，
                // 下一轮体检用旧 rt 必然 invalid refresh token，把能救的号判死。
                try {
                    if (sCtx != null) saveTokens(sCtx, "pikpak", email, rf, a.get("password"));
                } catch (Throwable t2) { Log.w(TAG, "saveTokens " + t2); }
                // PC profile 号的 about 必须用 PC captcha + PC 头，
                // 否则 400 captcha_invalid，导致 refreshOK 的号被误判死。
                String cidA = a.get("client_id");
                boolean pcA = cidA != null && cidA.contains("YvtoWO6GNHiuCl7x");
                String devA = a.get("device_id");
                if (pcA && (devA == null || devA.length() != 32)) {
                    devA = pcDeviceId();
                    a.put("device_id", devA);
                }
                Http h;
                if (pcA) {
                    String cap = pkCaptchaPc("GET:https://api-drive.mypikpak.com/drive/v1/about",
                            devA, com.coretools.magnet.PkSign.userIdOf(at2));
                    h = (cap == null) ? null
                            : get0Pc("https://api-drive.mypikpak.com/drive/v1/about", at2, cap, devA);
                } else {
                    String cap = pkCaptcha("GET:https://api-drive.mypikpak.com/drive/v1/about");
                    h = (cap == null) ? null
                            : get0("https://api-drive.mypikpak.com/drive/v1/about", at2, cap);
                }
                if (h == null || h.code != 200) {
                    // captcha 取不到 = 限流；5xx/429 = 服务端问题 —— 都不是号坏了。
                    // 之前这类会走到 dead → deny + prune，把 refresh 成功的可用号判死。
                    if (h == null) {
                        r.unknown = true;
                        r.note = "refreshOK 但 captcha 不可用（限流），本轮跳过不判死";
                        return r;
                    }
                    if (h.code == 429 || h.code >= 500) {
                        r.unknown = true;
                        r.note = "refreshOK 但 about=" + h.code + "（限流/服务端），本轮不判死";
                        return r;
                    }
                    r.note = "refreshOK 但 about=" + (h == null ? "no-captcha" : h.code)
                            + "（token 不可用）";
                    // r.ok 保持 false → 计入 dead → 触发补号
                    if (com.coretools.magnet.JwtCheck.expired(at2)) {
                        r.note += " / JWT 已过期（剩 "
                                + com.coretools.magnet.JwtCheck.left(at2) + "）";
                    }
                    return r;
                }
                saveTokens(ctx, "pikpak", email, rf, a.get("password"));
                r.ok = true;
                r.note = "about=200+persisted";
                try {
                    JSONObject q = new JSONObject(h.body).optJSONObject("quota");
                    long lim = q == null ? 0 : parseLong(q.optString("limit"));
                    long use = q == null ? 0 : parseLong(q.optString("usage"));
                    r.freeGb = (lim - use) / 1024.0 / 1024.0 / 1024.0;
                    r.note += String.format(java.util.Locale.US, " free=%.1fG", r.freeGb);
                } catch (Throwable ignore) { }
                return r;
            }
            int http = rf == null ? 0 : rf.optInt("_http", 0);
            String err = rf == null ? "" : rf.optString("error", "");
            String desc = rf == null ? "" : rf.optString("error_description", "");
            if ("rate_limited".equals(err)) {
                sCapBlockedUntil = System.currentTimeMillis() + CAP_BLOCK;
                r.unknown = true; r.note = "rate_limited"; return r;
            }
            if (http == 400 || http == 401 || "invalid_grant".equals(err)) {
                // 关键：refresh 失败 ≠ 号死。现有 access_token 可能还没过期
                //（PC profile 的 rt 用 Web client_id 刷必然 4126，但 at 还能用 2 小时）。
                // 之前直接判死 + prune 删号，手工号就是这样被误杀的。
                String atOld = a.get("access_token");
                if (atOld != null && atOld.length() > 40
                        && !com.coretools.magnet.JwtCheck.expired(atOld)) {
                    String cap2 = pkCaptcha();
                    Http h2 = (cap2 == null) ? null
                            : get0("https://api-drive.mypikpak.com/drive/v1/about", atOld, cap2);
                    if (h2 != null && h2.code == 200) {
                        r.ok = true;
                        r.note = "refresh 不可用（" + desc + "）但现有 token 仍有效 about=200";
                        try {
                            JSONObject q = new JSONObject(h2.body).optJSONObject("quota");
                            long lim = q == null ? 0 : parseLong(q.optString("limit"));
                            long use = q == null ? 0 : parseLong(q.optString("usage"));
                            r.freeGb = (lim - use) / 1024.0 / 1024.0 / 1024.0;
                            r.note += String.format(java.util.Locale.US, " free=%.1fG", r.freeGb);
                        } catch (Throwable ignore) { }
                        return r;
                    }
                    // 关键：refresh 被拒 ≠ 号死。AccessProhibited/rate_limited
                    // 是短时间登录太多次的临时风控，冷却后会恢复。
                    // 直接判死 → denylist + prune 会把还能救的号删掉。
                    String low2 = (desc == null ? "" : desc).toLowerCase();
                    if (low2.contains("accessprohibited") || low2.contains("rate_limited")
                            || "rate_limited".equals(err)) {
                        r.unknown = true;
                        r.note = "临时风控（" + desc + "），本轮跳过不判死";
                        return r;
                    }
                    r.note = "refreshRejected http=" + http + " " + desc
                            + "；现有 token about=" + (h2 == null ? "no-captcha" : h2.code);
                    // 修复：about 400 可能只是 access_token 被服务端吊销（风控），
                    // 号本身没死。有密码就先试 password signin，成了就是误判，
                    // 换新 token 继续用；只有 signin 也明确失败才判死。
                    String pwd0 = a.get("password");
                    if (pwd0 != null && pwd0.length() >= 6) {
                        JSONObject sj0 = pkSigninPwd(email, pwd0);
                        if (sj0 != null && sj0.optString("access_token", "").length() > 20) {
                            try {
                                if (sCtx != null) saveTokens(sCtx, "pikpak", email, sj0, a.get("password"));
                            } catch (Throwable t3) { Log.w(TAG, "saveTokens signin2 " + t3); }
                            r.ok = true;
                            r.note = "about400 但 password signin 成功（号没死，token 已换新）";
                            fillQuota(r, a, sj0.optString("access_token", ""));
                            return r;
                        }
                        String e3 = sj0 == null ? "" : sj0.optString("error", "");
                        String d3 = sj0 == null ? "" : sj0.optString("error_description", "");
                        String lowE3 = (e3 + " " + d3).toLowerCase();
                        if (lowE3.contains("accessprohibited") || lowE3.contains("rate_limited")
                                || lowE3.contains("captcha")) {
                            r.unknown = true;
                            r.note = "signin 临时风控/验证码限流，本轮跳过不判死";
                            return r;
                        }
                    }
                    return r;
                }
                String low3 = (desc == null ? "" : desc).toLowerCase();
                if (low3.contains("accessprohibited") || low3.contains("rate_limited")
                        || "rate_limited".equals(err)) {
                    r.unknown = true;
                    r.note = "临时风控（" + desc + "），本轮跳过不判死";
                    return r;
                }
                // 最终兜底：rt 失效 + 现有 token 过期，但号有密码就 password signin。
                // 实测：批量号的 rt 全 4126 但 signin 都能成功 —— 号没死，只是 token 层失效。
                String pwd = a.get("password");
                if (pwd != null && pwd.length() >= 6) {
                    JSONObject sj = pkSigninPwd(email, pwd);
                    if (sj != null && sj.optString("access_token", "").length() > 20) {
                        try {
                            if (sCtx != null) saveTokens(sCtx, "pikpak", email, sj, a.get("password"));
                        } catch (Throwable t2) { Log.w(TAG, "saveTokens signin " + t2); }
                        r.ok = true;
                        r.note = "rt 失效但 password signin 成功（号没死，token 已换新）";
                        fillQuota(r, a, sj.optString("access_token", ""));
                        return r;
                    }
                    String e2 = sj == null ? "" : sj.optString("error", "");
                    String d2 = sj == null ? "" : sj.optString("error_description", "");
                    String lowE = (e2 + " " + d2).toLowerCase();
                    if (lowE.contains("captcha")) {
                        // 服务端判 captcha_invalid(4002)：本地 PkSign 的 captcha_token 已不被接受，
                        // 走之前实现过的 WebView+CDP 天御验证码链路换真 ticket → signin
                        JSONObject hs = headlessSignin(ctx, email, pwd);
                        if (hs.optString("access_token", "").length() > 20) {
                            try { if (sCtx != null) saveTokens(sCtx, "pikpak", email, hs, a.get("password")); } catch (Throwable ignore) { }
                            r.ok = true;
                            r.note = "HeadlessFlow(WebView) signin 成功（captcha 4002 绕过）";
                            return r;
                        }
                        r.unknown = true;
                        r.note = "signin captcha 4002；HeadlessFlow 也失败(" + hs.optString("error", "") + ")";
                        return r;
                    }
                    if (lowE.contains("accessprohibited") || lowE.contains("rate_limited")) {
                        r.unknown = true;
                        r.note = "signin 也临时风控/验证码限流，本轮跳过不判死";
                        return r;
                    }
                    r.note = "refreshRejected + signin 失败（" + d2 + "）→ 真死";
                    return r;
                }
                r.note = "refreshRejected http=" + http + " " + desc + "；现有 token 也已过期且无密码";
                return r;
            }
            r.unknown = true; r.note = "refreshUnclear http=" + http + " " + err + " " + desc;
            return r;
        }

        // assets 里的号：只读探活，绝不轮换
        String cap = pkCaptcha();
        if (cap == null) { r.unknown = true; r.note = "captcha不可用(限流)，只读探活跳过"; return r; }
        Http h = get0("https://api-drive.mypikpak.com/drive/v1/about", a.get("access_token"), cap);
        if (h.code == 200) {
            r.ok = true;
            try {
                JSONObject q = new JSONObject(h.body).optJSONObject("quota");
                long lim = q == null ? 0 : parseLong(q.optString("limit"));
                long use = q == null ? 0 : parseLong(q.optString("usage"));
                r.note = "quota=" + gb(lim) + "G free=" + gb(lim - use) + "G";
                r.freeGb = (lim - use) / 1024.0 / 1024.0 / 1024.0;
            } catch (Throwable ignore) { r.note = "about200"; }
            return r;
        }
        String code = errCode(h.body);
        if ("16".equals(code) || h.code == 401) {
            // 401/code16 只是 token 无效，不一定是封号（历史结论：4126 才是封号）。
            // 有密码就 password signin 救一次，能换新 token 就是号没死。
            String pwdA = a.get("password");
            if (pwdA != null && pwdA.length() >= 6) {
                JSONObject sjA = pkSigninPwd(email, pwdA);
                if (sjA != null && sjA.optString("access_token", "").length() > 20) {
                    try {
                        if (sCtx != null) saveTokens(sCtx, "pikpak", email, sjA, a.get("password"));
                    } catch (Throwable t4) { Log.w(TAG, "saveTokens signinA " + t4); }
                    r.ok = true;
                    r.note = "about401 但 password signin 成功（号没死，token 已换新）";
                    return r;
                }
                String eA = sjA == null ? "" : sjA.optString("error", "");
                String dA = sjA == null ? "" : sjA.optString("error_description", "");
                String lowA = (eA + " " + dA).toLowerCase();
                if (lowA.contains("4126") || lowA.contains("accessprohibited")
                        || dA.contains("4126")) {
                    r.note = "signin 4126 平台封号（" + dA + "）→ 真死";
                    return r;
                }
                if (lowA.contains("captcha") || lowA.contains("rate_limited")) {
                    r.unknown = true;
                    r.note = "signin 临时风控/验证码限流，本轮跳过不判死";
                    return r;
                }
            }
            r.note = "unauthenticated(code=" + code + ")";
            return r;
        }
        r.unknown = true;
        r.note = "http=" + h.code + " code=" + code;
        return r;
    }

    /** 裁掉超出目标的号：优先 assets（文件里没有）且注册时间最早的。 */
    private static void trimTo(Context ctx, String line, List<Map<String, String>> pool, int excess) {
        List<Map<String, String>> cands = new ArrayList<Map<String, String>>();
        for (Map<String, String> a : pool) {
            String em = String.valueOf(a.get("email"));
            if (!fileHasEmail(ctx, line, em)) cands.add(a);
        }
        if (cands.isEmpty()) cands.addAll(pool);
        // 注册时间早的排前面
        java.util.Collections.sort(cands, new java.util.Comparator<Map<String, String>>() {
            public int compare(Map<String, String> x, Map<String, String> y) {
                return String.valueOf(x.get("registered_at")).compareTo(String.valueOf(y.get("registered_at")));
            }
        });
        for (int i = 0; i < excess && i < cands.size(); i++) {
            String em = String.valueOf(cands.get(i).get("email"));
            denyAdd(ctx, line, em);
            log("  trim-: " + mask(em) + "（超出目标 " + target(line) + "）");
        }
    }

    /** 该 email 是否存在于可写的池文件里。 */
    private static boolean fileHasEmail(Context ctx, String line, String email) {
        try {
            File f = poolFile(ctx, line);
            if (f == null || email == null || email.length() < 5) return false;
            for (String ln : readLines(f)) if (ln.contains("\"" + email + "\"")) return true;
        } catch (Throwable ignore) { }
        return false;
    }

    /** 把轮换后的 token 写回池文件（原地替换那一行）。 */
    static void saveTokens(Context ctx, String line, String email, JSONObject j, String pwd) {
        // refresh_token 一次性，必须写回；老号在 files 里没有行，TokenStore 会追加
        TokenStore.save(ctx, line, email,
                j.optString("access_token", ""), j.optString("refresh_token", ""), pwd);
    }

    private static Res checkTorbox(Map<String, String> a) throws Exception {
        Res r = new Res();
        String at = a.get("access_token");
        if (at == null || at.length() < 10) { r.note = "no token"; return r; }
        // JWT 过期直接判死：以前只看字段非空，过期 46 小时还报「有效」，
        // dead 恒为 0，于是永远不补号。
        if (com.coretools.magnet.JwtCheck.expired(at)) {
            // 关键：token 过期先试 refresh_token 续期，成功就不判死。
            // access_token 只有 1 小时寿命，不自动续期的话号每隔一小时批量报废，
            // 然后补号又要重新注册（浪费 + 触发风控）。这才是"检测系统有毛病"的根。
            boolean refreshed = false;
            try {
                refreshed = com.coretools.magnet.TorboxHttpReg.refresh(a);
            } catch (Throwable t) {
                r.unknown = true;   // 网络异常不是 token 坏，别把号判死
                r.note = "refresh 异常 " + root(t);
                return r;
            }
            if (!refreshed) {
                r.note = "JWT 已过期且 refresh 失败（剩 " + com.coretools.magnet.JwtCheck.left(at) + "）";
                return r;
            }
            at = a.get("access_token");
            try {
                if (sCtx != null) TokenStore.save(sCtx, "torbox",
                        a.get("email"), at, a.get("refresh_token"));
            } catch (Throwable t) {
                Log.w(TAG, "save refreshed torbox token " + t);
            }
            r.note = "JWT 已过期 → refresh 成功续期";
        }
        Http h = get0("https://api.torbox.app/v1/api/user/me?settings=true", at, null);
        if (h.code == 200) {
            // 有 token 但 data.settings 缺失 → createtorrent 会报 "No settings row for this auth_id"
            // （废号）。体检就判死 → deny+prune → 触发补号，别等选路试提交才发现。
            try {
                JSONObject jj = new JSONObject(h.body);
                JSONObject dd = jj.optJSONObject("data");
                if (dd != null && (!dd.has("settings") || dd.isNull("settings"))) {
                    r.note = "no settings row (废号) http=200";
                    return r;
                }
            } catch (Throwable ignore) { }
            r.ok = true;
            String plan = "";
            try { plan = new JSONObject(h.body).optString("plan", ""); } catch (Throwable ignore) { }
            r.note = "http=200 plan=" + plan;
            try {
                Http m = get0("https://api.torbox.app/v1/api/torrents/mylist?bypass_cache=true", at, null);
                // 实测：user/me?settings=true 返回 200 的 token，createtorrent 却是 401 BAD_TOKEN /
                // 429 COOLDOWN_LIMIT（选路还报试提交 OK 848ms）→ 体检拿 mylist 再验一次真可用性
                if (m != null && (m.code == 401 || m.code == 403)) {
                    r.ok = false; r.note += " mylist=BAD_TOKEN(http=" + m.code + ")";
                    return r;
                }
                if (m != null && m.code == 200) {
                    JSONObject mj = new JSONObject(m.body);
                    if (!mj.optBoolean("success", true)) {
                        r.ok = false;
                        r.note += " mylist=" + mj.optString("error") + " " + String.valueOf(mj.optString("detail")).substring(0, Math.min(40, mj.optString("detail").length()));
                        return r;
                    }
                    org.json.JSONArray da = mj.optJSONArray("data");
                    r.note += " cloud=" + (da == null ? 0 : da.length());
                }
            } catch (Throwable ignore) { }
            return r;
        }
        if (h.code == 401 || h.code == 403) { r.note = "http=" + h.code; return r; }
        r.unknown = true;
        r.note = "http=" + h.code;
        return r;
    }

    private static Res checkTerabox(Map<String, String> a) throws Exception {
        Res r = new Res();
        String ndus = a.get("ndus");
        if (ndus == null || ndus.length() < 10) { r.note = "no ndus"; return r; }
        HttpURLConnection c = (HttpURLConnection) new URL(
                "https://www.terabox.com/api/quota?checkexpire=1&checkfree=1").openConnection();
        c.setRequestProperty("User-Agent", "netdisk;P2SP;3.0.1.6;android-android;10.0;");
        c.setRequestProperty("Cookie", "ndus=" + ndus);
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        int code = c.getResponseCode();
        String body = read(c, code);
        c.disconnect();
        if (code == 200) {
            try {
                JSONObject j = new JSONObject(body);
                String total = j.optString("total", "");
                String used = j.optString("used", "");
                // 只有 JSON 解析成功才算 ok：之前先 r.ok=true 再 parse，parse 抛异常时
                // r.ok 仍为 true（同时又 unknown=true）→ doLine 先看 r.ok，把这个号当可用。
                r.ok = true;
                r.note = "http=200 total=" + total + " used=" + used;
            } catch (Throwable t) {
                r.unknown = true;
                if (body.contains("not available in current")) {
                    sRegionBlocked = true;
                    r.note = "区域受限（当前 IP 打不开 terabox，开 VPN 再测）";
                } else {
                    r.note = "http=200 body=" + cut(body);
                }
            }
            return r;
        }
        // ndus 可能过期/失效：先尝试用 email/password 重新登录换新 ndus。
        // 重登可能撞滑块（errmsg=dragdrop）——那属临时不可用，不判死、不浪费每日 1 号注册配额。
        String email = a.get("email");
        String pwd = a.get("password");
        if (email != null && email.length() > 5 && pwd != null && pwd.length() >= 6) {
            try {
                TeraboxRelogin.Out o = TeraboxRelogin.login(email, pwd);
                if (o.ndus != null && o.ndus.length() >= 10) {
                    a.put("ndus", o.ndus);
                    try {
                        if (sCtx != null) TokenStore.save(sCtx, "terabox", email, o.ndus, "");
                    } catch (Throwable ignore) { }
                    log("  terabox ndus 过期 → 重登成功，已更新");
                    HttpURLConnection c2 = (HttpURLConnection) new URL(
                            "https://www.terabox.com/api/quota?checkexpire=1&checkfree=1").openConnection();
                    c2.setRequestProperty("User-Agent", "netdisk;P2SP;3.0.1.6;android-android;10.0;");
                    c2.setRequestProperty("Cookie", "ndus=" + o.ndus);
                    c2.setConnectTimeout(15000);
                    c2.setReadTimeout(20000);
                    int code2 = c2.getResponseCode();
                    String body2 = read(c2, code2);
                    c2.disconnect();
                    if (code2 == 200) {
                        r.ok = true;
                        r.note = "重登后 http=200";
                        try {
                            JSONObject j2 = new JSONObject(body2);
                            r.note = "重登后 http=200 total=" + j2.optString("total", "")
                                    + " used=" + j2.optString("used", "");
                        } catch (Throwable ignore) { }
                        return r;
                    }
                    r.unknown = true;
                    r.note = "重登成功但 quota=" + code2;
                    return r;
                }
                r.unknown = true;
                r.note = "ndus 失效，重登失败(" + (o.err.length() > 60 ? o.err.substring(0, 60) : o.err)
                        + ")，本轮不判死";
                return r;
            } catch (Throwable t) {
                r.unknown = true;
                r.note = "ndus 失效，重登异常 " + t.getClass().getSimpleName() + "，本轮不判死";
                return r;
            }
        }
        r.note = "http=" + code + " body=" + cut(body);
        return r;
    }

    /** 磁力宅：用引擎自带的 probe（内部是加密请求）验 token。 */
    private static Res checkCilizhai(Map<String, String> a) throws Exception {
        Res r = new Res();
        String tok = a.get("token");
        if (tok == null || tok.trim().length() < 8) { r.note = "no token"; return r; }
        Class<?> c = Class.forName("com.coretools.magnet.line.CilizhaiEngine");
        Object eng = c.getConstructor(Proxy.class).newInstance(new Object[]{null});
        Map<String, String> cred = new LinkedHashMap<String, String>();
        cred.put("token", tok.trim());
        c.getMethod("setCredential", Map.class).invoke(eng, cred);
        Object p = c.getMethod("probe", String.class).invoke(eng, new Object[]{null});
        Object detail = p.getClass().getField("detail").get(p);
        String d = detail == null ? "" : String.valueOf(detail);
        r.ok = d.contains("有效") || d.contains("空间");
        // 实测：user_status 体检查得出“有效”，但真正 cloud/up_magnet_520 / add_magnet_5329 返回 E_INVALID_TOKEN。
        // 账号页的“可用”要按实际用的接口再确认一次。
        if (r.ok) {
            try {
                org.json.JSONObject cf = com.coretools.magnet.CilizhaiV1.callPublic(tok.trim(),
                        "cloud/get_files_h5", new String[]{"offset", "0", "limit", "1", "path", "/"});
                String code = cf == null ? "" : String.valueOf(cf.optString("code", ""));
                if (code.toUpperCase().contains("INVALID_TOKEN")) {
                    r.ok = false; r.unknown = false;
                    r.note = "trial 接口 E_INVALID_TOKEN（user_status 却通过）";
                }
            } catch (Throwable ignore) { }
        }
        // 引擎 detail 的格式是“空间 space_used MB / space_size MB”（已用/总量）。
        // ★ mg133 曾把 “空间 0MB/1150976MB”（已用 0 = 空的）当成“空间满” → ok=false+unknown
        //   → 磁力宅明明 token 有效却一路显示 0/1 可用。这里改回按 已用>=总量（剩余<64MB）判。
        if (r.ok && d.contains("空间 ")) {
            try {
                String sp = d.substring(d.indexOf("空间 ") + 3).trim();
                int sl = sp.indexOf('/');
                String left = sl > 0 ? sp.substring(0, sl) : sp;
                String right = sl > 0 ? sp.substring(sl + 1) : "";
                if (left.endsWith("MB")) left = left.substring(0, left.length() - 2);
                if (right.endsWith("MB")) right = right.substring(0, right.length() - 2);
                long used = Long.parseLong(left.trim());
                long total = right.length() > 0 ? Long.parseLong(right.trim()) : 0;
                if (total > 0 && total - used <= 64) {
                    r.ok = false;
                    r.unknown = true;
                    r.note = d + "（空间剩 " + (total - used) + "MB，不计可用）";
                }
            } catch (Throwable ignore) { }
        }
        // 关键：探测无响应/网络异常是环境问题，不是 token 坏。
        // 之前一律走 dead 路径 -> denyAdd 拉黑 7 天 + prune 删号。
        if (!r.ok) {
            String low = d.toLowerCase();
            if (d.contains("无响应") || d.contains("网络") || d.contains("解密失败")
                    || d.contains("超时") || low.contains("timeout")) {
                r.unknown = true;
            }
        }
        r.note = d.length() > 60 ? d.substring(0, 60) : d;
        return r;
    }

    /** 直接打种子站的登录接口：实测不带 seedr_sbvt 也返回 200 + success:true。 */
    private static Res checkSeedr(Map<String, String> a) {
        Res r = new Res();
        String email = a.get("email");
        String pass = a.get("password");
        if (email == null || pass == null || email.length() == 0 || pass.length() == 0) {
            r.unknown = true;
            r.note = "缺 email/password";
            return r;
        }
        String json = "{\"username\":\"" + jsonEsc(email) + "\",\"password\":\""
                + jsonEsc(pass) + "\",\"rememberme\":1}";
        java.net.HttpURLConnection c = null;
        try {
            java.net.URL u = new java.net.URL("https://www.seedr.cc/api/v0.1/auth/login");
            c = (java.net.HttpURLConnection) u.openConnection();
            c.setRequestMethod("POST");
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setDoOutput(true);
            c.setInstanceFollowRedirects(true);
            c.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                    + "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36");
            c.setRequestProperty("Origin", "https://www.seedr.cc");
            c.setRequestProperty("Referer", "https://www.seedr.cc/");
            c.setRequestProperty("Content-Type", "application/json");
            java.io.OutputStream os = c.getOutputStream();
            os.write(json.getBytes("UTF-8"));
            os.flush();
            os.close();
            int code = c.getResponseCode();
            java.io.InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            String body = readSmall(in);
            r.ok = code == 200 && body != null && body.contains("\"success\":true");
            r.note = "http=" + code + " successFlag=" + r.ok;
            if (!r.ok) {
                // 401/403 = 账号密码/凭证失效，是真死号（要补号）；
                // 其余（429/网络/滑块）才是不确定，不判死。
                if (code == 401 || code == 403) {
                    r.note = "http=" + code + " (账号失效)";
                } else {
                    r.unknown = true;
                }
            } else {
                // 登录成功顺手清云端旧任务，释放 2GB 配额
                int freed = sweepSeedrTasks(c);
                if (freed > 0) r.note += " 清理=" + freed;
                if (lastSeedrTasks >= 0) r.note += " cloud=" + lastSeedrTasks;
                // 队列里还有任务（转存中/未清理）≠ 号死：号能登录、空间没满就是活的，
                // 只标 note 不判死。以前 >0 就判死 → prune 清池 → 每轮补号 → 新号又被
                // 试提交/下载占队列 → 第二天再判死，号池永远在“无号可用”循环里。
                if (lastSeedrTasks > 0) {
                    r.note += " 队列有任务(cloud=" + lastSeedrTasks + "，号活着不判死)";
                }
                // 实测：登录成功 ≠ 能下 —— add_torrent 会 413 容量满。用 account/settings 的
                // space_used/space_max 判满号（>=95% 就算满，不算 usable → 触发补号）
                try {
                    String ck2 = null;
                    for (java.util.Map.Entry<String, java.util.List<String>> e : c.getHeaderFields().entrySet()) {
                        if (e.getKey() == null || !"set-cookie".equalsIgnoreCase(e.getKey())) continue;
                        for (String v : e.getValue()) {
                            if (v != null) {
                                int qi = v.indexOf("RSESS_session=");
                                if (qi >= 0) {
                                    String part = v.substring(qi);
                                    int semi = part.indexOf(';');
                                    ck2 = semi > 0 ? part.substring(0, semi) : part;
                                    break;
                                }
                            }
                        }
                        if (ck2 != null) break;
                    }
                    if (ck2 != null) {
                        String st = seedrReq("GET", "/api/v0.1/account/settings", ck2);
                        if (st != null && st.length() > 0) {
                            org.json.JSONObject sj = new org.json.JSONObject(st).optJSONObject("account");
                            if (sj != null) {
                                long used = sj.optLong("space_used", 0);
                                long max = sj.optLong("space_max", 0);
                                r.note += " 空间=" + (used / 1048576) + "/" + (max / 1048576) + "MB";
                                if (max > 0 && used * 100 / max >= 95) { r.ok = false; r.note += " 空间满"; }
                            } else r.note += " 空间接口无account";
                        } else r.note += " 空间接口失败";
                    } else r.note += " 无RSESS cookie";
                } catch (Throwable x) { r.note += " 空间检查异常=" + x.getClass().getSimpleName(); }
            }
        } catch (Throwable t) {
            r.unknown = true;
            r.note = "检查异常 " + t.getClass().getSimpleName();
        } finally {
            try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
        }
        return r;
    }

    /** 清掉 seedr 云端已完成/失败的旧任务，释放配额。复用已登录连接的 cookie。 */
    static int lastSeedrTasks = -1;

    private static int sweepSeedrTasks(java.net.HttpURLConnection loginConn) {
        String ck = null;
        try {
            for (java.util.Map.Entry<String, java.util.List<String>> e
                    : loginConn.getHeaderFields().entrySet()) {
                if (e.getKey() == null || !"set-cookie".equalsIgnoreCase(e.getKey())) continue;
                for (String v : e.getValue()) {
                    if (v != null && v.startsWith("RSESS_session=")) {
                        ck = v.split(";")[0];
                        break;
                    }
                }
                if (ck != null) break;
            }
        } catch (Throwable ignore) { }
        if (ck == null) return 0;
        String tasks = seedrReq("GET", "/api/v0.1/tasks", ck);
        if (tasks == null || tasks.length() == 0) return 0;
        int removed = 0;
        long now = System.currentTimeMillis();
        try {
            org.json.JSONArray arr = new org.json.JSONObject(tasks).optJSONArray("tasks");
            lastSeedrTasks = arr == null ? 0 : arr.length();
            if (arr == null) return 0;
            for (int i = 0; i < arr.length(); i++) {
                org.json.JSONObject t = arr.optJSONObject(i);
                if (t == null) continue;
                String st = t.optString("state", "");
                // 以前只清 finished/error/failed —— 卡死的 running 任务永远清不掉，
                // 队列被占满 → add_torrent 永远 queue_full_added_to_wishlist → seedr 全死。
                // 现在所有状态都清，仅保留 30 分钟内更新过的（可能正在用）。
                long id = t.optLong("id", 0);
                if (id <= 0) continue;
                // 只清 30 分钟前的，避免抢掉正在用的
                String updated = t.optString("updated_at", "");
                if (updated.length() >= 19) {
                    try {
                        java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                        java.util.Date d = f.parse(updated);
                        if (d != null && now - d.getTime() < 30L * 60 * 1000) continue;
                    } catch (Throwable ignore) { }
                }
                String res = seedrReq("DELETE", "/api/v0.1/tasks/" + id + "?delete_files=1", ck);
                if (res != null && res.contains("\"success\":true")) removed++;
            }
        } catch (Throwable ignore) { }
        if (removed > 0) log("  seedr 清理旧任务 " + removed + " 个");
        return removed;
    }

    private static String seedrReq(String method, String path, String ck) {
        java.net.HttpURLConnection c = null;
        try {
            java.net.URL u = new java.net.URL("https://www.seedr.cc" + path);
            c = (java.net.HttpURLConnection) u.openConnection();
            c.setRequestMethod(method);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setInstanceFollowRedirects(true);
            c.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                    + "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36");
            c.setRequestProperty("Referer", "https://www.seedr.cc/");
            c.setRequestProperty("Cookie", ck);
            int code = c.getResponseCode();
            java.io.InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            return readSmall(in);
        } catch (Throwable t) {
            return null;
        } finally {
            try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
        }
    }

    private static String jsonEsc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }

    private static String readSmall(java.io.InputStream in) {
        if (in == null) return "";
        try {
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
            in.close();
            return bo.toString("UTF-8");
        } catch (Throwable t) {
            return "";
        }
    }

    // ================= 清死号 =================

    /** 死号黑名单（assets 里的号删不掉，只能记下来不再体检）。 */
    private static File denyFile(Context ctx, String line) {
        return new File(new File(ctx.getFilesDir(), "accounts"), "denylist_" + line + ".jsonl");
    }

    private static final long DENY_TTL_MS = 2L * 24 * 3600 * 1000;

    private static java.util.Set<String> denyLoad(Context ctx, String line) {
        java.util.Set<String> set = new java.util.HashSet<String>();
        try {
            File f = denyFile(ctx, line);
            if (!f.exists()) return set;
            long now = System.currentTimeMillis();
            int expired = 0;
            java.util.List<String> valid = new java.util.ArrayList<String>();
            for (String ln : readLines(f)) {
                String t = ln.trim();
                if (t.length() == 0) continue;
                int tab = t.indexOf('\t');
                if (tab < 0) {
                    // 旧格式（无时间戳）：无法判断多久前拉的，按过期处理，让它重新体检一次
                    log("  deny expired (legacy): " + mask(t));
                    expired++;
                    continue;
                }
                String email = t.substring(0, tab);
                long ts = 0;
                try { ts = Long.parseLong(t.substring(tab + 1).trim()); } catch (Throwable ignore) { }
                if (ts > 0 && now - ts < DENY_TTL_MS) { set.add(email); valid.add(t); }
                else { log("  deny expired: " + mask(email)); expired++; }
            }
            // 压缩：把过期条目从文件里真正剔掉（文件只增不减会越积越大）
            if (expired > 0) {
                java.io.File tmp = new java.io.File(f.getParentFile(), f.getName() + ".tmp");
                FileOutputStream fo = new FileOutputStream(tmp, false);
                for (String v : valid) fo.write((v + "\n").getBytes("UTF-8"));
                fo.flush();
                fo.close();
                if (!tmp.renameTo(f)) { tmp.delete(); }
                log("  deny compact: dropped " + expired + " kept " + valid.size());
            }
        } catch (Throwable ignore) { }
        return set;
    }

    /** 试提交发现该号已废（如 torbox 返回 "No settings row for this auth_id"）：
     *  拉黑并删掉这个号，让体检把可用数降下来触发补号。 */
    public static void dropBadAccount(Context ctx, String line, String email) {
        if (ctx == null || email == null || email.length() < 3) return;
        try { denyAdd(ctx, line, email); } catch (Throwable ignore) { }
        try {
            java.util.List<Map<String, String>> one = new java.util.ArrayList<Map<String, String>>();
            Map<String, String> m = new java.util.LinkedHashMap<String, String>();
            m.put("email", email);
            one.add(m);
            prune(ctx, line, one);
        } catch (Throwable ignore) { }
        log("  drop bad " + line + " " + mask(email));
    }

    private static void denyAdd(Context ctx, String line, String email) {
        try {
            if (email == null || email.length() < 5) return;
            File f = denyFile(ctx, line);
            f.getParentFile().mkdirs();
            if (denyLoad(ctx, line).contains(email)) return;
            FileOutputStream fo = new FileOutputStream(f, true);
            fo.write((email + "\t" + System.currentTimeMillis() + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            log("  deny+: " + mask(email));
        } catch (Throwable t) { log("  deny err " + root(t)); }
    }

    /** 重登成功：把号从 denylist 里摘掉，让它重新参与体检。 */
    private static void denyRemove(Context ctx, String line, String email) {
        try {
            if (email == null || email.length() < 5) return;
            File f = denyFile(ctx, line);
            if (!f.exists()) return;
            List<String> keep = new ArrayList<String>();
            boolean hit = false;
            for (String ln : readLines(f)) {
                if (ln == null) continue;
                String k = ln;
                int tab = k.indexOf('\t');
                if (tab > 0) k = k.substring(0, tab);
                if (k.trim().equals(email)) { hit = true; continue; }
                if (ln.trim().length() > 0) keep.add(ln);
            }
            if (!hit) return;
            File tmp = new File(f.getParentFile(), f.getName() + ".tmp");
            FileOutputStream fo = new FileOutputStream(tmp, false);
            for (String v : keep) fo.write((v + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            if (!tmp.renameTo(f)) { tmp.delete(); }
            log("  deny-: " + mask(email));
        } catch (Throwable t) { log("  denyRemove err " + root(t)); }
    }

    private static void prune(Context ctx, String line, List<Map<String, String>> dead) {
        try {
            File f = poolFile(ctx, line);
            if (f == null || !f.exists()) { log("  prune: no file"); return; }
            List<String> keep = new ArrayList<String>();
            List<String> lines = readLines(f);
            java.util.Set<String> deadEmails = new java.util.HashSet<String>();
            for (Map<String, String> d : dead) deadEmails.add(String.valueOf(d.get("email")));
            int removed = 0;
            for (String ln : lines) {
                if (ln.trim().length() == 0) continue;
                boolean isDead = false;
                for (String de : deadEmails) {
                    if (de.length() > 3 && ln.contains("\"" + de + "\"")) { isDead = true; break; }
                }
                if (isDead) removed++; else keep.add(ln);
            }
            if (removed == 0) { log("  prune: nothing matched"); return; }
            File bak = new File(f.getParentFile(), f.getName() + ".bak" + System.currentTimeMillis() / 1000);
            copy(f, bak);
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String ln : keep) { fo.write((ln + "\n").getBytes("UTF-8")); }
            fo.flush();
            fo.close();
            log("  prune: removed=" + removed + " keep=" + keep.size() + " bak=" + bak.getName());
        } catch (Throwable t) {
            log("  prune err " + root(t));
        }
    }

    // ================= 补号 =================

    private static boolean refill(Context ctx, String line) {
        if (line.equals("terabox")) {
            // 用户：App 有补号逻辑，有冷却中的号就立刻补号 → 去掉 tb_next 的“今日 IP 已注册过” SKIP，
            // 每轮体检照常试（真被 code=24 拒也如实记，不再压到明天）
        }
        if (line.equals("pikpak")) {
            // 用户要求：有冷却中的号就立刻补号，不等 pk_next 冷却（原来的 30 分钟 SKIP 去掉）
            // 额度用完 → 体检把号算不可用 → usable<target 会走到这里补号。
            // HeadlessFlow 偶尔第一跑 "captcha/init no url"（网络抖动/captcha 未就绪）就失败，
            // 之前一次失败就放弃、这轮不补了；改成同轮重试一次。
            for (int attempt = 1; attempt <= 2; attempt++) {
                if (HeadlessFlow.sRunning) { log("  refill pikpak: busy"); return false; }
                log("  refill pikpak: HeadlessFlow attempt=" + attempt);
                HeadlessFlow.start(ctx);
                try {
                    HeadlessFlow.sDone.await(8, java.util.concurrent.TimeUnit.MINUTES);
                } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
                boolean got = HeadlessFlow.sAccessToken != null && HeadlessFlow.sAccessToken.length() > 20;
                log("  refill pikpak: " + (got ? "OK " + mask(HeadlessFlow.sEmail) : "FAIL " + HeadlessFlow.sError));
                if (got) return true;
                // captcha/init 409 "too frequent"：这是风控限流，8 秒重试只会更糟。
                // 记下冷却 30 分钟，这段时间体检不再尝试补号。
                if (System.currentTimeMillis() - HeadlessFlow.sRateLimitedAt < 60000L) {
                    // 用户要求：不等冷却，有冷却号就立刻补号；409 限流也继续试（不写 pk_next）
                    log("  refill pikpak: 被限流(409 too frequent)，不等冷却继续补");
                }
                if (attempt < 2) {
                    try { Thread.sleep(8000); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); return false; }
                }
            }
            return false;
        }
        if (line.equals("seedr")) {
            long nd = ctx.getSharedPreferences("poolmaint", 0).getLong("sd_next", 0);
            if (System.currentTimeMillis() < nd) {
                log("  refill seedr: SKIP 退避剩 " + ((nd - System.currentTimeMillis()) / 60000) + "min");
                return false;
            }
            long t0 = System.currentTimeMillis();
            try {
                java.util.Map<String, String> mp = SeedrRefill.run(ctx);
                log("  refill seedr: OK " + mask(String.valueOf(mp.get("email")))
                        + " cost=" + (System.currentTimeMillis() - t0) + "ms");
                try {
                    Class<?> pool = Class.forName("com.coretools.magnet.cred.AccountPool");
                    pool.getMethod("append", Context.class, String.class, Map.class)
                            .invoke(null, ctx, line, mp);
                    log("  refill seedr: appended");
                } catch (Throwable t2) { log("  refill seedr: append err " + root(t2)); }
                return true;
            } catch (Throwable t) {
                log("  refill seedr: FAIL " + t.getMessage());
                ctx.getSharedPreferences("poolmaint", 0).edit()
                        .putLong("sd_next", System.currentTimeMillis() + 30 * 60 * 1000L).apply();
                return false;
            }
        }
        // torbox 走纯 HTTP 注册：WebView/CDP 那条路在这台机器上握手必然失败
        // （abstract socket EAGAIN），而且 TorboxRegistrar(Context) 会把 Supabase
        // apikey 传成 null 导致 signup 401。这里直接用验证过的 HTTP 流程。
        if (line.equals("torbox")) {
            try {
                java.util.Map<String, String> got = TorboxHttpReg.register();
                log("  refill torbox: OK " + mask(String.valueOf(got.get("email"))));
                try {
                    Class<?> pool = Class.forName("com.coretools.magnet.cred.AccountPool");
                    pool.getMethod("append", Context.class, String.class, java.util.Map.class)
                            .invoke(null, ctx, line, got);
                    log("  refill torbox: appended");
                } catch (Throwable t2) { log("  refill torbox: append err " + root(t2)); }
                return true;
            } catch (Throwable t) {
                log("  refill torbox: FAIL " + root(t));
                return false;
            }
        }
        String cls = line.equals("terabox") ? "com.coretools.magnet.cred.TeraboxRegistrar"
                : line.equals("torbox") ? "com.coretools.magnet.cred.TorboxRegistrar"
                : line.equals("seedr") ? "com.coretools.magnet.cred.SeedrRegistrar" : null;
        if (cls == null) return false;
        long t0 = System.currentTimeMillis();
        try {
            Class<?> c = Class.forName(cls);
            // TorboxRegistrar(Context) 这个构造器把 apikey 传 null，导致
            // db.torbox.app/auth/v1/signup 必然 401 "No API key found"。
            // 用三参数构造器 (Context, Proxy, String) 显式传 Supabase anon key。
            Object reg;
            if ("torbox".equals(line)) {
                reg = c.getConstructor(Context.class, java.net.Proxy.class, String.class)
                        .newInstance(ctx, java.net.Proxy.NO_PROXY, TORBOX_SUPABASE_ANON);
            } else {
                reg = c.getConstructor(Context.class).newInstance(ctx);
            }
            Object out = c.getMethod("register").invoke(reg);
            Map<?, ?> mp = (Map<?, ?>) out;
            String email = String.valueOf(mp.get("email"));
            log("  refill " + line + ": OK " + mask(email) + " cost=" + (System.currentTimeMillis() - t0) + "ms");
            try {
                Class<?> pool = Class.forName("com.coretools.magnet.cred.AccountPool");
                pool.getMethod("append", Context.class, String.class, Map.class).invoke(null, ctx, line, mp);
                log("  refill " + line + ": appended");
            } catch (Throwable t2) { log("  refill " + line + ": append err " + root(t2)); }
            return true;
        } catch (InvocationTargetException ite) {
            Throwable t = ite.getCause() == null ? ite : ite.getCause();
            String msg = String.valueOf(t.getMessage());
            log("  refill " + line + ": FAIL " + msg);
            if (line.equals("seedr")) ctx.getSharedPreferences("poolmaint", 0).edit()
                    .putLong("sd_next", System.currentTimeMillis() + 30 * 60 * 1000L).apply();
            // terabox 的 code=24 "today register suc before" 不能当“按 IP 每天限 1 个”：
            // 报告（TeraBox邮箱注册闭环实测）同出口同天多账号注册成功；成功流程每次开全新
            // Chromium context（空 cookie）。App 之前只清 ndus，设备 cookie 还在 → 24。
            // 29.23：TeraboxRegistrar 注册前清空 WebView 全部 cookie；这里只 15 分钟冷却再试。
            if (line.equals("terabox") && msg.contains("\"code\":24")) {
                ctx.getSharedPreferences("poolmaint", 0).edit()
                        .putLong("tb_next", System.currentTimeMillis() + 15 * 60 * 1000L).apply();
                log("  refill terabox: code 24（设备/浏览器今日已注册）→ 清 cookie 后 15 分钟再试");
            }
            return false;
        } catch (Throwable t) {
            log("  refill " + line + ": ERR " + root(t));
            return false;
        }
    }

    // ================= 工具 =================

    static final class Http {
        int code;
        String body = "";
    }

    private static Http get0(String url, String token, String captcha) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        // Web profile 的 about/captcha 同样要桌面 Electron UA（Android UA 曾被 4126/400 拒）
        c.setRequestProperty("User-Agent", PC_UA);
        c.setRequestProperty("Accept", "application/json");
        if (token != null) c.setRequestProperty("Authorization", "Bearer " + token);
        if (captcha != null) c.setRequestProperty("X-Captcha-Token", captcha);
        c.setRequestProperty("X-Device-Id", PkSign.deviceId());
        // 手动复现 about=200 必须有 X-Client-Id（之前 get0 没带 → about=400）
        c.setRequestProperty("X-Client-Id", PK_CLIENT);
        c.setConnectTimeout(15000);
        c.setReadTimeout(25000);
        Http h = new Http();
        h.code = c.getResponseCode();
        h.body = read(c, h.code);
        c.disconnect();
        return h;
    }

    // PC profile 盐表（module 56433，mitmproxy 实抓验证）
    static final String[] PC_SALTS = {
        "KHBJ07an7ROXDoK7Db",
        "G6n399rSWkl7WcQmw5rpQInurc1DkLmLJqE",
        "JZD1A3M4x+jBFN62hkr7VDhkkZxb9g3rWqRZqFAAb",
        "fQnw/AmSlbbI91Ik15gpddGgyU7U",
        "/Dv9JdPYSj3sHiWjouR95NTQff",
        "yGx2zuTjbWENZqecNI+edrQgqmZKP",
        "ljrbSzdHLwbqcRn",
        "lSHAsqCkGDGxQqqwrVu",
        "TsWXI81fD1",
        "vk7hBjawK/rOSrSWajtbMk95nfgf3",
    };

    /** PC profile captcha：clientVersion 字面量 undefined + 固定时间戳 + PC 盐表。 */
    static String pkCaptchaPc(String action, String dev) { return pkCaptchaPc(action, dev, ""); }

    /** PC captcha：meta.user_id 必须是 token 的 sub（实测：空 → files 400 captcha_invalid，填 sub → 成功） */
    static String pkCaptchaPc(String action, String dev, String uid) {
        try {
            final String ts = "1794625834642";
            String raw = "YvtoWO6GNHiuCl7x" + "undefined" + "mypikpak.com" + dev + ts;
            for (String salt : PC_SALTS) raw = md5(raw + salt);
            String sign = "1." + raw;
            JSONObject meta = new JSONObject();
            meta.put("timestamp", ts);
            meta.put("client_version", "undefined");
            meta.put("package_name", "mypikpak.com");
            meta.put("captcha_sign", sign);
            meta.put("channel", "pc");
            meta.put("app_version", "2.16.1");
            meta.put("device_id", dev);
            meta.put("user_id", uid == null ? "" : uid);
            JSONObject body = new JSONObject();
            body.put("client_id", "YvtoWO6GNHiuCl7x");
            body.put("action", action);
            body.put("device_id", dev);
            body.put("meta", meta);
            body.put("redirect_uri", "xlaccsdk01://xbase.cloud/callback?state=harbor");
            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/shield/captcha/init").openConnection();
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setRequestProperty("Content-Type", "application/json; charset=utf-8");
            c.setRequestProperty("User-Agent", PC_UA);
            c.setRequestProperty("X-Device-Id", dev);
            c.setRequestProperty("X-Client-Id", "YvtoWO6GNHiuCl7x");
            c.setRequestProperty("Origin", "https://pc.mypikpak.com");
            c.setRequestProperty("Referer", "https://pc.mypikpak.com");
            OutputStream os = c.getOutputStream();
            os.write(body.toString().getBytes("UTF-8"));
            os.flush(); os.close();
            int code = c.getResponseCode();
            String resp = read(c, code);
            c.disconnect();
            if (code == 200 && resp != null) {
                return new JSONObject(resp).optString("captcha_token", null);
            }
            Log.w(TAG, "pkCaptchaPc " + code + " " + (resp == null ? "" : resp.substring(0, Math.min(80, resp.length()))));
        } catch (Throwable t) {
            Log.w(TAG, "pkCaptchaPc " + t);
        }
        return null;
    }

    static String md5(String in) {
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("MD5");
            byte[] b = md.digest(in.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte x : b) sb.append(String.format("%02x", x & 0xff));
            return sb.toString();
        } catch (Throwable t) { return in; }
    }

    private static Http get0Pc(String url, String token, String captcha, String dev) {
        Http h = new Http();
        try {
            HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
            c.setRequestProperty("User-Agent", PC_UA);
            c.setRequestProperty("Accept", "*/*");
            if (token != null) c.setRequestProperty("Authorization", "Bearer " + token);
            if (captcha != null) c.setRequestProperty("X-Captcha-Token", captcha);
            c.setRequestProperty("X-Device-Id", dev);
            c.setRequestProperty("X-Client-Id", "YvtoWO6GNHiuCl7x");
            c.setRequestProperty("X-Client-Version", "2.16.1.5956");
            c.setRequestProperty("X-Protocol-Version", "301");
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            h.code = c.getResponseCode();
            h.body = read(c, h.code);
            c.disconnect();
        } catch (Throwable t) {
            h.code = -1;
            h.body = String.valueOf(t);
        }
        return h;
    }

    private static String pkCaptcha() { return pkCaptcha("POST:/v1/auth/signin"); }

    /** captcha 与 action 强绑定（GET:/drive/v1/about 必须用它自己的），换 action 不能用旧 token。 */
    private static String pkCaptcha(String action) {
        if (action == null) action = "POST:/v1/auth/signin";
        if (!action.contains("signin")) {
            // 非 signin 的 action 不缓存（避免与 sCap 混用）
            return PkSign.token(action);
        }
        long now = System.currentTimeMillis();
        if (sCap != null && now - sCapTs < CAP_TTL) return sCap;
        if (now < sCapBlockedUntil) return null;
        String t = PkSign.token(action);
        if (t != null) { sCap = t; sCapTs = now; }
        return t;
    }

    /** PC profile 设备号：32 位 hex，第 13 位 4，第 17 位 8/9/a/b（等价桌面客户端 d()）。 */
    private static String pcDeviceId() {
        String h = java.util.UUID.randomUUID().toString().replace("-", "");
        char[] cs = h.toCharArray();
        cs[12] = '4';
        int b = (Character.digit(cs[16], 16) & 0x3) | 0x8;
        cs[16] = Character.forDigit(b, 16);
        return new String(cs);
    }

    /**
     * 密码 signin（Web profile）：token 过期 + rt 失效时最后的救命路径。
     * 实测（2026-12-14）：批量注册的两个号 rt 全 4126，但 password signin 都能成功 ——
     * 号没死，只是 token 层失效。signin 的 captcha meta.username 必须等于邮箱。
     */

    /** 变体探测：把同一个 password signin 用不同 captcha 传法发一遍，看哪种能过（当前 4002）。 */
    private static String[] pkSigninTry(String email, String pwd, String cap,
                                        boolean bodyTok, boolean headerTok) {
        try {
            JSONObject body = new JSONObject();
            body.put("client_id", PK_CLIENT);
            body.put("client_secret", "1NIH5R1IEe2pAxZE3hv3uA");
            body.put("grant_type", "password");
            body.put("username", email);
            body.put("password", pwd);
            if (bodyTok && cap != null) body.put("captcha_token", cap);
            HttpURLConnection c = (HttpURLConnection) new URL(
                    "https://user.mypikpak.com/v1/auth/signin").openConnection();
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setConnectTimeout(15000);
            c.setReadTimeout(25000);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", PK_UA);
            c.setRequestProperty("X-Client-Id", PK_CLIENT);
            c.setRequestProperty("X-Device-Id",
                    PkSign.lastDev() != null ? PkSign.lastDev() : PkSign.deviceId());
            if (headerTok && cap != null) c.setRequestProperty("X-Captcha-Token", cap);
            OutputStream os = c.getOutputStream();
            os.write(body.toString().getBytes("UTF-8"));
            os.flush(); os.close();
            int code = c.getResponseCode();
            String resp = read(c, code);
            c.disconnect();
            return new String[]{String.valueOf(code), resp == null ? "" : resp};
        } catch (Throwable t) {
            return new String[]{"-1", String.valueOf(t)};
        }
    }

    private static void pkLogSignin(String tag, String[] r) {
        try {
            String line = tag + " http=" + r[0] + " resp="
                    + (r[1] == null ? "" : r[1].substring(0, Math.min(2000, r[1].length()))) + "\n";
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    sCtx.getFilesDir() + "/pksign.log", true);
            fo.write(line.getBytes("UTF-8"));
            fo.close();
            Log.i(TAG, "pkSignin " + line);
        } catch (Throwable ignore) { }
    }

    static JSONObject pkSigninPwd(String email, String pwd) {
        if (email == null || pwd == null || email.length() < 5 || pwd.length() < 6) return null;
        for (int attempt = 0; attempt < 2; attempt++) {
            try {
                String cap = PkSign.token("POST:/v1/auth/signin", email);
                if (cap == null) { JSONObject o = new JSONObject(); o.put("error", "no_captcha"); return o; }
                JSONObject body = new JSONObject();
                body.put("client_id", PK_CLIENT);
                body.put("client_secret", "1NIH5R1IEe2pAxZE3hv3uA");
                body.put("grant_type", "password");
                body.put("username", email);
                body.put("password", pwd);
                body.put("captcha_token", cap);   // 报告脚本：captcha_token 放 body
                HttpURLConnection c = (HttpURLConnection) new URL(
                        "https://user.mypikpak.com/v1/auth/signin").openConnection();
                c.setRequestMethod("POST");
                c.setDoOutput(true);
                c.setConnectTimeout(15000);
                c.setReadTimeout(25000);
                c.setRequestProperty("Content-Type", "application/json");
                c.setRequestProperty("User-Agent", PK_UA);
                c.setRequestProperty("X-Client-Id", PK_CLIENT);
                c.setRequestProperty("X-Client-Version", "1.0.0");
                c.setRequestProperty("X-Device-Id",
                        PkSign.lastDev() != null ? PkSign.lastDev() : PkSign.deviceId());
                OutputStream os = c.getOutputStream();
                os.write(body.toString().getBytes("UTF-8"));
                os.flush(); os.close();
                int code = c.getResponseCode();
                String resp = read(c, code);
                c.disconnect();
                Log.i(TAG, "pkSignin capLen=" + cap.length() + " capUrl=" + (PkSign.sLastCapUrl == null ? 0 : PkSign.sLastCapUrl.length()) + " http=" + code + " resp=" + (resp == null ? "" : resp.length() > 2000 ? resp.substring(0, 2000) : resp));
                try {
                    java.io.FileOutputStream fo = new java.io.FileOutputStream(
                            sCtx.getFilesDir() + "/pksign.log", true);
                    fo.write(("http=" + code + " capLen=" + cap.length() + " capUrl=" + (PkSign.sLastCapUrl == null ? 0 : PkSign.sLastCapUrl.length()) + " resp=" + (resp == null ? "" : resp.length() > 2000 ? resp.substring(0, 2000) : resp) + "\n").getBytes("UTF-8"));
                    fo.close();
                } catch (Throwable ignore) { }
                if (code == 200 && resp != null) {
                    JSONObject j = new JSONObject(resp);
                    if (j.optString("access_token", "").length() > 20) return j;
                }
                if (code == 400 && resp != null && resp.contains("4002")) {
                    try {
                        String[] vB = pkSigninTry(email, pwd,
                                PkSign.token("POST:/v1/auth/signin", email), true, true);
                        pkLogSignin("B(body+header)", vB);
                        if ("200".equals(vB[0])) {
                            JSONObject jb = new JSONObject(vB[1]);
                            if (jb.optString("access_token", "").length() > 20) return jb;
                        }
                        String[] vC = pkSigninTry(email, pwd,
                                PkSign.token("POST:/v1/auth/signin", email), true, false);
                        pkLogSignin("C(bodyOnly)", vC);
                        if ("200".equals(vC[0])) {
                            JSONObject jc = new JSONObject(vC[1]);
                            if (jc.optString("access_token", "").length() > 20) return jc;
                        }
                        // 低风险 token（capUrl 空，如 367 字符）有约 40% 概率直接 200；review 是账号级的，
                        // 换新 deviceId 重新换 token 再试几次能过；拿到 url 的高风险 token 只能走天御。
                        if (PkSign.sLastCapUrl != null && PkSign.sLastCapUrl.length() == 0) {
                            for (int ri = 0; ri < 4; ri++) {
                                String rc2 = PkSign.token("POST:/v1/auth/signin", email);
                                if (rc2 == null) break;
                                if (PkSign.sLastCapUrl != null && PkSign.sLastCapUrl.length() > 0) break;
                                String[] rv = pkSigninTry(email, pwd, rc2, true, false);
                                pkLogSignin("S" + (ri + 1), rv);
                                if ("200".equals(rv[0])) {
                                    JSONObject jr = new JSONObject(rv[1]);
                                    if (jr.optString("access_token", "").length() > 20) return jr;
                                }
                                try { Thread.sleep(800L); } catch (Throwable ignore) { }
                            }
                        }

                    } catch (Throwable ignore) { }
                }
                JSONObject o = new JSONObject();
                o.put("_http", code);
                o.put("error", "signin_http_" + code);
                o.put("error_description", resp == null ? "" : resp.substring(0, Math.min(80, resp.length())));
                return o;
            } catch (Throwable t) {
                Log.w(TAG, "pkSigninPwd " + t);
            }
        }
        JSONObject o = new JSONObject();
        try { o.put("error", "signin_exception"); } catch (Throwable ignore) { }
        return o;
    }

    static JSONObject pkRefresh(Map<String, String> a) {
        String rt = a.get("refresh_token");
        if (rt == null || rt.length() < 20) {
            JSONObject o = new JSONObject();
            try { o.put("error", "no_refresh_token"); } catch (Throwable ignore) { }
            return o;
        }
        // PC profile 的号（client_id=YvtoWO6GNHiuCl7x）必须用 PC 客户端刷新：
        // 实测验证（2026-12-14）：
        //   Web profile 刷 PC 的 rt -> 400 invalid refresh token（误判号死）
        //   PC profile 刷 PC 的 rt -> 200 成功（新 at=1014 rt=142）
        String cid0 = a.get("client_id");
        final boolean pc = cid0 != null && cid0.contains("YvtoWO6GNHiuCl7x");
        final String useCid = pc ? "YvtoWO6GNHiuCl7x" : PK_CLIENT;
        String dev = a.get("device_id");
        if (pc) {
            if (dev == null || dev.length() != 32) dev = pcDeviceId();
        } else {
            dev = PkSign.deviceId();
        }
        for (int attempt = 0; attempt < 2; attempt++) {
            try {
                JSONObject body = new JSONObject();
                body.put("client_id", useCid);
                body.put("client_secret", "1NIH5R1IEe2pAxZE3hv3uA");
                body.put("grant_type", "refresh_token");
                body.put("refresh_token", rt);

                HttpURLConnection c = (HttpURLConnection) new URL(
                        "https://user.mypikpak.com/v1/auth/token").openConnection();
                c.setRequestMethod("POST");
                c.setDoOutput(true);
                c.setConnectTimeout(15000);
                c.setReadTimeout(25000);
                c.setRequestProperty("Content-Type", "application/json");
                if (pc) {
                    // PC 桌面客户端头（mitmproxy 实抓 v2.16.1.5956）：
                    // UA 必须是 MainWindow + Electron 串，纯浏览器 UA 会被反爬 403 error_code:7
                    c.setRequestProperty("User-Agent",
                            "MainWindow Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                                    + "(KHTML, like Gecko) PikPak/2.16.1.5956 Chrome/150.0.7871.250 "
                                    + "Electron/43.8.6 Safari/537.36");
                    c.setRequestProperty("X-Client-Version", "2.16.1.5956");
                    c.setRequestProperty("X-Protocol-Version", "301");
                } else {
                    // Web profile 的 refresh 也必须用桌面 Electron UA！
                    // 实测（20:46）：桌面 UA 三个号全部 refresh OK；
                    // 之前的 Android UA（PK_UA）一律 4126 invalid refresh token。
                    c.setRequestProperty("User-Agent", PC_UA);
                    c.setRequestProperty("X-Client-Version", "2.16.1.5956");
                    c.setRequestProperty("X-Protocol-Version", "301");
                }
                c.setRequestProperty("X-Client-Id", useCid);
                c.setRequestProperty("X-Device-Id", dev);
                OutputStream os = c.getOutputStream();
                os.write(body.toString().getBytes("UTF-8"));
                os.flush(); os.close();
                int code = c.getResponseCode();
                String resp = read(c, code);
                c.disconnect();
                JSONObject j;
                try { j = new JSONObject(resp); } catch (Throwable t) { j = new JSONObject(); }
                if (code == 200) return j;
                j.put("_http", code);
                if (code == 429 || code == 409 || resp.contains("\"error_code\":10")
                        || resp.contains("frequent")) {
                    try { Thread.sleep(2500L); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
                    if (attempt == 0) continue;
                    j.put("error", "rate_limited");
                    return j;
                }
                return j;
            } catch (Throwable t) {
                Log.w(TAG, "pkRefresh err " + t);
                if (attempt == 1) {
                    JSONObject o = new JSONObject();
                    try { o.put("error", "net"); } catch (Throwable ignore) { }
                    return o;
                }
            }
        }
        return null;
    }

    private static long pkNext(Context ctx) {
        try { return ctx.getSharedPreferences("poolmaint", 0).getLong("pk_next", 0); } catch (Throwable t) { return 0; }
    }

    private static void setPkNext(Context ctx, long ts) {
        try { ctx.getSharedPreferences("poolmaint", 0).edit().putLong("pk_next", ts).apply(); } catch (Throwable t) { }
    }

    private static boolean vpnOn(Context ctx) {
        try {
            ConnectivityManager cm = (ConnectivityManager) ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
            Network n = cm.getActiveNetwork();
            if (n == null) return false;
            NetworkCapabilities nc = cm.getNetworkCapabilities(n);
            return nc != null && nc.hasTransport(NetworkCapabilities.TRANSPORT_VPN);
        } catch (Throwable t) { return false; }
    }

    /**
     * 读某条线路的账号池。
     *
     * <p>原来只调 CredentialLoader.loadPool —— 它**只读 assets**（打包内置的那份），
     * 而补号成功是写到 files/accounts/&lt;line&gt;_accounts.jsonl 的。
     * 结果：进度读不到补进来的号，usable 永远按 assets 里那批「token_valid=true」算，
     * need=target-usable 恒 ≤0 → 永远不补号。这就是「pikpak 不自动补号」的根因。
     *
     * <p>现在改成：**先读 files，有内容就以它为准**，没有才回退 assets。
     */
    private static List<Map<String, String>> load(Context ctx, String line) {
        List<Map<String, String>> fromFiles = loadFile(ctx, line);
        if (!fromFiles.isEmpty()) return fromFiles;
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            Map<?, ?> pool = (Map<?, ?>) cl.getMethod("loadPool", Context.class).invoke(null, ctx);
            List<?> l = (List<?>) pool.get(line);
            List<Map<String, String>> out = new ArrayList<Map<String, String>>();
            if (l != null) for (Object o : l) out.add((Map<String, String>) o);
            return out;
        } catch (Throwable t) { return new ArrayList<Map<String, String>>(); }
    }

    /** 直接解析 files/accounts/&lt;line&gt;_accounts.jsonl。 */
    private static List<Map<String, String>> loadFile(Context ctx, String line) {
        List<Map<String, String>> out = new ArrayList<Map<String, String>>();
        try {
            File f = poolFile(ctx, line);
            if (f == null || !f.exists()) return out;
            BufferedReader br = new BufferedReader(new InputStreamReader(
                    new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (s.length() < 2 || s.charAt(0) != '{') continue;
                try {
                    org.json.JSONObject o = new org.json.JSONObject(s);
                    Map<String, String> m = new HashMap<String, String>();
                    java.util.Iterator<String> it = o.keys();
                    while (it.hasNext()) {
                        String k = it.next();
                        m.put(k, String.valueOf(o.opt(k)));
                    }
                    if (m.get("email") != null
                            // cilizhai 的登录页条目只有 token/line/saved_at，没有 email；
                            // 要求 email 会把新登录的 token 整行丢掉，退回 cred 层读旧 token。
                            || ("cilizhai".equals(line) && m.get("token") != null
                                && m.get("token").length() >= 5)) {
                        out.add(m);
                    }
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable t) {
            log("  loadFile " + line + " 失败 " + t);
        }
        return out;
    }

    private static File poolFile(Context ctx, String line) {
        File dir = new File(ctx.getFilesDir(), "accounts");
        File f = new File(dir, line + "_accounts.jsonl");
        return f.exists() ? f : null;
    }

    private static List<String> readLines(File f) throws Exception {
        List<String> out = new ArrayList<String>();
        FileInputStream in = new FileInputStream(f);
        ByteArrayOutputStream bo = new ByteArrayOutputStream();
        byte[] b = new byte[8192];
        int n;
        while ((n = in.read(b)) > 0) bo.write(b, 0, n);
        in.close();
        for (String ln : new String(bo.toByteArray(), "UTF-8").split("\n")) out.add(ln);
        return out;
    }

    private static void copy(File a, File b) throws Exception {
        FileInputStream in = new FileInputStream(a);
        FileOutputStream out = new FileOutputStream(b);
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
        out.flush(); out.close(); in.close();
    }

    private static String read(HttpURLConnection c, int code) {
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

    private static String errCode(String body) {
        try {
            JSONObject j = new JSONObject(body);
            return j.optString("error_code", "");
        } catch (Throwable t) { return ""; }
    }

    private static long parseLong(String s) {
        try { return Long.parseLong(s.trim()); } catch (Throwable t) { return 0; }
    }

    private static String gb(long bytes) {
        return String.format(java.util.Locale.US, "%.1f", bytes / 1024.0 / 1024.0 / 1024.0);
    }

    private static String cut(String s) { return s == null ? "" : s.substring(0, Math.min(140, s.length())); }

    private static String mask(String s) {
        if (s == null || s.length() == 0) return "?";
        int at = s.indexOf('@');
        if (at <= 3) return s;
        return s.substring(0, 3) + "…" + s.substring(at);
    }

    private static String root(Throwable t) {
        while (t.getCause() != null && t.getCause() != t) t = t.getCause();
        return t.getClass().getSimpleName() + (t.getMessage() == null ? "" : ": " + t.getMessage());
    }

    /** 账号目录里的 .bak 只留最近 5 个，其余删掉（每次 prune 都会生成一份）。 */
    private static void pruneOldBaks(Context ctx) {
        try {
            File dir = new File(ctx.getFilesDir(), "accounts");
            File[] fs = dir.listFiles();
            if (fs == null) return;
            java.util.List<File> baks = new java.util.ArrayList<File>();
            for (File f : fs) if (f.getName().contains(".bak")) baks.add(f);
            if (baks.size() <= 5) return;
            java.util.Collections.sort(baks, new java.util.Comparator<File>() {
                public int compare(File a, File b) { return Long.compare(b.lastModified(), a.lastModified()); }
            });
            int removed = 0;
            for (int i = 5; i < baks.size(); i++) if (baks.get(i).delete()) removed++;
            if (removed > 0) log("cleanup: 删掉 " + removed + " 个旧 .bak");
        } catch (Throwable ignore) { }
    }

    private static final String MainActivityCls = "com.coretools.magnet.ui.MainActivity";

    private static int unknownStreak(Context ctx, String line) {
        try { return ctx.getSharedPreferences("poolmaint", 0).getInt("unk_" + line, 0); }
        catch (Throwable t) { return 0; }
    }

    private static void setUnknownStreak(Context ctx, String line, int n) {
        try { ctx.getSharedPreferences("poolmaint", 0).edit().putInt("unk_" + line, n).apply(); }
        catch (Throwable ignore) { }
    }

    private static void log(String s) {
        Log.i(TAG, s);
        BUF.append(s).append('\n');
    }

    private static void dump(Context ctx) {
        try {
            // 网络不通/区域受限的线路这一轮不写状态，用上一次的值兜住，别让整条线路从面板消失
            File stFile = new File(ctx.getFilesDir(), "poolstatus.json");
            if (stFile.exists()) {
                try {
                    byte[] b = new byte[(int) stFile.length()];
                    java.io.FileInputStream in = new java.io.FileInputStream(stFile);
                    int n = in.read(b);
                    in.close();
                    if (n > 0) {
                        JSONObject old = new JSONObject(new String(b, 0, n, "UTF-8"));
                        java.util.Iterator<String> it = old.keys();
                        while (it.hasNext()) {
                            String k = it.next();
                            if (k.startsWith("_")) continue;
                            if (!STATUS.containsKey(k)) STATUS.put(k, old.optString(k, ""));
                        }
                    }
                } catch (Throwable ignore) { }
            }
            JSONObject st = new JSONObject();
            for (Map.Entry<String, String> e : STATUS.entrySet()) st.put(e.getKey(), e.getValue());
            st.put("_ts", new java.text.SimpleDateFormat("HH:mm:ss", java.util.Locale.US)
                    .format(new java.util.Date()));
            if (!SKIPPED.isEmpty()) {
                StringBuilder sb = new StringBuilder();
                for (Map.Entry<String, String> e : SKIPPED.entrySet()) {
                    if (sb.length() > 0) sb.append("，");
                    sb.append(e.getKey()).append("(").append(e.getValue()).append(")");
                }
                st.put("_skip", sb.toString());
            }
            FileOutputStream sf = new FileOutputStream(new File(ctx.getFilesDir(), "poolstatus.json"), false);
            sf.write(st.toString().getBytes("UTF-8"));
            sf.flush();
            sf.close();
            File f = new File(ctx.getFilesDir(), "poolmaint.log");
            FileOutputStream fo = new FileOutputStream(f, false);
            fo.write(BUF.toString().getBytes("UTF-8"));
            fo.flush(); fo.close();
            // 每轮写盘后清空缓冲，否则内存和日志文件都会无限增长
            BUF.setLength(0);
        } catch (Throwable ignore) { }
    }
}
