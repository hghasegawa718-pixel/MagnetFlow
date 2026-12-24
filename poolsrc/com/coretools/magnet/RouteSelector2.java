package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.InputStream;
import java.lang.reflect.Field;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * RouteSelector2 —— 四步选路的并行测速版（独立文件，RouteSelector.java 原样保留）。
 *
 * <p>规则（顺序即优先级，前三步是硬过滤，只看“能不能下”，不看快不快）：</p>
 * <ol>
 *   <li><b>死种过滤</b>：probe.hit=false（拿不到元数据/文件列表）→ 排除；</li>
 *   <li><b>容量过滤</b>：文件大小 &gt; 该线路最大免费容量 → 排除
 *       （pikpak 6GB、seedr 2GB、cilizhai 100GB、terabox 1TB，其余 0=不受限）；</li>
 *   <li><b>违规过滤</b>：detail 含 copyright/violation/违规/banned/infring/forbidden/not allowed → 排除；</li>
 *   <li><b>最快</b>：剩下的候选<b>同时</b>各拉 2MB（Range: bytes=0-2097151），2 秒统一停表，
 *       按 B/s 排序取第一。</li>
 * </ol>
 *
 * <p>为什么并行：串行版 9 条 × 2s ≈ 18s，而且先测的线路独占带宽、后测的被前一个的
 * 残留连接拖慢，排序本身就不公平。并行版所有候选在同一 2 秒窗口里抢同一条出口，
 * 测的是“同一时刻谁真能把字节搬回来”，总耗时收敛到 2~4 秒；对手机流量也更友好。</p>
 *
 * <p>线程约束：CountDownLatch 让所有任务同时起跑，共享一个绝对 deadline；主线程用
 * Future.get(剩余时间) 等，超时 cancel(true) + disconnect() 打断阻塞中的 socket read，
 * 最后 shutdownNow() + awaitTermination()，线程全部 daemon，异常路径也不会留下连接或线程。</p>
 *
 * <p>说明：云端 API 线路（pikpak/terabox/torbox/seedr/cilizhai）在探测阶段通常不给直链，
 * 这类候选 bps=0、保留但在排序里靠后；如果一个有实测吞吐的都没有，才回退按 probeMs 选，
 * 并在 note 里标注“回退”。bt 是本地引擎，同样按 probeMs 回退。</p>
 */
public final class RouteSelector2 {
    private static final String TAG = "RouteSel2";
    /** 最近一次选路的候选顺序（首位=选中）。保留给无参 rankedCsv() 兼容 smali。 */
    public static volatile String[] lastRanked = new String[0];

    /** 探测过程文本：写进 routehud.json 的 probe_log，雷达顶部日志框实时显示“现在到哪一步”。 */
    static final StringBuilder HUD_LOG = new StringBuilder();
    /** 按磁力 hash 绑定的候选顺序：多任务并发时不会互相串。 */
    private static final java.util.Map<String, String[]> RANKED =
            new java.util.concurrent.ConcurrentHashMap<String, String[]>();
    private static volatile android.content.Context sCtx;
    private static final long MB = 1024L * 1024L;
    /** 并行测速窗口：统一读 2 秒。 */
    private static final int READ_MS = 5000;
    /** 每个候选最多拉 2MB，Range 头固定按这个值算。 */
    private static final long SAMPLE = 12L * MB;
    private static final String RANGE = "bytes=0-" + (SAMPLE - 1);
    /** 至少读到这么多字节才算"测到了"，否则视为没有样本。 */
    private static final long MIN_GOT = 256L * 1024L;
    private static final String UA = "PikPak/2.16.1.5956";

    private RouteSelector2() { }

    /** 一条线路的静态能力。maxFree=0 表示不受云端容量限制。 */
    static final class Cap {
        final String line;
        final long maxFree;
        final String note;

        Cap(String l, long m, String n) {
            line = l;
            maxFree = m;
            note = n;
        }
    }

    private static final List<Cap> TABLE = buildTable();

    private static List<Cap> buildTable() {
        List<Cap> t = new ArrayList<Cap>();
        t.add(new Cap("pikpak", 6L * 1024 * MB, "免费号 6GB/号"));
        t.add(new Cap("seedr", 2L * 1024 * MB, "free plan 2GB"));
        t.add(new Cap("cilizhai", 100L * 1024 * MB, "磁力宅 100GB"));
        t.add(new Cap("terabox", 1024L * 1024 * MB, "1TB"));
        t.add(new Cap("torbox", 0, "按 plan，未知"));
        t.add(new Cap("bt", 0, "本地磁盘"));
        t.add(new Cap("webseed", 0, "直连不落盘"));
        t.add(new Cap("p2sp", 0, "直连不落盘"));
        t.add(new Cap("xunlei", 0, "P2SP 引擎，本地磁盘"));
        // zbigz 已下线：免费档 150KB/s + 单文件 100MB/1GB，实测缓存永远不推进
        return t;
    }

    static List<Cap> table() {
        return TABLE;
    }

    static Cap capOf(String line) {
        for (int i = 0; i < TABLE.size(); i++) {
            Cap c = TABLE.get(i);
            if (c.line.equals(line)) return c;
        }
        return new Cap(line, 0, "");
    }

    /** 违规文案判定（大小写不敏感，中文原样匹配）。 */
    static boolean isViolation(String detail) {
        if (detail == null) return false;
        String d = detail.toLowerCase();
        return d.contains("copyright") || d.contains("violation") || d.contains("违规")
                || d.contains("banned") || d.contains("infring") || d.contains("forbidden")
                || d.contains("not allowed");
    }

    /** 过滤后进入测速的候选（字段从 smali 里的 LineProbe 反射读出来）。 */
    static final class Cand {
        String line = "";
        String detail = "";
        String url = "";
        String note = "";
        boolean hit;
        long probeMs;
        long bps;
        int histSamples;   // 历史样本数，用于"死线路降级"判断
        long trialMs = -1;   // 云盘试提交耗时（-1=未试）。越快代表该线路对这个种子越"热"。
        long ttfb;           // 本次实测的首字节延迟（ms），越小越稳
        boolean verified;      // 是否针对"这个种子"验证过（不是只看账号）
        double secRate = -1;   // 该线路秒传率（-1=无样本）；低说明"种子吃不下"
        boolean unknownSize;   // 文件大小未知：容量无法校验，排序时压到后面
        boolean limited;       // 本轮试提交被限流/冷却（还没验证这个种子）：排序压后，别让它抢 picked
        boolean cloudDone;     // 云端已完成过这个种子（可直接复用、秒下）：全零回退时优先于 bt
        boolean diskLow;       // 本地空间不足（所有线路最终都写手机）
        long maxFree;          // 该线路容量上限，用于"大小未知"时按容量排序
    }

    /**
     * 排序 = 用户规则④「可选线路中，以最快的为最优」。
     *
     * 硬过滤（死种/容量/违规/账号无效）已经在 decide 的过滤层做完，
     * 走到这里的所有候选都是"能下"的，剩下唯一的任务就是比谁快。
     *
     * 速度证据分三层，从硬到软：
     *   ① 实测 bps（有直链的线路：bt/webseed/xunlei 实拉 2MB 测的吞吐）—— 最可信
     *   ② 试提交 trialMs（云盘线路：add_torrent 提交耗时，越快=线路越热）—— 次可信
     * 同分时最后才用探测延迟和线路类型 tiebreak，类型序不再压过速度。
     */
    private static final Comparator<Cand> CMP = new Comparator<Cand>() {
        public int compare(Cand a, Cand b) {
            // ① 本次实测吞吐（2MB 实拉）：谁快谁赢（规则④）。都 0 才进入下一层。
            if (a.bps != b.bps) return a.bps > b.bps ? -1 : 1;
            // ①a 相同吞吐看首字节延迟（更小更稳）
            if (a.ttfb != b.ttfb) return a.ttfb < b.ttfb ? -1 : 1;
            // ①a2 本轮试提交被限流/冷却的（没验证种子）排到已验证/未标记的后面，
            //      否则 terabox/torbox 刚报"试提交限流"还靠历史吞吐排第一 → 选中后一直等落盘。
            if (a.limited != b.limited) return a.limited ? 1 : -1;
            // ①b 种子级验证过的优先：未验证的（比如试提交没拿到字节、只靠历史吞吐）
            //     不能凭历史成绩压过已验证线路，否则死种会靠"昔日光环"排第一。
            if (a.verified != b.verified) return a.verified ? -1 : 1;
            // ①c 最近 15 分钟真的失败过（0 字节超时）的线，在同样无实测/同验证级时排后
            boolean af = com.coretools.magnet.RouteStats.recentFail(a.line);
            boolean bf = com.coretools.magnet.RouteStats.recentFail(b.line);
            if (af != bf) return af ? 1 : -1;
            // ①c2 无实测吞吐时，别让“试提交快”的迅雷压过云线路：
            //     迅雷试提交只是 createBtMagnetTask 拿到元数据，同轮实测 bt poll 是 0；
            //     云线(pikpak/torbox/seedr/terabox/cilizhai)能出直链/秒传，同为零测算时更可能下得动。
            int kka = kindOf(a.line), kkb = kindOf(b.line);
            if (kka != kkb) return kka < kkb ? -1 : 1;
            // ② 试提交：云盘线路无直链，提交越快代表该线路对这个种子越热（仅作次要参考）
            // 注意：不再用历史吞吐排前面——历史速度不是这条磁力这次的速度，
            // 之前 cilizhai 靠 0.82MB/s 的旧成绩把本轮没测到字节的它排到第一，实测就十几K/s。
            boolean at = a.trialMs >= 0, bt = b.trialMs >= 0;
            if (at != bt) return at ? -1 : 1;              // 试过的排在没试的前面
            if (at && a.trialMs != b.trialMs) return a.trialMs < b.trialMs ? -1 : 1;
            // ⑤ 大小未知的靠后（容量没校验过，风险高于已校验的）
            if (a.unknownSize != b.unknownSize) return a.unknownSize ? 1 : -1;
            // ⑥ 探测延迟兜底
            if (a.probeMs != b.probeMs) return a.probeMs < b.probeMs ? -1 : 1;
            // ⑦ 完全同分：类型序只作 tiebreak（云端>直连>BT），不再压过速度
            int ka = kindOf(a.line), kb = kindOf(b.line);
            if (ka != kb) return ka < kb ? -1 : 1;
            return a.line.compareTo(b.line);
        }
    };

