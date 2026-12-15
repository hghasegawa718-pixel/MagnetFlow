package com.coretools.magnet;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.PowerManager;
import android.os.IBinder;
import android.util.Log;

/**
 * 号池维护前台服务：让补号/体检线程在切后台、锁屏时也能继续跑。
 * 通知栏只显示一行状态，不弹页面、不发声。
 */
public final class PoolService extends Service {

    private static volatile boolean sPickPoll = false;

    /** 上次引擎挂死落盘的「下一条线路」，启动时接着跑（$1 永不结束时 pending 消费不到）。 */
    private static void resumeNextLine(android.content.Context ctx) {
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "nextline.txt");
            if (!f.exists()) return;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String line = br.readLine();
            String magnet = br.readLine();
            br.close();
            f.delete();
            if (line == null || magnet == null || line.length() == 0) return;
            android.util.Log.i("PoolService", "resume next line " + line);
            android.content.Intent it = new android.content.Intent();
            it.setClassName(ctx, "com.coretools.magnet.ui.DownloadService");
            it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
            it.putExtra("magnet", magnet);
            it.putExtra("line", line);
            it.putExtra("lines", RouteSelector2.fullCsvOf(magnet));
            if (android.os.Build.VERSION.SDK_INT >= 26) ctx.startForegroundService(it);
            else ctx.startService(it);
            // 续跑也要看门狗，否则失败后没人推
            RetryWatch.start(ctx, magnet, null);
        } catch (Throwable t) { android.util.Log.w("PoolService", "resumeNextLine " + t); }
    }

    private static final String TAG = "PoolService";
    private static final String CH = "pool_maint";
    private static final int NID = 0x504b;
    public static final String ACTION_START = "com.coretools.magnet.action.POOL_START";

    private static String readAll(java.io.File f) {
        try {
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            java.io.FileInputStream in = new java.io.FileInputStream(f);
            byte[] b = new byte[8192];
            int n;
            while ((n = in.read(b)) > 0) bo.write(b, 0, n);
            in.close();
            return bo.toString("UTF-8");
        } catch (Throwable t) { return ""; }
    }
    public static final String ACTION_STOP = "com.coretools.magnet.action.POOL_STOP";
    public static final String ACTION_TICK = "com.coretools.magnet.action.POOL_TICK";

    private static volatile boolean sLoop;
    private static volatile long sLastTick;
    private static volatile boolean sForegrounded;

    @Override public void onCreate() {
        super.onCreate();

        try {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CH) == null) {
                NotificationChannel c = new NotificationChannel(CH, "号池维护",
                        NotificationManager.IMPORTANCE_MIN);
                c.setShowBadge(false);
                c.setSound(null, null);
                nm.createNotificationChannel(c);
            }
        } catch (Throwable t) { Log.w(TAG, "channel " + t); }
    }

    @Override public int onStartCommand(Intent intent, int flags, int startId) {
        String action = intent == null ? ACTION_START : intent.getAction();
        if (ACTION_STOP.equals(action)) {
            sForegrounded = false;
            stopForeground(true);
            stopSelf();
            return START_NOT_STICKY;
        }
        String act0 = intent == null ? "" : String.valueOf(intent.getAction());
        if (act0 != null && act0.contains("HEADLESS_TEST")) {
            try { PoolMaint.debugHeadless(this); } catch (Throwable ignore) { }
        }
        // 只在第一次进前台时建通知，后续 onStartCommand 不再重建（避免通知栏反复刷新）
        if (!sForegrounded) {
            try {
                startForeground(NID, build());
                sForegrounded = true;
            } catch (Throwable t) { Log.w(TAG, "fg " + t); }
        }
        try { PoolAlarm.schedule(this); } catch (Throwable ignore) { }
        // 进程被杀后的任务恢复：live.json 里有未完成任务就重启下载（引擎断点续传）
        try {
            java.io.File lf = new java.io.File(getFilesDir(), "live.json");
            if (lf.exists() && !LiveTask.running) {
                org.json.JSONObject o = new org.json.JSONObject(readAll(lf));
                String m2 = o.optString("magnet", "");
                String line2 = o.optString("line", "");
                long t2 = o.optLong("t", 0);
                if (m2.startsWith("magnet:") && System.currentTimeMillis() - t2 < 24 * 3600_000L) {
                    android.util.Log.i(TAG, "恢复未完成任务 line=" + line2 + " " + m2.substring(0, 48));
                    android.content.Intent it = new android.content.Intent();
                    it.setClassName(getPackageName(), "com.coretools.magnet.ui.DownloadService");
                    it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
                    it.putExtra("magnet", m2);
                    it.putExtra("line", line2);
                    it.putExtra("lines", com.coretools.magnet.RouteSelector2.fullCsvOf(m2));
                    if (android.os.Build.VERSION.SDK_INT >= 26) startForegroundService(it);
                    else startService(it);
                }
            }
        } catch (Throwable ignore) { }
        try { DownloadWatcher.start(this); } catch (Throwable ignore) { }
        try { AutoTest.maybeStart(getApplicationContext()); } catch (Throwable ignore) { }
        try { RouteLab.maybeStart(getApplicationContext()); } catch (Throwable ignore) { }
        try { PickTest.maybeStart(getApplicationContext()); } catch (Throwable ignore) { }
        // 独立轮询：cycle() 在多个任务并发时会被阻塞，picktest 就永远读不到。
        if (!sPickPoll) {
            sPickPoll = true;
            final android.content.Context app = getApplicationContext();
            new Thread(new Runnable() {
                public void run() {
                    while (true) {
                        try { PickTest.maybeStart(app); } catch (Throwable ignore) { }
                        try { Thread.sleep(8000L); } catch (InterruptedException e) { return; }
                    }
                }
            }, "picktest-poll").start();
        }
        RetryPlan.appCtx = getApplicationContext();
        com.coretools.magnet.LiveTask.appCtx = getApplicationContext();
        try { resumeNextLine(getApplicationContext()); } catch (Throwable ignore) { }
        if (!sLoop) {
            sLoop = true;
            new Thread(new Runnable() {
                public void run() {
                    Log.i(TAG, "maint loop up");
                    while (sLoop) {
                        cycle();
                        try { Thread.sleep(Settings.intervalMs(getApplicationContext())); } catch (InterruptedException e) { return; }
                    }
                }
            }, "pool-svc").start();
        }
        if (ACTION_TICK.equals(action)) {
            // 闹钟叫醒：单独跑一轮；30 秒内重复的 tick 直接忽略，避免堆线程
            long now = System.currentTimeMillis();
            if (now - sLastTick > 30000L) {
                sLastTick = now;
                new Thread(new Runnable() { public void run() { cycle(); } }, "pool-tick").start();
            } else {
                Log.i(TAG, "tick skipped (too soon)");
            }
        }
        return START_STICKY;
    }

    /** 一轮体检+补号，带短时 WakeLock，锁屏/Doze 也能跑完。 */
    private void cycle() {
        if (PoolMaint.isRunning()) { Log.i(TAG, "in flight, skip"); return; }
        PowerManager.WakeLock wl = null;
        try {
            PowerManager pm = (PowerManager) getSystemService(Context.POWER_SERVICE);
            if (pm != null) {
                wl = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "coretools:pool");
                wl.acquire(15 * 60 * 1000L);
            }
        } catch (Throwable ignore) { }
        try {
            long t0 = System.currentTimeMillis();
            PoolMaint.runAll(getApplicationContext(), true);
            getSharedPreferences("poolmaint", MODE_PRIVATE).edit()
                    .putLong("last_cycle_ms", System.currentTimeMillis()).apply();
            Log.i(TAG, "cycle done in " + ((System.currentTimeMillis() - t0) / 1000) + "s");
        } catch (Throwable t) {
            Log.w(TAG, "cycle err " + t);
        } finally {
            try { if (wl != null) wl.release(); } catch (Throwable ignore) { }
            try { PoolAlarm.schedule(this); } catch (Throwable ignore) { }
        // 进程被杀后的任务恢复：live.json 里有未完成任务就重启下载（引擎断点续传）
        try {
            java.io.File lf = new java.io.File(getFilesDir(), "live.json");
            if (lf.exists() && !LiveTask.running) {
                org.json.JSONObject o = new org.json.JSONObject(readAll(lf));
                String m2 = o.optString("magnet", "");
                String line2 = o.optString("line", "");
                long t2 = o.optLong("t", 0);
                if (m2.startsWith("magnet:") && System.currentTimeMillis() - t2 < 24 * 3600_000L) {
                    android.util.Log.i(TAG, "恢复未完成任务 line=" + line2 + " " + m2.substring(0, 48));
                    android.content.Intent it = new android.content.Intent();
                    it.setClassName(getPackageName(), "com.coretools.magnet.ui.DownloadService");
                    it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
                    it.putExtra("magnet", m2);
                    it.putExtra("line", line2);
                    it.putExtra("lines", com.coretools.magnet.RouteSelector2.fullCsvOf(m2));
                    if (android.os.Build.VERSION.SDK_INT >= 26) startForegroundService(it);
                    else startService(it);
                }
            }
        } catch (Throwable ignore) { }
        try { DownloadWatcher.start(this); } catch (Throwable ignore) { }
        }
    }

    @Override public void onTaskRemoved(Intent root) {
        // 用户从最近任务划掉：闹钟保活，10 分钟内自恢复
        try { PoolAlarm.schedule(this); } catch (Throwable ignore) { }
        // 进程被杀后的任务恢复：live.json 里有未完成任务就重启下载（引擎断点续传）
        try {
            java.io.File lf = new java.io.File(getFilesDir(), "live.json");
            if (lf.exists() && !LiveTask.running) {
                org.json.JSONObject o = new org.json.JSONObject(readAll(lf));
                String m2 = o.optString("magnet", "");
                String line2 = o.optString("line", "");
                long t2 = o.optLong("t", 0);
                if (m2.startsWith("magnet:") && System.currentTimeMillis() - t2 < 24 * 3600_000L) {
                    android.util.Log.i(TAG, "恢复未完成任务 line=" + line2 + " " + m2.substring(0, 48));
                    android.content.Intent it = new android.content.Intent();
                    it.setClassName(getPackageName(), "com.coretools.magnet.ui.DownloadService");
                    it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
                    it.putExtra("magnet", m2);
                    it.putExtra("line", line2);
                    it.putExtra("lines", com.coretools.magnet.RouteSelector2.fullCsvOf(m2));
                    if (android.os.Build.VERSION.SDK_INT >= 26) startForegroundService(it);
                    else startService(it);
                }
            }
        } catch (Throwable ignore) { }
        try { DownloadWatcher.start(this); } catch (Throwable ignore) { }
        super.onTaskRemoved(root);
    }

    private Notification build() {
        PendingIntent pi = null;
        try {
            Intent it = new Intent(this, Class.forName("com.coretools.magnet.ui.MainActivity"));
            it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            int fl = Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0;
            pi = PendingIntent.getActivity(this, 0, it, fl);
        } catch (Throwable ignore) { }
        Notification.Builder b = Build.VERSION.SDK_INT >= 26
                ? new Notification.Builder(this, CH) : new Notification.Builder(this);
        b.setContentTitle("CoreTools 号池维护")
                .setContentText("后台巡检中 · 每 10 分钟自动体检补号")
                .setSmallIcon(android.R.drawable.stat_notify_sync)
                .setOngoing(true)
                .setPriority(Notification.PRIORITY_MIN);
        if (pi != null) b.setContentIntent(pi);
        return b.build();
    }

    @Override public void onDestroy() {
        Log.i(TAG, "service destroy, loop=" + sLoop);
        sLoop = false;
        sForegrounded = false;
        super.onDestroy();
    }

    @Override public IBinder onBind(Intent i) { return null; }
}
