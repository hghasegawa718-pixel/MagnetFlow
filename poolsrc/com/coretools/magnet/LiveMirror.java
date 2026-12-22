package com.coretools.magnet;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.net.Uri;
import android.os.Environment;
import android.os.ParcelFileDescriptor;
import android.provider.MediaStore;
import android.util.Log;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.nio.channels.FileChannel;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/**
 * 下载中把已落盘内容镜像到公共 Download/CoreTools（MediaStore），让半截视频也能在文件管理器里点开看。
 *
 * 稳定性设计（用户要求最稳）：
 *  - 下载本身仍写 App 私有目录，libtorrent/HTTP 写入路径一点不动（不受公共存储 FUSE/权限/慢 I/O 影响）；
 *  - 镜像线程是纯只读源文件 + 尽力写 MediaStore，任何异常只记日志，绝不影响下载和任务状态；
 *  - 条目名带 "[下载中] " 前缀，避免与完成后 PubMove 的正式文件同名冲突（MediaStore 自动改名 " (1)"）；
 *  - 3 秒一次、按 done/total 比例只写已下载前缀，文件读完/任务结束/换线时线程自动退出并删除镜像条目。
 */
public final class LiveMirror {
    private static final String TAG = "LiveMirror";
    private static final Map<String, Uri> URIS = new HashMap<String, Uri>();

    private LiveMirror() { }

    /** 在 TaskRunner 切到某条线开始下载前调用；同一 (run, line) 只起一个镜像线程。 */
    public static void start(final Context ctx, final LiveTask.Run r, final String line) {
        if (ctx == null || r == null || line == null) return;
        final String key = r.key + "|" + line;
        Thread t = new Thread(new Runnable() {
            public void run() {
                try { loop(ctx.getApplicationContext(), r, line, key); }
                catch (Throwable ignore) { }
                finally { drop(ctx, key); }
            }
        }, "live-mirror-" + line);
        t.setDaemon(true);
        t.start();
    }

    private static void loop(Context ctx, LiveTask.Run r, String line, String key) {
        long last = 0L;
        while (!r.cancel && !r.finished && !r.published && line.equals(r.line)) {
            long now = System.currentTimeMillis();
            if (now - last >= 3000L) {
                last = now;
                try { syncOnce(ctx, r, line, key); } catch (Throwable ignore) { }
            }
            try { Thread.sleep(1000L); }
            catch (InterruptedException ie) { return; }
        }
    }

    private static void syncOnce(Context ctx, LiveTask.Run r, String line, String key) {
        List<File> files;
        try { files = TaskStorage.outputs(TaskRunner.directory(ctx, r, line)); }
        catch (Throwable t) { return; }
        long total = Math.max(1L, r.total);
        long done = Math.max(0L, Math.min(r.done, total));
        for (File f : files) {
            try {
                long len = f.length();
                if (len <= 0 || done <= 0) continue;
                long cap = len * done / total;
                if (cap <= 0) continue;
                Uri uri = uri(ctx, key + "|" + f.getAbsolutePath(), f);
                if (uri == null) continue;
                mirror(ctx, f, uri, cap);
            } catch (Throwable ignore) { }
        }
    }

    private static Uri uri(Context ctx, String k, File f) {
        Uri u = URIS.get(k);
        if (u != null) return u;
        try {
            ContentValues v = new ContentValues();
            v.put(MediaStore.Downloads.DISPLAY_NAME, "[下载中] " + f.getName());
            v.put(MediaStore.Downloads.MIME_TYPE, mime(f.getName()));
            v.put(MediaStore.Downloads.RELATIVE_PATH,
                    Environment.DIRECTORY_DOWNLOADS + "/" + PubMove.SUB);
            v.put(MediaStore.Downloads.IS_PENDING, 0);
            // 视频走 MediaStore.Video 集合（否则插 Downloads 集合 media_type=NONE，相册/视频 App 里看不到、
            // 用户会以为“打不开”）；非视频仍走 Downloads。
            android.net.Uri coll = isVideo(f.getName())
                    ? MediaStore.Video.Media.EXTERNAL_CONTENT_URI
                    : MediaStore.Downloads.EXTERNAL_CONTENT_URI;
            Uri ins = ctx.getContentResolver().insert(coll, v);
            if (ins == null && isVideo(f.getName())) {
                ins = ctx.getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
            }
            if (ins != null) {
                synchronized (URIS) { URIS.put(k, ins); }
                Log.i(TAG, "mirror created " + ins);
            }
            return ins;
        } catch (Throwable t) {
            Log.w(TAG, "mirror create fail " + t.getClass().getSimpleName());
            return null;
        }
    }

    private static void mirror(Context ctx, File src, Uri uri, long cap) {
        ParcelFileDescriptor pfd = null;
        FileInputStream in = null;
        try {
            ContentResolver r = ctx.getContentResolver();
            pfd = r.openFileDescriptor(uri, "rw");
            if (pfd == null) return;
            in = new FileInputStream(src);
            FileChannel ic = in.getChannel();
            FileChannel oc = new FileOutputStream(pfd.getFileDescriptor()).getChannel();
            long pos = 0L;
            while (pos < cap) {
                oc.position(pos);
                long n = ic.transferTo(pos, cap - pos, oc);
                if (n <= 0L) break;
                pos += n;
            }
        } catch (Throwable t) {
            Log.w(TAG, "mirror write fail " + t.getClass().getSimpleName());
        } finally {
            try { if (in != null) in.close(); } catch (Throwable ignore) { }
            try { if (pfd != null) pfd.close(); } catch (Throwable ignore) { }
        }
    }

    /** 下载结束/取消/换线：删掉该 (run, line) 的镜像条目（正式文件由 PubMove 另行发布）。 */
    private static void drop(Context ctx, String key) {
        try {
            ContentResolver r = ctx.getContentResolver();
            synchronized (URIS) {
                Iterator<Map.Entry<String, Uri>> it = URIS.entrySet().iterator();
                while (it.hasNext()) {
                    Map.Entry<String, Uri> e = it.next();
                    if (!e.getKey().startsWith(key + "|")) continue;
                    try { r.delete(e.getValue(), null, null); }
                    catch (Throwable ignore) { }
                    it.remove();
                }
            }
        } catch (Throwable ignore) { }
    }

    private static boolean isVideo(String name) {
        String n = name.toLowerCase(java.util.Locale.ROOT);
        return n.endsWith(".mp4") || n.endsWith(".mkv") || n.endsWith(".wmv")
                || n.endsWith(".avi") || n.endsWith(".flv") || n.endsWith(".mov")
                || n.endsWith(".ts") || n.endsWith(".m4v") || n.endsWith(".3gp")
                || n.endsWith(".webm");
    }

    private static String mime(String name) {
        String n = name.toLowerCase(java.util.Locale.ROOT);
        if (n.endsWith(".mp4")) return "video/mp4";
        if (n.endsWith(".mkv")) return "video/x-matroska";
        if (n.endsWith(".wmv")) return "video/x-ms-wmv";
        if (n.endsWith(".avi")) return "video/x-msvideo";
        if (n.endsWith(".mp3")) return "audio/mpeg";
        if (n.endsWith(".jpg") || n.endsWith(".jpeg")) return "image/jpeg";
        if (n.endsWith(".png")) return "image/png";
        if (n.endsWith(".pdf")) return "application/pdf";
        if (n.endsWith(".apk")) return "application/vnd.android.package-archive";
        return "application/octet-stream";
    }
}
