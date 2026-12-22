package com.coretools.magnet;

/** 当前正在下载的任务（给界面显示进度用，纯内存）。 */
public final class LiveTask {
    public static volatile boolean running;
    /** PoolService 注入，用于 DHT 补真名 */
    public static volatile android.content.Context appCtx;
    public static volatile String name = "";
    /** 当前任务实际走的线路（bt/pikpak/terabox/seedr/...），用来在卡片上显示 */
    public static volatile String line = "";
    public static volatile String stage = "";
    public static volatile long done;
    public static volatile long total;
    public static volatile long rate;
    /** 本次下载开始时刻（成功回写实测 bps 用）。 */
    public static volatile long startAt;
    public static volatile boolean cancel;
    /** 暂停标志：true 时引擎把 torrent 挂起（不下载但保留连接状态） */
    public static volatile boolean paused;
    /** 已收尾标记：finish 后置 true，progress/stage 不再更新；新任务 start 会清零。 */
    public static volatile boolean finished;

    /** 并行下载用：每个任务一份状态（主线仍是上面的静态字段，兼容 221 处旧引用）。 */
    public static final class Run {
        public final String key;
        public final TaskSelection selection;
        public final String directory;
        final boolean managed;
        public volatile boolean published;
        volatile long lastNotification;
        final java.util.concurrent.atomic.AtomicInteger publishedCount = new java.util.concurrent.atomic.AtomicInteger();
        volatile boolean publishFailed;
        public boolean allPublished() {
            return published && !publishFailed && !cancel && (selection == null || !selection.incomplete(publishedCount.get()));
        }
        volatile org.json.JSONObject hud;
        String identity;
        volatile String attemptError;
        public volatile String magnet = "";
        public volatile String name = "";
        public volatile String line = "";
        public volatile String stage = "";
        public volatile long done, total, rate, startAt;
        public volatile boolean running, cancel, paused, finished;
        /** 用户选“转纯 BT”：当前线路中止后直接走 ParallelBt，不再试其它云线。 */
        public volatile boolean preferBt;
        public long lastLog;
        Run(String key, String magnet) {
            this(key, magnet, null, null);
        }
        Run(String key, String magnet, TaskSelection selection, String directory) {
            this.key = key;
            this.magnet = magnet == null ? "" : magnet;
            this.selection = selection;
            this.directory = directory;
            try {
                if (selection != null && selection.names != null && selection.names.length() > 0) {
                    sSelNames = selection.names;
                }
            } catch (Throwable ignore) { }
            this.managed = selection != null;
        }
    }
    /** 新任务表包含主卡和其他卡片；旧 DownloadService 的静态状态独立保存。 */
    public static volatile String featuredKey = "";   // UI 主卡片显示的那个 Run
    public static final java.util.concurrent.ConcurrentHashMap<String, Run> RUNS =
            new java.util.concurrent.ConcurrentHashMap<String, Run>();
    /** 当前线程绑定的并行任务（可继承给引擎自己 new 的线程）。 */
    private static final InheritableThreadLocal<Run> CUR = new InheritableThreadLocal<Run>();
    public static Run cur() { return CUR.get(); }
    public static void attachRun(Run r) { if (r != null) CUR.set(r); }
    public static void detachRun() { CUR.remove(); }
    public static java.util.List<Run> parallelRuns() {
        return new java.util.ArrayList<Run>(RUNS.values());
    }
    // ---- 线程感知的字段访问器（smali 侧的静态字段读写都会被转换成调用这些方法）----
    public static boolean g_running() { Run R = CUR.get(); return R != null ? R.running : running; }
    public static void s_running(boolean v) { Run R = CUR.get(); if (R != null) { R.running = v; return; } running = v; }
    public static boolean g_cancel() { Run R = CUR.get(); return R != null ? R.cancel : cancel; }
    public static void s_cancel(boolean v) { Run R = CUR.get(); if (R != null) { R.cancel = v; return; } cancel = v; }
    public static boolean g_paused() { Run R = CUR.get(); return R != null ? R.paused : paused; }
    public static void s_paused(boolean v) { Run R = CUR.get(); if (R != null) { R.paused = v; return; } paused = v; }
    public static boolean g_finished() { Run R = CUR.get(); return R != null ? R.finished : finished; }
    public static void s_finished(boolean v) { Run R = CUR.get(); if (R != null) { R.finished = v; return; } finished = v; }
    public static long g_done() { Run R = CUR.get(); return R != null ? R.done : done; }
    public static void s_done(long v) { Run R = CUR.get(); if (R != null) { R.done = v; return; } done = v; }
    public static long g_total() { Run R = CUR.get(); return R != null ? R.total : total; }
    public static void s_total(long v) { Run R = CUR.get(); if (R != null) { R.total = v; return; } total = v; }
    public static long g_rate() { Run R = CUR.get(); return R != null ? R.rate : rate; }
    public static void s_rate(long v) { Run R = CUR.get(); if (R != null) { R.rate = v; return; } rate = v; }
    public static long g_startAt() { Run R = CUR.get(); return R != null ? R.startAt : startAt; }
    public static void s_startAt(long v) { Run R = CUR.get(); if (R != null) { R.startAt = v; return; } startAt = v; }
    public static String g_name() { Run R = CUR.get(); return R != null ? R.name : name; }
    public static void s_name(String v) { Run R = CUR.get(); if (R != null) { R.name = v == null ? "" : v; return; } name = v; }
    public static String g_line() { Run R = CUR.get(); return R != null ? R.line : line; }
    public static void s_line(String v) { Run R = CUR.get(); if (R != null) { R.line = v == null ? "" : v; return; } line = v; }
    public static String g_stage() { Run R = CUR.get(); return R != null ? R.stage : stage; }
    public static void s_stage(String v) { Run R = CUR.get(); if (R != null) { R.stage = v == null ? "" : v; return; } stage = v; }
    public static String g_sMagnet() { Run R = CUR.get(); return R != null ? R.magnet : sMagnet; }
    public static void s_sMagnet(String v) { Run R = CUR.get(); if (R != null) { R.magnet = v == null ? "" : v; return; } sMagnet = v; }

