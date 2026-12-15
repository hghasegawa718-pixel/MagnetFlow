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
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;

/**
 * 把下完的文件放进用户能找到的公共目录 Download/CoreTools。
 *
 * <p>Android 10+ 走 MediaStore（不需要存储权限，文件管理器可见）；
 * 更低版本直接写 /sdcard/Download/CoreTools。失败保留原文件不动。</p>
 */
public final class PubMove {
    private static final String TAG = "PubMove";
    public static final String SUB = "CoreTools";

    private PubMove() { }

    public static final class Moved {
        public final String name; public final long size; public final String uri;
        Moved(String n, long s, String u) { name = n; size = s; uri = u; }
    }

    public static java.util.List<Moved> moveAll(Context ctx, File dir) {
        java.util.List<Moved> out = new java.util.ArrayList<Moved>();
        if (ctx == null) { moveAllFile(dir); return out; }
        if (dir == null || !dir.exists()) return out;
        File[] fs = dir.listFiles();
        if (fs == null) return out;
        for (File f : fs) {
            if (f.isDirectory()) { out.addAll(moveAll(ctx, f)); continue; }
            try {
                long size = f.length();   // 必须在删除源文件前取
                String uri = Build.VERSION.SDK_INT >= 29 ? viaMediaStore(ctx, f) : viaFileUri(f);
                if (uri != null) {
                    if (f.delete()) Log.i(TAG, "moved " + f.getName());
                    out.add(new Moved(f.getName(), size, uri));
                }
            } catch (Throwable t) {
                Log.w(TAG, "move fail " + f.getName() + " " + t);
            }
        }
        return out;
    }

    /** 搬单个文件到公开目录，返回 uri；失败返回 null（文件保留）。 */
    public static String moveOne(Context ctx, File f) { return moveOne(ctx, f, null); }

    /** displayName 非空时用它作为落盘文件名（例如种子里的真名）。 */
    public static String moveOne(Context ctx, File f, String displayName) {
        if (ctx == null || f == null || !f.exists()) return null;
        try {
            String dn = displayName == null || displayName.trim().length() == 0 ? f.getName() : displayName.trim();
            String u = Build.VERSION.SDK_INT >= 29 ? viaMediaStoreNamed(ctx, f, dn) : viaFileNamed(f, dn);
            if (u != null) { f.delete(); }
            return u;
        } catch (Throwable t) { Log.w(TAG, "moveOne " + t); return null; }
    }

    private static String viaMediaStoreNamed(Context ctx, File src, String displayName) throws Exception {
        ContentResolver r = ctx.getContentResolver();
        ContentValues v = new ContentValues();
        v.put(MediaStore.Downloads.DISPLAY_NAME, displayName);
        v.put(MediaStore.Downloads.MIME_TYPE, mime(displayName));
        v.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/" + SUB);
        v.put(MediaStore.Downloads.IS_PENDING, 1);
        Uri uri = r.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
        if (uri == null) return null;
        OutputStream out = r.openOutputStream(uri);
        if (out == null) return null;
        copy(new FileInputStream(src), out);
        v.clear();
        v.put(MediaStore.Downloads.IS_PENDING, 0);
        r.update(uri, v, null, null);
        return uri.toString();
    }

    private static String viaFileNamed(File src, String displayName) throws Exception {
        File pub = new File(Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_DOWNLOADS), SUB);
        if (!pub.exists() && !pub.mkdirs()) return null;
        File dst = new File(pub, displayName);
        if (dst.exists()) dst.delete();
        if (src.renameTo(dst)) return "file://" + dst.getAbsolutePath();
        java.io.FileOutputStream fo = new java.io.FileOutputStream(dst);
        copy(new FileInputStream(src), fo);
        return dst.length() == src.length() ? "file://" + dst.getAbsolutePath() : null;
    }

    private static long sizeOf(File f, String uri) { return f.length(); }

    private static void moveAllFile(File dir) {
        if (dir == null || !dir.exists()) return;
        File[] fs = dir.listFiles();
        if (fs == null) return;
        for (File f : fs) {
            if (f.isDirectory()) { moveAllFile(f); continue; }
            try { if (viaFile(f)) f.delete(); } catch (Throwable t) { Log.w(TAG, "file move " + t); }
        }
    }

    private static String viaMediaStore(Context ctx, File src) throws Exception {
        ContentResolver r = ctx.getContentResolver();
        ContentValues v = new ContentValues();
        v.put(MediaStore.Downloads.DISPLAY_NAME, src.getName());
        v.put(MediaStore.Downloads.MIME_TYPE, mime(src.getName()));
        v.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/" + SUB);
        v.put(MediaStore.Downloads.IS_PENDING, 1);
        Uri uri = r.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
        if (uri == null) return null;
        OutputStream out = r.openOutputStream(uri);
        if (out == null) return null;
        copy(new FileInputStream(src), out);
        v.clear();
        v.put(MediaStore.Downloads.IS_PENDING, 0);
        r.update(uri, v, null, null);
        return uri.toString();
    }

    private static String viaFileUri(File src) throws Exception {
        return viaFile(src) ? "file://" + new File("/sdcard/Download/" + SUB, src.getName()).getAbsolutePath() : null;
    }

    private static boolean viaFile(File src) throws Exception {
        File pub = new File(Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_DOWNLOADS), SUB);
        if (!pub.exists() && !pub.mkdirs()) return false;
        File dst = new File(pub, src.getName());
        if (dst.exists()) dst.delete();
        if (src.renameTo(dst)) return true;
        copy(new FileInputStream(src), new FileOutputStream(dst));
        return dst.length() == src.length();
    }

    private static void copy(InputStream in, OutputStream out) throws Exception {
        byte[] buf = new byte[65536];
        int n;
        while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
        out.flush();
        out.close();
        in.close();
    }

    private static String mime(String name) {
        String n = name.toLowerCase();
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