    /**
     * 对每条云盘线路做一次「试提交」，把结果写回 Cand：
     * <ul>
     *   <li>提交失败 + 违规关键词 → 直接排除（规则③）</li>
     *   <li>提交失败 + 容量关键词 → 直接排除（规则②兜底）</li>
     *   <li>提交失败其它 → 死种排除（规则①）</li>
     *   <li>提交成功 → bps 用「1e6/ms」当速度代理，越快的排越前（规则④）</li>
     * </ul>
     */
    /**
     * 云盘试提交（规则①②③的种子级验证）。
     * 失败按 kind 分类，写进 dropArr 并移出 live；成功只记 trialMs（不动 bps，量纲不再混淆）。
     */
    /** 单线试提交可能阻塞 30s+（xunlei/pikpak 等）；放在线程里等，取消时立刻放弃不等它跑完。 */
    private static LineTrial.Result probeCancelable(final Context ctx, final String line,
                                                    final String magnet) throws Exception {
        final LineTrial.Result[] out = new LineTrial.Result[1];
        final Throwable[] err = new Throwable[1];
        Thread t = new Thread(new Runnable() {
            public void run() {
                try { out[0] = LineTrial.probe(ctx, line, magnet); }
                catch (Throwable e) { err[0] = e; }
            }
        }, "trial-" + line);
        t.setDaemon(true);
        t.start();
        while (t.isAlive()) {
            if (com.coretools.magnet.LiveTask.cancelled()) throw new IllegalStateException("cancelled");
            t.join(200L);
        }
        if (err[0] != null) throw new RuntimeException(err[0]);
        return out[0];
    }

    private static boolean isCloudLine(String ln) {
        return "pikpak".equals(ln) || "terabox".equals(ln) || "torbox".equals(ln)
                || "seedr".equals(ln) || "cilizhai".equals(ln);
    }

    /** 从 magnet 的 dn= 取显示名（URL 解码）。 */
    static String dnOfMagnet(String magnet) {
        try {
            int i = magnet.indexOf("dn=");
            if (i < 0) return "";
            String s = magnet.substring(i + 3);
            int amp = s.indexOf('&');
            if (amp >= 0) s = s.substring(0, amp);
            return java.net.URLDecoder.decode(s.replace("+", "%2B"), "UTF-8");
        } catch (Throwable t) { return ""; }
    }

    private static void trialAll(Context ctx, String magnet, List<Cand> live,
                                 JSONArray dropArr) {
        if (ctx == null || magnet == null || live.isEmpty()) return;
        java.util.Iterator<Cand> it = live.iterator();
        while (it.hasNext()) {
            if (com.coretools.magnet.LiveTask.cancelled()) throw new IllegalStateException("cancelled");
            Cand c = it.next();
            // 已经有实测吞吐的（bt/xunlei/webseed 这类直连线路）不用再试
            if (c.bps > 0) continue;
            LineTrial.Result r = null;
            try { r = probeCancelable(ctx, c.line, magnet); }
            catch (Throwable t) {
                if (com.coretools.magnet.LiveTask.cancelled()) throw new IllegalStateException("cancelled");
                android.util.Log.w("RouteSel2", "trial ex " + c.line + ": " + t);
            }
            if (r == null) continue;   // 该线路没实现试提交，保持原样
            if (!r.ok) {
                if ("temp".equals(r.kind)) {
                    // 用户要求：探路 → 下载必须保证有号可用。
                    // 限流/冷却（pikpak task_daily_create_limit、terabox 探测号冷却…）
                    // 意味着这条线现在根本没有可用号，直接淘汰，不再“保留候选、排序压后”；
                    // 否则会选中它，一开下就失败（然后卡住/退到 bt）。
                    JSONObject rec0 = new JSONObject();
                    try {
                        rec0.put("line", c.line);
                        String rr0 = r.reason == null ? "" : r.reason;
                        boolean acct = rr0.contains("冷却") || rr0.contains("限流")
                                || rr0.contains("无号") || rr0.contains("账号")
                                || rr0.contains("池") || rr0.toLowerCase().contains("token");
                        rec0.put("drop", (acct ? "无号可用（" : "本次不可用（") + rr0 + "）");
                        dropArr.put(rec0);
                    } catch (Throwable ignore) { }
                    it.remove();
                    continue;
                }
                String kindName = "dead".equals(r.kind) ? "死种"
                        : "violation".equals(r.kind) ? "违规"
                        : "full".equals(r.kind) ? "容量"
                        : "auth".equals(r.kind) ? "账号失效"
                        : "inactive".equals(r.kind) ? "未激活" : "未知";
                // 失败必须留下可查记录，不再静默 remove
                JSONObject rec = new JSONObject();
                try {
                    rec.put("line", c.line);
                    rec.put("drop", "试提交失败[" + kindName + "] " + r.reason);
                    dropArr.put(rec);
                } catch (Throwable ignore) { }
                // 只要有 !r.ok（非 temp 限流）就淘汰：包括 kind=error（试提交异常/无响应）。
                // 之前 error 不在这个条件里 → 留在 live/kept 里，等于一条“没验证过/没号可用”的线
                // 也能被选中，然后下载时失败。用户要求探路→下载必须保证有号可用。
                it.remove();
            } else {
                c.verified = true;   // 规则①通过：这个种子在该线路提交成功 = 非死种
                c.trialMs = r.ms;    // 规则④：提交耗时作速度证据（独立字段，不混 bps）
                if (r.bps > 0) c.bps = r.bps;   // 试提交顺带测到的实测字节速率（如迅雷）
                c.note = (c.note == null ? "" : c.note) + "；试提交 OK（耗时" + r.ms + "ms，不是速度）";
            }
        }
    }

    /** 单条线路的一次 2MB 拉取：可被 cancel(true) / kill() 打断，读满 2 秒或 2MB 即停。 */
    private static final class SpeedTask implements Callable<Long> {
        private final String url;
        private final CountDownLatch gate;
        private final AtomicLong deadline;
        private volatile HttpURLConnection conn;
        private volatile long got;
        private volatile long startAt;
        private volatile long endAt;
        private volatile long firstAt;
        long ttfb;
        private volatile long warmAt;    // 预热（慢启动）结束时刻
        private volatile long warmGot;   // 预热结束时已读字节

        SpeedTask(String u, CountDownLatch g, AtomicLong d) {
            url = u;
            gate = g;
            deadline = d;
        }