    public static void pauseRun(String key) { setPaused(key, true); }
    public static void resumeRun(String key) { setPaused(key, false); }
    private static void setPaused(String key, boolean value) {
        Run r = key == null ? null : RUNS.get(key);
        if (r == null || r.finished || r.cancel || r.paused == value) return;
        r.paused = value;
        TaskRunner.checkpoint(r);
    }
    public static boolean anyActive() { return running || taskSlotBusy() || !RUNS.isEmpty(); }
    public static synchronized Run featured() {
        Run current = featuredKey == null ? null : RUNS.get(featuredKey);
        if (current != null && !current.finished) return current;
        Run first = null;
        for (Run candidate : RUNS.values()) {
            if (!candidate.finished && (first == null || candidate.startAt < first.startAt)) first = candidate;
        }
        featuredKey = first == null ? "" : first.key;
        return first;
    }
    public static void cancelRun(String key) {
        Run r = key == null ? null : RUNS.get(key);
        if (r != null && !r.finished && !r.cancel) {
            r.cancel = true; r.paused = false;
            TaskRunner.cancelled(r);
        }
    }

    /** 全局下载服务只有一份 LiveTask/live.json：禁止第二条磁力覆盖第一条。 */
    private static final java.util.concurrent.atomic.AtomicBoolean TASK_SLOT =
            new java.util.concurrent.atomic.AtomicBoolean(false);
    private static volatile String taskSlotMagnet = "";
    private static volatile long taskSlotSince = 0L;
    private static final long SLOT_STALE_MS = 15L * 60L * 1000L;
    // start() 为恢复/新任务先调用旧 finish() 清理 live 状态；这次内部清理不能释放新抢到的槽。
    private static volatile boolean suppressSlotRelease = false;

    /** 在 startMagnet 入口抢占唯一任务槽；路由/云端解析/下载全生命周期占用。 */
    public static boolean tryAcquireTaskSlot(String magnet) {
        if (TASK_SLOT.compareAndSet(false, true)) {
            taskSlotMagnet = magnet == null ? "" : magnet;
            taskSlotSince = System.currentTimeMillis();
            android.util.Log.i("LiveTask", "task slot acquired " + taskSlotMagnet);
            return true;
        }
        long age = taskSlotSince <= 0 ? 0 : System.currentTimeMillis() - taskSlotSince;
        if (!running && age > SLOT_STALE_MS) {
            android.util.Log.w("LiveTask", "stale task slot recovered age=" + age + " current=" + taskSlotMagnet);
            releaseTaskSlot();
            if (TASK_SLOT.compareAndSet(false, true)) {
                taskSlotMagnet = magnet == null ? "" : magnet;
                taskSlotSince = System.currentTimeMillis();
                return true;
            }
        }
        android.util.Log.w("LiveTask", "task slot busy current=" + taskSlotMagnet);
        return false;
    }

