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

    private static void doRun(Context ctx, String magnet0, int[] pick, File dir, Listener l) {
        final String magnet = Trackers.ensure(magnet0);
        Object session = null;
        try {
            if (!Net.allowedNow(ctx)) {
                l.onError("已开启「仅 Wi-Fi 下载」，当前是移动网络");
                TaskStore.addFailed(ctx, "本地BT", magnet, "仅 Wi-Fi 限制");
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
            LiveTask.start(magnet.length() > 40 ? magnet.substring(0, 40) + "…" : magnet);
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
            // status() 是 JNI 调用，handle 还没注册好/磁盘忙时会阻塞（实测 100% 挂起根因）。
            // 每次调用包进带超时的任务，超时按"没拿到状态"处理，绝不永久卡死。
            final java.util.concurrent.ExecutorService one =
                    java.util.concurrent.Executors.newSingleThreadExecutor();
            while (true) {
                Thread.sleep(1000);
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
                    // addMagnet 成功后 status 应立即返回对象；20 秒连续 null = 会话损坏
                    // （上次下载卡死没 stop，libtorrent 底层全局 session 被磁盘线程拖死）。
                    // 停掉当前会话并报错，让 RetryWatch 换线，避免单例污染后续任务。
                    if (++nullStreak > 20) {
                        log2f("st null x20 -> reset");
                        try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
                        l.onError("BT 会话无响应（20 秒无状态），已重置");
                        LiveTask.finish();
                        break;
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
                // 状态在推但一直拿不到元数据 = DHT/tracker 慢，给足 300 秒再放弃（原来 180s 对冷门种太短）
                if (false && !hasMeta && System.currentTimeMillis() - t0 > 300000) {   // 用户决定：BT 不自动判元数据超时，空转让用户自己决定下不下
                    try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
                    l.onError("元数据获取超时（检查网络/代理）");
                    LiveTask.finish();
                    break;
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
                    TaskStore.addFailed(ctx, "本地BT", "磁力任务", "已取消");
                    l.onError("已取消");
                    try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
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
                if ((total > 0 && done >= total) || (prog >= 1.0f && done > 0)) {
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
                        TaskStore.addFiles(ctx, "本地BT", dir, t0);
                    } else {
                        TaskStore.add(ctx, "本地BT", PubMove.moveAll(ctx, dir));
                    }
                    l.onDone(dir);
                    try { bc.getMethod("saveResume").invoke(session); } catch (Throwable ignore) { }
                    try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
                    return;
                }
                // 无进展 watchdog：done 60 秒不动且没到 100% → 停会话报错换线。
                if (done != lastDone) { lastDone = done; lastChangeAt = System.currentTimeMillis(); }
                if (System.currentTimeMillis() - lastChangeAt > 60000) {
                    log2f("stall 60s done=" + done + " total=" + total + " -> reset");
                    try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
                    l.onError("bt 60 秒无进展，换线");
                    LiveTask.finish();
                    break;
                }
            }
            try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
        } catch (Throwable t) {
            Log.w(TAG, "bt " + t);
            try {
                Class<?> bcls = Class.forName("com.coretools.magnet.bt.BtSession");
                bcls.getMethod("stop").invoke(session);
            } catch (Throwable ignore) { }
            String m = String.valueOf(t.getMessage() == null ? t : t.getMessage());
            TaskStore.addFailed(ctx, "本地BT", magnet, m);
            LiveTask.finish();
            ProgressNotifier.stop(ctx);
            l.onError(m);
        }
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
            if (handle == null) { l.onState("拿到元数据但找不到 handle，按全量下载"); return; }

            Class<?> prioCls = Class.forName("org.libtorrent4j.Priority");
            Object ignore = Enum.valueOf((Class<Enum>) prioCls, "IGNORE");
            Object def = Enum.valueOf((Class<Enum>) prioCls, "DEFAULT");
            Object arr = Array.newInstance(prioCls, pick.length);
            for (int i = 0; i < pick.length; i++) Array.set(arr, i, pick[i] == 0 ? ignore : def);
            Method pf = null;
            for (Method m : handle.getClass().getMethods()) {
                if (m.getName().equals("prioritizeFiles") && m.getParameterTypes().length == 1) { pf = m; break; }
            }
            if (pf == null) { l.onState("当前内核不支持文件选择，按全量下载"); return; }
            pf.invoke(handle, arr);
            l.onState("已按选择设置文件优先级");
            Log.i(TAG, "priorities applied n=" + pick.length);
        } catch (Throwable t) {
            Log.w(TAG, "priority " + t);
            l.onState("设置文件优先级失败，按全量下载");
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
