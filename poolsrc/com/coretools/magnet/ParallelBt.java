package com.coretools.magnet;

import android.content.Context;
import java.io.File;

/**
 * 并行任务：主任务正在下载时，第二条磁力直接在本地 BT（独立 libtorrent 会话）跑，
 * 状态写在 LiveTask.Run 里（线程绑定，不覆盖主任务的 LiveTask 静态字段）。
 */
public final class ParallelBt {
    private ParallelBt() { }

    public static int[] pickOf(Context ctx) {
        try {
            int[] sel = Settings.selectedFiles();       // 1-based
            int n = Settings.selectedTotal();
            if (sel == null || n <= 0) return null;
            int[] p = new int[n];
            for (int s : sel) if (s >= 1 && s <= n) p[s - 1] = 1;
            return p;
        } catch (Throwable t) { return null; }
    }

    /** 在当前（已绑定 Run 的）线程里直接把 BT 下载跑起来（ParallelPick 选到 bt 后调用）。 */
    public static void runBt(final Context ctx, final String magnet, final int[] pick, final LiveTask.Run r) {
        String h = null;
        try { h = TrackerBoost.hashOf(magnet); } catch (Throwable ignore) { }
        if (h == null || h.length() == 0) h = String.valueOf(System.currentTimeMillis());
        final File dir = new File(new File(ctx.getFilesDir(), "downloads"), "dl-" + h);
        dir.mkdirs();
        BtDownload.start(ctx, magnet, pick, dir, new BtDownload.Listener() {
            public void onState(String s) {
                r.stage = s;
                if (r.name == null || r.name.length() == 0) r.name = s;
            }
            public void onProgress(long done, long total, long bps) {
                r.done = done; r.total = total; r.rate = bps;
            }
            public void onDone(File d) {
                r.running = false; r.finished = true;
                LiveTask.RUNS.remove(r.key);
            }
            public void onError(String msg) {
                r.running = false; r.finished = true;
                r.stage = msg == null ? "" : msg;
                LiveTask.RUNS.remove(r.key);
            }
        });
    }

    public static LiveTask.Run start(final Context ctx, final String magnet, final int[] pick) {
        String h = null;
        try { h = TrackerBoost.hashOf(magnet); } catch (Throwable ignore) { }
        if (h == null || h.length() == 0) h = String.valueOf(System.currentTimeMillis());
        final LiveTask.Run r = new LiveTask.Run("bt-" + h, magnet);
        r.line = "bt";
        r.name = LiveTask.shortOf(magnet);
        r.stage = "准备中";
        r.running = true;
        r.startAt = System.currentTimeMillis();
        LiveTask.RUNS.put(r.key, r);
        final File dir = new File(new File(ctx.getFilesDir(), "downloads"), "dl-" + h);
        dir.mkdirs();
        Thread t = new Thread(new Runnable() {
            public void run() {
                LiveTask.attachRun(r);
                try {
                    BtDownload.start(ctx, magnet, pick, dir, new BtDownload.Listener() {
                        public void onState(String s) {
                            r.stage = s;
                            if (r.name == null || r.name.length() == 0) r.name = s;
                        }
                        public void onProgress(long done, long total, long bps) {
                            r.done = done;
                            r.total = total;
                            r.rate = bps;
                        }
                        public void onDone(File d) {
                            r.running = false; r.finished = true;
                            LiveTask.RUNS.remove(r.key);
                        }
                        public void onError(String msg) {
                            r.running = false; r.finished = true;
                            r.stage = msg == null ? "" : msg;
                            LiveTask.RUNS.remove(r.key);
                        }
                    });
                } catch (Throwable e) {
                    r.running = false; r.finished = true;
                    LiveTask.RUNS.remove(r.key);
                }
            }
        }, "parallel-bt");
        t.setDaemon(true);
        t.start();
        return r;
    }
}
