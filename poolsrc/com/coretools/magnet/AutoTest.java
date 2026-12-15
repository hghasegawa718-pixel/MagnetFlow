package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.RandomAccessFile;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;

/**
 * 8 小时自动化测试：拿一批真实磁力，逐个量四条线的真实表现。
 *
 * <p>每个磁力记：本地 BT 抓元数据（耗时/文件数）、pikpak 云端解析（耗时/文件数/总大小）、
 * 以及同一 URL 上 1 线程 vs 3 线程 Range 的吞吐对比。结果逐行写 autotest.jsonl。</p>
 */
public final class AutoTest {
    private static final String TAG = "AutoTest";
    private static final String LIST = "magnets.txt";
    /** 云端没额度时用它量「1 线程 vs 3 线程 Range」：清华镜像，支持 Range、国内直连快。 */
    private static final String SPEED_URL =
            "https://releases.ubuntu.com/24.04/ubuntu-24.04.3-live-server-amd64.iso";
    private static final String OUT = "autotest.jsonl";

    public static volatile boolean running;
    private static android.os.PowerManager.WakeLock wakeLock;
    public static volatile String stage = "待机";
    public static volatile int done;
    public static volatile int total;
    private static volatile long stopAt;
    private static volatile int btFailStreak;
    private static volatile boolean cloudQuotaOut;
    private static volatile long quotaOutAt;
    private static volatile boolean tbTried;
    private static volatile int tbFailStreak;
    private static volatile long tbSkipUntil;
    private static Thread worker;

    private AutoTest() { }

    public static String status() {
        if (!running) return "待机 · " + stage;
        long left = Math.max(0, stopAt - System.currentTimeMillis()) / 60000L;
        return "测试中 " + done + "/" + total + " · " + stage + " · 剩 " + left + " 分";
    }

    public static void stop() {
        running = false;
        releaseLock();
        stage = "手动停止";
    }

    private static void releaseLock() {
        try { if (wakeLock != null && wakeLock.isHeld()) wakeLock.release(); } catch (Throwable ignore) { }
        wakeLock = null;
    }

    /** 读 /sdcard/Download/CoreTools/magnets.txt 或 files/magnets.txt，一行一个磁力。 */
    public static List<String> loadMagnets(Context ctx) {
        List<String> out = new ArrayList<String>();
        File[] cands = new File[]{
                new File("/sdcard/Download/CoreTools/" + LIST),
                new File(ctx.getFilesDir(), LIST)
        };
        for (File f : cands) {
            if (!f.exists()) continue;
            try {
                BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
                String s;
                while ((s = br.readLine()) != null) {
                    s = s.trim();
                    if (s.startsWith("magnet:?xt=urn:btih:")) out.add(s);
                }
                br.close();
                if (!out.isEmpty()) { Log.i(TAG, "magnets from " + f + " n=" + out.size()); return out; }
            } catch (Throwable t) { Log.w(TAG, "load " + t); }
        }
        return out;
    }

    /** 存在 files/autotest.auto 且里面写了小时数时，进程一起来就自动开跑（熄屏/重开都续上）。 */
    public static void maybeStart(Context ctx) {
        if (running) return;
        try {
            File f = new File(ctx.getFilesDir(), "autotest.auto");
            if (!f.exists()) return;
            int hours = 8;
            try {
                BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
                String s0 = br.readLine();
                br.close();
                if (s0 != null && s0.trim().length() > 0) hours = Integer.parseInt(s0.trim());
            } catch (Throwable ignore) { }
            Log.i(TAG, "maybeStart hours=" + hours);
            start(ctx, hours);
        } catch (Throwable t) { Log.w(TAG, "maybeStart " + t); }
    }

