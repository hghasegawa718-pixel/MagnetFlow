package com.coretools.magnet;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.PowerManager;
import android.util.Log;

/**
 * 号池看护闹钟：不依赖 UI 线程存活。
 * 每 N 分钟一次 RTC_WAKEUP，Doze 里也走 allowWhileIdle 通道，
 * 收到后把 PoolService 拉起来跑一轮体检+补号，再排下一次。
 *
 * <p>对外只保留正式动作：POOL_ALARM / CLEAN / BACKUP / RESTORE / DIAG / HEALTH / PREVIEW。
 * 测试用的动作已移除，避免被外部广播误触发。</p>
 */
public final class PoolAlarm extends BroadcastReceiver {
    private static final String TAG = "PoolAlarm";
    public static final String ACTION_ALARM = "com.coretools.magnet.action.POOL_ALARM";
    /** 立即跑一次云端清理（含清空回收站）。 */
    public static final String ACTION_CLEAN = "com.coretools.magnet.action.CLEAN";
    public static final String ACTION_BACKUP = "com.coretools.magnet.action.BACKUP";
    public static final String ACTION_RESTORE = "com.coretools.magnet.action.RESTORE";
    public static final String ACTION_DIAG = "com.coretools.magnet.action.DIAG";
    public static final String ACTION_HEALTH = "com.coretools.magnet.action.HEALTH";
    /** 磁力预览（DHT/tracker 抓元数据），带 extra magnet。 */
    public static final String ACTION_PREVIEW = "com.coretools.magnet.action.PREVIEW";

    private static final int REQ = 0x5041;
    /** 60 秒内重复排程直接跳过（receiver 和 service 都会调，避免日志噪音）。 */
    private static volatile long sLastSchedule;

    @Override public void onReceive(Context ctx, Intent intent) {
        final Context app = ctx.getApplicationContext();
        final String action = intent == null ? ACTION_ALARM : intent.getAction();
        Log.i(TAG, "receive " + action);

        if (ACTION_HEALTH.equals(action)) {
            for (String ln : HealthCheck.run(app).split("\n")) Log.i(TAG, "HEALTH| " + ln);
            return;
        }
        if (ACTION_DIAG.equals(action)) {
            for (String ln : Tools.diagnose(app).split("\n")) Log.i(TAG, "DIAG| " + ln);
            return;
        }
        if (ACTION_BACKUP.equals(action)) {
            new Thread(new Runnable() {
                public void run() { Log.i(TAG, "backup: " + Backup.export(app)); }
            }, "backup").start();
            return;
        }
        if (ACTION_RESTORE.equals(action)) {
            new Thread(new Runnable() {
                public void run() { Log.i(TAG, "restore: " + Backup.restoreLatest(app)); }
            }, "restore").start();
            return;
        }
        if (ACTION_PREVIEW.equals(action)) {
            final String m = intent.getStringExtra("magnet");
            new Thread(new Runnable() {
                public void run() {
                    MagnetPreview.start(app, m, new MagnetPreview.Listener() {
                        public void onStage(String s) { Log.i(TAG, "preview stage " + s); }
                        public void onFiles(java.util.List<MagnetPreview.Item> f) {
                            Log.i(TAG, "preview files=" + f.size());
                            for (MagnetPreview.Item it : f) Log.i(TAG, "  " + it.path + " " + it.size);
                        }
                        public void onError(String e) { Log.w(TAG, "preview err " + e); }
                    });
                }
            }, "preview").start();
            return;
        }
        if (ACTION_CLEAN.equals(action)) {
            new Thread(new Runnable() {
                public void run() { CloudCleanup.run(app); }
            }, "clean").start();
            return;
        }

        // 默认：闹钟到点 → 排下一次 + 拉起服务跑一轮
        schedule(app);
        try {
            Intent svc = new Intent(app, PoolService.class);
            svc.setAction(PoolService.ACTION_TICK);
            if (Build.VERSION.SDK_INT >= 26) app.startForegroundService(svc);
            else app.startService(svc);
        } catch (Throwable t) { Log.w(TAG, "start svc " + t); }
    }

    /** 排下一次；精确闹钟被系统禁止时退回 setAndAllowWhileIdle（Doze 里也能送达）。 */
    public static void schedule(Context ctx) {
        long nowMs = System.currentTimeMillis();
        if (nowMs - sLastSchedule < 60000L) return;
        sLastSchedule = nowMs;
        try {
            AlarmManager am = (AlarmManager) ctx.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return;
            Intent it = new Intent(ctx, PoolAlarm.class);
            it.setAction(ACTION_ALARM);
            int fl = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= 23) fl |= PendingIntent.FLAG_IMMUTABLE;
            PendingIntent pi = PendingIntent.getBroadcast(ctx, REQ, it, fl);
            long interval = Settings.intervalMs(ctx);
            long at = System.currentTimeMillis() + interval;
            if (Build.VERSION.SDK_INT >= 23) {
                try {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
                } catch (Throwable t) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
                }
            } else {
                am.set(AlarmManager.RTC_WAKEUP, at, pi);
            }
            Log.i(TAG, "next alarm in " + (interval / 60000) + "min");
        } catch (Throwable t) { Log.w(TAG, "schedule " + t); }
    }

    /** 电池优化白名单（未加白时，小米/Doze 会把进程冻住）。 */
    public static boolean exempted(Context ctx) {
        try {
            PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
            return pm != null && pm.isIgnoringBatteryOptimizations(ctx.getPackageName());
        } catch (Throwable t) { return false; }
    }

    /** 静默申请白名单；系统会弹一次确认框，只做一次。 */
    public static void requestExemptOnce(Context ctx) {
        try {
            if (exempted(ctx)) return;
            android.content.SharedPreferences sp = ctx.getSharedPreferences("poolmaint", Context.MODE_PRIVATE);
            if (sp.getBoolean("asked_batt", false)) return;
            sp.edit().putBoolean("asked_batt", true).apply();
            Intent it = new Intent(android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS);
            it.setData(android.net.Uri.parse("package:" + ctx.getPackageName()));
            it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            ctx.startActivity(it);
        } catch (Throwable t) { Log.w(TAG, "batt req " + t); }
    }
}
