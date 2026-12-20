package com.coretools.magnet;

import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStreamReader;

/**
 * 下载失败自动换线。
 *
 * <p>原来的链路是「选一条线 → 交给 DownloadService → 一条道走到黑」，失败了不会换（红队第 13 点）。
 * 这里在 Java 层加一个看门狗：启动下载后盯 TaskStore 的记录，
 * 一段时间内拿不到成功记录就用候选列表里的下一条重新拉起 DownloadService。
 * DownloadService 本身不用改。</p>
 */
public final class RetryWatch {
    private static final String TAG = "RetryWatch";
    /** 每条线路给多少时间：短于这个不算失败，只是慢。 */
    private static final long PER_LINE_MS = 90_000L;
    /**
     * 线路级死活：云端"不秒传"就等于这条线对这个种子没用（用户明确定义），
     * 所以云端只给 90 秒；BT/直连靠 peer 慢慢攒，给 5 分钟。
     */
    /** 下载目录当前总字节：用来判断"慢但在动"还是"彻底挂死"。 */
    private static long dirBytes(Context ctx) {
        try {
            // 真在写的是**应用私有** files/downloads。之前只统计
            // getExternalFilesDir("downloads")（是空目录），等于永远返回 0，
            // 于是 grew 恒为 false → 云端明明在下也被 90 秒判死 → 三条线来回抽搐。
            long n = 0;
            java.io.File priv = new java.io.File(ctx.getFilesDir(), "downloads");
            if (priv.exists()) n += sizeOf(priv);
            java.io.File ext = ctx.getExternalFilesDir("downloads");
            if (ext != null && ext.exists()) n += sizeOf(ext);
            return n;
        } catch (Throwable t) { return 0; }
    }

    /** 只统计真正的下载数据；报告/备份/日志写在同目录，算进来会被误判成"在长"。 */
    private static boolean isDataFile(java.io.File f) {
        String n = f.getName().toLowerCase(java.util.Locale.ROOT);
        return !(n.endsWith(".json") || n.endsWith(".jsonl") || n.endsWith(".md")
                || n.endsWith(".log") || n.endsWith(".txt") || n.endsWith(".tmp"));
    }

    private static long sizeOf(java.io.File f) {
        if (f == null) return 0;
        if (f.isFile()) {
            if (!isDataFile(f)) return 0;
            // 只算活跃文件：旧残留/别的写入者不会把死线路喂成"在长"
            if (System.currentTimeMillis() - f.lastModified() > 5 * 60_000L) return 0;
            // 稀疏/预分配文件（pikpak 这类先 setLength 的）length() 一上来就是全量，
            // 看 length() 永远不增长 → grew=false → 300 秒 starved 判死，把下得好好的
            // pikpak 换走（用户实测：pikpak 正常下载中被换成磁力宅）。
            // 改看实际占用块数（st_blocks*512）才是真实写入量。
            try {
                android.system.StructStat st = android.system.Os.stat(f.getAbsolutePath());
                long blocks = st.st_blocks * 512L;
                if (blocks > 0) return Math.min(blocks, f.length());
            } catch (Throwable ignore) { }
            return f.length();
        }
        long n = 0;
        java.io.File[] kids = f.listFiles();
        if (kids != null) for (java.io.File k : kids) n += sizeOf(k);
        return n;
    }

    private static boolean isCloud(String line) {
        return "pikpak".equals(line) || "terabox".equals(line) || "torbox".equals(line)
                || "seedr".equals(line) || "cilizhai".equals(line);
    }

    private static long timeoutOf(String line) {
        if (line == null) return 5 * 60_000L;
        if ("bt".equals(line) || "webseed".equals(line) || "p2sp".equals(line))
            return 5 * 60_000L;
        // terabox 的 resolve 是「转存 + 取链」两跳，全程没有本地字节增长，
        // 看门狗只能靠秒表判死。实测美国节点下 90 秒不够，会误杀；
        // 给它 150 秒，其余云端保持 90 秒。
        if ("terabox".equals(line)) return 300_000L;   // 实测 status=1 还在转存，150s 不够
        return 300_000L;   // 云端：转存中(status=1) 实测 >90s，给 5 分钟再判
    }
    /** 云端阶段总预算：4 条云端各 90s 已经够久，超了就跳到直连/BT，否则 9 条要十几分钟。 */
    private static final long CLOUD_BUDGET_MS = 20 * 60_000L;

    private RetryWatch() { }

