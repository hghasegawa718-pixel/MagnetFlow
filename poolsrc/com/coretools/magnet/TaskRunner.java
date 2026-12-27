package com.coretools.magnet;

import android.content.Context;
import android.util.Log;
import java.io.File;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** One owner for dispatch, retries and terminal cleanup. No Activity retained. */
public final class TaskRunner {
    private static final String TAG = "TaskRunner";
    private static final ExecutorService CONTROL = Executors.newSingleThreadExecutor();
    /** 30.12：全局最多 2 个任务同时下载，多任务会互相抢带宽。 */
    private static final java.util.concurrent.Semaphore PERMIT =
            new java.util.concurrent.Semaphore(2, true);
    private static volatile TaskJournal journal;
    private static boolean restored;
    private TaskRunner() { }

    public static LiveTask.Run start(Context ctx, String magnet) {
        return start(ctx, magnet, TaskSelection.all());
    }

    public static LiveTask.Run start(Context ctx, String magnet, TaskSelection selection) {
        if (ctx == null || magnet == null || !magnet.startsWith("magnet:") || selection == null) return null;
        return launch(ctx.getApplicationContext(), new TaskJournal.Entry(UUID.randomUUID().toString(),
                magnet, selection, "", false), false);
    }

    private static synchronized LiveTask.Run launch(final Context ctx, final TaskJournal.Entry entry, boolean recovery) {
        if (journal == null) journal = new TaskJournal(ctx.getFilesDir());
        LiveTask.appCtx = ctx;
        String hash = TrackerBoost.hashOf(entry.magnet);
        String identity = hash == null || hash.isEmpty() ? entry.magnet : hash;
        for (LiveTask.Run other : LiveTask.RUNS.values()) {
            if (other.managed && identity.equals(other.identity) && entry.selection.csv.equals(other.selection.csv)
                    && entry.selection.names.equals(other.selection.names)) return null;
        }
        final LiveTask.Run r = new LiveTask.Run(entry.id, entry.magnet, entry.selection, "dl-" + entry.id);
        r.identity = identity;
        // 29.54：任务名优先取磁力 dn，再取预览选中的第一个文件名，最后才退回 hash 前 12 位。
        // 之前只 shortOf(magnet) → 无 dn / 有 dn 的 BT 任务在选路和下载阶段一直显示 hash（如 a8a36dc3bdc8），
        // 而不是真实文件名，用户反馈「任务列表里 BT 名字不对」。
        r.name = LiveTask.shortOf(entry.magnet);
        try {
            String dn0 = RouteSelector2.dnOfMagnet(entry.magnet);
            if (dn0 != null && dn0.length() >= 2) {
                r.name = dn0;
            } else if (entry.selection != null && entry.selection.names != null
                    && entry.selection.names.length() > 0) {
                String ln = entry.selection.names.split("\n")[0];
                int sp = ln.lastIndexOf('\t');
                String sn = (sp > 0 ? ln.substring(0, sp) : ln).trim();
                if (sn.length() >= 2) r.name = sn;
            }
        } catch (Throwable ignore) { }
        r.paused = entry.paused;
        // 恢复时不要把上次的线路显示在卡片上（会显示成“选路中·seedr”误导）；preferred 仍传给 execute 做首选
        r.line = recovery ? "" : entry.preferred;
        r.stage = entry.paused ? "已暂停" : "选路中";
        r.running = true;
        r.startAt = System.currentTimeMillis();
        if (LiveTask.RUNS.putIfAbsent(r.key, r) != null) return null;
        LiveTask.featured();
        if (!recovery) {
            // 先清掉上一条任务的 HUD 快照，雷达从“探测中”开始，不显示旧的判死结果
            RouteSelector2.resetHud(ctx);
            NewUi.showParallelRadar(r);
        }
        NewUi.requestRefresh();
        checkpoint(r);
        Thread thread = new Thread(new Runnable() {
            public void run() {
                r.stage = "排队中…";
                NewUi.requestRefresh();
                PERMIT.acquireUninterruptibly();
                try {
                    LiveTask.attachRun(r);
                    try {
                        execute(ctx, r, entry.preferred);
                    } catch (Exception | LinkageError e) {
                        if (!r.cancel) {
                            Log.w(TAG, "run failed: " + e.getClass().getSimpleName());
                            r.attemptError = "下载异常：" + e.getClass().getSimpleName();
                        }
                    } finally {
                        try {
                            if (!r.cancel) {
                                int count = r.publishedCount.get();
                                if (r.publishFailed) TaskStore.addFailed(ctx, r.line, r.name, "保存失败，请检查任务目录和可用空间");
                                else if (!r.published) TaskStore.addFailed(ctx, r.line, r.name,
                                        r.attemptError == null ? "未收到有效下载结果" : r.attemptError);
                                else if (r.selection.incomplete(count)) TaskStore.addFailed(ctx, r.line, r.name,
                                        "仅保存 " + count + "/" + r.selection.expected() + " 个文件，请核对");
                            }
                        } finally {
                            r.finished = true;
                            r.running = false;
                            LiveTask.RUNS.remove(r.key, r);
                            ProgressNotifier.stop(ctx);
                            checkpoint(r);
                            LiveTask.detachRun();
                            LiveTask.featured();
                            NewUi.requestRefresh();
                        }
                    }
                } finally {
                    PERMIT.release();
                }
            }
        }, "task-" + r.key);
        try { thread.start(); }
        catch (RuntimeException | Error e) {
            r.finished = true;
            r.running = false;
            LiveTask.RUNS.remove(r.key, r);
            checkpoint(r);
            throw e;
        }
        return r;
    }

