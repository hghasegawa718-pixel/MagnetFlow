package com.coretools.magnet;

import android.content.Context;
import com.coretools.magnet.engine.DownloadListener;
import com.coretools.magnet.engine.LineEngine;
import java.io.File;

/** Non-BT adapter. A return value alone never counts as a published file. */
public final class ParallelCloud {
    private ParallelCloud() { }

    public static boolean run(Context ctx, String magnet, String line, LiveTask.Run r, Object router) {
        Attempt listener = new Attempt(r, line);
        try {
            // 29.65：pikpak 不再走 smali PikpakEngine（它内部 resolve 一步返回空 →
            // 4ms 判失败换线，用户看到"选路 pikpak、下载却变 bt"）。改走 Java 版
            // PikpakPick.resolve + download，和试提交/选路同一套逻辑（等 COMPLETE、
            // 轮换号、空间判断）。
            if ("pikpak".equals(line)) {
                File dir = TaskRunner.directory(ctx, r, line);
                r.line = line;
                r.stage = "云端解析中";
                boolean ok = runPikpak(ctx, magnet, r, dir, listener);
                return listener.complete(ctx, ok);
            }
            LineEngine engine = (LineEngine) router.getClass().getMethod("engineOf", String.class).invoke(router, line);
            if (engine == null) { r.attemptError = "无对应引擎"; return false; }
            File target = TaskRunner.directory(ctx, r, line);
            r.line = line;
            r.stage = "准备中";
            boolean ok = engine.download(magnet, target, listener);
            return listener.complete(ctx, ok);
        } catch (Exception | LinkageError e) {
            r.attemptError = "线路异常：" + e.getClass().getSimpleName();
            return false;
        } finally {
            listener.close();
        }
    }

    /** pikpak：Java 版 resolve（等云端 COMPLETE 文件列表）→ 直链下载到目录 → 走 Attempt 收尾。 */
    private static boolean runPikpak(Context ctx, String magnet, LiveTask.Run r,
                                     File dir, final Attempt listener) {
        final java.util.List<PikpakPick.Item> files = new java.util.ArrayList<PikpakPick.Item>();
        final String[] err = {null};
        final Object lock = new Object();
        try {
            PikpakPick.resolve(ctx, magnet, new PikpakPick.Listener() {
                public void onStage(String s) { if (s != null && s.length() > 0) r.stage = s; }
                public void onFiles(java.util.List<PikpakPick.Item> fs) {
                    synchronized (lock) { if (fs != null) files.addAll(fs); lock.notifyAll(); }
                }
                public void onError(String m) {
                    synchronized (lock) { err[0] = m; lock.notifyAll(); }
                }
            });
            long ddl = System.currentTimeMillis() + 4 * 60_000L;
            while (files.isEmpty() && err[0] == null && !r.cancel && System.currentTimeMillis() < ddl) {
                synchronized (lock) { try { lock.wait(500); } catch (InterruptedException ie) { break; } }
            }
            if (r.cancel) return false;
            if (err[0] != null) { r.attemptError = err[0]; return false; }
            if (files.isEmpty()) { r.attemptError = "pikpak 解析超时（云端没产出可下载文件）"; return false; }
            // 部分选择：只下选中的名字（basename 匹配）
            java.util.List<PikpakPick.Item> chosen = files;
            if (r.selection != null && r.selection.partial() && !r.selection.names.isEmpty()) {
                java.util.Set<String> wanted = new java.util.HashSet<String>();
                for (String entry : r.selection.names.split("\n")) {
                    int tab = entry.lastIndexOf('\t');
                    if (tab > 0) wanted.add(entry.substring(0, tab));
                }
                java.util.List<PikpakPick.Item> keep = new java.util.ArrayList<PikpakPick.Item>();
                for (PikpakPick.Item it : files) if (wanted.contains(it.name)) keep.add(it);
                if (!keep.isEmpty()) chosen = keep;
            }
            long tot = 0;
            for (PikpakPick.Item it : chosen) tot += it.size;
            listener.onStart(null, dir, tot);
            final Object dl = new Object();
            final boolean[] done = {false};
            final String[] derr = {null};
            PikpakPick.download(ctx, chosen, dir, new PikpakPick.Dl() {
                public void onProgress(String name, long d, long t) { listener.onProgress(d, t, 0); }
                public void onDone(java.io.File f) {
                    synchronized (dl) { done[0] = true; dl.notifyAll(); }
                }
                public void onError(String m) {
                    synchronized (dl) { derr[0] = m; dl.notifyAll(); }
                }
            });
            while (!done[0] && derr[0] == null && !r.cancel) {
                synchronized (dl) { try { dl.wait(500); } catch (InterruptedException ie) { break; } }
            }
            if (r.cancel) return false;
            if (derr[0] != null) { listener.onError(derr[0]); return false; }
            if (!done[0]) { listener.onError("pikpak 下载未完成"); return false; }
            listener.onDone(dir, tot);
            return true;
        } catch (Throwable t) {
            r.attemptError = "pikpak 异常：" + t.getClass().getSimpleName();
            return false;
        }
    }