    public static void releaseTaskSlot() {
        taskSlotMagnet = "";
        taskSlotSince = 0L;
        TASK_SLOT.set(false);
        android.util.Log.i("LiveTask", "task slot released");
    }

    public static boolean taskSlotBusy() { return TASK_SLOT.get(); }
    public static String taskSlotMagnet() { return taskSlotMagnet; }

    private LiveTask() { }

    /** 引擎内部检测到取消时调用：把内存标志也置上，避免外部 ctl_cancel 被清掉后判断失效。 */
    public static void markCancelled() {
        Run owner = cur();
        if (owner == null) cancel = true;
        else if (RUNS.get(owner.key) == owner) cancelRun(owner.key);
    }

    // 无绑定调用属于兼容服务。UI 已显式传入卡片 key，绝不猜测后台调用的目标。
    public static void requestCancel() { markCancelled(); }

    public static void requestPause() { requestPaused(true); }

    public static void requestResume() { requestPaused(false); }

    private static void requestPaused(boolean value) {
        Run owner = cur();
        if (owner == null) paused = value;
        else if (RUNS.get(owner.key) == owner) setPaused(owner.key, value);
    }

    public static boolean paused() { return pausedNow(); }

    /**
     * 新任务排队时先清掉上一个任务留下的取消/暂停。
     * 必须在 DownloadService.startDownload 里调：那条路径比重试线程更早，
     * 否则 cancel 会一直是 true，新的下载永远起不来（取消一次后就再也下不动）。
     */
    public static void resetForNewTask() {
        Run R = CUR.get();
        if (R != null) {
            if (!R.managed) { R.cancel = false; R.paused = false; R.finished = false; }
            return;
        }
        cancel = false;
        paused = false;
        finished = false;
        // 关键：外部标志文件也必须清，否则上一轮测试/用户取消留下的 ctl_cancel
        // 会让新任务在 fetchCached 里立刻被判成"用户取消"，永远起不来
        clearCtl();
        TrackerBoost.reset();
        android.util.Log.i("LiveTask", "resetForNewTask: cancel=false");
    }

    /**
     * 云端线路（pikpak/terabox/seedr/...）统一的取消与暂停闸门。
     * 在 DownloadService$2.onProgress 里调用：
     *   取消 -> 抛 Cancelled 让引擎的 try/catch 中断传输
     *   暂停 -> 原地阻塞，进度回调不再推进，等于把流卡住
     */
    public static void gate() {
        // 暂停/取消时先把所有在用 socket 关掉：4 线程各自带缓冲，
        // 只靠"下次 read 前检查"会多写 8~21MB，关 socket 才能立刻停。
        if (cur() == null && RUNS.isEmpty() && (cancelled() || pausedNow())) {
            abortSockets();
            try { HttpAbort.abortAll(); } catch (Throwable ignore) { }
        }
        while (pausedNow() && !cancelled()) {
            try {
                Thread.sleep(300L);
            } catch (InterruptedException ie) {
                Thread.currentThread().interrupt();
                throw new Cancelled();
            }
        }
        if (cancelled()) throw new Cancelled();
    }

    private static Thread watchdog;

    /**
     * 所有线路的取消看门狗：云端线路在「转存阶段」没有进度回调，
     * gate() 挂不到那里，只能靠这个线程定时检查并打断工作线程。
     */
    public static void armWatchdog(final Object service, final Object workThread) {
        disarmWatchdog();
        watchdog = new Thread(new Runnable() {
            @Override public void run() {
                while (!watchdogDone) {
                    try { Thread.sleep(500L); }
                    catch (InterruptedException ie) { return; }
                    if (cancelled() || pausedNow()) {
                        abortSockets();
                    }
                    if (cancelled()) {
                        android.util.Log.i("LiveTask", "看门狗：检测到取消，打断工作线程");
                        // 准备阶段（云端转存/列文件/拿直链）阻塞在 HttpURLConnection
                        // 的 read 上，interrupt() 对它无效，必须先把连接断掉，
                        // 否则任务会卡在「准备中」直到 30~40 秒超时。
                        try { HttpAbort.abortAll(); } catch (Throwable ignore) { }
                        try {
                            if (workThread instanceof Thread) {
                                ((Thread) workThread).interrupt();
                            }
                        } catch (Throwable ignore) { }
                        return;
                    }
                }
            }
        }, "cancel-watchdog");
        watchdog.setDaemon(true);
        watchdog.start();
    }

    private static volatile boolean watchdogDone;

    public static void disarmWatchdog() {
        watchdogDone = true;
        if (watchdog != null) {
            try { watchdog.interrupt(); } catch (Throwable ignore) { }
            watchdog = null;
        }
        watchdogDone = false;
    }