    private static void execute(Context ctx, LiveTask.Run r, String preferred) throws Exception {
        LiveTask.gate();
        if (!Net.allowedNow(ctx)) { r.attemptError = "仅 Wi-Fi 下载"; return; }
        // 熄屏/切后台后系统把非前台进程丢进 freezer，选路探测线程会整体冻结
        // （pool-maint 曾实测卡 do_freezer_trap；选路线程同样中招）→ 表现为“切后台选不中”。
        // 整条任务链（选路→逐线路下载）持 partial WakeLock，后台也能跑完并自动开下。
        android.os.PowerManager pm = (android.os.PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
        android.os.PowerManager.WakeLock wl = null;
        try {
            try {
                wl = pm.newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "magnetflow:task");
                wl.setReferenceCounted(false);
                wl.acquire(3 * 60 * 60 * 1000L);
            } catch (Throwable ignore) { }
            try {
                Object router = ParallelPick.buildRouter();
                List<?> probes = probeAllCancelable(router, r);
                LiveTask.gate();
                Object picked = RouteSelector2.pick(probes, ctx, r.magnet);
                if (picked == null) { r.attemptError = "没有可用线路或本地空间不足"; return; }
                String first = String.valueOf(picked.getClass().getField("line").get(picked));
                List<String> lines;
                if ("bt".equals(first)) {
                    // 选路选了 BT（含全零兜底）：就是"纯 BT"语义——只跑 BT，
                    // 失败不自动换云线，恢复也不再被上次的 preferred（如 seedr）顶到首位。
                    lines = new ArrayList<>();
                    // 29.78 实验（仅测试用）：若 journal 的 preferred 指定了别的线，把它放到 bt 前面，
                    // 用来强制走 xunlei 真下载做抓包对照；正式版要回退这段。
                    if (preferred != null && preferred.length() > 0 && !"bt".equals(preferred)) lines.add(preferred);
                    lines.add("bt");
                } else {
                    lines = new ArrayList<>(RouteSelector2.attempts(r.magnet, first));
                    if (lines.remove(preferred)) lines.add(0, preferred);
                }
                // 29.80 实验：preferred 指定了线（如 xunlei）但没进 attempts（被选路丢了）时，
                // 仍把它插到最前，用来强制走那条线做抓包对照。
                if (preferred != null && preferred.length() > 0 && !lines.contains(preferred)) lines.add(0, preferred);
                if (lines.isEmpty()) { r.attemptError = "本轮没有可尝试的线路"; return; }
                try {
                for (String line : lines) {
                    LiveTask.gate();
                    if (r.cancel || r.published || r.publishFailed) return;
                    r.line = line;
                    LiveMirror.start(ctx, r, line);
                    r.stage = "准备中";
                    r.done = r.rate = r.total = 0;
                    r.attemptError = null;
                    checkpoint(r);
                    Log.i(TAG, "picked=" + line + " r=" + r.key);
                    try {
                        if ("bt".equals(line)) ParallelBt.runBt(ctx, r);
                        else ParallelCloud.run(ctx, r.magnet, line, r, router);
                    } catch (RuntimeException e) {
                        r.attemptError = e.getClass().getSimpleName();
                    }
                    if (r.cancel || r.published || r.publishFailed) return;
                    if (r.preferBt) { runBtNow(ctx, r); return; }
                    if (r.attemptError == null) {
                        r.attemptError = "文件尚未发布，请检查保存目录";
                        return;
                    }
                    // 29.41：这条云线失败要换线了（如 picked=seedr 失败换 bt / picked=pikpak 失败换 bt）。
                    // decide 那轮清理只清「非 picked」的线 → 失败这条原线的云端条目没人清（第 25/27 轮残留）。
                    // 换线前按磁力 dn 把它清掉。
                    try {
                        String fl = line;
                        if ("pikpak".equals(fl) || "terabox".equals(fl) || "torbox".equals(fl)
                                || "seedr".equals(fl) || "cilizhai".equals(fl)) {
                            String fdn = RouteSelector2.dnOfMagnet(r.magnet);
                            if (fdn.length() >= 2) CloudPurge.purgeAsync(ctx, fl, fdn);
                        }
                    } catch (Throwable ignore) { }
                    // Each engine gets a separate child directory; never feed one engine another's partial output.
                    r.stage = "尝试下一条线路";
                }
                } finally {
                    // 29.47：托管任务（Run）的 finish() 早退，不会跑 LiveTask.finish 里那段 CloudPurge
                    //（那段只在旧的静态字段分支）。所以 picked 线的云端条目在 成功/取消/全失败 后
                    // 一直没人清（第 25/29 轮的 picked 线残留）。这里在收尾统一按磁力 dn 清当前线。
                    try {
                        String tl = r.line;
                        if (tl != null && ("pikpak".equals(tl) || "terabox".equals(tl)
                                || "torbox".equals(tl) || "seedr".equals(tl) || "cilizhai".equals(tl))) {
                            String dn0 = RouteSelector2.dnOfMagnet(r.magnet);
                            if (dn0.length() >= 2) CloudPurge.purgeAsync(ctx, tl, dn0);
                        }
                    } catch (Throwable ignore) { }
                }
            } catch (Exception e) {
                // 选路阶段被「转纯BT」取消（cancelled() 现在含 preferBt）→ 直接走纯 BT，不报失败
                if (r.preferBt) { runBtNow(ctx, r); return; }
                throw e;
            }
        } finally {
            try { if (wl != null && wl.isHeld()) wl.release(); } catch (Throwable ignore) { }
        }
    }