        public Long call() {
            try {
                // 所有任务在同一把发令枪后起跑，尽量让 2 秒窗口重叠
                gate.await(1500L, TimeUnit.MILLISECONDS);
            } catch (InterruptedException ie) {
                Thread.currentThread().interrupt();
                return Long.valueOf(0);
            }
            HttpURLConnection c = null;
            InputStream in = null;
            startAt = System.currentTimeMillis();
            try {
                c = (HttpURLConnection) new URL(url).openConnection();
                conn = c;
                c.setConnectTimeout(2500);
                c.setReadTimeout(2500);
                c.setUseCaches(false);
                c.setInstanceFollowRedirects(true);
                c.setRequestProperty("User-Agent", UA);
                // 只要前 2MB，既省流量又能真实反映吞吐
                c.setRequestProperty("Range", RANGE);
                c.setRequestProperty("Accept-Encoding", "identity");
                int code = c.getResponseCode();
                if (code / 100 != 2) {
                    Log.w(TAG, "speed http " + code + " " + shortUrl());
                    return Long.valueOf(0);
                }
                in = c.getInputStream();
                byte[] buf = new byte[65536];
                long limit = deadline.get();
                while (!Thread.currentThread().isInterrupted()) {
                    if (System.currentTimeMillis() >= limit) break;
                    int n = in.read(buf);
                    if (n <= 0) break;
                    if (firstAt == 0) { firstAt = System.currentTimeMillis(); ttfb = firstAt - startAt; }
                    got += n;
                    // 丢慢启动：首字节后前 1 秒只预热不计入稳态吞吐
                    if (warmAt == 0 && System.currentTimeMillis() - firstAt >= 1000L) {
                        warmAt = System.currentTimeMillis();
                        warmGot = got;
                    }
                    if (got >= SAMPLE) break;
                }
            } catch (Throwable t) {
                // 连接失败 / 被 cancel / 读超时：已读到的字节仍然算数
            } finally {
                endAt = System.currentTimeMillis();
                closeQuietly(in);
                if (c != null) {
                    try { c.disconnect(); } catch (Throwable ignore) { }
                }
                conn = null;
            }
            return Long.valueOf(bpsNow());
        }

        /** 当前吞吐（B/s），主线程在超时取消后也能安全取值。 */
        long bpsNow() {
            // 吞吐口径：TTFB/DNS/TLS 不算；首字节后前 1 秒（TCP 慢启动）也丢掉，算稳态速率。
            long e = endAt > 0 ? endAt : System.currentTimeMillis();
            if (warmAt > 0 && e - warmAt >= 300L) {
                long bytes = got - warmGot;
                if (bytes < MIN_GOT) return 0;
                return bytes * 1000L / (e - warmAt);
            }
            long s = firstAt > 0 ? firstAt : startAt;
            if (s <= 0 || got < MIN_GOT) return 0;
            long spent = e - s;
            if (spent < 1) spent = 1;
            return got * 1000L / spent;
        }

        /** 从外部掐断阻塞中的连接，让 read 立刻抛异常退出。 */
        void kill() {
            HttpURLConnection c = conn;
            if (c != null) {
                try { c.disconnect(); } catch (Throwable ignore) { }
            }
        }

        private String shortUrl() {
            return url.length() > 60 ? url.substring(0, 60) : url;
        }
    }

    private static final class SpeedThreadFactory implements ThreadFactory {
        private final AtomicInteger seq = new AtomicInteger(0);

        public Thread newThread(Runnable r) {
            Thread t = new Thread(r, "rsel2-speed-" + seq.incrementAndGet());
            t.setDaemon(true);
            return t;
        }
    }

    /**
     * 走完整四步并给出结果。
     *
     * <p>参数用 {@code List<?>}：擦除后就是 List，{@code List<LineProbe>} / {@code List<Object>}
     * 都能直接传（和 RouteSelector.decide 的写法一致，LineProbe 在 smali 里，只能反射读）。</p>
     *
     * @param size 文件大小；&lt;=0 表示未知，此时取各 probe.size 的最大值，仍然未知就跳过容量过滤并标注
     * @return JSONObject：size、kept[{line,note}]、dropped[{line,drop}]、speeds[{line,bps}]、
     *         picked（最快线路名，没有候选时 "none"）、elapsed_ms
     */
    public static JSONObject decide(Context ctx, String magnet, long size, List<?> probes) throws Exception {
        RouteRound round = RouteRound.begin(LiveTask.cur(), magnet);
        LineTrial.beginSpeeds();
        try { return decideRound(ctx, magnet, size, probes, round); }
        finally { LineTrial.endSpeeds(); }
    }

    /** 换线只消费绑定 Run 的本轮有效结果，绝不拼入历史全局候选。 */
    public static List<String> attempts(String magnet, String picked) {
        LiveTask.Run run = LiveTask.cur();
        if (run == null || run.cancel || run.finished) return Collections.emptyList();
        return RouteRound.attempts(run, magnet, picked);
    }