    /** 关掉 SocketDownloader 里所有在用的 socket。 */
    private static void abortSockets() {
        if (!RUNS.isEmpty()) return;
        try {
            com.coretools.magnet.engine.SocketDownloader.abortAll();
        } catch (Throwable ignore) { }
    }

    /** 取消信号，仅用于中断云端传输循环。 */
    public static final class Cancelled extends RuntimeException {
        public Cancelled() { super("cancelled"); }
    }

    /**
     * 引擎每轮开头调用：处理取消和暂停，返回 true 表示该停下来了。
     * 全部逻辑收在这里，smali 侧只要一次 move-result，不用挤寄存器。
     */
    public static void shouldStop(Object btSession, String infohash) {
        if (btSession == null) return;
        try {
            java.lang.reflect.Method m;
            boolean extCancel = ctlFlag("ctl_cancel");
            if (cancel || extCancel) {
                m = btSession.getClass().getMethod("stop");
                m.invoke(btSession);
                if (!finished) {
                    android.util.Log.i("LiveTask", "已按用户请求取消");
                    // 立刻收尾：引擎超时退出要等 120 秒，这段时间界面还挂着旧进度，
                    // 用户看到的就是"取消了但还在跑"。
                    finish();
                    stage = "已取消";
                }
                return;
            }
            if (paused || ctlFlag("ctl_pause")) {
                m = btSession.getClass().getMethod("pause", String.class);
                m.invoke(btSession, infohash);
                if (!"已暂停".equals(stage)) {
                    android.util.Log.i("LiveTask", "已暂停 torrent");
                    stage = "已暂停";
                }
            } else if ("已暂停".equals(stage)) {
                m = btSession.getClass().getMethod("resumeTorrent", String.class);
                m.invoke(btSession, infohash);
                stage = "下载中";
            }
        } catch (Throwable e) {
            android.util.Log.i("LiveTask", "shouldStop 失败 " + e);
        }
        // 关键：live.json 的 line 必须跟着更新，否则被杀/重启后 PoolService 拿到的
        // 还是旧线路（或“选路中”），恢复出来的就不是原线路了。
        try { saveLive(); } catch (Throwable ignore) { }
    }

    /** 由 DownloadService / PickTest 在真正开始下载前调用。 */
    public static void setLine(String s) {
        Run R = CUR.get();
        if (R != null) { R.line = s == null ? "" : s; return; }
        line = s == null ? "" : s;
        android.util.Log.i("LiveTask", "line=" + line);
        // 持久化：sweep 兜底路径在进程重启后仍要知道这条任务走的哪条线路
        try {
            android.content.Context c = appCtx;
            if (c != null && line.length() > 0) {
                c.getSharedPreferences("cfg", android.content.Context.MODE_PRIVATE)
                 .edit().putString("last_line", line).apply();
            }
        } catch (Throwable e) {
            android.util.Log.i("LiveTask", "shouldStop 失败 " + e);
        }
    }

    /** 给 sweep 等兜底路径用：内存有就用内存，否则读上次持久化的线路。 */
    public static String lineOrLast() {
        Run owner = cur();
        if (owner != null) return owner.line;
        if (line != null && line.length() > 0) return line;
        try {
            android.content.Context c = appCtx;
            if (c != null) {
                String v = c.getSharedPreferences("cfg", android.content.Context.MODE_PRIVATE)
                        .getString("last_line", "");
                if (v != null) return v;
            }
        } catch (Throwable ignore) { }
        return "";
    }

    private static volatile long lastCancelLog;

    public static boolean cancelled() {
        Run R = CUR.get();
        // 用户点了「转纯BT」：把 preferBt 也当"取消当前线"信号，
        // 各引擎的等待循环（seedr 等转存、torbox waitCached、pikpak resolve…）都检查 cancelled()，
        // 立刻退出当前线阻塞，execute 随后看到 preferBt 转 ParallelBt。
        if (R != null) return R.cancel || R.preferBt;
        boolean c = cancel;
        if (!c) {
            boolean f = ctlFlag("ctl_cancel");
            // 每秒最多打一条，避免刷屏
            long now = System.currentTimeMillis();
            if (f && now - lastCancelLog > 1000) {
                lastCancelLog = now;
                android.util.Log.i("LiveTask", "cancelled() 读到 ctl_cancel=true");
                // 取消时把「下次接着跑」的队列一并清掉，否则 PoolService
                // 下次启动 resumeNextLine 又把任务拉起来，用户看到的就是
                // 「点了取消，过一会儿又自己在跑」。
                try {
                    new java.io.File("/data/data/com.coretools.magnet/files/nextline.txt").delete();
                } catch (Throwable ignore) { }
                try {
                    com.coretools.magnet.RetryPlan.clearPending();
                } catch (Throwable ignore) { }
            }
            c = f;
        }
        return c;
    }

