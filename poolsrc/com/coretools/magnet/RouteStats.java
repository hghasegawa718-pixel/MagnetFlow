package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;

/**
 * 线路历史吞吐与成败记录。
 *
 * <p>云端线路在探测阶段拿不到直链，没法当场测速（红队第 10 点）。所以把每次真实下载的
 * 线路、字节数、耗时记下来，选路时用「历史中位吞吐 + 成功率」排序，覆盖「按 PRIORITY 名次回退」。</p>
 */
public final class RouteStats {
    private static final String TAG = "RouteStats";
    private static final String FILE = "routestats.json";
    private static final int KEEP = 20;   // 每线保留最近 20 条样本

    private RouteStats() { }

    /** 一条线路的统计快照。 */
    /** 记录一次「提交结果」：sec=true 表示秒传（几秒内文件就在云端了）。 */
    public static synchronized void recordSubmit(Context ctx, String line, long elapsedMs, boolean ok, boolean sec) {
        if (ctx == null || line == null) return;
        try {
            org.json.JSONObject all = load(ctx);
            org.json.JSONObject one = all.optJSONObject(line);
            if (one == null) one = new org.json.JSONObject();
            org.json.JSONArray arr = one.optJSONArray("submits");
            if (arr == null) arr = new org.json.JSONArray();
            org.json.JSONObject o = new org.json.JSONObject();
            o.put("ok", ok);
            o.put("sec", sec);
            o.put("ms", elapsedMs);
            o.put("ts", System.currentTimeMillis());
            arr.put(o);
            while (arr.length() > 20) arr.remove(0);
            one.put("submits", arr);
            all.put(line, one);
            save(ctx, all);
            Log.i(TAG, "submit " + line + " ok=" + ok + " sec=" + sec + " " + elapsedMs + "ms");
        } catch (Throwable t) { Log.w(TAG, "recordSubmit " + t); }
    }

    /** 秒传率（0~1）；没有提交样本返回 -1。 */
    public static double secRate(Context ctx, String line) {
        try {
            org.json.JSONObject one = load(ctx).optJSONObject(line);
            if (one == null) return -1;
            org.json.JSONArray arr = one.optJSONArray("submits");
            if (arr == null || arr.length() == 0) return -1;
            int sec = 0, ok = 0;
            for (int i = 0; i < arr.length(); i++) {
                org.json.JSONObject o = arr.optJSONObject(i);
                if (o == null) continue;
                if (o.optBoolean("ok")) ok++;
                if (o.optBoolean("sec")) sec++;
            }
            return (double) sec / arr.length();
        } catch (Throwable t) { return -1; }
    }

    /** 秒传率窗口：没有样本时按"未知"，不参与排序惩罚。 */
    public static boolean hasSecData(Context ctx, String line) {
        return secRate(ctx, line) >= 0;
    }

    public static final class Stat {
        public long medianBps;
        public double successRate;
        public int samples;
        public String toString() {
            return String.format("%.2fMB/s 成功率%.0f%% n=%d", medianBps / 1048576.0, successRate * 100, samples);
        }
    }

    private static synchronized JSONObject load(Context ctx) {
        try {
            File f = new File(ctx.getFilesDir(), FILE);
            if (!f.exists()) return new JSONObject();
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            StringBuilder sb = new StringBuilder();
            String s;
            while ((s = br.readLine()) != null) sb.append(s);
            br.close();
            return new JSONObject(sb.toString());
        } catch (Throwable t) { return new JSONObject(); }
    }

    private static synchronized void save(Context ctx, JSONObject j) {
        try {
            File tmp = new File(ctx.getFilesDir(), FILE + ".tmp");
            FileOutputStream fo = new FileOutputStream(tmp, false);
            fo.write(j.toString().getBytes("UTF-8"));
            fo.flush();
            try { fo.getFD().sync(); } catch (Throwable ignore) { }
            fo.close();
            File dst = new File(ctx.getFilesDir(), FILE);
            if (!tmp.renameTo(dst)) {
                fo = new FileOutputStream(dst, false);
                fo.write(j.toString().getBytes("UTF-8"));
                fo.close();
                tmp.delete();
            }
        } catch (Throwable t) { Log.w(TAG, "save " + t); }
    }

    private static final java.util.Map<String, Long> sRecentFail =
            new java.util.concurrent.ConcurrentHashMap<String, Long>();

    /** 记录某线路这次选路后真的没出字节/超时失败 → 15 分钟内选路降权（写盘，跨进程有效）。 */
    public static void noteFail(android.content.Context ctx, String line) {
        try {
            if (line == null || line.length() == 0) return;
            long now = System.currentTimeMillis();
            sRecentFail.put(line, now);
            if (ctx != null) {
                java.io.File f = new java.io.File(ctx.getFilesDir(), "routefail.jsonl");
                java.io.FileOutputStream fo = new java.io.FileOutputStream(f, true);
                fo.write((line + "\t" + now + "\n").getBytes("UTF-8"));
                fo.flush();
                fo.close();
            }
        } catch (Throwable ignore) { }
    }

