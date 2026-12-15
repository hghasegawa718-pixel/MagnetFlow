package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 体检历史：每轮每条线路记一行，界面汇总成报告。 */
public final class HealthReport {
    private static final String TAG = "Health";
    private static final int MAX = 800;

    private HealthReport() { }

    public static synchronized void record(Context ctx, String line, int ok, int usable,
                                           int dead, int total, String skip) {
        try {
            File f = new File(ctx.getFilesDir(), "health.jsonl");
            List<String> rows = read(f);
            JSONObject o = new JSONObject();
            o.put("ts", System.currentTimeMillis());
            o.put("line", line);
            o.put("ok", ok);
            o.put("usable", usable);
            o.put("dead", dead);
            o.put("total", total);
            if (skip != null && skip.length() > 0) o.put("skip", skip);
            rows.add(o.toString());
            while (rows.size() > MAX) rows.remove(0);
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
        } catch (Throwable t) { Log.w(TAG, "record " + t); }
    }

    /** 最近 rounds 轮的汇总文本。 */
    public static String summary(Context ctx, int rounds) {
        try {
            List<String> rows = read(new File(ctx.getFilesDir(), "health.jsonl"));
            if (rows.isEmpty()) return "还没有体检记录，等下一轮巡检（最多 10 分钟）";
            Map<String, int[]> agg = new LinkedHashMap<String, int[]>();  // line -> [轮数, 可用和, 死号和, 跳过次数]
            int count = 0;
            for (int i = rows.size() - 1; i >= 0 && count < rounds * 9; i--, count++) {
                JSONObject o = new JSONObject(rows.get(i));
                String line = o.optString("line", "?");
                int[] a = agg.get(line);
                if (a == null) { a = new int[4]; agg.put(line, a); }
                a[0]++;
                a[1] += o.optInt("usable", 0);
                a[2] += o.optInt("dead", 0);
                if (o.has("skip")) a[3]++;
            }
            StringBuilder sb = new StringBuilder();
            for (Map.Entry<String, int[]> e : agg.entrySet()) {
                int[] a = e.getValue();
                if (a[0] == 0) continue;
                sb.append(String.format(java.util.Locale.US, "%-10s 平均可用 %.1f   死号 %d   跳过 %d/%d 轮%n",
                        e.getKey(), a[1] * 1.0 / a[0], a[2], a[3], a[0]));
            }
            return sb.length() == 0 ? "记录太少，再等几轮" : sb.toString();
        } catch (Throwable t) { return "汇总失败：" + t; }
    }

    /** 最近几轮的简要时间线：HH:mm · 可用 N · 跳过说明。每轮恰好 5 条（一条线路一条）。 */
    public static String recent(Context ctx, int cycles) {
        try {
            List<String> rows = read(new File(ctx.getFilesDir(), "health.jsonl"));
            if (rows.isEmpty()) return "";
            final int perRound = 5;
            java.util.List<String> out = new java.util.ArrayList<String>();
            int end = rows.size();
            for (int c = 0; c < cycles && end > 0; c++) {
                int from = Math.max(0, end - perRound);
                long firstTs = 0;
                int usable = 0;
                StringBuilder skip = new StringBuilder();
                for (int i = from; i < end; i++) {
                    JSONObject o = new JSONObject(rows.get(i));
                    if (firstTs == 0) firstTs = o.optLong("ts", 0);
                    usable += o.optInt("usable", 0);
                    if (o.has("skip")) {
                        if (skip.length() > 0) skip.append('、');
                        skip.append(o.optString("line", "?"));
                    }
                }
                if (firstTs > 0) out.add(fmt(firstTs, usable, skip.toString()));
                end = from;
            }
            if (out.isEmpty()) return "";
            StringBuilder sb = new StringBuilder();
            for (String line : out) sb.append(line).append('\n');
            return sb.toString().trim();
        } catch (Throwable t) { return ""; }
    }

    private static String fmt(long ts, int usable, String skip) {
        String when = android.text.format.DateFormat.format("HH:mm", ts).toString();
        return when + " · 可用 " + usable + (skip.length() > 0 ? " · 跳过 " + skip : "");
    }

    public static synchronized void clear(Context ctx) {
        try { new File(ctx.getFilesDir(), "health.jsonl").delete(); } catch (Throwable ignore) { }
    }

    private static List<String> read(File f) {
        List<String> out = new ArrayList<String>();
        if (f == null || !f.exists()) return out;
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) if (s.trim().length() > 0) out.add(s);
            br.close();
        } catch (Throwable ignore) { }
        return out;
    }
}