    /**
     * 确保 appCtx 已就绪。
     *
     * <p>原来 appCtx 只在 PoolService.onCreate 里赋值。如果用户直接点下载、
     * PoolService 还没起来，appCtx 就是 null，ctlFlag 一路 return false，
     * 界面上点「取消」写出来的 ctl_cancel 文件根本读不到 ——
     * 表现就是「取消了但任务还在跑」。
     *
     * <p>这里用一个反射兜底拿 ActivityThread.currentApplication()，
     * 任何进程都能拿到 Application 实例，不依赖哪个 Service 先起。
     */
    public static void ensureCtx() {
        try { NetProxy.install(); } catch (Throwable ignore) { }

        if (appCtx != null) return;
        try {
            Class<?> at = Class.forName("android.app.ActivityThread");
            java.lang.reflect.Method m = at.getDeclaredMethod("currentApplication");
            m.setAccessible(true);
            Object app = m.invoke(null);
            if (app instanceof android.content.Context) {
                appCtx = (android.content.Context) app;
                android.util.Log.i("LiveTask", "ensureCtx 兜底拿到 Application");
            }
        } catch (Throwable t) {
            android.util.Log.w("LiveTask", "ensureCtx 失败 " + t);
        }
    }

    /** 外部控制通道：downloads 同级目录下的标志文件，脚本可直接 touch 触发。 */
    private static boolean ctlFlag(String name) {
        // 先用硬编码包路径 —— 完全不依赖 appCtx。
        // 之前 appCtx 只在 PoolService.onCreate 赋值，用户直接点下载时它是 null，
        // ctlFlag 一路 return false，界面上点取消写出来的 ctl_cancel 根本读不到。
        try {
            java.io.File direct = new java.io.File(
                    "/data/data/com.coretools.magnet/files/" + name);
            if (direct.exists()) return true;
        } catch (Throwable ignore) { }
        try {
            ensureCtx();
            android.content.Context c = appCtx;
            if (c == null) return false;
            return new java.io.File(c.getFilesDir(), name).exists();
        } catch (Throwable ignore) { return false; }
    }

    /** 判断当前是否应处于暂停态（含外部标志）。 */
    public static boolean pausedNow() {
        Run R = CUR.get();
        if (R != null) return R.paused;
        return paused || ctlFlag("ctl_pause");
    }

    /** 清掉外部控制标志。 */
    public static void clearCtl() {
        // 与 ctlFlag 对称：硬编码包路径直删，不依赖 appCtx。
        // appCtx 只在 PoolService.onCreate 赋值，PickTest/直连下载时是 null，
        // clearCtl 直接 return → ctl_cancel 残留 → probeAll 全部 LineProbe("skipped")。
        try {
            new java.io.File("/data/data/com.coretools.magnet/files/ctl_cancel").delete();
            new java.io.File("/data/data/com.coretools.magnet/files/ctl_pause").delete();
        } catch (Throwable ignore) { }
        try {
            android.content.Context c = appCtx;
            if (c == null) return;
            new java.io.File(c.getFilesDir(), "ctl_cancel").delete();
            new java.io.File(c.getFilesDir(), "ctl_pause").delete();
        } catch (Throwable ignore) { }
    }

    /** 当前任务的 magnet（进程死后用它恢复任务）。 */
    public static volatile String sMagnet = "";
    /** 29.42：最近一个任务的选择文件名（selection.names，name\tsize 每行一条）。
     *  云端清理线程里 ThreadLocal 没有 Run，只能从这里取来做按名兜底删除。 */
    public static volatile String sSelNames = "";

