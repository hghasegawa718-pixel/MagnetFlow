package com.coretools.magnet;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.os.Build;
import android.util.Log;

/** 长下载在通知栏显示进度（2 秒最多更新一次，避免刷系统限流）。 */
public final class ProgressNotifier {
    private static final String TAG = "ProgNotify";
    private static final String CH = "progress";
    private static final int NID = 0x5052;
    private static long last;

    private ProgressNotifier() { }

    public static void update(Context ctx, String name, long done, long total) {
        long now = System.currentTimeMillis();
        LiveTask.Run owner = LiveTask.cur();
        if (now - (owner == null ? last : owner.lastNotification) < 2000) return;
        if (owner == null) last = now; else owner.lastNotification = now;
        try {
            NotificationManager nm = (NotificationManager) ctx.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CH) == null) {
                NotificationChannel c = new NotificationChannel(CH, "下载进度", NotificationManager.IMPORTANCE_LOW);
                c.setShowBadge(false);
                nm.createNotificationChannel(c);
            }
            int pct = total > 0 ? (int) (done * 100 / total) : 0;
            Notification.Builder b = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(ctx, CH) : new Notification.Builder(ctx);
            // 实时取当前线路：换线后（bt→torbox 等）标题会跟着变，
            // 不再出现"通知栏写 bt、App 里显示 torbox"的不一致。
            String line = "";
            try { line = LiveTask.lineOrLast(); } catch (Throwable ignore) { }
            if (line == null) line = "";
            String head = line.length() > 0 ? line + " · " : "";
            b.setContentTitle(head + (name == null ? "" : name))
                    .setContentText(total > 0
                            ? pct + "%  " + shortHuman(done) + " / " + shortHuman(total)
                            : shortHuman(done))
                    .setSmallIcon(android.R.drawable.stat_sys_download)
                    .setOngoing(true)
                    .setOnlyAlertOnce(true);
            if (total > 0) b.setProgress(100, pct, false);
            nm.notify(owner == null ? null : owner.key, NID, b.build());
        } catch (Throwable t) { Log.w(TAG, "update " + t); }
    }

    public static void stop(Context ctx) {
        try {
            NotificationManager nm = (NotificationManager) ctx.getSystemService(Context.NOTIFICATION_SERVICE);
            LiveTask.Run owner = LiveTask.cur();
            if (nm != null) nm.cancel(owner == null ? null : owner.key, NID);
        } catch (Throwable ignore) { }
    }

    private static String shortHuman(long b) {
        if (b >= 1L << 30) return String.format("%.2fG", b / 1073741824.0);
        if (b >= 1L << 20) return String.format("%.1fM", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + "K";
        return b + "B";
    }
}
