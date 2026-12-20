package com.coretools.magnet;

import android.content.Context;
import java.io.File;
import java.lang.reflect.Method;

/**
 * 并行第二任务：跑与主任务一样的 probeAll → RouteSelector2.pick 选路（线程绑定独立 LiveTask.Run），
 * 选到 bt 就直接并行 BT 下载；选到云线就先排队等主任务槽空出来。
 */
public final class ParallelPick {
    private ParallelPick() { }

    public static LiveTask.Run start(final Context ctx, final String magnet) {
        String h = null;
        try { h = TrackerBoost.hashOf(magnet); } catch (Throwable ignore) { }
        if (h == null || h.length() == 0) h = String.valueOf(System.currentTimeMillis());
        final LiveTask.Run r = new LiveTask.Run("pk-" + h, magnet);
        r.line = "选路中";
        r.name = LiveTask.shortOf(magnet);
        r.stage = "选路中";
        r.running = true;
        r.startAt = System.currentTimeMillis();
        LiveTask.RUNS.put(r.key, r);
        try { NewUi.showParallelRadar(); } catch (Throwable ignore) { }
        Thread t = new Thread(new Runnable() {
            public void run() {
                LiveTask.attachRun(r);
                try {
                    LiveTask.start(magnet);
                    Object router = buildRouter();
                    java.util.List<?> probes = (java.util.List<?>) router.getClass()
                            .getMethod("probeAll", String.class).invoke(router, magnet);
                    Object picked = RouteSelector2.pick(probes, ctx, magnet);
                    String line = "";
                    if (picked != null) {
                        try { line = String.valueOf(picked.getClass().getField("line").get(picked)); }
                        catch (Throwable ignore) { }
                    }
                    android.util.Log.i("ParallelPick", "picked=" + line);
                    if (r.cancel) {
                        android.util.Log.i("ParallelPick", "cancelled before download, stop");
                        r.running = false; r.finished = true;
                        LiveTask.RUNS.remove(r.key);
                        return;
                    }
                    if ("bt".equals(line)) {
                        r.line = "bt"; r.stage = "准备中";
                        ParallelBt.runBt(ctx, magnet, ParallelBt.pickOf(ctx), r);
                    } else if (line.length() > 0) {
                        // 选到云线：同样并行下载（独立线程 Run；engine.download 回调写 Run）
                        ParallelCloud.run(ctx, magnet, line, r, router);
                    } else {
                        // 选不出线：先排队等主任务结束（主线槽空闲后 pending_queue 会拉起完整流程）
                        r.running = false; r.finished = true;
                        LiveTask.RUNS.remove(r.key);
                        try {
                            org.json.JSONObject q = new org.json.JSONObject();
                            q.put("m", magnet);
                            java.io.File pf = new java.io.File(ctx.getFilesDir(), "pending_queue.jsonl");
                            java.io.FileOutputStream fo = new java.io.FileOutputStream(pf, true);
                            fo.write((q.toString() + "\n").getBytes("UTF-8"));
                            fo.close();
                        } catch (Throwable ignore) { }
                    }
                } catch (Throwable e) {
                    android.util.Log.w("ParallelPick", "pick failed " + e);
                    r.running = false; r.finished = true;
                    LiveTask.RUNS.remove(r.key);
                }
            }
        }, "parallel-pick");
        t.setDaemon(true);
        t.start();
        return r;
    }

    /** 装配与 MainActivity 一样的 8 条线引擎（+代理/账号池从 CredentialLoader 取）。 */
    public static Object buildRouter() throws Exception {
        Class<?> rc = Class.forName("com.coretools.magnet.engine.MagnetRouter");
        Object router = rc.newInstance();
        String[] names = {"BtEngine", "WebseedEngine", "P2spEngine", "PikpakEngineV2",
                "TeraboxEngine", "TorboxEngine", "SeedrEngine", "CilizhaiEngine"};
        java.util.Map<String, java.util.List<?>> pool = null;
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            Method lp = cl.getMethod("loadPool", Context.class);
            Object o = lp.invoke(null, LiveTask.appCtx);
            if (o instanceof java.util.Map) pool = (java.util.Map<String, java.util.List<?>>) o;
        } catch (Throwable ignore) { }
        for (String n : names) {
            try {
                Class<?> c = Class.forName("com.coretools.magnet.line." + n);
                Object e = c.newInstance();
                if (pool != null) {
                    try {
                        String ln = String.valueOf(e.getClass().getMethod("name").invoke(e));
                        java.util.List<?> pl = pool.get(ln);
                        if (pl != null && !pl.isEmpty()) {
                            e.getClass().getMethod("setCredentialPool", java.util.List.class).invoke(e, pl);
                        }
                    } catch (Throwable ignore) { }
                }
                rc.getMethod("add", Class.forName("com.coretools.magnet.engine.LineEngine")).invoke(router, e);
            } catch (Throwable ignore) { }
        }
        return router;
    }
}