    /** 持久化当前任务快照：进程被杀后 PoolService 读它重启下载（断点续传）。 */
    private static void saveLive() {
        if (CUR.get() != null) return;
        try {
            if (appCtx == null || !running) return;
            org.json.JSONObject o = new org.json.JSONObject();
            o.put("magnet", sMagnet == null ? "" : sMagnet);
            o.put("name", name == null ? "" : name);
            o.put("line", lineOrLast());
            o.put("done", done);
            o.put("total", total);
            o.put("t", System.currentTimeMillis());
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    new java.io.File(appCtx.getFilesDir(), "live.json"), false);
            fo.write(o.toString().getBytes("UTF-8"));
            fo.close();
        } catch (Throwable ignore) { }
    }

    /** 任务正常结束/取消后清掉快照。 */
    public static void clearLive() {
        try {
            if (appCtx != null) new java.io.File(appCtx.getFilesDir(), "live.json").delete();
        } catch (Throwable ignore) { }
    }

    public static void start(String n) {
        Run PR = CUR.get();
        if (PR != null) {
            PR.finished = false;
            PR.startAt = System.currentTimeMillis();
            // 并行任务：Start 不能清 cancel（取消可能在选路阶段就已下达）
            if (!PR.managed) PR.paused = false;
            PR.name = shortOf(n);
            PR.stage = "准备中";
            PR.done = 0;
            PR.total = 0;
            PR.rate = 0;
            PR.running = true;
            return;
        }
        SubmitLog.log("LiveTask.start " + SubmitLog.shortOf(n));
        // 恢复任务时不经过 NewUi.startMagnet 的 sMagnet 赋值；doDownload 会以 magnet 调 start()，
        // 必须在这里补上，否则 saveLive() 会把 live.json 的 magnet 写成空 → 下一次被杀就恢复不了。
        if (n != null && n.startsWith("magnet:")) sMagnet = n;
        android.util.Log.i("LiveTask", "start(" + n + ") called from " + Thread.currentThread().getName());
        // 进程被杀后重来：从 live.json 接上上次的 done/total，别一进来就显示 0 /「准备中」
        long prevDone = 0, prevTotal = 0;
        try {
            if (appCtx != null) {
                java.io.File lf = new java.io.File(appCtx.getFilesDir(), "live.json");
                if (lf.exists()) {
                    byte[] bb = new byte[(int) Math.min(lf.length(), 64 * 1024)];
                    java.io.FileInputStream in = new java.io.FileInputStream(lf);
                    int off = 0, rn;
                    while (off < bb.length && (rn = in.read(bb, off, bb.length - off)) > 0) off += rn;
                    in.close();
                    org.json.JSONObject oo = new org.json.JSONObject(new String(bb, 0, off, "UTF-8"));
                    if (n != null && n.equals(oo.optString("magnet", ""))) {
                        prevDone = oo.optLong("done", 0);
                        prevTotal = oo.optLong("total", 0);
                    }
                }
            }
        } catch (Throwable ignore) { }
        // 新任务开始前先把上一个收掉：engine.download 有时不返回，不能让旧状态压住新任务。
        // 这是内部清理，不能释放刚在 NewUi 入口抢到的唯一槽。
        suppressSlotRelease = true;
        try { finish(); } finally { suppressSlotRelease = false; }
        finished = false;
        startAt = System.currentTimeMillis();
        cancel = false;
        paused = false;
        name = shortOf(n);
        stage = prevDone > 0 ? "恢复上次进度 · 续传中…" : "准备中";
        done = prevDone;
        total = prevTotal;
        rate = 0;
        running = true;
        // 任务从“解析/选路”开始就落一条 running 卡片，避免云端 413、stalled 或换线时
        // 用户看不到任何任务；finish() -> endTask() 会清掉它，成功文件由引擎正式入库。
        try { if (appCtx != null) com.coretools.magnet.TaskStore.startTask(appCtx, name); }
        catch (Throwable t) { android.util.Log.w("LiveTask", "startTask card " + t); }
        // 纯 BT / p2sp / webseed 这些线路本身没有文件名，
        // 起一个后台 DHT 抓元数据，拿到后把 hash 换成真名
        if (n != null && n.toLowerCase().contains("btih:")) {
            fillNameFromDht(n);
        }
        saveLive();
    }

    /** DHT 兜底取真名：只对拿不到 file_name 的线路生效。 */
    private static void fillNameFromDht(final String magnet) {
        // 0) torrent 缓存站：一次 HTTP 就能拿到 .torrent 里的 name，比 DHT 快得多，
        //    对冷门/死种尤其有效（DHT 上可能根本没有 peer 提供 metadata）
        final String ih = TrackerBoost.hashOf(magnet);
        if (ih != null) {
            final String cachedName = TorrentCache.nameOf(ih);
            if (cachedName != null && cachedName.length() > 0) {
                android.util.Log.i("LiveTask", "缓存站补名 " + cachedName);
                setName(cachedName);
                return;
            }
        }

        // 1) 磁力自带 dn= 参数最省事，不需要任何网络
        String dn = queryParam(magnet, "dn");
        if (dn != null && dn.length() > 0) {
            android.util.Log.i("LiveTask", "dn 补名 " + dn);
            setName(dn);
            return;
        }
        // libtorrent 2.1.0 在 socks5 host 空串上会 abort，BtSession.start 已改成空 host 不设代理
        final android.content.Context ctx = appCtx;
        if (ctx == null) return;
        new Thread(new Runnable() {
            public void run() {
                try {
                    MagnetPreview.start(ctx, magnet, new MagnetPreview.Listener() {
                        public void onStage(String s) {
                            android.util.Log.i("LiveTask", "DHT 阶段 " + s);
                            // 用户取消/任务结束时立刻从 MagnetPreview 里退出来。
                            // 原来这条线程完全不看取消，取消后还在后台抓 DHT，
                            // 界面就一直停在「准备中」/「DHT 阶段 Ns」。
                            if (cancelled() || !running) {
                                android.util.Log.i("LiveTask", "DHT 补名中止（已取消）");
                                throw new RuntimeException("cancelled");
                            }
                        }
                        public void onFiles(java.util.List<MagnetPreview.Item> files) {
                            if (files == null || files.isEmpty()) return;
                            MagnetPreview.Item best = files.get(0);
                            for (MagnetPreview.Item it : files) {
                                if (it.size > best.size) best = it;
                            }
                            String p = best.path;
                            if (p == null || p.length() == 0) return;
                            int slash = p.lastIndexOf('/');
                            String base = slash >= 0 ? p.substring(slash + 1) : p;
                            if (base.length() == 0) return;
                            android.util.Log.i("LiveTask", "DHT 补名 " + base);
                            setName(base);
                        }
                        public void onError(String m) {
                            android.util.Log.i("LiveTask", "DHT 补名失败 " + m);
                        }
                    });
                } catch (Throwable ignore) { }
            }
        }, "dht-name").start();
    }

    /** 从 magnet 的 query 里取参数（只处理常见情况，不做完整 URL 解码）。 */
    private static String queryParam(String magnet, String key) {
        if (magnet == null) return null;
        int q = magnet.indexOf('?');
        if (q < 0) return null;
        String[] parts = magnet.substring(q + 1).split("&");
        for (String kv : parts) {
            int eq = kv.indexOf('=');
            if (eq <= 0) continue;
            if (!key.equals(kv.substring(0, eq))) continue;
            String v = kv.substring(eq + 1);
            try {
                return java.net.URLDecoder.decode(v, "UTF-8");
            } catch (Throwable t) {
                return v;
            }
        }
        return null;
    }

    /** 磁力/哈希统一缩成可读短名：dd8255ecdc7c 这种。 */
    static String shortOf(String s) {
        if (s == null) return "";
        String t = s.trim();
        int i = t.toLowerCase().indexOf("btih:");
        if (i >= 0) t = t.substring(i + 5);
        int amp = t.indexOf('&');
        if (amp > 0) t = t.substring(0, amp);
        if (t.length() > 12) t = t.substring(0, 12);
        return t;
    }

    /** 解析出真实文件名后立刻替换掉占位的线路名。 */
    public static void setName(String n) {
        Run R = CUR.get();
        if (R != null) { if (n != null && n.trim().length() > 0) R.name = n.trim(); return; }
        if (n != null && n.trim().length() > 0) name = n.trim();
    }

    private static long sLastLiveSave = 0;

    public static void progress(String n, long d, long t, long r) {
        Run R = CUR.get();
        if (R != null) {
            if (R.finished) return;
            if (n != null && n.length() > 0) R.name = n;
            R.done = d;
            if (t > 0) R.total = t;
            R.rate = r;
            R.stage = "下载中";
            R.running = true;
            try {
                long now = System.currentTimeMillis();
                if (now - R.lastLog > 5000L) {
                    R.lastLog = now;
                    SubmitLog.log("PARPROG " + R.key + " " + R.line + " " + d + "/" + t + " " + r + " name=" + R.name);
                }
            } catch (Throwable ignore) { }
            return;
        }
        if (System.currentTimeMillis() - sLastLiveSave > 5000) {
            sLastLiveSave = System.currentTimeMillis();
            saveLive();
        }
        // 只挡「已经收尾」的任务；running=false 但没 finished（例如 start 没赶上）要自愈
        if (finished) return;
        if (n != null && n.length() > 0) name = n;
        done = d;
        if (t > 0) {
            if (t != total) {
                try {
                    SubmitLog.log("progress total " + t + " (was " + total + ") name="
                            + n + " thread=" + Thread.currentThread().getName());
                } catch (Throwable ignore) { }
            }
            total = t;   // t=0 是"未知"：不要把已知的 total 冲成 0（否则收尾条件 total>0 永远不成立）
        }
        rate = r;
        stage = "下载中";
        running = true;
    }

    /** onStart 的总大小入口：原来 DownloadService$2.onStart 完全没用这个参数 → total 恒 0。 */
    public static void setTotal(long t) {
        Run R = CUR.get();
        if (R != null) { if (t > 0) R.total = t; return; }
        if (t > 0) {
            if (t != total) {
                try {
                    SubmitLog.log("setTotal " + t + " (was " + total + ") thread="
                            + Thread.currentThread().getName());
                } catch (Throwable ignore) { }
            }
            total = t;
        }
    }

    public static void stage(String s) {
        Run R = CUR.get();
        if (R != null) { if (!R.finished) { R.stage = s; R.running = true; } return; }
        if (finished) return;
        stage = s;
        running = true;
    }

    public static void finish() {
        Run R = CUR.get();
        if (R != null) {
            // 托管任务由调度器在引擎退栈、发布完成后唯一收尾。一次失败仍可换线。
            if (R.managed) return;
            R.running = false;
            R.finished = true;
            R.stage = "";
            R.done = 0;
            R.total = 0;
            R.rate = 0;
            RUNS.remove(R.key, R);
            return;
        }
        clearLive();
        if (running) {
            StringBuilder sb = new StringBuilder("finish() from ")
                    .append(Thread.currentThread().getName())
                    .append(" name=").append(name)
                    .append(" done=").append(done).append("/").append(total);
            StackTraceElement[] st = new Throwable().getStackTrace();
            for (int i = 1; i < st.length && i <= 6; i++) {
                String c = st[i].getClassName();
                sb.append(" <- ").append(c.substring(c.lastIndexOf('.') + 1))
                  .append('.').append(st[i].getMethodName());
            }
            android.util.Log.i("LiveTask", sb.toString());
        }
        // 同步清掉 tasks.jsonl 里的 running 标记，否则 NewUi 的
        // listRunning() 会一直把已结束的任务当成「下载中」渲染出来。
        try {
            ensureCtx();
            if (appCtx != null) com.coretools.magnet.TaskStore.endTask(appCtx);
        } catch (Throwable ignore) { }
        // 任务收尾时扫掉下载目录里的空壳目录（多文件种子取消/失败会留下）。
        try {
            ensureCtx();
            if (appCtx != null) com.coretools.magnet.DirCleanup.sweepAsync(appCtx);
        } catch (Throwable ignore) { }
        // 任务收尾时删云端那一份（完成和取消都走这里）。
        // 以前 purgeFid/purgeRecent 只在 AutoTest 里调过，生产路径一次都没调，
        // 所以云端文件一直留着占配额。
        try {
            ensureCtx();
            if (appCtx != null) {
                String ln = line;
                String nm = name;
                // 29.27：用户明确磁力宅刚下的文件也要自动删（之前这里刻意跳过 cilizhai）。
                android.util.Log.i("CloudPurge", "finish 触发云端清理 line=" + ln + " name=" + nm);
                com.coretools.magnet.CloudPurge.purgeAsync(appCtx, ln, nm);
            }
        } catch (Throwable t) {
            android.util.Log.w("CloudPurge", "finish 清理异常 " + t);
        }
        // 主动让 UI 重绘。NewUi 的定时器实测没跑起来（日志一条都没有），
        // 这里用主线程 Handler post 一个 NewUi.sRefresh 的调用兜底。
        try {
            com.coretools.magnet.NewUi.requestRefresh();
        } catch (Throwable ignore) { }
        running = false;
        finished = true;
        stage = "";
        done = 0;
        total = 0;
        rate = 0;
        // 任务收尾后自动跑一次兜底清理：清理逻辑里「下载中跳过」的守卫此时已放行，
        // 把残留的云端文件清干净（cilizhai 除外）。
        try {
            final android.content.Context cc = appCtx;
            if (cc != null) {
                // 云端清理包含多线路 HTTP 请求，不能同步跑在 MainActivity$5/router-watch 上。
                // LiveTask.start -> finish 的内部清理若阻塞，连 probeAll 都不会开始，表现就是“探测卡死”。
                new Thread(new Runnable() { public void run() {
                    try { com.coretools.magnet.CloudCleanup.run(cc); }
                    catch (Throwable t) { android.util.Log.w("CloudPurge", "async cleanup " + t); }
                }}, "cloud-cleanup-finish").start();
            }
        } catch (Throwable ignore) { }
        if (!suppressSlotRelease) releaseTaskSlot();
    }
}
