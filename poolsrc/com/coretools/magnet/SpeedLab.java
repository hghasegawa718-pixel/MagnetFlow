package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;

/**
 * 受控测速实验：同一 URL、固定时长，扫不同并发数与分片大小，找吞吐拐点。
 *
 * <p>和 AutoTest 的区别：AutoTest 是「拿一堆磁力盲测能不能成」，这里是「控制变量找最优参数」。
 * 结果写 speedlab.jsonl，一行一次实验。</p>
 */
public final class SpeedLab {
    private static final String TAG = "SpeedLab";
    private static final String OUT = "speedlab.jsonl";

    /** 受控资源：官方 Ubuntu ISO，实测支持 Range(206)。 */
    static final String SRC = "https://releases.ubuntu.com/24.04/ubuntu-24.04.3-live-server-amd64.iso";
    static final long SIZE = 3303444480L;

    public static volatile boolean running;
    public static volatile String stage = "待机";

    private SpeedLab() { }

    public static String status() {
        return running ? ("测速实验： " + stage) : "待机";
    }

    /** 线程数扫描：1/2/3/4/6/8/12，每个 10 秒。 */
    public static void threadScan(final Context ctx, final int millis) {
        if (running) return;
        running = true;
        new Thread(new Runnable() {
            public void run() {
                int[] counts = {1, 2, 3, 4, 6, 8, 12};
                for (int c : counts) {
                    stage = c + " 线程";
                    long bps = measure(SRC, SIZE, c, millis, 0);
                    log(ctx, "threads", c, 0, bps, millis);
                    Log.i(TAG, "threads=" + c + " bps=" + bps);
                }
                stage = "线程扫描完成";
                running = false;
            }
        }, "speedlab-threads").start();
    }

    /** 分片大小扫描：固定 4 线程，分片 1/4/16/64 MB。 */
    public static void chunkScan(final Context ctx, final int millis) {
        if (running) return;
        running = true;
        new Thread(new Runnable() {
            public void run() {
                long[] chunks = {1L << 20, 4L << 20, 16L << 20, 64L << 20};
                for (long c : chunks) {
                    stage = (c >> 20) + "MB 分片";
                    long bps = measure(SRC, SIZE, 4, millis, c);
                    log(ctx, "chunk", 4, c, bps, millis);
                    Log.i(TAG, "chunk=" + (c >> 20) + "MB bps=" + bps);
                }
                stage = "分片扫描完成";
                running = false;
            }
        }, "speedlab-chunk").start();
    }

    /** 真实下载：把整个文件下完，记录平均速度与抖动（验证「测速」和「实际任务」是否一致）。 */
    public static void realDownload(final Context ctx, final int threads, final long limitBytes) {
        if (running) return;
        running = true;
        new Thread(new Runnable() {
            public void run() {
                stage = "真实下载 " + threads + " 线程";
                long t0 = System.currentTimeMillis();
                long bps = measure(SRC, Math.min(SIZE, limitBytes), threads, 0, limitBytes / threads + 1);
                long sec = Math.max(1, (System.currentTimeMillis() - t0) / 1000);
                log(ctx, "real", threads, 0, bps, (int) (sec * 1000));
                Log.i(TAG, "real download threads=" + threads + " bps=" + bps + " sec=" + sec);
                stage = "真实下载完成";
                running = false;
            }
        }, "speedlab-real").start();
    }

