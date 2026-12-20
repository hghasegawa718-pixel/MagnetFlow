package com.coretools.magnet;

import android.content.Context;
import java.io.File;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;

/**
 * 并行云线下载：与 DownloadService.doDownload 同样的 engine.download 调用，
 * 但回调写到当前线程绑定的 LiveTask.Run（不覆盖主线状态）。
 * 由 ParallelPick 在选到云线后调用。
 */
public final class ParallelCloud {
    private ParallelCloud() { }

    public static boolean run(final Context ctx, final String magnet, final String line,
                              final LiveTask.Run r, final Object router) {
        try {
            Object engine = router.getClass().getMethod("engineOf", String.class).invoke(router, line);
            if (engine == null) { r.stage = "无对应引擎"; return false; }
            String h = TrackerBoost.hashOf(magnet);
            if (h == null || h.length() == 0) h = String.valueOf(System.currentTimeMillis());
            File base = new File(ctx.getFilesDir(), "downloads");
            base.mkdirs();
            final File target = new File(base, "dl-" + h);
            target.mkdirs();
            r.line = line;
            r.stage = "准备中";
            r.running = true;
            r.finished = false;
            Class<?> lc = Class.forName("com.coretools.magnet.engine.DownloadListener");
            Object listener = Proxy.newProxyInstance(lc.getClassLoader(), new Class<?>[]{lc},
                    new InvocationHandler() {
                        public Object invoke(Object proxy, Method m, Object[] args) throws Throwable {
                            String mn = m.getName();
                            if ("onStart".equals(mn)) {
                                if (args != null && args.length > 0 && args[0] != null)
                                    r.name = String.valueOf(args[0]);
                                if (args != null && args.length > 2 && args[2] instanceof Long)
                                    r.total = (Long) args[2];
                                r.stage = "下载中";
                            } else if ("onProgress".equals(mn)) {
                                long d = args != null && args.length > 0 && args[0] instanceof Long ? (Long) args[0] : 0;
                                long t = args != null && args.length > 1 && args[1] instanceof Long ? (Long) args[1] : 0;
                                long b = args != null && args.length > 2 && args[2] instanceof Number ? ((Number) args[2]).longValue() : 0;
                                r.done = d;
                                if (t > 0) r.total = t;
                                r.rate = b;
                                r.stage = "下载中";
                            } else if ("onDone".equals(mn)) {
                                File f = args != null && args.length > 0 && args[0] instanceof File ? (File) args[0] : null;
                                try {
                                    if (f != null) TaskStore.addFile(ctx, line, f);
                                } catch (Throwable ignore) { }
                                r.running = false; r.finished = true;
                                LiveTask.RUNS.remove(r.key);
                            } else if ("onError".equals(mn)) {
                                String msg = args != null && args.length > 0 && args[0] != null ? String.valueOf(args[0]) : "";
                                r.stage = "失败:" + msg;
                                r.running = false; r.finished = true;
                                LiveTask.RUNS.remove(r.key);
                            }
                            return mn.equals("onProgress") || mn.equals("onStart") || mn.equals("onError")
                                    ? null : (m.getReturnType() == boolean.class ? Boolean.FALSE : null);
                        }
                    });
            Method dm = engine.getClass().getMethod("download", String.class, File.class, lc);
            Object ok = dm.invoke(engine, magnet, target, listener);
            if (!(ok instanceof Boolean) || !((Boolean) ok)) {
                if (r.stage == null || !r.stage.startsWith("失败")) r.stage = "下载失败";
                r.running = false; r.finished = true;
                LiveTask.RUNS.remove(r.key);
            }
            return true;
        } catch (Throwable t) {
            android.util.Log.w("ParallelCloud", "run " + t);
            r.stage = "异常:" + t;
            r.running = false; r.finished = true;
            LiveTask.RUNS.remove(r.key);
            return false;
        }
    }
}