    /** MainActivity$5 启动首个下载后调用（smali 只加这一行）。 */
    /** 同一磁力只允许一条看门狗：PoolService 每 tick、MainActivity、PickTest 各起一条会互相 force 抢占。 */
    private static final java.util.Set<String> WATCHING =
            java.util.Collections.synchronizedSet(new java.util.HashSet<String>());

    public static void start(final Context ctx, final String magnet, final String name) {
        String k0;
        try { k0 = PikpakPick.hexOf(magnet); } catch (Throwable t) { k0 = String.valueOf(magnet); }
        if (k0 == null || k0.length() == 0) k0 = String.valueOf(magnet);
        final String key = k0;
        if (!WATCHING.add(key)) {
            Log.i(TAG, "watch already running for " + (key.length() > 8 ? key.substring(0, 8) : key));
            return;
        }
        // 用 rankedCsv() 而不是直接读 lastRanked：后者在「强制指定线路」时是空的，
        // 但 rankedCsv() 会回退到 PRIORITY 顺序，保证永远有候选可换。
        // 换线必须看完整候选（含直连/BT），否则云端全失败后 BT 永远轮不到
        String csv = RouteSelector2.fullCsvOf(magnet);
        String[] parsed = (csv == null || csv.length() == 0) ? new String[0] : csv.split(",");
        if (parsed.length <= 1) {
            // 单候选（常见：只剩 BT）也必须监控——否则引擎挂死后"下载中"永远挂着，
            // 既不报失败也不报"全部线路失败"。
            Log.i(TAG, "single candidate, timeout-only monitor");
            parsed = new String[]{"pikpak", "terabox", "torbox", "seedr", "cilizhai",
                    "webseed", "p2sp", "bt"};
        }
        final String[] lines = parsed;
        // 服务 stopSelf 后进程会被回收，看门狗线程跟着消失 → 必须自己持锁
        final android.os.PowerManager.WakeLock wl;
        try {
            android.os.PowerManager pm = (android.os.PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
            wl = pm.newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "CoreTools:retrywatch");
            wl.setReferenceCounted(false);
            wl.acquire(15 * 60_000L);
        } catch (Throwable t) { Log.w(TAG, "wakelock " + t); }

        new Thread(new Runnable() {
            public void run() {
                try {
                    long baseline = RetryPlan.lastFailAt;
                    // 每条线路的硬 deadline：不依赖 i 自增（之前 i-- 把超时判定抵成死代码）
                    long lineStart = System.currentTimeMillis();
                    int idle = 0;
                    // 真正在跑的线路是 RetryPlan.current（可能不在 lines[0]），节拍按它算
                    String running = RetryPlan.current;
                    if (running == null || running.length() == 0) running = lines[0];
                    int idx = 0;
                    for (int k = 0; k < lines.length; k++) if (lines[k].equals(running)) { idx = k; break; }
                    long cloudSpent = 0;
                    long lastBytes = dirBytes(ctx);
                    long stuckSince = System.currentTimeMillis();   // 该线路上次出现字节增长的时刻
                    // 入口即末位时 for 零次迭代 → 至少让末位走一次判定
                    int from = Math.max(1, idx + 1);
                    // 末位也要至少跑一次（否则 for 零次迭代 = 不监控 = "下载中"永远挂着）
                    if (from >= lines.length) from = Math.max(0, lines.length - 1);
                    for (int i = from; i < lines.length; i++) {
                        // 节拍不能超过阈值的 1/2，否则健康下载第一次检查就必判超时
                        long tick = Math.max(10_000L, timeoutOf(running) / 2);
                        // 检查周期上限 20 秒：否则云端 timeout/2=150 秒，20 秒换线规则要 150 秒后才评估
                        if (tick > 20_000L) tick = 20_000L;
                        // 用户取消后立刻停手：之前这里完全不看 cancel，
                        // 取消了还会继续换线下回来，界面永远停在「重试中」。
                        if (userCancelled(ctx)) {
                            Log.i(TAG, "cancelled, stop watch");
                            done(key);
                            return;
                        }
                        // done 已到 total 但引擎不再回调 onProgress → 100% 收尾那条捷径永远不会跑
                        if (LiveTask.running && LiveTask.total > 0L && LiveTask.done >= LiveTask.total) {
                            Log.i(TAG, "done>=total, force finish");
                            try { RetryPlan.noteSuccess(); } catch (Throwable ignore) { }
                            try { LiveTask.finish(); } catch (Throwable ignore) { }
                            done(key);
                            return;
                        }
                        // 分片睡眠：tick 可能是 10~60 秒，一次睡完的话用户点取消
                        // 要等满 tick 才响应 —— 表现就是「点了取消没反应，过一会儿才停」。
                        // 切成 500ms 片，最多半秒就能感知取消/成功。
                        {
                            long slept = 0;
                            while (slept < tick) {
                                if (userCancelled(ctx)) {
                                    Log.i(TAG, "cancelled, stop watch (slice)");
                                    done(key);
                                    return;
                                }
                                if (RetryPlan.lastSuccessAt > lineStart) {
                                    Log.i(TAG, "success detected, stop watch (slice)");
                                    done(key);
                                    return;
                                }
                                long slice = Math.min(500L, tick - slept);
                                Thread.sleep(slice);
                                slept += slice;
                            }
                        }
                        if (userCancelled(ctx)) {
                            Log.i(TAG, "cancelled, stop watch");
                            done(key);
                            return;
                        }
                        long waited = System.currentTimeMillis() - lineStart;
                        // 幽灵看门狗：下载已经结束（LiveTask.running=false）且这轮没有新的成功/失败，
                        // 说明上次的任务早没了，别再空转（实测看到 waited=3764155ms 还在 running）
                        if (!LiveTask.running && RetryPlan.lastSuccessAt <= lineStart
                                && RetryPlan.lastFailAt <= baseline) {
                            android.util.Log.i(TAG, "ghost watch: not running, exit waited=" + waited);
                            done(key);
                            return;
                        }
                        // 成功信号优先于一切：下完了就别再判超时、更别重下
                        if (RetryPlan.lastSuccessAt > lineStart) {
                            Log.i(TAG, "success detected, stop watch");
                            done(key);
                            return;
                        }
                        boolean newFail = RetryPlan.lastFailAt != baseline;
                        // 引擎挂死不会返回 false，也拿不到 cancel 接口 → 只能超时判死
                        long bytesNow = dirBytes(ctx);
                        boolean grew = bytesNow > lastBytes;
                        lastBytes = bytesNow;
                        // 慢但在动就不算死（原来纯秒表会把健康的大文件误判成超时）
                        if (grew) stuckSince = System.currentTimeMillis();
                        // 0 字节空等 20 秒就早判死换线（原来云端要等 5 分钟）
                        // 云端线路（pikpak/seedr/torbox/xunlei/terabox/cilizhai）先要提交离线、
                        // 等云端处理后才能拿直链，20 秒根本不够 —— 给 120 秒；BT/p2sp/webseed 仍 20 秒。
                        boolean cloudNeedWait = "pikpak".equals(running) || "seedr".equals(running)
                                || "torbox".equals(running) || "xunlei".equals(running)
                                || "terabox".equals(running) || "cilizhai".equals(running);
                        // 20 秒 tick + 20 秒 starved 阈值 ⇒ 只要某一次 20 秒窗口没看到增长
                        // 就被判死：BT 下到 45%、55MB 也会被误杀（实测 timeout on bt after 60046ms）。
                        // 直连给 60 秒（连续 3 个窗口无增长才换），云端 180 秒。
                        long starveMs = cloudNeedWait ? 300_000L : 60_000L;
                        // 迅雷空转（status=1、0 字节）常见：120 秒无增长就判“下不了”，换下一条（候选里 xunlei 后面是 bt）
                        if ("xunlei".equals(running)) starveMs = 120_000L;
                        // BT 也一样：180s 一点字节都不涨 = 没源/卡死，别永远拎着“下载中”空转
                        if ("bt".equals(running)) starveMs = 180_000L;
                        // 网络切换/断网期间不判死：等网络恢复，stuckSince 顺延，避免把切网瞬断
                        // 当成线路失败（WIFI↔流量切换时必现的误换线）。
                        boolean netDown = false;
                        try {
                            android.net.ConnectivityManager cm = (android.net.ConnectivityManager)
                                    ctx.getSystemService(android.content.Context.CONNECTIVITY_SERVICE);
                            android.net.NetworkInfo ni = cm == null ? null : cm.getActiveNetworkInfo();
                            netDown = (ni == null || !ni.isConnected());
                        } catch (Throwable ignore) { }
                        if (netDown) stuckSince = System.currentTimeMillis();
                        boolean starved = !netDown && (System.currentTimeMillis() - stuckSince) >= starveMs;
                        // 用户明确要求：下载途中不自动换线。
                        // 看门狗原来的「沉默 60s/300s 就 timeout 换线」误伤过正常下载（pikpak 稀疏文件、
                        // 慢速但仍在写、云端等待回源等），一律不再触发；只记录日志。
                        // 只有引擎自己返回失败（newFail=true，doDownload 那条）才会换线。
                        // 只有迅雷开“空转超时换线”：其它线维持“不自动换线”（之前误伤正常慢速下载）
                        boolean timeout = ("xunlei".equals(running) || "bt".equals(running)) && starved;
                        if (grew) Log.i(TAG, "progress, keep waiting");
                        // 下一条 = 当前线路在候选里的后一位（不是数组下标 i）
                        String next = (idx + 1 < lines.length) ? lines[idx + 1] : "";
                        if (timeout) {
                            Log.w(TAG, "timeout on " + running + " after " + waited + "ms");
                            // 真正中断云端等待循环（否则只是"我们不理它"，线程还在空转）
                            try { PikpakPick.cancelResolve("timeout " + running); } catch (Throwable ignore) { }
                            // 引擎挂死时 $1 永不结束，pending 永远消费不到 → 把下一条落盘，下次启动接着换
                            try {
                                if (i + 1 < lines.length) {
                                    java.io.FileOutputStream fo = new java.io.FileOutputStream(
                                            new java.io.File(ctx.getFilesDir(), "nextline.txt"), false);
                                    fo.write((next + "\n" + magnet).getBytes("UTF-8"));
                                    fo.flush(); fo.close();
                                    Log.w(TAG, "persist next line " + next);
                                }
                            } catch (Throwable ignore) { }
                        }
                        // 分工：engine 返回 false 的快速失败由服务内 $1 自己换（同线程串行、安全）；
                        // 看门狗只管"挂死超时"——否则两条链同时换线，旧线程的失败会算到新线路头上。
                        if (newFail && !timeout) {
                            if (idx + 1 >= lines.length) {
                                // 末位快速失败也是终态：别让 for 静默退出、只留一条 frozen 通知
                                Log.w(TAG, "last line fast-failed, exhausted");
                                try { RetryPlan.noteExhausted(ctx, magnet); } catch (Throwable ignore) { }
                                done(key);
                            return;
                            }
                            // 服务自己换线了：看门狗必须同步到它换到的那条，否则下一步 force 的是正在跑的线
                            String cur = RetryPlan.current;
                            if (cur != null && cur.length() > 0 && !cur.equals(running)) {
                                running = cur;
                                int k = 0;
                                for (; k < lines.length; k++) if (lines[k].equals(cur)) break;
                                if (k >= lines.length) {
                                    // cur 不在候选里（RANKED 重排/换磁力）：保留原 idx，别压到末位导致循环退出
                                    Log.w(TAG, "cur " + cur + " not in candidates, keep idx=" + idx);
                                } else {
                                    idx = k;
                                }
                                lineStart = System.currentTimeMillis();   // 新线路重新计时
                                lastBytes = dirBytes(ctx);
                                stuckSince = System.currentTimeMillis();
                                Log.i(TAG, "service switched to " + cur + ", watch synced");
                            }
                            baseline = RetryPlan.lastFailAt;
                            // 同步后如果已经到末位，下一次迭代就必须评估末位本身（否则 for 直接退出）
                            i = Math.min(idx + 1, lines.length - 1) - 1;
                            continue;
                        }
                        String verdict = (newFail || timeout) ? "failed" : "running";
                        Log.i(TAG, "try " + running + " verdict=" + verdict
                                + " waited=" + waited + "ms idle=" + idle);
                        if (!newFail && !timeout) {
                            if (++idle >= 3) { Log.i(TAG, "no fail and no timeout, keep watching"); idle = 0; }
                            i--; continue;
                        }
                        idle = 0;
                        baseline = RetryPlan.lastFailAt;
                        lineStart = System.currentTimeMillis();
                        stuckSince = System.currentTimeMillis();
                        // 云端阶段累计预算：超了就跳到第一条非云端（直连/BT）
                        if (isCloud(lines[i - 1])) {
                            cloudSpent += waited;
                            if (cloudSpent > CLOUD_BUDGET_MS) {
                                Log.w(TAG, "cloud budget exhausted, jump to non-cloud");
                                int j = i;
                                while (j < lines.length && isCloud(lines[j])) j++;
                                if (j < lines.length) i = j;
                            }
                        }
                        if (RouteViolation.isBlocked(ctx, next, PikpakPick.hexOf(magnet))) {
                            // 下一条本身在违规负缓存里：别 launch 它，直接跳到再下一条
                            Log.i(TAG, "skip violated next=" + next);
                            running = next;
                            idx = idx + 1;
                            i = Math.min(idx + 1, lines.length - 1) - 1;
                            lineStart = System.currentTimeMillis();
                            stuckSince = System.currentTimeMillis();
                            continue;
                        }
                        RouteStats.record(ctx, running, 0, 0, false);
                        if (next.length() == 0) {
                            // 末位线路真的超时了才算耗尽（不再在算 next 时提前收尾）
                            Log.w(TAG, "all lines exhausted, last=" + running);
                            try { RetryPlan.noteExhausted(ctx, magnet); } catch (Throwable ignore) { }
                            done(key);
                            return;
                        }
                        // 换线统一走 RetryPlan.next()（与 DownloadService$1 同一个入口、同一个 switched 计数）
                        String viaNext = null;
                        try { viaNext = RetryPlan.next(running); } catch (Throwable ignore) { }
                        if (viaNext != null && viaNext.length() > 0) next = viaNext;
                        Log.i(TAG, "switch to " + next);
                        if (!launch(ctx, magnet, next, name)) {
                            // 换线没发出去：必须让用户看见，否则通知停在"下载中"
                            Log.w(TAG, "launch failed for " + next + ", abort switch");
                            try { RetryPlan.notifyAllFailed(ctx, "换线请求发不出去（" + next + "）"); } catch (Throwable ignore) { }
                            done(key);
                            return;
                        }
                        RetryPlan.current = next;
                        // 关键：超时换线后必须把 running/idx 推进到下一条，
                        // 否则下一轮 next 还是同一条 → 挂死型死种只重试一条线，BT 永远到不了
                        running = next;
                        idx = idx + 1;
                        i = idx - 1;
                        lineStart = System.currentTimeMillis();
                        lastBytes = dirBytes(ctx);
                        baseline = RetryPlan.lastFailAt;
                    }
                } catch (Throwable t) {
                    Log.w(TAG, "watch " + t);
                    try { RetryPlan.notifyAllFailed(ctx, "看门狗异常：" + t); } catch (Throwable ignore) { }
                } finally {
                    done(key);
                }
            }
        }, "retry-watch").start();
    }