    private static JSONObject decideRound(Context ctx, String magnet, long size, List<?> probes,
                                          RouteRound round) throws Exception {
        if (ctx != null) sCtx = ctx;
        if (com.coretools.magnet.LiveTask.cancelled()) throw new IllegalStateException("cancelled");
        try { com.coretools.magnet.RouteStats.loadRecentFails(ctx); } catch (Throwable ignore) { }

        long t0 = System.currentTimeMillis();
        JSONObject out = new JSONObject();
        JSONArray keptArr = new JSONArray();
        JSONArray dropArr = new JSONArray();

        Class<?> pc = Class.forName("com.coretools.magnet.model.LineProbe");
        Field fLine = pc.getField("line");
        Field fHit = pc.getField("hit");
        Field fDetail = fieldOf(pc, "detail");
        Field fMs = fieldOf(pc, "probeMs");
        Field fSize = fieldOf(pc, "size");
        Field fUrls = fieldOf(pc, "urls");

        // 先全部读出来，顺便推断真实大小
        List<Cand> all = new ArrayList<Cand>();
        long maxProbeSize = 0;
        java.util.List<Long> probeSizes = new java.util.ArrayList<Long>();
        if (probes != null) {
            for (int i = 0; i < probes.size(); i++) {
                Object p = probes.get(i);
                if (p == null) continue;
                Cand c = new Cand();
                c.line = strOf(fLine, p);
                if (c.line.length() == 0) c.line = "?";
                c.hit = boolOf(fHit, p);
                c.detail = strOf(fDetail, p);
                c.probeMs = numOf(fMs, p);
                long ps = numOf(fSize, p);
                // 不能用最大值：p2sp / webseed 的索引有时会命中同名但完全不同的
                // 资源，返回 50GB 这种离谱 size，结果把 2GB 的种子判成"容量不足"，
                // pikpak(6G)/seedr(2G) 直接被 drop。取中位数更稳。
                if (ps > 0 && c.hit && RouteRound.Engine.known(c.line)) { probeSizes.add(ps); }
                c.url = firstUrl(fUrls, p);
                all.add(c);
            }
        }
        if (!probeSizes.isEmpty()) {
            java.util.Collections.sort(probeSizes);
            maxProbeSize = probeSizes.get(probeSizes.size() / 2);   // 中位数，抗离群值
        }
        // 优先用 .torrent 的真实大小：probe 报的 size 各引擎互相矛盾，
        // 会导致 pikpak(6G)/seedr(2G) 被误判成容量不足而丢弃。
        Log.i(TAG, "decide ENTER magnet=" + (magnet == null ? "null" : magnet.substring(0, Math.min(60, magnet.length()))));
        long realSize = 0;
        try {
            String hh0 = PikpakPick.hexOf(magnet);
            Log.i(TAG, "hex=" + hh0 + " len=" + (hh0 == null ? -1 : hh0.length()));
            if (hh0 != null && hh0.length() == 40) realSize = TorrentCache.realSizeOf(hh0);
        } catch (Throwable t) {
            Log.w(TAG, "realSizeOf fail " + t);
        }
        long effSize = realSize > 0 ? realSize : (size > 0 ? size : maxProbeSize);
        // 用户只选中了部分文件：只影响「本地直连/bt 线路」的容量判断（本地只落选中文件）。
        // 云盘线路（pikpak/seedr/torbox/terabox/cilizhai）依旧按整包算：
        // PikPak 官方帮助明确「不能只保存 torrent 里的部分文件，建任务前不能选文件」；
        // 实测选中 128MB 文件后 pikpak 仍回 space、seedr 回 not_enough_space。
        long pickSize = 0;
        try {
            if (Settings.partialPick()) {
                Settings.selectedNames(ctx);
                pickSize = Settings.selectedBytes();
                if (pickSize > 0) Log.i(TAG, "partialPick size: seed=" + effSize + " -> selected=" + pickSize);
            }
        } catch (Throwable ignore) { }

        // ⓪ 全局磁盘门槛：所有线路最终都写同一分区，不够就别开下（原来当成排序键，恒等无意义）
        long localBytes = pickSize > 0 ? pickSize : effSize;
        long usableAll = usableBytes();
        boolean diskTooLow = RouteRound.diskTooLow(localBytes, usableAll);

        // ⓪ 违规负缓存 → ① 死种 → ② 容量 → ③ 违规
        final String vHash;
        { String hh = ""; try { hh = PikpakPick.hexOf(magnet); } catch (Throwable ignore) { } vHash = hh; }
        List<Cand> live = new ArrayList<Cand>();
        for (int i = 0; i < all.size(); i++) {
            Cand c = all.get(i);
            JSONObject rec = new JSONObject();
            rec.put("line", c.line);
            if (!RouteRound.Engine.known(c.line)) {
                rec.put("drop", "未知线路或探测超时");
                dropArr.put(rec);
                continue;
            }
            // 云线路的“号池可用数”= 0（全部 denylist / 限流冷却 / 每日次数用完）时，
            // 这条线现在根本没有可用号：探路→下载必当场失败。直接淘汰，别让它进 kept。
            if (kindOf(c.line) == 1) {
                int pok = poolOk(ctx, c.line);
                if (pok == 0) {
                    // poolstatus 可能滞后（体检轮还没跑/上一轮误判），池文件里明明有号。
                    // 有号就放行交给试提交实测，别凭旧状态一票“无号可用”。
                    int rows = accountRows(ctx, c.line);
                    if (rows > 0) {
                        c.note = (c.note == null ? "" : c.note)
                                + "；池状态旧(0可用)，池文件有 " + rows + " 行，按试提交实测判定";
                    } else {
                        rec.put("drop", "无号可用（池内 0 可用）");
                        dropArr.put(rec);
                        continue;
                    }
                }
            }
            // 29.38：磁力宅只给单个视频文件（云端只列 1 个 "xxx.mkv" 条目）。
            // 用户多选文件时它只能下那一个 → 选路直接跳过它，交给能多文件的线路（BT/其它云线）。
            if ("cilizhai".equals(c.line)) {
                try {
                    int[] pks0 = com.coretools.magnet.Settings.selectedFiles();
                    if (pks0 != null && pks0.length > 1) {
                        rec.put("drop", "多文件选择：磁力宅只出单文件，跳过");
                        dropArr.put(rec);
                        continue;
                    }
                } catch (Throwable ignore) { }
            }
            if (vHash.length() == 40) {
                try {
                    if (RouteViolation.isBlocked(ctx, c.line, vHash)) {
                        rec.put("drop", "违规负缓存");
                        dropArr.put(rec);
                        continue;
                    }
                } catch (Throwable ignore) { }
            }

            if (!c.hit) {
                // p2sp 的「无内容 SHA1（索引未命中或节点不可达）」分不清是真没有还是暂时不可达，
                // 不能当死种丢掉：保留候选（排序压后）可重试。
                if ("p2sp".equals(c.line) && c.detail != null
                        && (c.detail.contains("无内容 SHA1") || c.detail.contains("索引未命中")
                            || c.detail.contains("不可达"))) {
                    c.note = (c.note == null ? "" : c.note)
                            + "P2SP 索引未命中或节点不可达（不确定，可重试，排序压后）";
                    c.limited = true;
                    live.add(c);
                    continue;
                }
                // 线路级判定：BT 无 peer 只说明本机 P2P 拿不到，跟云端能不能秒传无关
                String why = "bt".equals(c.line) ? "BT 无 peer（不影响云端）"
                        : (isDiskLine(c.line) ? "直连源不可用" : "云端不可用");
                // 把线路自己给的 detail 一并记下来，否则只看到「直连源不可用」
                // 根本分不清是解析失败、step1 无 SHA1、还是 step2 无 URL。
                if (c.detail != null && c.detail.length() > 0) why = why + " | " + c.detail;
                rec.put("drop", why);
                dropArr.put(rec);
                continue;
            }
            // 用户只勾了部分文件：整包源线路（webseed/p2sp）拿不到文件级直链，
            // 无法只下选中文件 → 直接排除，别假装能选。
            if (com.coretools.magnet.Settings.partialPick()
                    && ("webseed".equals(c.line) || "p2sp".equals(c.line))) {
                rec.put("drop", "该线路不支持只下选中文件");
                dropArr.put(rec);
                continue;
            }
            Cap cap = capOf(c.line);
            // 实测：pikpak 带 url.files 后云端只存选中文件（1 项 134933309 字节，下载 done/134MB），
            // 所以只有 pikpak 可以在部分选中时按选中大小算容量；其余云盘仍按整包。
            long needSize = ("pikpak".equals(c.line) || isDiskLine(c.line))
                    ? (pickSize > 0 ? pickSize : effSize) : effSize;
            if (needSize > 0 && cap.maxFree > 0 && needSize > cap.maxFree) {
                rec.put("drop", "容量不足(" + mb(cap.maxFree) + "MB < " + mb(needSize) + "MB)");
                dropArr.put(rec);
                continue;
            }
            if (isViolation(c.detail)) {
                rec.put("drop", "违规资源");
                dropArr.put(rec);
                continue;
            }

            // 哪些线路的 hit 是针对"这个种子"的？只有这三条直连/缓存线真探测了种子
            // p2sp 的 hit 只是"索引里有条目"，镜像可能已失效，不能算对种子的验证
            if ("webseed".equals(c.line)) {
                c.verified = true;
            }
            boolean noteAlive = false;
            try {
                if ("pikpak".equals(c.line) && doneCached(ctx, magnet)) {
                    // 这个种子在 pikpak 上有人离线完成过：种子确定活着且能复用，直接给最高优先
                    c.verified = true;
                    c.cloudDone = true;
                    noteAlive = true;
                }
            } catch (Throwable ignore) { }
            try { c.secRate = RouteStats.secRate(ctx, c.line); } catch (Throwable ignore) { }

            StringBuilder note = new StringBuilder(cap.note == null ? "" : cap.note);
            if (noteAlive) note.append("；该种子在 pikpak 已完成过（可直接复用）");
            if (!c.verified) note.append("；未针对种子验证（账号有效≠能下）");
            // 历史吞吐不再写进 note：那是旧任务的中位速度，不是这条磁力这次的速度，
            // 写上去会被当成“实测有速度”。本轮没测到就老实不写。
            if (effSize <= 0 && cap.maxFree > 0) {
                // 红队指出的致命点：大小未知就跳过容量 = 规则②失效。
                // 这里不再静默放行，而是标记 unknownSize，排序时压到「容量已验证」的后面。
                c.unknownSize = true;
                // 云盘线路在探测阶段不给直链，probeSizes 永远空，effSize 恒为 0。
                // 于是容量检查从来没生效过：seedr 免费 2GB 却去接 2GB+ 的种子，必现 413。
                // 保守策略：容量 < 5GB 的线路在大小未知时直接当"高风险"，排到最后。
                // 用户要求“所有线路都要试提交+参与选路”：大小未知时不丢线，只标 unknownSize 排序降级
                // （以前小容量线 <5GB 直接 drop → seedr 几乎永远不参与）
                note.append("；大小未知，容量未校验（排序降级）");
            }
            // 落盘线路要检查本地磁盘：0 不等于无限
            c.maxFree = cap.maxFree;
            if (diskTooLow) {
                c.diskLow = true;
                rec.put("drop", "本地磁盘不足");
                dropArr.put(rec);
                continue;
            }
            if (c.url.length() == 0) note.append("；无直链，不参与实测，按探测延迟回退");
            c.note = note.toString();
            live.add(c);
        }

        writeHud(ctx, "probe", all, live, null, t0, null);
        writeHud(ctx, "drop", all, live, dropArr, t0, null);
        // ④ 并行测速：全部候选同时起跑，2 秒后统一收表
        runSpeedTest(live);
        writeHud(ctx, "speed", all, live, dropArr, t0, null);
        // ④b 云盘试提交：probe 阶段拿不到直链，bps 恒为 0，规则①③完全没生效。
        //     调一次 add_torrent（只提交不下载，成功后立刻删）能同时得到：
        //       成功 = 非死种；失败含 copyright = 违规；失败含 quota = 容量
        //     提交耗时当作速度代理（越快说明这条线路对这个种子越"热"）。
        trialAll(ctx, magnet, live, dropArr);
        writeHud(ctx, "trial", all, live, dropArr, t0, null);
        // 云线真测速：试提交成功后等离线完成 → 直链 → Range 2MB → 实测 bps（并行，最晚 45s）
        try {
            java.util.List<Cand> cloud = new java.util.ArrayList<Cand>();
            for (int i = 0; i < live.size(); i++) {
                Cand c = live.get(i);
                if (c.bps == 0 && c.verified
                        && ("seedr".equals(c.line) || "torbox".equals(c.line))) cloud.add(c);
            }
            if (!cloud.isEmpty()) {
                final long[] bpsArr = new long[cloud.size()];
                final Context cctx = ctx;
                final String mg = magnet;
                Thread[] th = new Thread[cloud.size()];
                for (int i = 0; i < cloud.size(); i++) {
                    final int idx = i;
                    final Cand cc = cloud.get(i);
                    th[i] = new Thread(new Runnable() {
                        public void run() {
                            try {
                                // 实测窗口 40s：转存已完成的线几秒就能 Range 2MB 测到速度；
                                // 冷种 40s 测不到，等 90s 也一样测不到，反而白拖选路时间。
                                // 全零时有“不自动开下”闸兜底，不用靠长窗口抢救测速。
                                bpsArr[idx] = LineTrial.measureAfterTrial(cctx, cc.line, mg, 40000L);
                            } catch (Throwable ignore) { }
                        }
                    }, "measure-" + cc.line);
                    th[i].start();
                }
                long dl = System.currentTimeMillis() + 50000L;
                boolean cxl = false;
                for (int i = 0; i < th.length && !cxl; i++) {
                    while (System.currentTimeMillis() < dl) {
                        if (com.coretools.magnet.LiveTask.cancelled()) { cxl = true; break; }
                        if (!th[i].isAlive()) break;
                        long left = dl - System.currentTimeMillis();
                        try { th[i].join(Math.min(left > 0 ? left : 1L, 200L)); } catch (Throwable ignore) { }
                    }
                }
                for (int i = 0; i < cloud.size(); i++) {
                    if (bpsArr[i] > 0) {
                        Cand cc = cloud.get(i);
                        cc.bps = bpsArr[i];
                        cc.note = (cc.note == null ? "" : cc.note)
                                + "；直链实测 " + String.format(java.util.Locale.US, "%.1f", cc.bps / 1024.0 / 1024.0) + "MB/s";
                    }
                }
                writeHud(ctx, "speed", all, live, dropArr, t0, null);
            }
        } catch (Throwable ignore) { }
        // 其余云线（pikpak/terabox/cilizhai）测速是异步线程：等它们完成并收回实测 bps
        try {
            long dl2 = System.currentTimeMillis() + 50000L;
            while (System.currentTimeMillis() < dl2 && LineTrial.speedRunning()) {
                if (com.coretools.magnet.LiveTask.cancelled()) throw new IllegalStateException("cancelled");
                Thread.sleep(200L);
            }
            for (int i = 0; i < live.size(); i++) {
                Cand c = live.get(i);
                if (c.bps == 0) {
                    long b = LineTrial.lastSpeedSince(c.line, t0);
                    if (b > 0) {
                        c.bps = b;
                        c.note = (c.note == null ? "" : c.note)
                                + "；直链实测 " + String.format(java.util.Locale.US, "%.1f", b / 1024.0 / 1024.0) + "MB/s";
                    }
                }
            }
            writeHud(ctx, "speed", all, live, dropArr, t0, null);
        } catch (Throwable ignore) { }
        for (Object o : live) {
            try {
                java.lang.reflect.Field fl = o.getClass().getDeclaredField("line");
                fl.setAccessible(true);
                Object lineV = fl.get(o);
                java.lang.reflect.Field fb = o.getClass().getDeclaredField("bps");
                fb.setAccessible(true);
                long bpsV = ((Long) fb.get(o)).longValue();
                Log.i(TAG, "cand " + lineV + " bps=" + bpsV);
            } catch (Throwable ignore) { }
        }
        // 写 note 前再捞一次异步 bps（speedProbeTerabox 是线程，可能刚好在等待窗口之后才回来）
        for (int i = 0; i < live.size(); i++) {
            Cand c0 = live.get(i);
            if (c0.bps == 0) {
                long b0 = LineTrial.lastSpeedSince(c0.line, t0);
                if (b0 > 0) {
                    c0.bps = b0;
                    c0.note = (c0.note == null ? "" : c0.note) + "；直链实测 "
                            + String.format(java.util.Locale.US, "%.1f", b0 / 1024.0 / 1024.0) + "MB/s";
                }
            }
        }
        if (LiveTask.cancelled()) throw new IllegalStateException("cancelled");
        Collections.sort(live, CMP);
        boolean allZero = true;
        for (int i = 0; i < live.size(); i++) {
            if (live.get(i).bps > 0) { allZero = false; break; }
        }

        JSONArray speedArr = new JSONArray();
        for (int i = 0; i < live.size(); i++) {
            Cand c = live.get(i);
            String note = c.note;
            if (allZero && i == 0) note = note + "；全部无实测吞吐，按试提交/探测延迟回退";

            JSONObject k = new JSONObject();
            k.put("line", c.line);
            k.put("note", note);
            keptArr.put(k);

            JSONObject s = new JSONObject();
            s.put("line", c.line);
            s.put("bps", c.bps);
            speedArr.put(s);
        }

        // 一个"针对种子验证过"的候选都没有 = 这批线路全靠账号有效撑，死种风险高
        boolean anyVerified = false;
        boolean anySpeed = false;
        for (int i = 0; i < live.size(); i++) {
            if (live.get(i).verified) anyVerified = true;
            if (live.get(i).bps > 0) anySpeed = true;
        }
        // 「不确定」的 p2sp（!hit，无直链）只保留在 kept 里展示，不能真的被选中：
        // 它没有可用 URL，选中后会把 261B 的错误页/元数据当即完成，写出假记录。
        int pickIdx = -1;
        for (int i = 0; i < live.size(); i++) {
            Cand cc = live.get(i);
            if (!cc.hit || cc.diskLow || diskTooLow) continue;
            pickIdx = i; break;
        }
        // 全零实测时的决断（29.3 改回）：有“试提交 OK”（verified）的候选就选它开下——
        // 全零实测时的决断（29.6，权衡试提交后）：
        // 试提交 OK 只=“任务受理成功”，不代表能下（seedr/torbox 转存慢，选了就卡“准备中”）。
        // 全零=没有任何线路证明能下 → 优先选 BT（本地线，有进度/可换线），不选没速度的云线。
        // 没有 BT 候选时才退回 verified 云线；连 verified 都没有 → none。
        if (allZero && pickIdx >= 0) {
            // 29.61：优先“云端已完成过、可直接复用”的线（pikpak 离线完成过 = 秒下，比 bt 更确定）。
            // 之前全零一律回退 bt：种子第 1 轮在 pikpak 测到 0.8MB/s 被选中；取消后再解析，
            // pikpak 已“完成过”跳过直链测速 → speed=0 → 全零回退 bt。这是错的：云端有现成文件就该选它。
            int doneIdx = -1;
            for (int i = 0; i < live.size(); i++) {
                Cand cc = live.get(i);
                if (cc.cloudDone && cc.hit && !cc.diskLow && !diskTooLow) { doneIdx = i; break; }
            }
            if (doneIdx >= 0) { pickIdx = doneIdx; }
            else {
            int btIdx = -1;
            for (int i = 0; i < live.size(); i++) {
                Cand cc = live.get(i);
                if ("bt".equals(cc.line) && cc.hit && !cc.diskLow && !diskTooLow) { btIdx = i; break; }
            }
            if (btIdx >= 0) {
                pickIdx = btIdx;
            } else {
                boolean anyVerifiedPick = false;
                for (int i = 0; i < live.size(); i++) {
                    Cand cc = live.get(i);
                    if (cc.verified && cc.hit && !cc.diskLow && !diskTooLow) { anyVerifiedPick = true; break; }
                }
                if (!anyVerifiedPick) {
                    pickIdx = -1;
                    try {
                        JSONObject rec = new JSONObject();
                        rec.put("line", "无线路命中");
                        rec.put("drop", "全部线路本轮无实测速度且无试提交验证，不自动开下（可重试或手动选线）");
                        dropArr.put(rec);
                    } catch (Throwable ignore) { }
                }
            }
            }
        }
        String picked = pickIdx < 0 ? "none" : live.get(pickIdx).line;
        // 29.28：选路定完，把未选中的云线试提交任务清掉（pikpak 试测会 keep task/file 不删，最典型）。
        // 用磁力的 dn 当名字交给 CloudPurge 各线按名删（seedr/torbox/pikpak/terabox/cilizhai）。
        try {
            if (!"pikpak".equals(picked)) {
                try { com.coretools.magnet.LineTrial.cleanupPikpakTrial(ctx); }
                catch (Throwable ignore) { }
            }
            String dn0 = dnOfMagnet(magnet);
            if (dn0.length() >= 2) {
                // 29.31：原来只遍历 live（kept）→ 被 dropped 的线（pikpak 试提交 30s 未完成等）
                // 试提交任务从来没清 → 10 轮实测后 PikPak 6 个号还有 Sintel/Tears/Agent 残留。
                // 改成遍历 all（含 dropped），凡非 picked 的云线都按 dn 清一次（purgeByName 只删名字匹配的）。
                for (int i = 0; i < all.size(); i++) {
                    Cand cc0 = all.get(i);
                    if (cc0 == null || !isCloudLine(cc0.line) || cc0.line.equals(picked)) continue;
                    try { com.coretools.magnet.CloudPurge.purgeAsync(ctx, cc0.line, dn0); }
                    catch (Throwable ignore) { }
                }
            }
        } catch (Throwable ignore) { }
        long elapsed = System.currentTimeMillis() - t0;
        out.put("size", effSize);
        out.put("disk_too_low", diskTooLow);
        out.put("usable_bytes", usableAll);
        out.put("kept", keptArr);
        out.put("dropped", dropArr);
        out.put("speeds", speedArr);
        // 记下候选顺序（含 picked 在首位），供下载失败时换线
        try {
            java.util.List<String> order = new java.util.ArrayList<String>();
            if (pickIdx >= 0) order.add(live.get(pickIdx).line);
            for (int i = 0; i < live.size(); i++) {
                Cand cc = live.get(i);
                if (!cc.hit || cc.diskLow || diskTooLow) continue;
                String ln = cc.line;
                if (!order.contains(ln)) order.add(ln);
            }
            round.publish(order);
            String[] arr = order.toArray(new String[0]);
            lastRanked = arr;
            try {
                String h = PikpakPick.hexOf(magnet);
                if (h.length() == 40) {
                    RANKED.put(h, arr);
                    // 进程重启 RANKED 会丢 → 早先的 dropped 线路会被当候选再试一遍。
                    // 把“选路保留顺序”按磁力 hash 存一份，换线/恢复都只在这个顺序里换。
                    try {
                        if (sCtx != null) {
                            StringBuilder sb = new StringBuilder();
                            for (int k = 0; k < arr.length; k++) {
                                if (k > 0) sb.append(',');
                                sb.append(arr[k]);
                            }
                            sCtx.getSharedPreferences("routeorder", Context.MODE_PRIVATE)
                                    .edit().putString(h, sb.toString()).apply();
                        }
                    } catch (Throwable ignore) { }
                }
            } catch (Throwable ignore) { }
        } catch (Throwable ignore) { }
        writeHud(ctx, "pick", all, live, dropArr, t0, picked);
        out.put("picked", picked);
        // confidence 只认「实测到字节」(bps>0)；试提交成功(verified)≠实测速度。
        // 之前全 bps=0 也写 verified → 误导“选的是实测最快线路”。
        out.put("no_verified", !anySpeed && !live.isEmpty());
        out.put("confidence", anySpeed ? "verified" : (live.isEmpty() ? "none" : "unverified"));
        out.put("elapsed_ms", elapsed);
        if (!anyVerified && !live.isEmpty()) {
            Log.w(TAG, "no verified candidate: 全线路只看账号有效，可能死种");
        }
        // 丢弃原因一直是黑盒：只看到 dropped=4，不知道是哪 4 条、为什么。
        try {
            Log.i(TAG, "drop detail " + dropArr.toString());
        } catch (Throwable ignore) { }
        Log.i(TAG, "decide m=" + (magnet == null ? 0 : magnet.length()) + " size=" + effSize
                + " kept=" + live.size() + " dropped=" + dropArr.length()
                + " picked=" + picked + " in " + elapsed + "ms");
        return out;
    }

