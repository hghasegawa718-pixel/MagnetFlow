package com.coretools.magnet;

import android.app.*;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.IBinder;
import android.util.Log;
import java.io.*;
import java.util.concurrent.*;
import org.json.JSONObject;

/** Service owns scheduling; task recovery and maintenance each have their own owner. */
public final class PoolService extends Service {
    private static final String TAG = "PoolService", CH = "pool_maint";
    private static final int NID = 0x504b;
    public static final String ACTION_START = "com.coretools.magnet.action.POOL_START";
    public static final String ACTION_STOP = "com.coretools.magnet.action.POOL_STOP";
    public static final String ACTION_TICK = "com.coretools.magnet.action.POOL_TICK";
    private final ScheduledExecutorService worker = Executors.newSingleThreadScheduledExecutor();
    private ScheduledFuture<?> next;
    private boolean started;
    private volatile long lastTick;

    @Override public void onCreate() {
        super.onCreate();
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null && nm.getNotificationChannel(CH) == null) {
                NotificationChannel c = new NotificationChannel(CH, "号池维护", NotificationManager.IMPORTANCE_MIN);
                c.setShowBadge(false);
                c.setSound(null, null);
                nm.createNotificationChannel(c);
            }
        }
    }

    @Override public int onStartCommand(Intent intent, int flags, int startId) {
        String action = intent == null ? ACTION_START : intent.getAction();
        if (ACTION_STOP.equals(action)) {
            stopForeground(true);
            stopSelf();
            return START_NOT_STICKY;
        }
        final Context app = getApplicationContext();
        if (!started) {
            startForeground(NID, build());
            started = true;
            RetryPlan.appCtx = LiveTask.appCtx = app;
            worker.execute(new Runnable() {
                public void run() {
                    try { if (!TaskRunner.restore(app)) resumeLegacy(app); }
                    catch (Exception e) { Log.w(TAG, "旧任务恢复失败：" + e.getClass().getSimpleName()); }
                }
            });
            if ((getApplicationInfo().flags & android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
                worker.scheduleWithFixedDelay(new Runnable() { public void run() {
                    try { PickTest.maybeStart(app); } catch (Exception e) { Log.w(TAG, "picktest", e); }
                }}, 0, 8, TimeUnit.SECONDS);
                AutoTest.maybeStart(app);
                RouteLab.maybeStart(app);
            }
            schedule(0);
        } else if (ACTION_TICK.equals(action)) {
            long now = android.os.SystemClock.elapsedRealtime();
            if (now - lastTick > 30000L) schedule(0);
        }
        PoolAlarm.schedule(app);
        return START_STICKY;
    }

    private synchronized void schedule(long delay) {
        if (worker.isShutdown()) return;
        if (next != null) next.cancel(false);
        next = worker.schedule(new Runnable() {
            public void run() {
                final Context app = getApplicationContext();
                lastTick = android.os.SystemClock.elapsedRealtime();
                try {
                    PoolMaint.runAll(app, true, new Runnable() {
                        public void run() {
                            app.getSharedPreferences("poolmaint", MODE_PRIVATE).edit()
                                    .putLong("last_cycle_ms", System.currentTimeMillis()).apply();
                        }
                    });
                } catch (Exception e) { Log.w(TAG, "维护启动失败", e); }
                finally { schedule(Settings.intervalMs(app)); }
            }
        }, delay, TimeUnit.MILLISECONDS);
    }

    /** Old snapshots lack a per-task selection. Never guess a selection for a different magnet. */
    private static void resumeLegacy(Context ctx) throws Exception {
        File dir = ctx.getFilesDir();
        File next = new File(dir, "nextline.txt"), live = new File(dir, "live.json");
        if (new File(dir, "ctl_cancel").exists() || LiveTask.running || !LiveTask.RUNS.isEmpty()) return;
        File source = next.isFile() ? next : live;
        if (!source.isFile() || source.length() > 65536) return;
        String line, magnet;
        long stamp = source.lastModified();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(new FileInputStream(source), "UTF-8"))) {
            if (source == next) {
                line = reader.readLine();
                magnet = reader.readLine();
            } else {
                JSONObject json = new JSONObject(reader.readLine());
                line = json.optString("line", "");
                magnet = json.optString("magnet", "");
                stamp = json.getLong("t");
            }
        }
        long age = System.currentTimeMillis() - stamp;
        if (age < 0 || age >= 86400000L || magnet == null || !magnet.startsWith("magnet:") || line == null) return;
        Intent it = new Intent().setClassName(ctx, "com.coretools.magnet.ui.DownloadService");
        it.setAction("com.coretools.magnet.action.START_DOWNLOAD");
        it.putExtra("magnet", magnet).putExtra("line", line).putExtra("lines", RouteSelector2.fullCsvOf(magnet));
        android.content.ComponentName launched = Build.VERSION.SDK_INT >= 26 ? ctx.startForegroundService(it) : ctx.startService(it);
        if (launched != null) {
            if (source == next && !next.delete()) Log.w(TAG, "旧队列标记清理失败");
            RetryWatch.start(ctx, magnet, null);
        }
    }

    @Override public void onTaskRemoved(Intent root) {
        PoolAlarm.schedule(this);
        super.onTaskRemoved(root);
    }

    private Notification build() {
        Notification.Builder b = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(this, CH) : new Notification.Builder(this);
        b.setContentTitle("磁流后台服务").setContentText("巡检间隔 " + Settings.intervalMs(this) / 60000L + " 分钟")
                .setSmallIcon(android.R.drawable.stat_notify_sync).setOngoing(true).setPriority(Notification.PRIORITY_MIN);
        Intent it = getPackageManager().getLaunchIntentForPackage(getPackageName());
        if (it != null) b.setContentIntent(PendingIntent.getActivity(this, 0, it,
                Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0));
        return b.build();
    }

    @Override public synchronized void onDestroy() {
        worker.shutdownNow();
        super.onDestroy();
    }
    @Override public IBinder onBind(Intent i) { return null; }
}