    /** 从 routefail.jsonl 恢复 15 分钟内的失败记录（跨进程）。 */
    public static void loadRecentFails(android.content.Context ctx) {
        try {
            if (ctx == null) return;
            java.io.File f = new java.io.File(ctx.getFilesDir(), "routefail.jsonl");
            if (!f.exists()) return;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            long now = System.currentTimeMillis();
            StringBuilder keep = new StringBuilder();
            String ln;
            while ((ln = br.readLine()) != null) {
                int t = ln.indexOf('\t');
                if (t <= 0) continue;
                try {
                    long ts = Long.parseLong(ln.substring(t + 1).trim());
                    if (now - ts < 15 * 60_000L) {
                        sRecentFail.put(ln.substring(0, t), ts);
                        keep.append(ln).append('\n');
                    }
                } catch (Throwable ignore) { }
            }
            br.close();
            java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
            fo.write(keep.toString().getBytes("UTF-8"));
            fo.flush();
            fo.close();
        } catch (Throwable ignore) { }
    }

    public static boolean recentFail(String line) {
        try {
            Long t = sRecentFail.get(line);
            return t != null && System.currentTimeMillis() - t < 15 * 60_000L;
        } catch (Throwable e) { return false; }
    }

    /** 记一次真实下载结果。ok=false 时 bytes/ms 可传 0。 */
    public static synchronized void record(Context ctx, String line, long bytes, long ms, boolean ok) {
        if (ctx == null || line == null || line.length() == 0) return;
        try {
            if (!ok) noteFail(ctx, line);
            JSONObject all = load(ctx);
            JSONObject one = all.optJSONObject(line);
            if (one == null) one = new JSONObject();
            org.json.JSONArray arr = one.optJSONArray("samples");
            if (arr == null) arr = new org.json.JSONArray();
            JSONObject s = new JSONObject();
            s.put("ok", ok);
            s.put("bps", (ok && ms > 0) ? bytes * 1000L / ms : 0);
            s.put("ts", System.currentTimeMillis());
            arr.put(s);
            while (arr.length() > KEEP) arr.remove(0);
            one.put("samples", arr);
            all.put(line, one);
            save(ctx, all);
            Log.i(TAG, "record " + line + " ok=" + ok + " bps=" + s.optLong("bps"));
        } catch (Throwable t) { Log.w(TAG, "record " + t); }
    }

    /** 下载完成：把这条线本次真实吞吐写进历史（规则④的数据来源）。 */
    public static void noteDone(Context ctx, String line, long bytes) {
        try {
            long ms = System.currentTimeMillis() - LiveTask.startAt;
            if (ms < 1000L) ms = 1000L;
            if (bytes > 0) record(ctx, line, bytes, ms, true);
        } catch (Throwable ignore) { }
    }

    /** 取某线路的历史统计；没有样本返回 null。 */
    public static Stat stat(Context ctx, String line) {
        try {
            JSONObject one = load(ctx).optJSONObject(line);
            if (one == null) return null;
            org.json.JSONArray arr = one.optJSONArray("samples");
            if (arr == null || arr.length() == 0) return null;
            java.util.List<Long> bps = new java.util.ArrayList<Long>();
            int okCount = 0;
            for (int i = 0; i < arr.length(); i++) {
                JSONObject s = arr.optJSONObject(i);
                if (s == null) continue;
                boolean ok = s.optBoolean("ok", false);
                if (ok) okCount++;
                long b = s.optLong("bps", 0);
                if (b > 0) bps.add(b);
            }
            Stat st = new Stat();
            st.samples = arr.length();
            st.successRate = (double) okCount / arr.length();
            if (!bps.isEmpty()) {
                java.util.Collections.sort(bps);
                st.medianBps = bps.get(bps.size() / 2);
            }
            // 最近连续失败 ≥3 次：陈年吞吐不能继续当"最快"依据（实测 xunlei 3.43MB/s
            // 连续 3 次超时无进展，仍然凭历史判第一 → 反复选它、反复失败）。
            int tailFail = 0;
            for (int i = arr.length() - 1; i >= 0; i--) {
                JSONObject s = arr.optJSONObject(i);
                if (s == null) continue;
                if (s.optBoolean("ok", false)) break;
                tailFail++;
            }
            if (tailFail >= 3) st.medianBps = 0;
            return st;
        } catch (Throwable t) { return null; }
    }

    /** 给界面看的一行摘要。 */
    public static String summary(Context ctx) {
        StringBuilder sb = new StringBuilder();
        for (String line : new String[]{"pikpak", "terabox", "torbox", "seedr", "cilizhai", "bt"}) {
            Stat st = stat(ctx, line);
            if (st == null) continue;
            if (sb.length() > 0) sb.append("\n");
            sb.append(line).append("：").append(st);
        }
        return sb.length() == 0 ? "还没有下载历史" : sb.toString();
    }
}
