package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;

/**
 * 选路智能性测量：直接调 App 自己的 MagnetRouter.probeAll / pickBest（反射，走真实现），
 * 记下 9 条线路各自的探测结果和最终选中哪条，用来判断"选得对不对"。
 *
 * <p>不复制选路逻辑，避免测的是我的理解而不是 App 的行为。</p>
 */
public final class RouteLab {
    private static final String TAG = "RouteLab";
    private static final String OUT = "routelab.jsonl";
    private static final String LIST = "movies.txt";

    private static final String[] ENGINES = {
            "BtEngine", "WebseedEngine", "P2spEngine", "PikpakEngineV2",
            "TeraboxEngine", "TorboxEngine", "SeedrEngine", "CilizhaiEngine"
    };

    public static volatile boolean running;
    public static volatile String stage = "待机";
    public static volatile int done;

    private RouteLab() { }

    public static String status() {
        return running ? ("选路测量中 · " + stage + " · 已完成 " + done) : "待机";
    }

    public static List<String> load(Context ctx) {
        List<String> out = new ArrayList<String>();
        try {
            File f = new File(ctx.getFilesDir(), LIST);
            if (!f.exists()) return out;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (s.startsWith("magnet:?xt=urn:btih:")) out.add(s);
            }
            br.close();
        } catch (Throwable t) { Log.w(TAG, "load " + t); }
        return out;
    }

    /** 建一个装好 9 个引擎的 router（反射，因为引擎类在 smali 里）。 */
    private static Object buildRouter(Context ctx) throws Exception {
        Class<?> routerCls = Class.forName("com.coretools.magnet.engine.MagnetRouter");
        Object router = routerCls.getConstructor().newInstance();
        Class<?> iface = Class.forName("com.coretools.magnet.engine.LineEngine");
        Method add = routerCls.getMethod("add", iface);
        Method setPool = iface.getMethod("setCredentialPool", java.util.List.class);

        // App 在 MainActivity / DownloadService 里会注入账号池；这里必须照做，
        // 否则 5 条云端线路会全部报「缺账号凭据」——那是测法错，不是 App 错
        java.util.Map<?, ?> pool = null;
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            pool = (java.util.Map<?, ?>) cl.getMethod("loadPool", Context.class).invoke(null, ctx);
            Log.i(TAG, "credential pool lines=" + (pool == null ? 0 : pool.size()));
            if (pool != null) {
                for (Object k : pool.keySet()) {
                    Object v = pool.get(k);
                    int n = (v instanceof java.util.List) ? ((java.util.List<?>) v).size() : -1;
                    String keys = "";
                    if (v instanceof java.util.List && n > 0) {
                        Object m0 = ((java.util.List<?>) v).get(0);
                        if (m0 instanceof java.util.Map) keys = ((java.util.Map<?, ?>) m0).keySet().toString();
                    }
                    Log.i(TAG, "pool " + k + " n=" + n + " keys=" + keys);
                    if (!"pikpak".equals(String.valueOf(k))) continue;
                    if (v instanceof java.util.List && n > 0) {
                        Object m0 = ((java.util.List<?>) v).get(0);
                        if (m0 instanceof java.util.Map) {
                            Object at = ((java.util.Map<?, ?>) m0).get("access_token");
                            Object st = ((java.util.Map<?, ?>) m0).get("state");
                            Log.i(TAG, "pikpak[0] token_len=" + (at == null ? 0 : String.valueOf(at).length())
                                    + " state=" + st);
                        }
                    }
                }
            }
        } catch (Throwable t) { Log.w(TAG, "loadPool " + t); }

        int ok = 0;
        for (String e : ENGINES) {
            try {
                Object inst = Class.forName("com.coretools.magnet.line." + e).getConstructor().newInstance();
                String line = e.replace("Engine", "").replace("V2", "").toLowerCase();
                if (pool != null) {
                    Object list = pool.get(line);
                    if (list instanceof java.util.List) {
                        try { setPool.invoke(inst, list); } catch (Throwable ignore) { }
                    }
                }
                add.invoke(router, inst);
                ok++;
            } catch (Throwable t) {
                Log.w(TAG, "engine " + e + " " + t);
            }
        }
        Log.i(TAG, "router ready engines=" + ok);
        return router;
    }

    /** 存在 files/routelab.auto 时自动开跑（省得点屏幕）。 */
    public static void maybeStart(Context ctx) {
        if (running) return;
        try {
            if (!new File(ctx.getFilesDir(), "routelab.auto").exists()) return;
            Log.i(TAG, "maybeStart");
            start(ctx);
        } catch (Throwable t) { Log.w(TAG, "maybeStart " + t); }
    }

    public static void start(final Context ctx) {
        if (running) return;
        final List<String> magnets = load(ctx);
        if (magnets.isEmpty()) { stage = "没找到 movies.txt"; return; }
        running = true;
        done = 0;
        new Thread(new Runnable() {
            public void run() {
                File out = new File(ctx.getFilesDir(), OUT);
                try {
                    Object router = buildRouter(ctx);
                    Class<?> routerCls = router.getClass();
                    Method probeAll = routerCls.getMethod("probeAll", String.class);
                    Method pickBest = routerCls.getMethod("pickBest", java.util.List.class);
                    Class<?> probeCls = Class.forName("com.coretools.magnet.model.LineProbe");
                    Field fLine = probeCls.getField("line");
                    Field fHit = probeCls.getField("hit");
                    Field fSize = probeCls.getField("size");
                    Field fMs = probeCls.getField("probeMs");
                    Field fDetail = probeCls.getField("detail");

                    for (String m : magnets) {
                        // 用户取消下载时也要停：RouteLab 原来只看自己的 running，
                        // 取消下载后它还会把 736 条磁力挨个 probeAll 一遍（约 2.8 小时），
                        // 日志里表现为 [pikpak] probe begin / [seedr] check 无限刷。
                        if (!running || com.coretools.magnet.LiveTask.cancelled()) {
                            android.util.Log.i(TAG, "RouteLab 中止（cancelled=" 
                                    + com.coretools.magnet.LiveTask.cancelled() + "）");
                            running = false;
                            break;
                        }
                        stage = PikpakPick.hexOf(m).substring(0, 8);
                        JSONObject row = new JSONObject();
                        long t0 = System.currentTimeMillis();
                        try {
                            List<?> probes = (List<?>) probeAll.invoke(router, m);
                            long spent = System.currentTimeMillis() - t0;
                            JSONArray arr = new JSONArray();
                            for (Object p : probes) {
                                JSONObject o = new JSONObject();
                                o.put("line", String.valueOf(fLine.get(p)));
                                o.put("hit", fHit.get(p));
                                o.put("size", fSize.get(p));
                                o.put("ms", fMs.get(p));
                                Object d = fDetail.get(p);
                                o.put("detail", d == null ? "" : (String.valueOf(d).length() > 60
                                        ? String.valueOf(d).substring(0, 60) : String.valueOf(d)));
                                arr.put(o);
                            }
                            Object best = pickBest.invoke(router, probes);
                            row.put("hash", PikpakPick.hexOf(m));
                            row.put("probe_ms", spent);
                            row.put("lines", arr);
                            row.put("picked", best == null ? "none" : String.valueOf(fLine.get(best)));
                            row.put("picked_size", best == null ? 0 : fSize.get(best));

                            // 用新选路器（死种→容量→违规→最快）再算一次，做 A/B 对比
                            // 取中位数而不是“第一个非零”：只要有一条线路索引到
                            // 同名的另一个大资源，第一条就能把 2GB 种子抬到 50GB，
                            // 后面 pikpak/seedr 全被判容量不足。
                            java.util.List<Long> szs = new java.util.ArrayList<Long>();
                            for (Object p : probes) {
                                Object sz = fSize.get(p);
                                if (sz instanceof Number && ((Number) sz).longValue() > 0) {
                                    szs.add(((Number) sz).longValue());
                                }
                            }
                            long size = 0;
                            if (!szs.isEmpty()) {
                                java.util.Collections.sort(szs);
                                size = szs.get(szs.size() / 2);
                            }
                            try {
                                // 三方对比：旧 pickBest(上面 picked) / 串行选路器 / 并行选路器
                                try {
                                    JSONObject par = RouteSelector2.decide(ctx, m, size, probes);
                                    row.put("sel2_picked", par.optString("picked"));
                                    row.put("sel2_ms", par.optLong("elapsed_ms"));
                                    RouteSelector2.class.getMethod("logRow", android.content.Context.class, JSONObject.class)
                                            .invoke(null, ctx, par);
                                } catch (Throwable t3) { row.put("sel2_err", String.valueOf(t3)); }
                                // 给有直链的线路积累真实吞吐样本（喂 routestats）
                                try {
                                    for (Object p : probes) {
                                        String ln = String.valueOf(fLine.get(p));
                                        Object u = null;
                                        try { u = probeCls.getField("urls").get(p); } catch (Throwable ignore) { }
                                        if (!(u instanceof java.util.List)) continue;
                                        java.util.List<?> urls = (java.util.List<?>) u;
                                        if (urls.isEmpty()) continue;
                                        String u0 = String.valueOf(urls.get(0));
                                        if (u0.length() < 20) continue;
                                        long bps = RouteSelector.sampleSpeed(u0, 5000);
                                        if (bps > 0) {
                                            RouteStats.record(ctx, ln, bps * 5, 5000, true);
                                            Log.i(TAG, "stat+ " + ln + " " + (bps / 1024) + "KB/s");
                                        }
                                    }
                                } catch (Throwable ignore) { }
                                JSONObject alt = RouteSelector.decide(ctx, m, size, probes);
                                row.put("sel_picked", alt.optString("picked"));
                                row.put("sel_kept", alt.optInt("kept_n", alt.optJSONArray("kept") == null ? 0 : alt.optJSONArray("kept").length()));
                                row.put("sel_dropped", alt.optJSONArray("dropped"));
                                row.put("sel_speeds", alt.optJSONArray("speeds"));
                                RouteSelector.log(ctx, alt);
                            } catch (Throwable t2) {
                                row.put("sel_err", String.valueOf(t2));
                            }
                        } catch (Throwable t) {
                            row.put("hash", PikpakPick.hexOf(m));
                            row.put("err", String.valueOf(t));
                        }
                        done++;
                        try {
                            FileOutputStream fo = new FileOutputStream(out, true);
                            fo.write((row.toString() + "\n").getBytes("UTF-8"));
                            fo.flush();
                            fo.close();
                        } catch (Throwable ignore) { }
                    }
                } catch (Throwable t) {
                    Log.w(TAG, "run " + t);
                    stage = "出错: " + t;
                }
                running = false;
                stage = "完成 " + done + " 个";
                Log.i(TAG, "done " + done);
            }
        }, "routelab").start();
    }

    public static void stop() {
        running = false;
        stage = "已停止";
    }
}
