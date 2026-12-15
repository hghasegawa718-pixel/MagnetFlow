package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;

/**
 * 选路器：按「死种 → 容量 → 违规 → 最快」四步挑线路。
 *
 * <p>和原来 pickBest 的区别：原来只看探测快慢（cilizhai 探测 1.5s 就永远赢），
 * 这里先做硬性过滤，再让剩下的候选实测 2MB 速度，按真实吞吐排序。</p>
 */
public final class RouteSelector {
    private static final String TAG = "RouteSel";
    private static final String OUT = "routeselect.jsonl";
    private static final long MB = 1024L * 1024L;

    /** 一条线路的静态能力。maxFree=0 表示不受云端容量限制。 */
    static final class Cap {
        String line; long maxFree; String note;
        Cap(String l, long m, String n) { line = l; maxFree = m; note = n; }
    }

    /** 容量表：数值来自实测（about/日志/账号页）。 */
    static List<Cap> table() {
        List<Cap> t = new ArrayList<Cap>();
        t.add(new Cap("pikpak", 6L * 1024 * MB, "免费号 6GB/号"));
        t.add(new Cap("seedr", 2L * 1024 * MB, "free plan 2GB"));
        t.add(new Cap("cilizhai", 100L * 1024 * MB, "磁力宅 100GB"));
        t.add(new Cap("terabox", 1024L * 1024 * MB, "1TB"));
        t.add(new Cap("torbox", 0, "按 plan，未知"));
        t.add(new Cap("bt", 0, "本地磁盘"));
        t.add(new Cap("webseed", 0, "直连不落盘"));
        t.add(new Cap("p2sp", 0, "直连不落盘"));
        // zbigz 已下线（免费档 150KB/s、单文件 100MB/1GB，缓存不推进）
        return t;
    }

    static Cap capOf(String line) {
        for (Cap c : table()) if (c.line.equals(line)) return c;
        return new Cap(line, 0, "");
    }

    /** 违规文案判定。 */
    static boolean isViolation(String detail) {
        if (detail == null) return false;
        String d = detail.toLowerCase();
        return d.contains("copyright") || d.contains("violation") || d.contains("违规")
                || d.contains("banned") || d.contains("infring") || d.contains("forbidden")
                || d.contains("not allowed");
    }

    /** 对一条线路试拉 2MB，返回 B/s（0 = 拿不到）。 */
    static long sampleSpeed(String url, int millis) {
        if (url == null || url.length() < 20) return 0;
        HttpURLConnection c = null;
        InputStream in = null;
        long got = 0;
        long t0 = System.currentTimeMillis();
        try {
            c = (HttpURLConnection) new URL(url).openConnection();
            c.setConnectTimeout(4000);
            c.setReadTimeout(6000);
            c.setRequestProperty("User-Agent", "PikPak/2.16.1.5956");
            c.setRequestProperty("Range", "bytes=0-" + (2 * MB - 1));
            if (c.getResponseCode() / 100 != 2) return 0;
            in = c.getInputStream();
            byte[] b = new byte[65536];
            int n;
            long endAt = t0 + millis;
            while (System.currentTimeMillis() < endAt && (n = in.read(b)) > 0) got += n;
        } catch (Throwable t) {
            return 0;
        } finally {
            try { if (in != null) in.close(); } catch (Throwable ignore) { }
            try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
        }
        long spent = Math.max(1, System.currentTimeMillis() - t0);
        return got * 1000L / spent;
    }

    /**
     * 走完整四步。probes 是 App 自己探测出来的 9 条结果（反射拿到的 LineProbe）。
     *
     * @param size 文件大小；0 表示未知（容量过滤会被跳过并标注）
     */
    public static JSONObject decide(Context ctx, String magnet, long size, List<?> probes) throws Exception {
        JSONObject out = new JSONObject();
        JSONArray kept = new JSONArray();
        JSONArray drop = new JSONArray();
        List<Object> candidates = new ArrayList<Object>();
        Class<?> pc = Class.forName("com.coretools.magnet.model.LineProbe");
        java.lang.reflect.Field fLine = pc.getField("line");
        java.lang.reflect.Field fHit = pc.getField("hit");
        java.lang.reflect.Field fDetail = pc.getField("detail");
        java.lang.reflect.Field fMs = pc.getField("probeMs");

        for (Object p : probes) {
            String line = String.valueOf(fLine.get(p));
            boolean hit = Boolean.TRUE.equals(fHit.get(p));
            Object d = fDetail.get(p);
            String detail = d == null ? "" : String.valueOf(d);
            long ms = fMs.get(p) instanceof Number ? ((Number) fMs.get(p)).longValue() : 0;
            JSONObject rec = new JSONObject();
            rec.put("line", line);
            rec.put("ms", ms);

            // ① 死种
            if (!hit) {
                rec.put("drop", "死种/无响应");
                drop.put(rec);
                continue;
            }
            // ③ 违规（放在容量前：违规是硬拒绝，容量还有换号空间）
            if (isViolation(detail)) {
                rec.put("drop", "违规资源");
                drop.put(rec);
                continue;
            }
            // ② 容量
            Cap c = capOf(line);
            if (size > 0 && c.maxFree > 0 && size > c.maxFree) {
                rec.put("drop", "容量不足(" + (c.maxFree / MB) + "MB < " + (size / MB) + "MB)");
                drop.put(rec);
                continue;
            }
            if (size <= 0 && c.maxFree > 0) {
                rec.put("warn", "大小未知，容量未校验");
            }
            rec.put("note", c.note);
            kept.put(rec);
            candidates.add(p);
        }

        // ④ 最快：对剩下的候选做小样本测速（没有直链的就按探测延迟当代理）
        String best = "none";
        long bestSpeed = -1;
        JSONArray speeds = new JSONArray();
        for (Object p : candidates) {
            String line = String.valueOf(fLine.get(p));
            String url = "";
            try {
                java.lang.reflect.Field fu = pc.getField("urls");
                Object u = fu.get(p);
                if (u instanceof java.util.List && !((java.util.List<?>) u).isEmpty()) {
                    url = String.valueOf(((java.util.List<?>) u).get(0));
                }
            } catch (Throwable ignore) { }
            long sp = sampleSpeed(url, 2000);
            long ms = fMs.get(p) instanceof Number ? ((Number) fMs.get(p)).longValue() : 0;
            JSONObject s = new JSONObject();
            s.put("line", line);
            s.put("bps", sp);
            s.put("probe_ms", ms);
            speeds.put(s);
            // 有真实吞吐就按吞吐；都没有就退化成「探测最快」
            long score = sp > 0 ? sp : (ms > 0 ? (1000000L / ms) : 0);
            if (score > bestSpeed) { bestSpeed = score; best = line; }
        }
        out.put("size", size);
        out.put("kept", kept);
        out.put("dropped", drop);
        out.put("speeds", speeds);
        out.put("picked", best);
        return out;
    }

    static void log(Context ctx, JSONObject row) {
        try {
            FileOutputStream fo = new FileOutputStream(new File(ctx.getFilesDir(), OUT), true);
            fo.write((row.toString() + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
        } catch (Throwable ignore) { }
    }
}