    /**
     * 只有界面点「取消」时才会写 ctl_cancel 文件。
     * LiveTask.cancelled() 还会读内存 cancel —— 抢占式换线（DownloadService 里 requestCancel）
     * 也会把它置 true，看门狗若看它，换线刚发出就会"If cancelled, stop watch"自杀（实测 xunlei→bt→停）。
     */
    private static boolean userCancelled(Context ctx) {
        try {
            return new java.io.File(ctx.getFilesDir(), "ctl_cancel").exists();
        } catch (Throwable t) { return false; }
    }

    private static void done(String key) {
        if (key != null) WATCHING.remove(key);
    }

    private static boolean launch(Context ctx, String magnet, String line, String name) {
        try {
            Intent it = new Intent();
            it.setClassName(ctx, "com.coretools.magnet.ui.DownloadService");
            it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
            it.putExtra("magnet", magnet);
            it.putExtra("line", line);
            // 关键：重试也必须带候选列表，否则服务端 setCandidates(null) 会把 cand 清空
            it.putExtra("lines", RouteSelector2.fullCsvOf(magnet));
            // 抢占标志：服务端在 :goto_1（p1 还是 Intent）读取，配合代际管理保证旧线程不回滚
            it.putExtra("force", true);
            if (name != null) it.putExtra("name", name);
            if (Build.VERSION.SDK_INT >= 26) ctx.startForegroundService(it);
            else ctx.startService(it);
            return true;
        } catch (Throwable t) { Log.w(TAG, "launch " + t); return false; }
    }

    private static int countLines(Context ctx) {
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            if (!f.exists()) return 0;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            int n = 0;
            while (br.readLine() != null) n++;
            br.close();
            return n;
        } catch (Throwable t) { return 0; }
    }

    /** 读 base 之后新增的记录：成功=done，失败=failed，没有=running。 */
    private static String judge(Context ctx, int base, String magnet) {
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            if (!f.exists()) return "running";
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            int idx = 0;
            String verdict = "running";
            while ((s = br.readLine()) != null) {
                if (idx++ >= base) {
                    try {
                        JSONObject o = new JSONObject(s);
                        if (o.has("failed")) verdict = "failed";
                        else if (o.has("uri") || o.has("size")) verdict = "done";
                    } catch (Throwable ignore) { }
                }
            }
            br.close();
            return verdict;
        } catch (Throwable t) { return "running"; }
    }
}