    public static void start(final Context ctx, final int hours) {
        if (running) return;
        final List<String> magnets = loadMagnets(ctx);
        if (magnets.isEmpty()) { stage = "没找到 magnets.txt"; return; }
        // 长测必须自己持锁：靠前台服务不够，Doze 会把主进程线程冻住（实测挂起 4 小时）
        try {
            android.os.PowerManager pm = (android.os.PowerManager)
                    ctx.getSystemService(Context.POWER_SERVICE);
            wakeLock = pm.newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "CoreTools:autotest");
            wakeLock.setReferenceCounted(false);
            wakeLock.acquire();
            Log.i(TAG, "wakelock acquired");
        } catch (Throwable t) { Log.w(TAG, "wakelock " + t); }
        running = true;
        done = 0;
        total = magnets.size();
        stopAt = System.currentTimeMillis() + hours * 3600_000L;
        stage = "启动";
        worker = new Thread(new Runnable() {
            public void run() {
                loop(ctx, magnets);
            }
        }, "autotest");
        worker.setDaemon(true);
        worker.start();
    }

    private static void loop(Context ctx, List<String> magnets) {
        File out = new File(ctx.getFilesDir(), OUT);
        Set<String> seen = new HashSet<String>();
        try {
            if (out.exists()) {
                BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(out), "UTF-8"));
                String s;
                while ((s = br.readLine()) != null) {
                    try { seen.add(new JSONObject(s).optString("hash", "")); } catch (Throwable ignore) { }
                }
                br.close();
                Log.i(TAG, "resume: already tested " + seen.size());
            }
        } catch (Throwable ignore) { }
        while (running && System.currentTimeMillis() < stopAt) {
            for (String m : magnets) {
                if (!running || System.currentTimeMillis() >= stopAt) break;
                String hex = PikpakPick.hexOf(m);
                if (hex.length() != 40 || seen.contains(hex)) continue;
                JSONObject row = testOne(ctx, m, hex);
                if (row == null) continue;
                seen.add(hex);
                done++;
                try {
                    FileOutputStream fo = new FileOutputStream(out, true);
                    fo.write((row.toString() + "\n").getBytes("UTF-8"));
                    fo.flush();
                    fo.close();
                } catch (Throwable ignore) { }
                stage = "完成 " + done + " 个（" + hex.substring(0, 8) + "）";
            }
        }
        running = false;
        releaseLock();
        if (stage.startsWith("完成") || stage.equals("启动")) stage = "已跑满时长";
        Log.i(TAG, "autotest end done=" + done);
    }

    private static JSONObject testOne(final Context ctx, final String magnet, final String hex) {
        JSONObject row = new JSONObject();
        try {
            row.put("hash", hex);
            row.put("ts", System.currentTimeMillis());
            row.put("net", Net.wifi(ctx) ? "wifi" : "mobile");

            // 1) 本地 BT：抓元数据（最多等 25s，别被内部 90s 超时拖住）
            stage = "BT 预览 " + hex.substring(0, 8);
            final CountDownLatch l1 = new CountDownLatch(1);
            final int[] btFiles = new int[]{-1};
            final long[] btSize = new long[]{0};
            long t0 = System.currentTimeMillis();
            MagnetPreview.start(ctx, magnet, new MagnetPreview.Listener() {
                public void onStage(String s) { }
                public void onFiles(List<MagnetPreview.Item> f) {
                    btFiles[0] = f.size();
                    long sz = 0;
                    for (MagnetPreview.Item it : f) sz += it.size;
                    btSize[0] = sz;
                    l1.countDown();
                }
                public void onError(String e) { l1.countDown(); }
            });
            // DHT 不通时每个都白等 25s，连续失败就把等待降下来，把时间让给云端和测速
            // 成功的样本几乎都在 6 秒内出元数据，等太久纯浪费
            int btWait = btFailStreak >= 3 ? 6 : 10;
            l1.await(btWait, TimeUnit.SECONDS);
            if (btFiles[0] <= 0) btFailStreak++; else btFailStreak = 0;
            row.put("bt_ms", System.currentTimeMillis() - t0);
            row.put("bt_files", btFiles[0]);
            row.put("bt_size", btSize[0]);

            // 2) 云端解析：pikpak 离线 → 文件列表（最多等 90s）
            stage = "云端解析 " + hex.substring(0, 8);
            final CountDownLatch l2 = new CountDownLatch(1);
            final List<PikpakPick.Item> cloud = new ArrayList<PikpakPick.Item>();
            final String[] cloudErr = new String[]{""};
            long t1 = System.currentTimeMillis();
            // 额度是按时段/按号恢复的，别一次 403 就永久放弃云端
            if (cloudQuotaOut && System.currentTimeMillis() - quotaOutAt > 30 * 60 * 1000L) {
                cloudQuotaOut = false;
                Log.i(TAG, "retry cloud after 30min cooldown");
            }
            if (cloudQuotaOut) {
                row.put("cloud_ms", -1);
                row.put("cloud_files", 0);
                row.put("cloud_size", 0);
                row.put("cloud_err", "quota_out(跳过)");
            } else {
            PikpakPick.resolve(ctx, magnet, new PikpakPick.Listener() {
                public void onStage(String s) { }
                public void onFiles(List<PikpakPick.Item> files) {
                    cloud.addAll(files);
                    l2.countDown();
                }
                public void onError(String m) { cloudErr[0] = m == null ? "" : m; l2.countDown(); }
            });
            boolean cdone = l2.await(90, TimeUnit.SECONDS);
            if (!cdone) {
                cloudErr[0] = "timeout_90s";
                Log.i(TAG, "cloud resolve timeout");
            }
            row.put("cloud_ms", System.currentTimeMillis() - t1);
            }
            row.put("cloud_files", cloud.size());
            long csz = 0;
            for (PikpakPick.Item it : cloud) csz += it.size;
            row.put("cloud_size", csz);
            String ce = cloudErr[0].length() > 80 ? cloudErr[0].substring(0, 80) : cloudErr[0];
            row.put("cloud_err", ce);
            if (ce.contains("task_daily_create_limit") || ce.contains("code=403")) {
                cloudQuotaOut = true;   // 免费号每天离线次数用完，先转直链测速，30 分钟后再试云端
                quotaOutAt = System.currentTimeMillis();
                Log.i(TAG, "cloud quota out, switch to BT-only mode");
            }

            // 3) 多线程提速：同一 URL 单线程 vs 3 线程各 12 秒
            String url = "";
            for (PikpakPick.Item it : cloud) if (it.url != null && it.url.length() > 20) { url = it.url; break; }
            if (url.length() > 20) {
                stage = "测速 " + hex.substring(0, 8);
                long s1 = rangeSpeed(url, 1, 12000);
                long s3 = rangeSpeed(url, 3, 12000);
                row.put("speed_1", s1);
                row.put("speed_3", s3);
                row.put("speedup", s1 > 0 ? (double) s3 / s1 : 0);
            } else if (System.currentTimeMillis() > tbSkipUntil) {
                // pikpak 没额度了：试 torbox，给「智能选线路」补一条真实线路的样本
                tbTried = true;
                stage = "torbox " + hex.substring(0, 8);
                long t2 = System.currentTimeMillis();
                try {
                    java.util.List<TorboxPick.Item> tf = TorboxPick.resolve(ctx, magnet, 45000);
                    row.put("tb_ms", System.currentTimeMillis() - t2);
                    row.put("tb_files", tf.size());
                    long tsz = 0;
                    String turl = "";
                    for (TorboxPick.Item it : tf) { tsz += it.size; if (turl.length() == 0) turl = it.url; }
                    row.put("tb_size", tsz);
                    if (turl.length() > 20) {
                        long t1s = rangeSpeed(turl, 1, 10000);
                        long t3s = rangeSpeed(turl, 3, 10000);
                        row.put("tb_speed_1", t1s);
                        row.put("tb_speed_3", t3s);
                        row.put("tb_speedup", t1s > 0 ? (double) t3s / t1s : 0);
                    }
                    tbFailStreak = 0;
                } catch (Throwable te) {
                    row.put("tb_ms", System.currentTimeMillis() - t2);
                    String em = String.valueOf(te.getMessage() == null ? te : te.getMessage());
                    row.put("tb_err", em.length() > 60 ? em.substring(0, 60) : em);
                    if (++tbFailStreak >= 3) {
                        tbSkipUntil = System.currentTimeMillis() + 30 * 60 * 1000L;
                        tbFailStreak = 0;
                        Log.i(TAG, "torbox 连失败 3 次，冷却 30 分钟");
                    }
                }
            } else {
                // 云端没额度：先用固定直链量引擎本身的多线程提速（可重复、稳定）
                stage = "直链测速 " + hex.substring(0, 8);
                long p1 = rangeSpeed(SPEED_URL, 1, 10000);
                long p3 = rangeSpeed(SPEED_URL, 3, 10000);
                row.put("probe_1", p1);
                row.put("probe_3", p3);
                row.put("probe_speedup", p1 > 0 ? (double) p3 / p1 : 0);
                // 再顺手看本地 BT 能不能动
                // 云端没额度了：改用本地 BT 真下 20 秒，量 libtorrent 的实际吞吐
                stage = "BT 下载 " + hex.substring(0, 8);
                final CountDownLatch l3 = new CountDownLatch(1);
                final long[] btBps = new long[]{0};
                final long[] btGot = new long[]{0};
                final String[] btErr = new String[]{""};
                java.io.File bdir = new java.io.File(ctx.getCacheDir(), "bt-test");
                if (!bdir.exists()) bdir.mkdirs();
                BtDownload.start(ctx, magnet, null, bdir, new BtDownload.Listener() {
                    public void onState(String s) { }
                    public void onProgress(long done, long total, long bps) {
                        btGot[0] = done;
                        if (bps > btBps[0]) btBps[0] = bps;
                    }
                    public void onDone(java.io.File dir) { l3.countDown(); }
                    public void onError(String m) { btErr[0] = m == null ? "" : m; l3.countDown(); }
                });
                l3.await(20, TimeUnit.SECONDS);
                LiveTask.requestCancel();
                row.put("bt_dl_bps", btBps[0]);
                row.put("bt_dl_bytes", btGot[0]);
                row.put("bt_dl_err", btErr[0].length() > 60 ? btErr[0].substring(0, 60) : btErr[0]);
            }
            // 测完立刻清云端，否则 6GB 免费号两个种子就满，后面全报 file_space_not_enough
            try { PikpakPick.purgeRecent(ctx); } catch (Throwable ignore) { }
        } catch (Throwable t) {
            try { row.put("fatal", String.valueOf(t)); } catch (Throwable ignore) { }
        }
        return row;
    }

    /** 用 N 条 Range 连接下 s 秒，返回字节/秒（不落盘，读完就丢）。 */
    private static long rangeSpeed(final String url, final int threads, final int millis) {
        long v = rangeSpeedOnce(url, threads, millis);
        if (v > 0) return v;
        // 直链偶尔要带 Referer/UA 才给数据，失败一次后换个头再试
        return rangeSpeedOnce(url, threads, Math.max(4000, millis / 2));
    }

    private static long rangeSpeedOnce(final String url, final int threads, final int millis) {
        final AtomicLong total = new AtomicLong();
        final long endAt = System.currentTimeMillis() + millis;
        Thread[] ts = new Thread[threads];
        for (int i = 0; i < threads; i++) {
            final int idx = i;
            ts[i] = new Thread(new Runnable() {
                public void run() {
                    HttpURLConnection c = null;
                    InputStream in = null;
                    try {
                        c = (HttpURLConnection) new URL(url).openConnection();
                        c.setConnectTimeout(8000);
                        c.setReadTimeout(10000);
                        c.setRequestProperty("User-Agent", "PikPak/2.16.1.5956");
                        c.setRequestProperty("Referer", "https://mypikpak.com/");
                        // 每线程要一段独立的 8MB 窗口，避免都从 0 开始互相抢同一个 range
                        long start = idx * 8L * 1024 * 1024;
                        c.setRequestProperty("Range", "bytes=" + start + "-" + (start + 16L * 1024 * 1024 - 1));
                        in = c.getInputStream();
                        byte[] buf = new byte[65536];
                        int n;
                        while (System.currentTimeMillis() < endAt && (n = in.read(buf)) > 0) {
                            total.addAndGet(n);
                        }
                    } catch (Throwable ignore) {
                    } finally {
                        try { if (in != null) in.close(); } catch (Throwable ignore) { }
                        try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
                    }
                }
            });
            ts[i].setDaemon(true);
            ts[i].start();
        }
        for (Thread t : ts) { try { t.join(millis + 3000); } catch (Throwable ignore) { } }
        long spent = Math.max(1, millis);
        return total.get() * 1000L / spent;
    }

    // 供 UI 直接读结果
    public static String summary(Context ctx) {
        File f = new File(ctx.getFilesDir(), OUT);
        if (!f.exists()) return "还没有测试数据";
        int n = 0;
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            while (br.readLine() != null) n++;
            br.close();
        } catch (Throwable ignore) { }
        return "已记录 " + n + " 条 · " + status();
    }
}