    /** 用户选「转纯BT」：重置任务字段后直接用 ParallelBt 下载（不再试其它云线）。 */
    private static void runBtNow(Context ctx, LiveTask.Run r) {
        r.preferBt = false;
        r.line = "bt";
        LiveMirror.start(ctx, r, "bt");
        r.stage = "纯BT下载中";
        r.attemptError = null;
        r.done = r.rate = r.total = 0;
        checkpoint(r);
        try { ParallelBt.runBt(ctx, r); }
        catch (RuntimeException e) { r.attemptError = e.getClass().getSimpleName(); }
    }

    /** probeAll 串行等 9 条线（每条最多 8s，最坏 ~72s）：放线程里等，取消时立刻放弃不等它跑完。 */
    private static List<?> probeAllCancelable(final Object router, final LiveTask.Run r) throws Exception {
        final Object[] out = new Object[2];
        Thread t = new Thread(new Runnable() {
            public void run() {
                try {
                    out[0] = router.getClass().getMethod("probeAll", String.class).invoke(router, r.magnet);
                } catch (Throwable e) {
                    out[1] = e;
                }
            }
        }, "probe-" + r.key);
        t.setDaemon(true);
        t.start();
        while (t.isAlive()) {
            if (r.cancel) throw new IllegalStateException("cancelled");
            t.join(200L);
        }
        if (out[1] != null) throw new Exception(String.valueOf(out[1]));
        return (List<?>) out[0];
    }

    static File directory(Context ctx, LiveTask.Run r, String line) {
        if (!line.matches("[a-z0-9_-]+")) throw new IllegalArgumentException("无效线路");
        File dir = new File(new File(new File(ctx.getFilesDir(), "downloads"), r.directory), line);
        if (!dir.isDirectory() && !dir.mkdirs() && !dir.isDirectory()) throw new IllegalStateException("创建任务目录失败");
        return dir;
    }

    static void checkpoint(final LiveTask.Run r) {
        if (!r.managed || journal == null) return;
        CONTROL.execute(new Runnable() {
            public void run() {
                try {
                    if (r.finished || r.cancel || r.allPublished()) {
                        if (!journal.finish(r.key)) Log.w(TAG, "清理任务快照失败");
                    } else journal.save(new TaskJournal.Entry(r.key, r.magnet, r.selection, r.line, r.paused),
                            System.currentTimeMillis());
                } catch (Exception error) { Log.w(TAG, "快照操作失败：" + error.getClass().getSimpleName()); }
            }
        });
    }

    static void cancelled(final LiveTask.Run r) {
        checkpoint(r);
        new Thread(new Runnable() { public void run() { HttpAbort.abort(r); } }, "cancel-http").start();
    }

    /** Called once on the service worker, before considering legacy recovery. */
    static synchronized boolean restore(final Context ctx) throws java.io.IOException {
        if (restored) return true;
        if (journal == null) journal = new TaskJournal(ctx.getFilesDir());
        List<TaskJournal.Entry> partial = new ArrayList<>();
        List<TaskJournal.Entry> entries = journal.recover(System.currentTimeMillis(), partial);
        restored = true;
        for (TaskJournal.Entry interrupted : partial) {
            TaskStore.addFailed(ctx, interrupted.preferred, "文件保存中断", "部分文件已保存，请仅选择缺失项");
        }
        for (TaskJournal.Entry entry : entries) {
            try { launch(ctx.getApplicationContext(), entry, true); }
            catch (RuntimeException e) { Log.w(TAG, "恢复失败：" + e.getClass().getSimpleName()); }
        }
        return !entries.isEmpty() || !partial.isEmpty();
    }
}
