package com.coretools.magnet;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.util.Log;
import org.json.JSONObject;

/** A completed history commit is the only source of completion notifications. */
public final class DownloadWatcher {
    private static final String CH = "download_done";
    private DownloadWatcher() { }

    static void published(Context app, JSONObject row) {
        try {
            if (!Settings.notifyDone(app)) return;
            NotificationManager nm = (NotificationManager) app.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CH) == null) {
                nm.createNotificationChannel(new NotificationChannel(CH, "下载完成", NotificationManager.IMPORTANCE_DEFAULT));
            }
            String uri = row.optString("uri", "");
            Intent it = app.getPackageManager().getLaunchIntentForPackage(app.getPackageName());
            if (uri.startsWith("content://media/")) {
                android.net.Uri item = android.net.Uri.parse(uri);
                Intent view = new Intent(Intent.ACTION_VIEW).setDataAndType(item, app.getContentResolver().getType(item));
                view.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
                if (view.resolveActivity(app.getPackageManager()) != null) it = view;
            }
            String id = row.optString("recordId", uri);
            Notification.Builder b = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(app, CH) : new Notification.Builder(app);
            if (it != null) b.setContentIntent(PendingIntent.getActivity(app, id.hashCode(), it,
                    Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0));
            nm.notify(id, 0x444c, b.setContentTitle("下载完成").setContentText(row.optString("name", ""))
                    .setSmallIcon(android.R.drawable.stat_sys_download_done).setAutoCancel(true).build());
        } catch (RuntimeException e) { Log.w("DlWatch", "通知失败：" + e.getClass().getSimpleName()); }
    }
}
