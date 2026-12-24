package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import java.io.File;
import java.lang.reflect.Array;
import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.Method;

/**
 * 本地 BT 下载（带文件选择）。
 *
 * <p>原 App 的 BtEngine 不给选文件，这里用同一个 BtSession 重走一遍流程：
 * metadata 到手后反射拿 TorrentHandle，调 prioritizeFiles(Priority[])，
 * 没勾的文件设 IGNORE，这样只下选中的部分。</p>
 */
public final class BtDownload {
    private static final String TAG = "BtPick";

    /** 关键路径打点：logcat 在真机上会被系统刷掉，写文件才可靠。 */
    private static void log2f(String s) {
        try {
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    LiveTask.appCtx.getFilesDir() + "/bt.log", true);
            fo.write((System.currentTimeMillis() + " " + s + "\n").getBytes("UTF-8"));
            fo.close();
        } catch (Throwable ignore) { }
    }

    public interface Listener {
        void onState(String s);
        void onProgress(long done, long total, long bps);
        void onDone(File dir);
        void onError(String msg);
    }

    private BtDownload() { }

    /**
     * @param priorities null=全下；否则按文件索引给 0(跳过)/1(要)
     */
    public static void start(final Context ctx, final String magnet, final int[] priorities,
                             final File dir, final Listener l) {
        new Thread(new Runnable() {
            public void run() { doRun(ctx, magnet, priorities, dir, l); }
        }, "bt-pick").start();
    }

    static void doRun(Context ctx, String magnet0, int[] pick, File dir, Listener l) {
        final String magnet = Trackers.ensure(magnet0);
        Object session = null;
        final boolean managed = LiveTask.cur() != null && LiveTask.cur().managed;
        java.util.concurrent.ExecutorService one = null;
        try {
            if (!Net.allowedNow(ctx)) {
                l.onError("已开启「仅 Wi-Fi 下载」，当前是移动网络");
                if (!managed) TaskStore.addFailed(ctx, "本地BT", magnet, "仅 Wi-Fi 限制");
                LiveTask.finish();
                return;
            }
            Class<?> bc = Class.forName("com.coretools.magnet.bt.BtSession");
            log2f("doRun enter");
            session = bc.getConstructor().newInstance();
            log2f("session new");
            Method start = bc.getMethod("start", File.class, String.class, int.class);
            String host = proxyHost(ctx), portStr = proxyPort(ctx);
            start.invoke(session, dir, host, Integer.parseInt(portStr));
            log2f("session started");
            // 异步调优：底层全局 session 坏时 applySettings 会阻塞，绝不能挡住下载轮询
            try {
                final Object sess = session;
                new Thread(new Runnable() {
                    public void run() { BtTune.apply(sess); }
                }, "bt-tune").start();
            } catch (Throwable ignore) { }
            Method hexOf = bc.getMethod("hexOf", String.class);
            String hex = (String) hexOf.invoke(null, magnet);
            if (!managed) LiveTask.start(magnet.length() > 40 ? magnet.substring(0, 40) + "…" : magnet);
            // 部分选择时下载中显示"选了几个文件"，完成列表走真实文件名
            if (pick != null) {
                int on = 0;
                for (int p : pick) if (p != 0) on++;
                if (on > 0 && on < pick.length) LiveTask.setName(on + " 个文件");
            }
            Method addMagnet = bc.getMethod("addMagnet", String.class);
            log2f("addMagnet calling");
            if (!Boolean.TRUE.equals(addMagnet.invoke(session, magnet))) {
                log2f("addMagnet FAILED");
                l.onError("addMagnet 失败");
                LiveTask.finish();
                return;
            }
            Method status = bc.getMethod("status", String.class);
            l.onState("正在获取种子元数据…");
            boolean applied = false;
            long t0 = System.currentTimeMillis();
            int nullStreak = 0;
            int loopN = 0;
            long lastDone = -1;
            long lastChangeAt = System.currentTimeMillis();
            int stallKicks = 0;
            // status() 是 JNI 调用，handle 还没注册好/磁盘忙时会阻塞（实测 100% 挂起根因）。
            // 每次调用包进带超时的任务，超时按"没拿到状态"处理，绝不永久卡死。
            one = java.util.concurrent.Executors.newSingleThreadExecutor();
            while (true) {
                Thread.sleep(1000);
                if (LiveTask.cancelled()) { l.onError("已取消"); LiveTask.finish(); return; }
                if (LiveTask.pausedNow()) {
                    control(session, hex, true);
                    l.onState("已暂停");
                    while (LiveTask.pausedNow() && !LiveTask.cancelled()) Thread.sleep(250L);
                    if (LiveTask.cancelled()) { l.onError("已取消"); LiveTask.finish(); return; }
                    control(session, hex, false);
                    lastChangeAt = System.currentTimeMillis();
                    l.onState("下载中");
                }
                Object st = null;
                try {
                    final Method stM = status;
                    final Object sess = session;
                    java.util.concurrent.Future<Object> f = one.submit(
                            new java.util.concurrent.Callable<Object>() {
                                public Object call() throws Exception {
                                    return stM.invoke(sess, hex);
                                }
                            });
                    st = f.get(3, java.util.concurrent.TimeUnit.SECONDS);
                } catch (Throwable t2) {
                    st = null;   // 超时/异常都当没拿到
                }
                if (st == null) {
                    // 用户要求：BT 不自动中断（中间断掉不算没进展）——status 暂时拿不到
                    // 只记日志继续等，由用户自己暂停/取消；不再 onError+finish 判死。
                    if (++nullStreak > 20 && nullStreak % 20 == 0) {
                        log2f("st null x" + nullStreak + " (keep waiting, no auto-stop)");
                    }
                    continue;
                }
                nullStreak = 0;
                boolean hasMeta = false;
                try {
                    Method hm = st.getClass().getMethod("hasMetadata");
                    hasMeta = Boolean.TRUE.equals(hm.invoke(st));
                } catch (Throwable ignore) { }
                if (!applied && hasMeta) {
                    applied = true;
                    lastChangeAt = System.currentTimeMillis();
                    if (managed && pick != null) {
                        java.util.List<MagnetPreview.Item> manifest = MagnetPreview.readFiles(session, hex);
                        java.util.List<String> names = new java.util.ArrayList<>();
                        java.util.List<Long> sizes = new java.util.ArrayList<>();
                        for (MagnetPreview.Item item : manifest) {
                            names.add(new File(item.path).getName());
                            sizes.add(item.size);
                        }
                        pick = new int[manifest.size()];
                        for (int i : SelectedOutputs.indices(LiveTask.cur().selection, names, sizes)) pick[i] = 1;
                    }
                    applyPriority(session, hex, pick, l);
                    // 任务名换成真实文件名（下载中卡片/完成记录显示文件名而不是种子名）
                    try {
                        java.util.List<MagnetPreview.Item> fs = MagnetPreview.readFiles(session, hex);
                        int on = 0;
                        String firstName = null;
                        for (int fi = 0; fi < fs.size(); fi++) {
                            if (pick != null && (fi >= pick.length || pick[fi] == 0)) continue;
                            on++;
                            if (firstName == null) {
                                String nm = fs.get(fi).path;
                                int sl = nm.lastIndexOf('/');
                                firstName = sl >= 0 ? nm.substring(sl + 1) : nm;
                            }
                        }
                        if (firstName != null) LiveTask.setName(on > 1 ? on + " 个文件" : firstName);
                    } catch (Throwable ignore) { }
                }
                if (loopN++ % 15 == 0) log2f("loop meta=" + hasMeta + " t=" + (System.currentTimeMillis() - t0));
                long done = (Long) st.getClass().getMethod("totalDone").invoke(st);
                long total = (Long) st.getClass().getMethod("total").invoke(st);
                long rate = ((Number) st.getClass().getMethod("downloadRate").invoke(st)).longValue();
                float prog = ((Number) st.getClass().getMethod("progress").invoke(st)).floatValue();
                LiveTask.progress(null, done, total, rate);
                ProgressNotifier.update(ctx, magnet, done, total);
                l.onProgress(done, total, rate);
                if (LiveTask.cancelled()) {
                    if (!managed) TaskStore.addFailed(ctx, "本地BT", "磁力任务", "已取消");
                    l.onError("已取消");
                    LiveTask.finish();
                    ProgressNotifier.stop(ctx);
                    return;
                }
                // 完成判定：
                // ① done>=total（total>0 时的常规完成）
                // ② prog>=1 且 done>0 —— 下完转 seed 后 libtorrent 的 total() 会变 0，
                //    只判 total>0 会永远不 finish（实测 total=0 done=1.9GB prog=1.0 卡死）。
                // 防误判：total==0 且 done==0 的 0/0 场景 progress() 也是 1.0，
                //    但 done>0 条件把它排除，任务刚建不会被当成已完成。
                log2f("loop done=" + done + " total=" + total + " prog=" + prog);
                if ((pick == null || applied) && ((total > 0 && done >= total) || (prog >= 1.0f && done > 0))) {
                    log2f("FINISH done=" + done + " total=" + total);
                    LiveTask.finish();
                    ProgressNotifier.stop(ctx);
                    // 按本次种子的文件清单精准入库（选中过滤），不看文件时间：
                    // resume 秒完成时文件是旧时间戳，按时间过滤会漏入库。
                    java.util.Set<String> wanted = new java.util.HashSet<String>();
                    try {
                        java.util.List<MagnetPreview.Item> fs = MagnetPreview.readFiles(session, hex);
                        for (int fi = 0; fi < fs.size(); fi++) {
                            if (pick != null && (fi >= pick.length || pick[fi] == 0)) continue;
                            String nm = fs.get(fi).path;
                            int sl = nm.lastIndexOf('/');
                            wanted.add(sl >= 0 ? nm.substring(sl + 1) : nm);
                        }
                    } catch (Throwable ignore) { }
                    if (!wanted.isEmpty()) {
                        TaskStore.addFilesByName(ctx, "本地BT", dir, wanted);
                    } else if (pick != null) {
                        if (managed && LiveTask.cur().selection.partial()) {
                            l.onError("无法核对选中文件清单");
                            return;
                        }
                        TaskStore.addFiles(ctx, "本地BT", dir, t0);
                    } else {
                        TaskStore.addFiles(ctx, "本地BT", dir, managed ? 0L : t0);
                    }
                    l.onDone(dir);
                    try { bc.getMethod("saveResume").invoke(session); } catch (Throwable ignore) { }
                    return;
                }
                // 无进展 watchdog：原来 done 60 秒不动就 l.onError("bt 60 秒无进展，换线") 并 break——
                // 会把已下到 3.x GB、只是暂时没新数据的正常任务误判成死任务（用户明确：BT 不自动判死/换线，
                // 没速度也让用户自己决定等、暂停或取消；RetryWatch 早已按此约定。这里只记日志，不判死。
                if (done != lastDone) { lastDone = done; lastChangeAt = System.currentTimeMillis(); stallKicks = 0; }
                if (hasMeta && System.currentTimeMillis() - lastChangeAt > 60000) {
                    // 29.52：BT 中途没速度（卡在某个进度不动）——按 libtorrent 常见做法救一下：
                    // ① 每个 stalled 周期（60s 无新字节）forceReannounce + dhtAnnounce 重新找 peer；
                    // ② 连续 3 个周期（3 分钟）没进展 → pause/resume 一次（重连 swarm）；
                    // 仍不判死、不换线（用户要求），只是多踢几脚。
                    stallKicks++;
                    log2f("stall 60s done=" + done + " total=" + total + " kick#" + stallKicks + " (keep waiting)");
                    try {
                        Object h = handleOf(session, hex);
                        if (h != null) {
                            h.getClass().getMethod("forceReannounce").invoke(h);
                            log2f("stall kick: forceReannounce ok");
                        }
                    } catch (Throwable t) { log2f("stall kick reannounce ex " + t); }
                    try {
                        // 29.53：dhtAnnounce 在 SessionManager（BtSession.sm 字段）上，BtSession 没有 →
                        // 上版日志 NoSuchMethodException: BtSession.dhtAnnounce。
                        Class<?> shc = Class.forName("org.libtorrent4j.Sha1Hash");
                        Object sh = shc.getMethod("parseHex", String.class).invoke(null, hex);
                        Field smf = session.getClass().getDeclaredField("sm");
                        smf.setAccessible(true);
                        Object smObj = smf.get(session);
                        smObj.getClass().getMethod("dhtAnnounce", shc).invoke(smObj, sh);
                        log2f("stall kick: dhtAnnounce ok");
                    } catch (Throwable t) { log2f("stall kick dht ex " + t); }
                    if (stallKicks % 2 == 0) {
                        try {
                            control(session, hex, true);
                            Thread.sleep(500L);
                            control(session, hex, false);
                            log2f("stall kick: pause/resume done");
                        } catch (Throwable t) { log2f("stall kick pauseresume ex " + t); }
                    }
                    lastChangeAt = System.currentTimeMillis();
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "bt " + t);
            String m = String.valueOf(t.getMessage() == null ? t : t.getMessage());
            if (!managed) TaskStore.addFailed(ctx, "本地BT", magnet, m);
            LiveTask.finish();
            ProgressNotifier.stop(ctx);
            l.onError(m);
        } finally {
            if (one != null) one.shutdownNow();
            if (session != null) try { session.getClass().getMethod("stop").invoke(session); }
            catch (Exception ignored) { }
        }
    }

    private static Object handleOf(Object session, String hex) throws Exception {
        Field f = session.getClass().getDeclaredField("sm");
        f.setAccessible(true);
        Object sm = f.get(session);
        Method find = sm.getClass().getMethod("find", Class.forName("org.libtorrent4j.Sha1Hash"));
        Object hash = Class.forName("org.libtorrent4j.Sha1Hash")
                .getMethod("parseHex", String.class).invoke(null, hex);
        return find.invoke(sm, hash);
    }

    private static void control(Object session, String hex, boolean pause) throws Exception {
        Class<?> type = session.getClass();
        try { type.getMethod(pause ? "pause" : "resumeTorrent", String.class).invoke(session, hex); }
        catch (NoSuchMethodException missing) { type.getMethod(pause ? "pause" : "resume").invoke(session); }
    }

    /** 反射设置文件优先级：没勾的 IGNORE，勾了的 DEFAULT。 */
    private static void applyPriority(Object session, String hex, int[] pick, Listener l) {
        if (pick == null) return;
        try {
            Field f = session.getClass().getDeclaredField("sm");
            f.setAccessible(true);
            Object sm = f.get(session);
            Method find = sm.getClass().getMethod("find", Class.forName("org.libtorrent4j.Sha1Hash"));
            Object hash = Class.forName("org.libtorrent4j.Sha1Hash")
                    .getMethod("parseHex", String.class).invoke(null, hex);
            Object handle = find.invoke(sm, hash);
            if (handle == null) throw new IllegalStateException("未找到 BT 任务");

            Class<?> prioCls = Class.forName("org.libtorrent4j.Priority");
            Object ignore = Enum.valueOf((Class<Enum>) prioCls, "IGNORE");
            Object def = Enum.valueOf((Class<Enum>) prioCls, "DEFAULT");
            Object arr = Array.newInstance(prioCls, pick.length);
            for (int i = 0; i < pick.length; i++) Array.set(arr, i, pick[i] == 0 ? ignore : def);
            Method pf = null;
            for (Method m : handle.getClass().getMethods()) {
                if (m.getName().equals("prioritizeFiles") && m.getParameterTypes().length == 1) { pf = m; break; }
            }
            if (pf == null) throw new IllegalStateException("当前内核不支持文件选择");
            pf.invoke(handle, arr);
            l.onState("已按选择设置文件优先级");
            Log.i(TAG, "priorities applied n=" + pick.length);
        } catch (Throwable t) {
            Log.w(TAG, "priority " + t);
            throw new IllegalStateException("文件选择失败，已停止整包下载", t);
        }
    }

    private static String proxyHost(Context c) {
        if (!Settings.btProxy(c)) return "";
        String p = c.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "");
        if (p == null || p.length() == 0) return "";
        int i = p.lastIndexOf(':');
        return i > 0 ? p.substring(0, i) : p;
    }

    private static String proxyPort(Context c) {
        if (!Settings.btProxy(c)) return "0";
        String p = c.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "");
        if (p == null || p.length() == 0) return "0";
        int i = p.lastIndexOf(':');
        try { return i > 0 ? p.substring(i + 1).trim() : "0"; } catch (Throwable t) { return "0"; }
    }
}
