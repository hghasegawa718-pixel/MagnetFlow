package com.coretools.magnet;

import android.util.Log;

/**
 * 换线计划：把候选线路顺序带进 DownloadService，失败时给出下一条。
 *
 * <p>红队否掉了「外部 90 秒轮询」的架构：DownloadService 这条路径不写 tasks.jsonl，
 * 外部根本看不到成败；而且旧线程未结束时新 intent 会被 `if(!running)` 静默丢弃。
 * 所以换线只能在 doDownload 自己的线程里做，这里只负责「下一条是谁」。</p>
 */
public final class RetryPlan {
    private static final String TAG = "RetryPlan";
    /** 最多换几条：跟着候选数走（9 条线只换 2 次等于后 7 条永远不试）。 */
    private static int maxSwitch() {
        int n = cand.length - 1;
        return n < 1 ? 1 : n;
    }

    private static volatile String[] cand = new String[0];
    private static volatile int switched;
    private static volatile long lastMagnetHash;

    private RetryPlan() { }

    /** 由 DownloadService.onStartCommand 调用：设置候选顺序（逗号分隔）。 */
    /** 由 PickTest / 首次启动时设置当前线路，保证 noteFailure 能记到具体线路。 */
    public static void setCurrent(String line) { current = line == null ? "" : line; }

    /** 从 intent 直接读（smali 调用最省寄存器，也避免传错类型）。 */
    public static void setCandidatesFrom(android.content.Intent it) {
        if (it == null) return;
        try {
            String m = it.getStringExtra("magnet");
            if (m != null) currentMagnet = m;
            setCandidates(it.getStringExtra("lines"));
        } catch (Throwable t) { Log.w(TAG, "setCandidatesFrom " + t); }
    }

    public static void setCandidatesFor(String magnet, String csv) {
        if (magnet != null) currentMagnet = magnet;
        setCandidates(csv);
    }

    public static void setCandidates(String csv) {
        try {
            if (csv == null || csv.length() == 0) { cand = new String[0]; return; }
            cand = csv.split(",");
            switched = 0;
            Log.i(TAG, "candidates=" + csv);
        } catch (Throwable t) { cand = new String[0]; }
    }

    /** 同一个磁力连续提交时重置换线计数（避免跨任务累积）。 */
    public static void noteMagnet(String magnet) {
        long h = magnet == null ? 0 : magnet.hashCode();
        if (h != lastMagnetHash) {
            lastMagnetHash = h;
            switched = 0;
        }
    }

    /** 服务失败时写入内存信号，RetryWatch 读到就换下一条。 */
    public static volatile long lastFailAt;
    public static volatile String lastFailMsg;
    public static volatile String lastFailLine;

    /**
     * 代际号：每次 startDownload 递增。旧线程收尾时对比自己和当前代，
     * 不是当前代就【不回滚 running、不释放锁、不 stopSelf】——否则新任务刚起就被旧线程按回去。
     */
    private static final java.util.concurrent.atomic.AtomicInteger ATTEMPT =
            new java.util.concurrent.atomic.AtomicInteger(0);

    /** 诊断：$1 初始 access$000 前记录 val$line 实际值（定位 null line 来源）。 */
    public static void logInitialLine(String line) {
        Log.i(TAG, "initial doDownload line=[" + line + "]");
    }

    public static int bump() { return ATTEMPT.incrementAndGet(); }

    public static int attemptId() { return ATTEMPT.get(); }

    public static void logStale(String msg) { Log.i(TAG, msg); }

    /** 成功信号：看门狗靠它区分「下完了」和「挂死了」，否则成功也会被判超时重下。 */
    public static volatile long lastSuccessAt;