    /**
     * 并行跑完所有带直链的候选。串行版是 9×2s；这里是同一个 2 秒窗口 + 统一收尾，
     * 最坏情况也只多等一个连接超时。
     */
    /** 真实探测过程快照：每条线的状态（判死/试提交/测速/选中）逐阶段写 routehud.json，供 HUD 实时渲染。 */
    private static void writeHud(Context ctx, String stage, List<Cand> all, List<Cand> live,
                                 JSONArray dropArr, long t0, String picked) {
        try {
            if (ctx == null || all == null) return;
            long el = System.currentTimeMillis() - t0;
            try {
                synchronized (HUD_LOG) {
                    if ("probe".equals(stage)) {
                        HUD_LOG.append(String.format(java.util.Locale.US, "%d 线探测完成，保留 %d 条候选\n",
                                all.size(), live == null ? 0 : live.size()));
                    } else if ("drop".equals(stage)) {
                        HUD_LOG.append("过滤无效候选（" + (dropArr == null ? 0 : dropArr.length())
                                + " 条被淘汰）\n");
                    } else if ("speed".equals(stage)) {
                        HUD_LOG.append("实测测速中…\n");
                    } else if ("trial".equals(stage)) {
                        HUD_LOG.append("云盘试提交完成\n");
                    } else if ("pick".equals(stage)) {
                        HUD_LOG.append("选路完成：" + (picked == null ? "none" : picked) + "\n");
                    }
                }
            } catch (Throwable ignore) { }
            java.util.Map<String, String> dead = new java.util.HashMap<String, String>();
            java.util.Map<String, Cand> liveBy = new java.util.HashMap<String, Cand>();
            if (dropArr != null) {
                for (int i = 0; i < dropArr.length(); i++) {
                    JSONObject o = dropArr.optJSONObject(i);
                    if (o != null) dead.put(o.optString("line"), o.optString("drop"));
                }
            }
            if (live != null) for (int i = 0; i < live.size(); i++) liveBy.put(live.get(i).line, live.get(i));
            // pick 阶段补逐线结论：雷达节点只放短标签，完整原因看顶部日志框
            try {
                if ("pick".equals(stage)) {
                    synchronized (HUD_LOG) {
                        for (int i = 0; i < all.size(); i++) {
                            Cand a = all.get(i);
                            if (a == null || a.line == null) continue;
                            String why = dead.get(a.line);
                            if (why != null && why.length() > 0) {
                                String s = why;
                                if (s.length() > 44) s = s.substring(0, 44) + "…";
                                HUD_LOG.append("判死 " + a.line + "：" + s + "\n");
                            } else if (liveBy.containsKey(a.line)) {
                                Cand c = liveBy.get(a.line);
                                HUD_LOG.append("保留 " + a.line
                                        + (c.bps > 0 ? " 实测" : (c.verified ? " 试提交OK" : " 候选")) + "\n");
                            }
                        }
                    }
                }
            } catch (Throwable ignore) { }
            JSONObject h = new JSONObject();
            h.put("stage", stage);
            h.put("ts", System.currentTimeMillis());
            h.put("elapsed_ms", el);
            h.put("picked", picked == null ? "" : picked);
            h.put("probe_log", HUD_LOG.toString());
            JSONArray ls = new JSONArray();
            java.util.Set<String> seen = new java.util.HashSet<String>();
            for (int i = 0; i < all.size(); i++) {
                Cand a = all.get(i);
                if (a == null || a.line == null || !seen.add(a.line)) continue;
                JSONObject o = new JSONObject();
                o.put("line", a.line);
                Cand c = liveBy.get(a.line);
                if (dead.containsKey(a.line)) {
                    o.put("state", "dead");
                    o.put("why", dead.get(a.line));
                } else if (picked != null && picked.equals(a.line)) {
                    o.put("state", "picked");
                    o.put("bps", c == null ? 0 : c.bps);
                    o.put("trial_ms", c == null ? 0 : c.trialMs);
                } else if (c != null) {
                    o.put("state", c.bps > 0 ? "speed" : (c.verified ? "trial" : "alive"));
                    o.put("bps", c.bps);
                    o.put("trial_ms", c.trialMs);
                } else {
                    o.put("state", "probing");
                }
                ls.put(o);
            }
            if (picked != null && picked.length() > 0 && !"none".equals(picked) && !seen.contains(picked)) {
                JSONObject o = new JSONObject();
                o.put("line", picked);
                o.put("state", "picked");
                Cand c = liveBy.get(picked);
                o.put("bps", c == null ? 0 : c.bps);
                o.put("trial_ms", c == null ? 0 : c.trialMs);
                ls.put(o);
            }
            h.put("lines", ls);
            LiveTask.Run owner = LiveTask.cur();
            if (owner != null) {
                h.put("taskId", owner.key);
                owner.hud = h;
            }
            java.io.File tmp = java.io.File.createTempFile("routehud-", ".tmp", ctx.getFilesDir());
            try {
                try (java.io.FileOutputStream fo = new java.io.FileOutputStream(tmp)) {
                    fo.write(h.toString().getBytes("UTF-8"));
                }
                if (!tmp.renameTo(new java.io.File(ctx.getFilesDir(), "routehud.json"))) Log.w(TAG, "HUD 保存失败");
            } finally { if (tmp.exists()) tmp.delete(); }
        } catch (Throwable ignore) { }
    }

