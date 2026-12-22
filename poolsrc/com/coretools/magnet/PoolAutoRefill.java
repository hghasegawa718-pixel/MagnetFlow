package com.coretools.magnet;

import android.content.Context;
import android.util.Log;



/** 号池看护：后台定时体检，发现失效就静默补号（无界面、无声音、不打断前台）。 */
public final class PoolAutoRefill {
    private static final String TAG = "PoolAutoRefill";
    private static volatile boolean sStarted;
    private static volatile long sLastAttempt;
    private static volatile int sAddedThisSession;
    private static final long COOLDOWN_MS = 20 * 60 * 1000L;
    private static final long COOLDOWN_RATE_LIMIT_MS = 35 * 60 * 1000L;
    private static volatile long sCooldown = COOLDOWN_MS;

    /** 天御限流（errorCode=12）后退避 35 分钟，别把 IP 打黑。 */
    public static void noteResult(boolean ok, String err) {
        if (ok) { sCooldown = COOLDOWN_MS; return; }
        if (err != null && err.contains("12")) sCooldown = COOLDOWN_RATE_LIMIT_MS;
    }

    public static synchronized void start(final Context ctx) {
        if (sStarted) return;
        final Context app = ctx.getApplicationContext();
        final Thread t = new Thread(new Runnable() {
            public void run() {
                Log.i(TAG, "watcher up");
                sleep(60_000L);
                while (!Thread.currentThread().isInterrupted()) {
                    try {
                        tick(app);
                    } catch (Throwable e) {
                        Log.w(TAG, "tick err " + e);
                    }
                    sleep(5 * 60_000L);
                }
                synchronized (PoolAutoRefill.class) { sStarted = false; }
            }
        }, "pool-watch");
        t.setDaemon(true);
        t.start();
        sStarted = true;
    }

    private static void tick(Context ctx) {
        if (PoolMaint.isRunning()) { Log.i(TAG, "maint in flight, skip"); return; }
        if (System.currentTimeMillis() - sLastAttempt < sCooldown) { Log.i(TAG, "cooldown, skip"); return; }
        if (PoolMaint.runAll(ctx, true, null)) {
            sLastAttempt = System.currentTimeMillis();
            Log.i(TAG, "maint cycle start");
        }
    }

    private static void sleep(long ms) {
        try { Thread.sleep(ms); } catch (InterruptedException e) { Thread.currentThread().interrupt(); }
    }
}