    /** 所有候选都试过了：重置 running 状态并留下可见记录，避免新任务永久排队。 */
    public static void noteExhausted(android.content.Context ctx, String magnet) {
        current = "";
        // 只清本磁力的排队；别的任务（磁力不同）的 pending 必须留着并落盘
        try {
            String pm = pendingMagnet;
            if (pm.length() > 0 && magnet != null && !pm.equals(magnet)) {
                if (ctx != null && pending.length() > 0) {
                    java.io.FileOutputStream fo = new java.io.FileOutputStream(
                            new java.io.File(ctx.getFilesDir(), "nextline.txt"), false);
                    fo.write((pending + "\n" + pm).getBytes("UTF-8"));
                    fo.flush(); fo.close();
                    Log.w(TAG, "exhausted but preserved other magnet's pending");
                }
            } else {
                pending = "";
                pendingMagnet = "";
            }
        } catch (Throwable ignore) { }
        Log.w(TAG, "ALL LINES EXHAUSTED");
        // 全线路失败也必须释放 LiveTask 的唯一槽，否则下一条磁力会永久提示上一条仍在运行。
        try { LiveTask.releaseTaskSlot(); } catch (Throwable ignore) { }
        // 用户报“选中迅雷卡半天然后任务卡片不见了”：全线路失败后留一张失败卡片，
        // 别再让任务从列表里凭空消失（LiveTask.finish 会删 live.json）。
        try {
            if (ctx != null) {
                String nm = LiveTask.name;
                if (nm == null || nm.length() == 0) nm = "磁力任务";
                String detail = "9 条线路都没下成（可能死种/无源）";
                if (lastFailLine != null && lastFailLine.length() > 0) {
                    detail += "；最后失败线路=" + lastFailLine;
                    if (lastFailMsg != null && lastFailMsg.length() > 0) {
                        detail += "：" + lastFailMsg.substring(0, Math.min(120, lastFailMsg.length()));
                    }
                }
                TaskStore.addFailed(ctx, "磁力", nm, detail);
            }
        } catch (Throwable ignore) { }
        // 停掉挂死的服务：否则 running 永远 true，新任务只会进 pending 静默排队
        try {
            if (ctx != null) {
                android.content.Intent it = new android.content.Intent();
                it.setClassName(ctx, "com.coretools.magnet.ui.DownloadService");
                ctx.stopService(it);
                Log.w(TAG, "stopped stuck DownloadService");
            }
        } catch (Throwable ignore) { }
        // 用户可见：所有线路都试过了，别再让通知停在"准备下载"
        try {
            if (ctx != null) {
                android.app.NotificationManager nm = (android.app.NotificationManager)
                        ctx.getSystemService(android.content.Context.NOTIFICATION_SERVICE);
                if (nm != null && android.os.Build.VERSION.SDK_INT >= 26) {
                    android.app.NotificationChannel ch = new android.app.NotificationChannel(
                            "dl_fail", "下载失败", android.app.NotificationManager.IMPORTANCE_HIGH);
                    nm.createNotificationChannel(ch);
                    android.app.Notification.Builder b = new android.app.Notification.Builder(ctx, "dl_fail")
                            .setSmallIcon(android.R.drawable.stat_sys_download_done)
                            .setContentTitle("全部线路都失败了")
                            .setContentText("这个种子在 9 条线路上都没下成，可以过一会儿重试")
                            .setAutoCancel(true);
                    nm.notify(9901, b.build());
                }
            }
        } catch (Throwable ignore) { }
        try {
            if (ctx != null) {
                java.io.File f = new java.io.File(ctx.getFilesDir(), "last_exhausted.txt");
                java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
                fo.write((System.currentTimeMillis() + "\n").getBytes("UTF-8"));
                fo.flush(); fo.close();
            }
        } catch (Throwable ignore) { }
    }