    /** 新任务启动时写初始快照：清掉上一条任务的旧路线图，否则雷达一弹出就显示
     *  上一条的“pikpak 30s 未完成”等旧结果，用户以为新任务几秒就被判死。 */
    public static void resetHud(Context ctx) {
        try {
            if (ctx == null) return;
            synchronized (HUD_LOG) { HUD_LOG.setLength(0); HUD_LOG.append("开始探测 9 条线路…\n"); }
            org.json.JSONObject h = new org.json.JSONObject();
            h.put("stage", "probe");
            h.put("ts", System.currentTimeMillis());
            h.put("elapsed_ms", 0);
            h.put("picked", "");
            h.put("probe_log", HUD_LOG.toString());
            org.json.JSONArray ls = new org.json.JSONArray();
            for (String id : RouteRound.Engine.ids()) {
                org.json.JSONObject o = new org.json.JSONObject();
                o.put("line", id);
                o.put("state", "probing");
                ls.put(o);
            }
            h.put("lines", ls);
            java.io.File f = new java.io.File(ctx.getFilesDir(), "routehud.json");
            java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
            fo.write(h.toString().getBytes("UTF-8"));
            fo.flush();
            fo.close();
        } catch (Throwable ignore) { }
    }

    private static void runSpeedTest(List<Cand> live) {
        List<Cand> testable = new ArrayList<Cand>();
        for (int i = 0; i < live.size(); i++) {
            Cand c = live.get(i);
            if (c.url.length() > 4) testable.add(c);
        }
        if (testable.isEmpty()) return;

        final CountDownLatch gate = new CountDownLatch(1);
        final AtomicLong deadline = new AtomicLong(System.currentTimeMillis() + READ_MS);
        int n = testable.size();
        ExecutorService pool = Executors.newFixedThreadPool(n, new SpeedThreadFactory());
        List<SpeedTask> tasks = new ArrayList<SpeedTask>(n);
        List<Future<Long>> futures = new ArrayList<Future<Long>>(n);

        try {
            for (int i = 0; i < n; i++) {
                SpeedTask t = new SpeedTask(testable.get(i).url, gate, deadline);
                tasks.add(t);
                futures.add(pool.submit(t));
            }
            gate.countDown();

            // 主线程总等待上限：2s 窗口 + 2s 收尾，绝不逐条累加
            long hardStop = System.currentTimeMillis() + READ_MS + 2000L;
            for (int i = 0; i < tasks.size(); i++) {
                SpeedTask t = tasks.get(i);
                Future<Long> f = futures.get(i);
                long bps = -1;
                try {
                    long left = hardStop - System.currentTimeMillis();
                    if (left < 1) left = 1;
                    Long v = f.get(left, TimeUnit.MILLISECONDS);
                    if (v != null) bps = v.longValue();
                } catch (Throwable th) {
                    if (th instanceof InterruptedException) Thread.interrupted();
                    f.cancel(true);
                    t.kill();
                }
                // 被取消/超时：用量到当前为止的字节数折算，不用 0 一棒打死
                if (bps < 0) bps = t.bpsNow();
                if (bps < 0) bps = 0;
                testable.get(i).bps = bps;
                if (tasks.get(i).ttfb > 0) testable.get(i).ttfb = tasks.get(i).ttfb;
            }
        } catch (Throwable th) {
            Log.w(TAG, "speed test " + th);
        } finally {
            gate.countDown();
            for (int i = 0; i < tasks.size(); i++) {
                try {
                    if (!futures.get(i).isDone()) {
                        futures.get(i).cancel(true);
                        tasks.get(i).kill();
                    }
                } catch (Throwable ignore) { }
            }
            pool.shutdownNow();
            try {
                pool.awaitTermination(3000L, TimeUnit.MILLISECONDS);
            } catch (Throwable ignore) { }
        }
    }

