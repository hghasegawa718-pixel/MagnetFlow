package com.coretools.magnet;

import android.content.Context;
import java.io.File;

/**
 * 单个任务的完整流程：解析→探测选路→下载。
 * 每个任务一个 LiveTask.Run，线程绑定，互不影响；没有全局单任务槽。
 */
public final class TaskRunner {
    private TaskRunner() { }

    public static LiveTask.Run start(final Context ctx, final String magnet) {
        String h = null;
        try { h = TrackerBoost.hashOf(magnet); } catch (Throwable ignore) { }
        if (h == null || h.length() == 0) h = String.valueOf(System.currentTimeMillis());
        final LiveTask.Run r = new LiveTask.Run("t-" + h, magnet);
        r.line = "选路中";
        r.name = LiveTask.shortOf(magnet);
        r.stage = "选路中";
        r.running = true;
        r.startAt = System.currentTimeMillis();
        LiveTask.RUNS.put(r.key, r);
        if (LiveTask.featuredKey == null || LiveTask.featuredKey.length() == 0
                || LiveTask.featured() == null) LiveTask.featuredKey = r.key;
        try { NewUi.showParallelRadar(); } catch (Throwable ignore) { }
        Thread t = new Thread(new Runnable() {
            public void run() {
                LiveTask.attachRun(r);
                try {
                    LiveTask.start(magnet);
                    Object router = ParallelPick.buildRouter();
                    java.util.List<?> probes = (java.util.List<?>) router.getClass()
                            .getMethod("probeAll", String.class).invoke(router, magnet);
                    Object picked = RouteSelector2.pick(probes, ctx, magnet);
                    String line = "";
                    if (picked != null) {
                        try { line = String.valueOf(picked.getClass().getField("line").get(picked)); }
                        catch (Throwable ignore) { }
                    }
                    android.util.Log.i("TaskRunner", "picked=" + line + " r=" + r.key);
                    if (r.cancel) {
                        r.running = false; r.finished = true;
                        LiveTask.RUNS.remove(r.key);
                        return;
                    }
                    if ("bt".equals(line)) {
                        r.line = "bt"; r.stage = "准备中";
                        ParallelBt.runBt(ctx, magnet, ParallelBt.pickOf(ctx), r);
                    } else if (line.length() > 0) {
                        r.line = line;
                        ParallelCloud.run(ctx, magnet, line, r, router);
                    } else {
                        r.stage = "无对应引擎";
                        r.running = false; r.finished = true;
                        LiveTask.RUNS.remove(r.key);
                    }
                } catch (Throwable e) {
                    android.util.Log.w("TaskRunner", "run " + e);
                    r.stage = "异常:" + e;
                    r.running = false; r.finished = true;
                    LiveTask.RUNS.remove(r.key);
                }
            }
        }, "task-" + h);
        t.setDaemon(true);
        t.start();
        return r;
    }
}
