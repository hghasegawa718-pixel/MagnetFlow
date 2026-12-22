package com.coretools.magnet;

import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.util.Log;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStreamReader;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.List;

/**
 * 绕开输入法的选路/换线验证器。
 *
 * <p>files/picktest.txt 格式：
 * <pre>
 * magnet:?xt=urn:btih:...
 * line=bt          ← 可选：强制起始线路（用于构造失败，验证换线）
 * </pre></p>
 */
public final class PickTest {
    private static final String TAG = "PickTest";
    private static volatile boolean running;

    private PickTest() { }

    public static void maybeStart(Context ctx) {
        if (running) return;
        try {
            File f = new File(ctx.getFilesDir(), "picktest.txt");
            if (!f.exists()) return;
            String magnet = "";
            String forceLine = null;
            String par2 = null;
            int par2cancel = 0;
            boolean direct = false;
            boolean noLaunch = false;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (s.startsWith("magnet:")) magnet = s;
                else if (s.startsWith("line=")) forceLine = s.substring(5).trim();
                else if (s.startsWith("direct=")) direct = "1".equals(s.substring(7).trim());
                else if (s.startsWith("nolaunch=")) noLaunch = "1".equals(s.substring(9).trim());
                else if (s.startsWith("par2=")) par2 = s.substring(5).trim();
                else if (s.startsWith("par2cancel=")) par2cancel = Integer.parseInt(s.substring(11).trim());
            }
            br.close();
            f.delete();
            if (magnet.length() < 10) { Log.w(TAG, "no magnet"); return; }
            if (!com.coretools.magnet.LiveTask.tryAcquireTaskSlot(magnet)) {
                Log.w(TAG, "picktest rejected: task slot busy current=" + com.coretools.magnet.LiveTask.taskSlotMagnet());
                return;
            }
            running = true;
            // 必须先复位：上一条任务留下的 cancel=true / ctl_cancel 文件
            // 会让新任务一开头就判成「已取消」，日志里出现
            // cloud/add_magnet_5329 异常 java.io.IOException: Canceled，
            // 然后拿不到 fid 直接失败。
            try { com.coretools.magnet.LiveTask.resetForNewTask(); } catch (Throwable ignore) { }
            // picktest 直接绕过 NewUi.forcePreview；也必须清掉上一条种子的持久化 sel_idx，
            // 否则新单文件种子会继承旧的 picks=7，在 torbox/seedr 选文件阶段失败。
            try {
                com.coretools.magnet.Settings.setSelectedIdx(ctx, "");
                com.coretools.magnet.Settings.setSelectedTotal(ctx, 0);
                com.coretools.magnet.Settings.setSelectedNames(ctx, "");
            } catch (Throwable ignore) { }
            LiveTask.sMagnet = magnet;
            try {
                String h0 = com.coretools.magnet.PikpakPick.hexOf(magnet);
                if (h0 != null && h0.length() == 40) {
                    java.io.File d0 = new java.io.File(new java.io.File(ctx.getFilesDir(), "downloads"), "dl-" + h0);
                    java.io.File[] fs0 = d0.listFiles();
                    if (fs0 != null) for (java.io.File f0 : fs0)
                        if (f0.isFile() && f0.length() == 0) {
                            boolean ok = f0.delete();
                            SubmitLog.log("clean stale 0B " + f0.getName() + " del=" + ok);
                        }
                }
            } catch (Throwable ignore) { }
            Log.i(TAG, "start forceLine=" + forceLine);
            run(ctx, magnet, forceLine, direct, noLaunch, par2, par2cancel);
        } catch (Throwable t) {
            Log.w(TAG, "maybeStart " + t);
        } finally {
            running = false;
        }
    }

    private static void run(final Context ctx, final String magnet, final String forceLine, final boolean direct, final boolean noLaunch, final String par2, final int par2cancel) {
        new Thread(new Runnable() {
            public void run() {
                try {
                    Object router = buildRouter(ctx);
                    Method probeAll = router.getClass().getMethod("probeAll", String.class);
                    long t0 = System.currentTimeMillis();
                    List<?> probes = (List<?>) probeAll.invoke(router, magnet);
                    Log.i(TAG, "probeAll n=" + probes.size() + " in " + (System.currentTimeMillis() - t0) + "ms");

                    if (forceLine != null) {
                        Class<?> pc = Class.forName("com.coretools.magnet.model.LineProbe");
                        Object probe = null;
                        for (Object p : probes) {
                            if (forceLine.equals(String.valueOf(pc.getField("line").get(p)))) { probe = p; break; }
                        }
                        if (probe == null) { Log.w(TAG, "forceLine not in probes"); return; }
                        Log.i(TAG, "force start line=" + forceLine);
                        launch(ctx, magnet, forceLine, true, direct);
                        return;
                    }

                    Object picked = RouteSelector2.pick(probes, ctx, magnet);
                    if (picked == null) { Log.w(TAG, "pick null -> 界面会显示无线路命中"); return; }
                    String line = String.valueOf(picked.getClass().getField("line").get(picked));
                    Log.i(TAG, "picked line=" + line + " noLaunch=" + noLaunch);
                    // 批量采样：只做选路，不启动下载服务。
                    // 反复 startForegroundService 会撞 ForegroundServiceDidNotStartInTimeException 把 App 搞崩。
                    if (noLaunch) { com.coretools.magnet.LiveTask.releaseTaskSlot(); return; }
                    launch(ctx, magnet, line, false, false);
                    if (par2 != null && par2.length() > 10) {
                        Log.i(TAG, "PAR2 pick start " + SubmitLog.shortOf(par2));
                        final com.coretools.magnet.LiveTask.Run r2 = com.coretools.magnet.ParallelPick.start(ctx, par2);
                        if (r2 != null && par2cancel > 0) {
                            new Thread(new Runnable() { public void run() {
                                try {
                                    Thread.sleep(par2cancel * 1000L);
                                    LiveTask.cancelRun(r2.key);
                                    Log.i(TAG, "PAR2 cancel sent " + r2.key);
                                } catch (Throwable ignore) { }
                            }}, "par2-cancel-test").start();
                        }
                    }
                } catch (Throwable t) {
                    try { com.coretools.magnet.LiveTask.releaseTaskSlot(); } catch (Throwable ignore) { }
                    Log.w(TAG, "run " + t);
                }
            }
        }, "pick-test").start();
    }

    private static void launch(Context ctx, String magnet, String line, boolean force, boolean direct) {
        try {
            if (direct && force) {
                // 直测 BtDownload（绕过 DownloadService/RetryPlan 进程内状态干扰）
                Log.i(TAG, "launch DIRECT bt");
                LiveTask.resetForNewTask();
                LiveTask.start("测试");
                java.io.File dir = ctx.getExternalFilesDir("downloads");
                BtDownload.start(ctx, magnet, null, dir, new BtDownload.Listener() {
                    public void onState(String s) { Log.i(TAG, "direct " + s); }
                    public void onProgress(long d, long t, long r) { }
                    public void onDone(java.io.File f) {
                        Log.i(TAG, "direct DONE");
                        LiveTask.finish();
                    }
                    public void onError(String m) {
                        Log.i(TAG, "direct ERR " + m);
                        LiveTask.finish();
                    }
                });
                return;
            }
            RetryPlan.setCurrent(line);
            Intent it = new Intent();
            it.setClassName(ctx, "com.coretools.magnet.ui.DownloadService");
            it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
            it.putExtra("magnet", magnet);
            it.putExtra("line", line);
            it.putExtra("force", true);
            // 强制测某条线时必须只传这一条：之前传 fullCsvOf(magnet)，
            // DownloadService 内部又跑了一遍选路，直接把 forceLine 覆盖成
            // torbox/terabox —— 测了半天测的根本不是 pikpak。
            // 自动选路：lines 必须传完整候选，否则 RetryPlan.cand 只有 1 条 → next() 永远 null；
            // 强制模式才只传当前这条（防止 DownloadService 重跑 decide 覆盖 forceLine）
            it.putExtra("lines", force ? line : RouteSelector2.fullCsvOf(magnet));
            Log.i(TAG, "launch line=" + line + " lines=" + RouteSelector2.rankedCsv());
            if (Build.VERSION.SDK_INT >= 26) ctx.startForegroundService(it);
            else ctx.startService(it);
            // 超时兜底：引擎挂死不返回时由它强制换线
            RetryWatch.start(ctx, magnet, null);
        } catch (Throwable t) { Log.w(TAG, "launch " + t); }
    }

    private static Object buildRouter(Context ctx) throws Exception {
        Class<?> routerCls = Class.forName("com.coretools.magnet.engine.MagnetRouter");
        Object router = routerCls.getConstructor().newInstance();
        Class<?> iface = Class.forName("com.coretools.magnet.engine.LineEngine");
        Method add = routerCls.getMethod("add", iface);
        Method setPool = iface.getMethod("setCredentialPool", List.class);
        String[] names = {"BtEngineV2", "WebseedEngine", "P2spEngine", "PikpakEngineV2",
                "TeraboxEngine", "TorboxEngine", "SeedrEngine", "CilizhaiEngine", "XunleiEngine"};
        java.util.Map<?, ?> pool = null;
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            pool = (java.util.Map<?, ?>) cl.getMethod("loadPool", Context.class).invoke(null, ctx);
        } catch (Throwable ignore) { }
        int ok = 0;
        for (String e : names) {
            try {
                Object inst = Class.forName("com.coretools.magnet.line." + e).getConstructor().newInstance();
                // "PikpakEngineV2" 去掉 Engine 后是 "pikpakv2"，但号池 key 是 "pikpak"，
                // pool.get("pikpakv2") 恒为 null → setCredentialPool 永不执行 →
                // pikpak 在选路里永远显示「无账号」，跟实际补了多少号无关。
                String line = e.replace("Engine", "").replace("V2", "").toLowerCase();
                if (pool != null) {
                    Object list = pool.get(line);
                    if (list instanceof List) { try { setPool.invoke(inst, list); } catch (Throwable ignore) { } }
                }
                add.invoke(router, inst);
                ok++;
            } catch (Throwable t) { Log.w(TAG, "engine " + e + " " + t); }
        }
        Log.i(TAG, "router engines=" + ok);
        return router;
    }
}