    // ---------- 反射 / 小工具 ----------

    private static Field fieldOf(Class<?> c, String name) {
        try {
            return c.getField(name);
        } catch (Throwable t) {
            return null;
        }
    }

    private static String strOf(Field f, Object o) {
        if (f == null || o == null) return "";
        try {
            Object v = f.get(o);
            return v == null ? "" : String.valueOf(v);
        } catch (Throwable t) {
            return "";
        }
    }

    private static boolean boolOf(Field f, Object o) {
        if (f == null || o == null) return false;
        try {
            Object v = f.get(o);
            return v instanceof Boolean && ((Boolean) v).booleanValue();
        } catch (Throwable t) {
            return false;
        }
    }

    private static long numOf(Field f, Object o) {
        if (f == null || o == null) return 0;
        try {
            Object v = f.get(o);
            return v instanceof Number ? ((Number) v).longValue() : 0;
        } catch (Throwable t) {
            return 0;
        }
    }

    /** urls 是 List<String>，取第一个非空项做测速地址。 */
    private static String firstUrl(Field f, Object o) {
        if (f == null || o == null) return "";
        try {
            Object v = f.get(o);
            if (v instanceof List) {
                List<?> l = (List<?>) v;
                for (int i = 0; i < l.size(); i++) {
                    Object u = l.get(i);
                    if (u == null) continue;
                    String s = String.valueOf(u).trim();
                    if (s.length() > 0) return s;
                }
            } else if (v instanceof String) {
                return ((String) v).trim();
            }
        } catch (Throwable ignore) { }
        return "";
    }

    private static long mb(long bytes) {
        return bytes / MB;
    }

    private static void closeQuietly(InputStream in) {
        if (in == null) return;
        try { in.close(); } catch (Throwable ignore) { }
    }

    /** 供 smali / RouteLab 用：只给探测结果的引用，返回选中那条的 LineProbe 对象。 */
    public static Object pick(java.util.List<?> probes) {
        return pick(probes, null, null);
    }

    public static Object pick(java.util.List<?> probes, Context ctx) {
        return pick(probes, ctx, null);
    }

    /** 主入口：必须带 Context 和 magnet —— magnet 为空会导致 RANKED 写不进去、csvOf 永远回退全局。 */
    public static Object pick(java.util.List<?> probes, Context ctx, String magnet) {
        try {
            SubmitLog.log("pick start probes=" + (probes == null ? -1 : probes.size()) + " magnet=" + SubmitLog.shortOf(magnet));
            org.json.JSONObject r = decide(ctx, magnet, 0L, probes);
            if (LiveTask.cur() != null) r.put("taskId", LiveTask.cur().key);
            logRow(ctx, r);
            // 磁盘不够就别开下（全局门槛，之前只输出没人用）
            if (r.optBoolean("disk_too_low", false)) {
                Log.w(TAG, "disk too low, refuse to start: usable=" + r.optLong("usable_bytes"));
                return null;
            }
            String picked = r.optString("picked", "none");
            // 诊断：picked 与实际 probe 列表对不上时，这里能一眼看出来
            StringBuilder sb = new StringBuilder();
            for (Object p : probes) {
                String ln = lineOf(p);
                sb.append(ln.length() == 0 ? "<反射失败>" : ln).append(' ');
            }
            Log.i(TAG, "pick picked=" + picked + " in " + r.optLong("elapsed_ms")
                    + "ms probes=[" + sb.toString().trim() + "]");
            // 原来是 logRow(null, r)：ctx=null 时写到 /data/local/tmp，
            // 而 App 的 uid 没权限写那里，导致选路记录全部丢失（0 字节）。
            // 只允许本轮决策命中的探针；不重新启用被过滤掉的 BT 或其他线路。
            if (!"none".equals(picked)) {
                for (Object p : probes) {
                    if (p != null && picked.equals(lineOf(p)) && boolOf(p.getClass().getField("hit"), p)) return p;
                }
            }
            return null;
        } catch (Throwable t) {
            Log.w(TAG, "pick fallback " + t);
            try {
                Object router = Class.forName("com.coretools.magnet.engine.MagnetRouter")
                        .getConstructor().newInstance();
                // 不再回退到 MagnetRouter.pickBest：它的 PRIORITY 是"直连优先"，与本版"云端优先"相反
                return null;
            } catch (Throwable t2) { return null; }
        }
    }

    /** 落盘一行（A/B 对比用）。 */
    public static synchronized void logRow(Context ctx, org.json.JSONObject row) {
        try {
            if (ctx == null) return;
            java.io.File dir = ctx.getFilesDir();
            java.io.File log = new java.io.File(dir, "routeselect2.jsonl");
            if (log.length() > 1024 * 1024 && !log.renameTo(new java.io.File(dir, "routeselect2.jsonl.1"))) return;
            try (java.io.FileOutputStream fo = new java.io.FileOutputStream(log, true)) {
                fo.write((row.toString() + "\n").getBytes("UTF-8"));
            }
        } catch (Throwable ignore) { }
    }

    /** hasDoneTask 结果缓存：同一 hash 10 分钟内只查一次（8 个号各查一次太贵）。 */
    private static final java.util.Map<String, Boolean> DONE_CACHE =
            new java.util.concurrent.ConcurrentHashMap<String, Boolean>();
    private static final java.util.Map<String, Long> DONE_TS =
            new java.util.concurrent.ConcurrentHashMap<String, Long>();
    private static final long DONE_TTL = 10 * 60 * 1000L;

