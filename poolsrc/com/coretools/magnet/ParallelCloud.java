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
            LineEngine engine = (LineEngine) router.getClass().getMethod("engineOf", String.class).invoke(router, line);
            if (engine == null) { r.attemptError = "无对应引擎"; return false; }
            File target = TaskRunner.directory(ctx, r, line);
            // 29.37：pikpak 引擎（smali→SocketDownloader）把 target 当文件写。
            // 之前拿到的是目录 downloads/<id>/pikpak → onStart 名字变成目录名 "pikpak"
            // （界面标题显示 pikpak、没进度），写文件 open(EISDIR) 失败（第 21 轮换线后一直下不了）。
            // 这里改成目录 + 磁力 dn 文件名。
            if ("pikpak".equals(line)) {
                String nm0 = "";
                try {
                    int di = magnet.indexOf("dn=");
                    if (di >= 0) {
                        nm0 = magnet.substring(di + 3);
                        int amp = nm0.indexOf('&');
                        if (amp >= 0) nm0 = nm0.substring(0, amp);
                        nm0 = java.net.URLDecoder.decode(nm0.replace("+", "%2B"), "UTF-8");
                    }
                } catch (Throwable ignore) { }
                nm0 = nm0.replace('/', '_').replace('\\', '_').trim();
                if (nm0.length() == 0) nm0 = r.key + ".bin";
                target = new File(target, nm0);
            }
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
