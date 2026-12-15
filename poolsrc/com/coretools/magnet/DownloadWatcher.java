package com.coretools.magnet;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.FileObserver;
import android.util.Log;

import java.io.File;
import java.util.HashMap;
import java.util.Map;

/**
 * 下载完成监视：盯着 App 的下载目录（getExternalFilesDir("downloads")），
 * 文件写完（连续两次大小不再变化）就发一条通知。
 * 只在自己进程里跑，不读别人目录，不需要存储权限。
 */
public final class DownloadWatcher {
    private static final String TAG = "DlWatch";
    private static final String CH = "download_done";
    private static final int NID = 0x444c;
    private static FileObserver sObs;
    private static File sDir;

    private DownloadWatcher() { }

    public static void start(final Context ctx) {
        if (sObs != null) return;
        final Context app = ctx.getApplicationContext();
        sDir = app.getExternalFilesDir("downloads");
        if (sDir == null) sDir = new File(app.getFilesDir(), "downloads");
        if (!sDir.exists()) {
            try { sDir.mkdirs(); } catch (Throwable ignore) { }
        }
        try {
            sObs = new FileObserver(sDir.getAbsolutePath(), FileObserver.CLOSE_WRITE | FileObserver.MOVED_TO) {
                @Override public void onEvent(int event, String path) {
                    if (path == null) return;
                    if (path.endsWith(".part") || path.endsWith(".tmp") || path.endsWith(".download")) return;
                    final File f = new File(sDir, path);
                    new Thread(new Runnable() {
                        public void run() { settle(app, f); }
                    }, "dl-settle").start();
                }
            };
            sObs.startWatching();
            Log.i(TAG, "watching " + sDir);
        } catch (Throwable t) { Log.w(TAG, "start " + t); }
    }

    /** 等文件大小稳定（最多 15s）再通知，避免半截文件。 */
    private static void settle(Context app, File f) {
        long last = -1;
        for (int i = 0; i < 15; i++) {
            long len = f.length();
            if (len > 0 && len == last) { notifyDone(app, f, len); return; }
            last = len;
            try { Thread.sleep(1000); } catch (InterruptedException e) { return; }
        }
        if (f.length() > 0) notifyDone(app, f, f.length());
    }

    private static void notifyDone(Context app, File f, long len) {
        if (!Settings.notifyDone(app)) return;
        try {
            NotificationManager nm = (NotificationManager) app.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CH) == null) {
                NotificationChannel c = new NotificationChannel(CH, "下载完成", NotificationManager.IMPORTANCE_DEFAULT);
                c.setShowBadge(true);
                nm.createNotificationChannel(c);
            }
            Intent it = null;
            // 点通知直接打开刚下完的文件；拿不到地址就退回主界面
            try {
                java.util.List<org.json.JSONObject> ts = TaskStore.list(app);
                for (org.json.JSONObject o : ts) {
                    String uri = o.optString("uri", "");
                    if (o.optString("name", "").equals(f.getName()) && uri.length() > 0) {
                        it = new Intent(Intent.ACTION_VIEW);
                        it.setDataAndType(android.net.Uri.parse(uri), mime(f.getName()));
                        it.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
                        break;
                    }
                }
            } catch (Throwable ignore) { }
            if (it == null) {
                it = new Intent();
                it.setClassName(app, "com.coretools.magnet.ui.MainActivity");
                it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            }
            int fl = Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0;
            PendingIntent pi = PendingIntent.getActivity(app, 0, it, fl);
            Notification.Builder b = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(app, CH) : new Notification.Builder(app);
            b.setContentTitle("下载完成 · " + human(len))
                    .setContentText(f.getName())
                    .setSmallIcon(android.R.drawable.stat_sys_download_done)
                    .setAutoCancel(true)
                    .setContentIntent(pi);
            nm.notify(NID, b.build());
            Log.i(TAG, "notified " + f.getName() + " " + len);
        } catch (Throwable t) { Log.w(TAG, "notify " + t); }
    }

    private static String mime(String n) {
        String s = n == null ? "" : n.toLowerCase();
        if (s.endsWith(".mp4")) return "video/mp4";
        if (s.endsWith(".mkv")) return "video/x-matroska";
        if (s.endsWith(".mp3")) return "audio/mpeg";
        if (s.endsWith(".jpg") || s.endsWith(".jpeg")) return "image/jpeg";
        if (s.endsWith(".png")) return "image/png";
        if (s.endsWith(".pdf")) return "application/pdf";
        return "*/*";
    }

    private static String human(long b) {
        if (b >= 1L << 30) return String.format("%.2f GB", b / 1073741824.0);
        if (b >= 1L << 20) return String.format("%.1f MB", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + " KB";
        return b + " B";
    }
}