    /**
     * 只读缓存，不阻塞选路。
     *
     * <p>实测 hasDoneTask 要串行查号（每号一次 HTTP），放在选路主路径上会把决定拖到 17-19 秒。
     * 改成：本次只用缓存值（miss 当 false），后台线程异步预热，下一次选同一个种子就能命中。</p>
     */
    /** 候选顺序的逗号串，给 DownloadService 的换线用。 */
    /** 完整候选（含直连和 BT）：换线时必须用它，不能用 decide 后的 kept，否则 BT 永远到不了。 */
    /**
     * 换线用的完整候选：decide 的 kept + 追加直连/BT。
     *
     * <p>只补 webseed/p2sp/bt —— 这四条被 decide 丢掉通常只是"当前探测没命中"，
     * 换线时值得再试一次。而云端线被 drop 是「容量不足/违规」，补回纯属白试
     * （红队审计：并集等于 FULL_ORDER，集合层面零修复）。</p>
     */
    public static String fullCsvOf(String magnet) {
        String cached = csvOf(magnet);
        if (cached == null || cached.length() == 0) return FULL_ORDER;
        StringBuilder sb = new StringBuilder(cached);
        // 不再把选路已丢弃的 webseed/p2sp/bt 追加回候选：它们要么无源（webseed 404 / p2sp 无镜像），
        // 要么容量不够（seedr 2GB 上限丢掉的），捡回来只会白跑一轮。真没候选时 csvOf 已兜底 FULL_ORDER。
        // 正在跑的那条线必须在候选里：重排/重算后排名表可能没有它，
        // RetryPlan.next() 找不到就 return null，换线链会断（实测 candidates 没 pikpak）。
        String cur = RetryPlan.current;
        if (cur != null && cur.length() > 0
                && ("," + sb.toString() + ",").indexOf("," + cur + ",") < 0) {
            sb.insert(0, cur + ",");
        }
        return sb.toString();
    }

    // xunlei 是 P2SP 正式线：实测 4.83MB/s，比纯 BT（0.2-2MB/s）快一个量级。
    // 放在云盘之后、webseed/p2sp/bt 之前：云盘转存最快，其次是迅雷 P2SP。
    private static final String FULL_ORDER =
            "pikpak,terabox,torbox,seedr,cilizhai,xunlei,webseed,p2sp,bt";

    /** 按磁力取候选顺序（多任务并发时用这个，避免串任务）。 */
    public static String csvOf(String magnet) {
        try {
            String h = PikpakPick.hexOf(magnet);
            String[] arr = RANKED.get(h);
            if (arr != null && arr.length > 0) {
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < arr.length; i++) {
                    if (i > 0) sb.append(',');
                    sb.append(arr[i]);
                }
                return sb.toString();
            }
            try {
                android.content.Context c = sCtx != null ? sCtx
                        : com.coretools.magnet.LiveTask.appCtx;
                if (c != null && h != null && h.length() == 40) {
                    String saved = c.getSharedPreferences("routeorder", Context.MODE_PRIVATE)
                            .getString(h, "");
                    if (saved != null && saved.length() > 0) return saved;
                }
            } catch (Throwable ignore) { }
        } catch (Throwable ignore) { }
        return rankedCsv();
    }

    public static String rankedCsv() {
        try {
            String[] arr = lastRanked;
            if (arr == null || arr.length == 0) {
                // 没走过 decide（例如强制指定线路）时，用 PRIORITY 兜底，
                // 否则服务端收到空串会把候选清掉，换线直接失效。
                return FULL_ORDER;
            }
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < arr.length; i++) {
                if (i > 0) sb.append(',');
                sb.append(arr[i]);
            }
            return sb.toString();
        } catch (Throwable t) { return ""; }
    }

    private static boolean doneCached(Context ctx, final String magnet) {
        try {
            final Context fc = ctx;   // 子线程里 ThreadLocal 是空的，必须闭包捕获
            final String h = PikpakPick.hexOf(magnet);
            Long ts = DONE_TS.get(h);
            if (ts != null && System.currentTimeMillis() - ts < DONE_TTL) {
                Boolean v = DONE_CACHE.get(h);
                if (v != null) return v;
            }
            if (!INFLIGHT.containsKey(h)) {
                INFLIGHT.put(h, Boolean.TRUE);
                new Thread(new Runnable() {
                    public void run() {
                        try {
                            boolean v = PikpakPick.hasDoneTask(fc, magnet);
                            DONE_CACHE.put(h, v);
                            DONE_TS.put(h, System.currentTimeMillis());
                        } catch (Throwable ignore) {
                        } finally {
                            INFLIGHT.remove(h);
                        }
                    }
                }, "done-prefetch").start();
            }
        } catch (Throwable ignore) { }
        return false;
    }

    private static final java.util.Map<String, Boolean> INFLIGHT =
            new java.util.concurrent.ConcurrentHashMap<String, Boolean>();


    /**
     * 线路类型：0=云端（有服务端缓存，秒传成功即完整）、1=直连（webseed/p2sp）、2=BT。
     * 用户要求：先试云端，云端都下不了才用纯 BT —— 因为移动网络下 BT 基本没速度。
     */
    private static int kindOf(String line) {
        // 全部线路都是 0 实测时，不再优先云盘（它们只是“试提交 OK”，实测常常 0 B/s、
        // 等几分钟转存还失败：seedr 450ms 试提交 → 选中后一直 0 速度）。
        // 此时优先本地/直连线路（xunlei/p2sp/webseed/bt），云盘垫后。
        if (line == null) return 2;
        if ("pikpak".equals(line) || "terabox".equals(line) || "torbox".equals(line)
                || "seedr".equals(line) || "cilizhai".equals(line)) return 1;
        return 0;
    }

    /** 这些线路最终写手机磁盘，容量等于本地可用空间。 */
    private static boolean isDiskLine(String line) {
        return "bt".equals(line) || "webseed".equals(line) || "p2sp".equals(line) || "xunlei".equals(line);
    }

    private static long usableBytes() {
        try {
            File f = android.os.Environment.getExternalStorageDirectory();
            if (f == null || !f.exists()) f = new File("/data");
            return f.getUsableSpace();
        } catch (Throwable t) { return 0; }
    }

    /** 与 MagnetRouter.PRIORITY 一致的回退顺序。 */
    private static final String[] PRIORITY = {
            "terabox", "pikpak", "torbox", "seedr", "cilizhai",
            "webseed", "p2sp", "bt"};

    private static int rankOf(String line) {
        for (int i = 0; i < PRIORITY.length; i++) if (PRIORITY[i].equals(line)) return i;
        return PRIORITY.length;
    }

    /** 读取 poolstatus.json 里该线路的“可用数”（"ok|target|total|dead" 的第一位）；-1=读不到。 */
    private static int poolOk(android.content.Context ctx, String line) {
        try {
            if (ctx == null) return -1;
            java.io.File f = new java.io.File(ctx.getFilesDir(), "poolstatus.json");
            if (!f.exists()) return -1;
            byte[] b = new byte[(int) Math.min(f.length(), 8192)];
            java.io.FileInputStream in = new java.io.FileInputStream(f);
            int off = 0, n;
            while (off < b.length && (n = in.read(b, off, b.length - off)) > 0) off += n;
            in.close();
            org.json.JSONObject j = new org.json.JSONObject(new String(b, 0, off, "UTF-8"));
            String v = j.optString(line, "");
            if (v.length() == 0) return -1;
            return Integer.parseInt(v.split("\\|")[0].trim());
        } catch (Throwable t) { return -1; }
    }

    /** 池文件里的账号行数：poolstatus 滞后时的兜底证据（有号就交给试提交实测）。 */
    private static int accountRows(android.content.Context ctx, String line) {
        try {
            if (ctx == null) return 0;
            java.io.File dir = new java.io.File(ctx.getFilesDir(), "accounts");
            java.io.File f = new java.io.File(dir, line + "_accounts.jsonl");
            if (!f.isFile()) {
                // cilizhai 的下载链读 txt；txt 存在就算有号
                java.io.File txt = new java.io.File(dir, line + "_token.txt");
                return (txt.isFile() && txt.length() > 4) ? 1 : 0;
            }
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            int n = 0;
            String s;
            while ((s = br.readLine()) != null) if (s.trim().length() > 4) n++;
            br.close();
            return n;
        } catch (Throwable t) { return 0; }
    }

    private static String lineOf(Object p) {
        try {
            Object v = p.getClass().getField("line").get(p);
            return v == null ? "" : String.valueOf(v);
        } catch (Throwable t) {
            try {
                Object v = p.getClass().getField("name").get(p);
                return v == null ? "" : String.valueOf(v);
            } catch (Throwable t2) { return ""; }
        }
    }
}