    /** The engine is synchronous; publish after it returns, once, on the owning task thread. */
    private static final class Attempt implements DownloadListener {
        private final LiveTask.Run run;
        private final String line;
        private volatile boolean closed;
        private File output;
        private String error;
        private boolean done;
        Attempt(LiveTask.Run run, String line) { this.run = run; this.line = line; }
        private boolean active() { return !closed && !run.finished && !run.cancel && line.equals(run.line); }
        public synchronized void onStart(String name, File file, long bytes) {
            if (!active() || done) return;
            if (name != null && !name.isEmpty()) run.name = name;
            if (bytes > 0) run.total = bytes;
            run.stage = "下载中";
        }
        public void onProgress(long bytes, long total, double rate) {
            while (active() && run.paused) {
                try { Thread.sleep(200); }
                catch (InterruptedException e) { Thread.currentThread().interrupt(); return; }
            }
            // 29.40：这里抛 LiveTask.Cancelled 时引擎线程没 catch → 取消 App 直接崩
            //（第 22 轮取消 cilizhai：AndroidRuntime LiveTask$Cancelled at ParallelCloud.onProgress）。
            // 只返回不更新；引擎自己的 LiveTask.cancelled() 检查会停。
            if (run.cancel) return;
            synchronized (this) {
                if (!active() || done) return;
                run.done = bytes;
                if (total > 0) run.total = total;
                run.rate = (long) rate;
                run.stage = "下载中";
            }
        }
        public synchronized void onDone(File file, long bytes) {
            if (!active() || done) return;
            done = true;
            output = file;
        }
        public synchronized void onError(String message) {
            if (!active() || done) return;
            done = true;
            error = message == null || message.isEmpty() ? "下载失败" : message;
        }
        synchronized void close() { closed = true; }
        synchronized boolean complete(Context ctx, boolean ok) {
            closed = true;
            if (run.cancel) return false;
            if (run.published || run.publishFailed || run.attemptError != null) return run.published;
            if (error != null || !ok || !done) {
                run.attemptError = error != null ? error : (ok ? "缺少完成回调" : "下载失败");
                return false;
            }
            run.stage = "正在保存";
            if (output != null && output.isFile()) TaskStore.addFile(ctx, line, output);
            else if (output != null && output.isDirectory() && run.managed) {
                if (!run.selection.names.isEmpty()) {
                    java.util.Set<String> names = new java.util.HashSet<>();
                    for (String entry : run.selection.names.split("\n")) {
                        int tab = entry.lastIndexOf('\t');
                        if (tab <= 0) { run.attemptError = "文件清单无效"; return false; }
                        names.add(entry.substring(0, tab));
                    }
                    TaskStore.addFilesByName(ctx, line, output, names);
                } else if (!run.selection.partial()) TaskStore.addFiles(ctx, line, output, 0L);
            }
            return run.published;
        }
    }
}
