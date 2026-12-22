package com.coretools.magnet;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.MediaStore;
import android.util.Log;
import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;

/** 产物发布到 Download/CoreTools；只在目标确认写完后清理源文件。 */
public final class PubMove {
    private static final String TAG = "PubMove";
    public static final String SUB = "CoreTools";
    private PubMove() { }

    public static final class Moved {
        public final String name;
        public final long size;
        public final String uri;
        Moved(String n, long s, String u) { name = n; size = s; uri = u; }
    }

    public static List<Moved> moveAll(Context ctx, File dir) {
        List<Moved> out = new ArrayList<>();
        try {
            for (File f : TaskStorage.outputs(dir)) {
                Moved published = publish(ctx, f, f.getName());
                if (published != null) out.add(published);
            }
        } catch (Exception e) { Log.w(TAG, "moveAll " + e.getClass().getSimpleName()); }
        return out;
    }

    public static String moveOne(Context ctx, File f) { return moveOne(ctx, f, null); }
    public static String moveOne(Context ctx, File f, String displayName) {
        if (ctx == null) return null;
        Moved moved = publish(ctx, f, displayName);
        return moved == null ? null : moved.uri;
    }

    private static final Object[] LOCKS = new Object[32];
    static { for (int i = 0; i < LOCKS.length; i++) LOCKS[i] = new Object(); }
    static Object lockFor(File f) { return LOCKS[f.getAbsolutePath().hashCode() & (LOCKS.length - 1)]; }

    // 大文件复制不占用历史写锁。兼容 moveOne/moveAll 的调用者需要搬移语义。
    private static Moved publish(Context ctx, File f, String displayName) {
        if (f == null) return null;
        synchronized (lockFor(f)) {
            if (!TaskStorage.isOutput(f)) return null;
            long size = f.length(), modified = f.lastModified();
            Moved result = copyOnly(ctx, f, displayName, size);
            if (result != null) cleanSource(f, size, modified);
            return result;
        }
    }

    static void cleanSource(File f, long size, long modified) {
        try {
            if (f.isFile() && f.length() == size && f.lastModified() == modified && !f.delete()) Log.w(TAG, "source retained");
        } catch (SecurityException e) { Log.w(TAG, "source retained"); }
    }

    static Moved copyOnly(Context ctx, File f, String displayName, long size) {
        String name = TaskStorage.displayName(f, displayName);
        try {
            if (ctx != null && Build.VERSION.SDK_INT >= 29) return viaMediaStore(ctx.getContentResolver(), f, name, size);
            File dir = new File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), SUB);
            File dst = TaskStorage.publishLocal(f, dir, name, size);
            return new Moved(dst.getName(), size, "file://" + dst.getAbsolutePath());
        } catch (Exception e) {
            Log.w(TAG, "publish failed: " + e.getClass().getSimpleName());
            return null;
        }
    }

    private static Moved viaMediaStore(ContentResolver r, File src, String name, long size) throws IOException {
        ContentValues values = new ContentValues();
        values.put(MediaStore.Downloads.DISPLAY_NAME, name);
        values.put(MediaStore.Downloads.MIME_TYPE, mime(name));
        values.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/" + SUB);
        values.put(MediaStore.Downloads.IS_PENDING, 1);
        Uri uri = r.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values);
        if (uri == null) throw new IOException("no media item");
        boolean published = false;
        try {
            try (OutputStream out = r.openOutputStream(uri)) { TaskStorage.copy(src, out, size); }
            values.clear();
            values.put(MediaStore.Downloads.IS_PENDING, 0);
            if (r.update(uri, values, null, null) != 1) throw new IOException("media publish");
            published = true;
            // MediaStore 遇重名会自动编号；保存目标真实名称而不是猜测重命名规则。
            try (android.database.Cursor c = r.query(uri, new String[]{MediaStore.Downloads.DISPLAY_NAME}, null, null, null)) {
                if (c != null && c.moveToFirst() && !c.isNull(0)) name = c.getString(0);
            } catch (RuntimeException e) { Log.w(TAG, "media name unavailable"); }
            return new Moved(name, size, uri.toString());
        } finally {
            if (!published) {
                try { r.delete(uri, null, null); }
                catch (RuntimeException ignore) { Log.w(TAG, "pending item retained"); }
            }
        }
    }

    private static String mime(String name) {
        String n = name.toLowerCase(java.util.Locale.ROOT);
        if (n.endsWith(".mp4")) return "video/mp4";
        if (n.endsWith(".mkv")) return "video/x-matroska";
        if (n.endsWith(".mp3")) return "audio/mpeg";
        if (n.endsWith(".jpg") || n.endsWith(".jpeg")) return "image/jpeg";
        if (n.endsWith(".png")) return "image/png";
        if (n.endsWith(".pdf")) return "application/pdf";
        if (n.endsWith(".apk")) return "application/vnd.android.package-archive";
        return "application/octet-stream";
    }
}