    /** 任何提前退出都要走这里：HIGH 通道 + 声音，别让用户以为还在下。 */
    public static void notifyAllFailed(android.content.Context ctx, String reason) {
        try {
            if (ctx == null) return;
            android.app.NotificationManager nm = (android.app.NotificationManager)
                    ctx.getSystemService(android.content.Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            if (android.os.Build.VERSION.SDK_INT >= 26) {
                android.app.NotificationChannel ch = new android.app.NotificationChannel(
                        "dl_fail", "下载失败", android.app.NotificationManager.IMPORTANCE_HIGH);
                ch.enableVibration(true);
                nm.createNotificationChannel(ch);
                android.app.Notification.Builder b = new android.app.Notification.Builder(ctx, "dl_fail")
                        .setSmallIcon(android.R.drawable.stat_sys_download_done)
                        .setContentTitle("下载没成功")
                        .setContentText(reason == null ? "所有线路都失败了" : reason)
                        .setAutoCancel(true);
                nm.notify(9902, b.build());
            }
            Log.w(TAG, "NOTIFY FAILED: " + reason);
        } catch (Throwable ignore) { }
    }

    public static void noteSuccess() {
        lastSuccessAt = System.currentTimeMillis();
        Log.i(TAG, "success at " + lastSuccessAt);
    }

    public static void noteFailure(String msg) {
        lastFailAt = System.currentTimeMillis();
        lastFailMsg = msg;
        lastFailLine = current;
        Log.w(TAG, "fail line=" + current + " msg=" + msg);
    }

    /** 正在尝试的线路（由 RetryWatch 设置）。 */
    public static volatile String current = "";

    /** 服务正在跑时收到的新线路请求，排队等这一轮结束再执行（避免 intent 被丢弃）。 */
    /** 当前任务的磁力：next() 要拿它查违规负缓存（服务内换线也必须跳过违规线）。 */
    public static volatile String currentMagnet = "";

    private static volatile String pending = "";
    private static volatile String pendingMagnet = "";

    public static void setPending(String line) {
        if (line == null || line.length() == 0) return;
        pending = line;
        Log.i(TAG, "queued " + line);
    }

    /** 带磁力的排队：换磁力时不重放旧线路。 */
    public static void setPendingFor(String magnet, String line) {
        if (line == null || line.length() == 0) return;
        pending = line;
        pendingMagnet = magnet == null ? "" : magnet;
        Log.i(TAG, "queued " + line + " for " + (magnet == null ? "" : magnet.substring(0, Math.min(24, magnet.length()))));
    }

    /** 由 PoolService 注入，供 takePendingFor 落盘用。 */
    public static volatile android.content.Context appCtx;

    /**
     * 取走排队线路。磁力不匹配说明用户又提交了别的磁力——
     * 不能静默丢弃（红队 P0-2），落盘到 nextline.txt 让 PoolService 下次启动接着跑。
     */
    public static String takePendingFor(String magnet) {
        String p = pending;
        String pm = pendingMagnet;
        pending = "";
        pendingMagnet = "";
        if (p == null || p.length() == 0) return "";
        if (pm.length() > 0 && magnet != null && !pm.equals(magnet)) {
            Log.w(TAG, "pending belongs to another magnet, persist instead of dropping");
            try {
                android.content.Context c = appCtx;
                if (c != null) {
                    java.io.FileOutputStream fo = new java.io.FileOutputStream(
                            new java.io.File(c.getFilesDir(), "nextline.txt"), false);
                    fo.write((p + "\n" + pm).getBytes("UTF-8"));
                    fo.flush(); fo.close();
                }
            } catch (Throwable t) { Log.w(TAG, "persist pending " + t); }
            return "";
        }
        return p;
    }

    /** 兼容旧调用。 */
    public static String takePending() {
        String p = pending;
        pending = "";
        return p == null ? "" : p;
    }

    /** 给 smali 用：取当前失败时间戳，作为「这次尝试之前」的基线。 */
    public static long failStamp() {
        return lastFailAt;
    }

    /** 给 smali 用：自基线以来有没有新失败（只有失败才该换线）。 */
    public static boolean failedSince(long baseline) {
        return lastFailAt > baseline;
    }

    /** 给 smali 用：null 或空串算空（避免对 String 直接 if-eqz 触发 VerifyError）。 */
    public static boolean isEmpty(String s) {
        return s == null || s.length() == 0;
    }

    /** 当前线路失败，返回下一条；返回 null 表示不再换。 */
    /** 用户取消时清空待重试队列，避免 PoolService 下次启动把任务拉回来。 */
    public static void clearPending() {
        pending = "";
        pendingMagnet = "";
        current = "";
    }

    public static String next(String currentLine) {
        try {
            Log.i(TAG, "next() called currentLine=" + currentLine + " cur=" + current
                    + " switched=" + switched + " max=" + maxSwitch() + " cand=" + cand.length);
            // 用户要求：线路一旦选定（或续传恢复）后绝不自动换线——下载失败也不换。
            // 要换线由用户自己取消后重新提交。
            if (true) {
                Log.i(TAG, "auto-switch disabled by user, stay on " + currentLine);
                return null;
            }
            // 用户取消后绝不再换线：之前取消会被 RetryPlan 当成一次失败，
            // 立刻换下一条线重新 start，界面表现就是"取消后任务又自己回来了"。
            if (LiveTask.cancelled()) {
                android.util.Log.i("RetryPlan", "用户已取消，停止换线");
                return null;
            }
            if (switched >= maxSwitch()) return null;
            if (cand.length == 0) return null;
            // 用「当前真正在跑的线路」，不是调用方传进来的初始线路：
            // $1 每次都传 val$line（初始线），会导致每轮都从同一条往下算 → 永远返回同一条 → 误判耗尽
            String current = RetryPlan.current;
            if (current == null || current.length() == 0) current = currentLine;
            for (int i = 0; i < cand.length; i++) {
                if (cand[i].equals(current)) {
                    // 往下找：跳过违规负缓存里的线路（服务内换线也要遵守，不能只靠看门狗）
                    String h = "";
                    try { h = PikpakPick.hexOf(currentMagnet); } catch (Throwable ignore) { }
                    for (int j = i + 1; j < cand.length; j++) {
                        String nxt = cand[j];
                        if (h.length() == 40 && appCtx != null
                                && RouteViolation.isBlocked(appCtx, nxt, h)) {
                            Log.i(TAG, "skip violated " + nxt);
                            continue;
                        }
                        switched++;
                        Log.i(TAG, "switch " + current + " -> " + nxt + " (n=" + switched + ")");
                        return nxt;
                    }
                    return null;
                }
            }
        } catch (Throwable t) { Log.w(TAG, "next " + t); }
        return null;
    }
}