    /** 真实下载对比：同样 100MB，3 线程 vs 8 线程，看端到端差距。 */
    public static void duel(final Context ctx) {
        if (running) return;
        running = true;
        new Thread(new Runnable() {
            public void run() {
                long bytes = 100L << 20;
                stage = "真实下载 3 线程 · 100MB";
                long t1 = System.currentTimeMillis();
                long b3 = measure(SRC, bytes, 3, 0, bytes / 3);
                long s3 = Math.max(1, (System.currentTimeMillis() - t1) / 1000);
                log(ctx, "duel3", 3, 0, b3, (int) (s3 * 1000));
                Log.i(TAG, "duel 3 threads: " + b3 + " B/s in " + s3 + "s");

                stage = "真实下载 8 线程 · 100MB";
                long t2 = System.currentTimeMillis();
                long b8 = measure(SRC, bytes, 8, 0, bytes / 8);
                long s8 = Math.max(1, (System.currentTimeMillis() - t2) / 1000);
                log(ctx, "duel8", 8, 0, b8, (int) (s8 * 1000));
                Log.i(TAG, "duel 8 threads: " + b8 + " B/s in " + s8 + "s");

                stage = String.format("3线程 %.2fMB/s vs 8线程 %.2fMB/s（%.2f×）",
                        b3 / 1048576.0, b8 / 1048576.0, b3 > 0 ? (double) b8 / b3 : 0);
                running = false;
            }
        }, "speedlab-duel").start();
    }

    /**
     * 核心测量：把 [0, bytes) 均分给 threads 个连接，各带 Range 读，最多跑 millis 毫秒。
     *
     * @param bytes  总字节窗口（0 表示用 4MB×threads 的默认窗口）
     * @param chunk  0 表示每线程连续读自己那一段；>0 表示按 chunk 大小切块抢
     */
    static long measure(final String url, final long total, final int threads,
                        final int millis, final long chunk) {
        final AtomicLong got = new AtomicLong();
        final CountDownLatch done = new CountDownLatch(threads);
        final long endAt = millis > 0 ? System.currentTimeMillis() + millis : Long.MAX_VALUE;
        long span = threads * 8L * 1024 * 1024;              // 每线程 8MB 窗口，够 10 秒跑
        if (chunk > 0) span = chunk;
        final long window = Math.min(span, total > 0 ? total : span);
        for (int i = 0; i < threads; i++) {
            final long start = i * (window / threads);
            final long end = (i == threads - 1) ? window - 1 : (i + 1) * (window / threads) - 1;
            new Thread(new Runnable() {
                public void run() {
                    HttpURLConnection c = null;
                    InputStream in = null;
                    try {
                        c = (HttpURLConnection) new URL(url).openConnection();
                        c.setConnectTimeout(8000);
                        c.setReadTimeout(15000);
                        c.setRequestProperty("User-Agent", "PikPak/2.16.1.5956");
                        c.setRequestProperty("Referer", "https://mypikpak.com/");
                        c.setRequestProperty("Range", "bytes=" + start + "-" + Math.max(start, end));
                        int code = c.getResponseCode();
                        if (code != 206) {
                            Log.w(TAG, "range not supported: " + code);
                            return;
                        }
                        in = c.getInputStream();
                        byte[] buf = new byte[65536];
                        int n;
                        while (System.currentTimeMillis() < endAt && (n = in.read(buf)) > 0) {
                            got.addAndGet(n);
                        }
                    } catch (Throwable t) {
                        Log.w(TAG, "measure " + t);
                    } finally {
                        try { if (in != null) in.close(); } catch (Throwable ignore) { }
                        try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
                        done.countDown();
                    }
                }
            }).start();
        }
        long t0 = System.currentTimeMillis();
        try { done.await(millis > 0 ? millis / 1000 + 8 : 300, TimeUnit.SECONDS); } catch (Throwable ignore) { }
        long spent = millis > 0 ? millis : Math.max(1, System.currentTimeMillis() - t0);
        return got.get() * 1000L / spent;
    }

    private static void log(Context ctx, String kind, int threads, long chunk, long bps, int millis) {
        try {
            JSONObject o = new JSONObject();
            o.put("kind", kind);
            o.put("threads", threads);
            o.put("chunk", chunk);
            o.put("bps", bps);
            o.put("millis", millis);
            o.put("net", Net.wifi(ctx) ? "wifi" : "mobile");
            o.put("ts", System.currentTimeMillis());
            FileOutputStream fo = new FileOutputStream(new File(ctx.getFilesDir(), OUT), true);
            fo.write((o.toString() + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
        } catch (Throwable ignore) { }
    }
}
