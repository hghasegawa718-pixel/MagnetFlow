package com.coretools.magnet;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.util.Log;

/** 需要人管的事情（比如 token 失效）发个通知，带 1 小时去重。 */
public final class Alert {
    private static final String TAG = "Alert";
    private static final String CH = "alert";
    private static final int NID = 0x414c;

    private Alert() { }

    public static void once(Context ctx, String key, String title, String text) {
        once(ctx, key, title, text, null);
    }

    public static void once(Context ctx, String key, String title, String text, String activityClass) {
        try {
            android.content.SharedPreferences sp = ctx.getSharedPreferences("alert", Context.MODE_PRIVATE);
            long last = sp.getLong(key, 0);
            if (System.currentTimeMillis() - last < 60 * 60 * 1000L) return;
            sp.edit().putLong(key, System.currentTimeMillis()).apply();
            send(ctx, title, text, activityClass);
        } catch (Throwable t) { Log.w(TAG, "once " + t); }
    }

    public static void send(Context ctx, String title, String text) { send(ctx, title, text, null); }

    public static void send(Context ctx, String title, String text, String activityClass) {
        try {
            NotificationManager nm = (NotificationManager) ctx.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CH) == null) {
                NotificationChannel c = new NotificationChannel(CH, "需要处理", NotificationManager.IMPORTANCE_DEFAULT);
                nm.createNotificationChannel(c);
            }
            Intent it = new Intent();
            it.setClassName(ctx, activityClass != null && activityClass.length() > 0
                    ? activityClass : "com.coretools.magnet.ui.MainActivity");
            it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            int fl = Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0;
            PendingIntent pi = PendingIntent.getActivity(ctx, 0, it, fl);
            Notification.Builder b = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(ctx, CH) : new Notification.Builder(ctx);
            b.setContentTitle(title).setContentText(text)
                    .setSmallIcon(android.R.drawable.stat_notify_error)
                    .setAutoCancel(true).setContentIntent(pi);
            nm.notify(NID, b.build());
        } catch (Throwable t) { Log.w(TAG, "send " + t); }
    }
}
