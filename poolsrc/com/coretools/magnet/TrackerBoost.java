package com.coretools.magnet;

import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.HashSet;

/**
 * 用官方 libtorrent4j 的公开 API 给已建好的 torrent 补 tracker。
 *
 * 全程反射（poolsrc 编译时没有 libtorrent4j 的 classpath）：
 *   BtSession.sm -> SessionManager.find(Sha1Hash) -> TorrentHandle
 *   -> addTracker(AnnounceEntry) * N -> resume() -> forceReannounce()
 *
 * 不拼进 magnet URI（会膨胀到十几 KB），也不塞 add_torrent_params
 * （p.setTrackers() 会让 async_add_torrent 卡死，实测过）。
 */
public final class TrackerBoost {

    private static final java.util.WeakHashMap<Object, HashSet<String>> DONE = new java.util.WeakHashMap<>();

    /** 新任务开始前清掉去重缓存，否则同一磁力重下时 tracker 不会再注入（没 peer）。 */
    public static void reset() {
        synchronized (DONE) { DONE.clear(); }
    }

    /** BtSession.addMagnet 成功后调用；内部起后台线程等 torrent 建好再补。 */
    public static void onAdded(final Object btSession, final String magnet) {
        if (btSession == null || magnet == null) return;
        final String infohash = hashOf(magnet);
        if (infohash == null) return;
        synchronized (DONE) {
            HashSet<String> hashes = DONE.get(btSession);
            if (hashes == null) { hashes = new HashSet<>(); DONE.put(btSession, hashes); }
            if (!hashes.add(infohash)) return;
        }
        Thread t = new Thread(new Runnable() {
            @Override public void run() {
                try {
                    attach(btSession, infohash);
                } catch (Throwable e) {
                    android.util.Log.i("TrackerBoost", "attach 失败 " + e);
                }
            }
        }, "tracker-boost");
        t.setDaemon(true);
        t.start();
    }

    /** 从 magnet 里取出 40 位 hex infohash。 */
    static String hashOf(String magnet) {
        if (magnet == null) return null;
        int i = magnet.toLowerCase().indexOf("btih:");
        if (i < 0) return null;
        String h = magnet.substring(i + 5);
        int end = h.indexOf('&');
        if (end >= 0) h = h.substring(0, end);
        h = h.trim().toLowerCase();
        return h.length() == 40 ? h : null;
    }

    private static void attach(Object btSession, String infohash) throws Exception {
        Field f = btSession.getClass().getDeclaredField("sm");
        f.setAccessible(true);
        Object sm = f.get(btSession);
        if (sm == null) {
            android.util.Log.i("TrackerBoost", "sm 为空");
            return;
        }

        Class<?> cSha1 = Class.forName("org.libtorrent4j.Sha1Hash");
        Object hash = cSha1.getMethod("parseHex", String.class).invoke(null, infohash);
        Method find = sm.getClass().getMethod("find", cSha1);

        Class<?> cHandle = Class.forName("org.libtorrent4j.TorrentHandle");
        Method is_valid = cHandle.getMethod("isValid");
        Class<?> cEntry = Class.forName("org.libtorrent4j.AnnounceEntry");
        Constructor<?> entryCtor = cEntry.getConstructor(String.class);
        Method addTracker = cHandle.getMethod("addTracker", cEntry);
        Method reannounce = cHandle.getMethod("forceReannounce");

        Object handle = null;
        for (int i = 0; i < 240; i++) {
            handle = find.invoke(sm, hash);
            if (handle != null && Boolean.TRUE.equals(is_valid.invoke(handle))) break;
            handle = null;
            Thread.sleep(500);
        }
        if (handle == null) {
            android.util.Log.i("TrackerBoost", "torrent 未出现，放弃补 tracker");
            return;
        }

        android.util.Log.i("TrackerBoost", "torrent 已就绪，开始补 tracker");
        int ok = 0, fail = 0;
        for (String url : Trackers.ALL) {
            try {
                addTracker.invoke(handle, entryCtor.newInstance(url));
                ok++;
            } catch (Throwable e) {
                fail++;
            }
        }
        try {
            cHandle.getMethod("resume").invoke(handle);
            android.util.Log.i("TrackerBoost", "已 resume");
        } catch (Throwable e) {
            android.util.Log.i("TrackerBoost", "resume 失败 " + e);
        }
        try { reannounce.invoke(handle); } catch (Throwable ignore) { }
        android.util.Log.i("TrackerBoost", "tracker 注入完成 ok=" + ok + " fail=" + fail);

        // 注入 != 生效：等 announce 跑几轮后回读每条 tracker 的真实结果
        probeTrackers(handle, cHandle, btSession);
    }

    /** 回读 torrent 上真实挂着的 tracker，按 announce 结果分类统计。 */
    private static void probeTrackers(final Object handle, final Class<?> cHandle,
                                      final Object btSession) {
        Thread t = new Thread(new Runnable() {
            @Override public void run() {
                try {
                    Method trackersM = cHandle.getMethod("trackers");
                    for (int round = 0; round < 6; round++) {
                        Thread.sleep(15000);
                        java.util.List<?> list = (java.util.List<?>) trackersM.invoke(handle);
                        int n = list == null ? 0 : list.size();
                        int working = 0, failed = 0, updating = 0, never = 0, responded = 0;
                        StringBuilder sample = new StringBuilder();
                        if (list != null) {
                            for (Object ae : list) {
                                try {
                                    java.util.List<?> eps = (java.util.List<?>)
                                            ae.getClass().getMethod("endpoints").invoke(ae);
                                    if (eps == null || eps.isEmpty()) { never++; continue; }
                                    Object ep = eps.get(0);
                                    Object ih = ep.getClass().getMethod("infohashV1").invoke(ep);
                                    if (ih == null) { never++; continue; }
                                    String msg = String.valueOf(
                                            ih.getClass().getMethod("message").invoke(ih));
                                    int fails = ((Number) ih.getClass().getMethod("fails").invoke(ih)).intValue();
                                    boolean wk = Boolean.TRUE.equals(
                                            ih.getClass().getMethod("isWorking").invoke(ih));
                                    boolean up = Boolean.TRUE.equals(
                                            ih.getClass().getMethod("updating").invoke(ih));
                                    if (up) updating++;
                                    boolean hasMsg = msg != null && msg.length() > 0
                                            && !"null".equals(msg);
                                    if (hasMsg) responded++;
                                    if (wk && fails == 0) working++;
                                    else if (fails > 0) failed++;
                                    if (fails == 0 && msg != null && msg.length() > 0
                                            && msg.length() < 40 && sample.length() < 70) {
                                        sample.append(msg).append(" | ");
                                    }
                                } catch (Throwable ignore) { }
                            }
                        }
                        android.util.Log.i("TrackerBoost", "探针#" + (round + 1)
                                + " 总数=" + n + " 工作=" + working + " 失败=" + failed
                                + " 进行中=" + updating + " 无端点=" + never
                                + " 有响应=" + responded
                                + " peers=" + peersOf(handle, cHandle, btSession)
                                + (sample.length() > 0 ? " msg=" + sample : ""));
                    }
                } catch (Throwable e) {
                    android.util.Log.i("TrackerBoost", "探针失败 " + e);
                }
            }
        }, "tracker-probe");
        t.setDaemon(true);
        t.start();
    }

    /** 读 torrent 当前的 peer/seed 数（区分「列表空」和「连不上」）。 */
    private static String peersOf(Object handle, Class<?> cHandle, Object btSession) {
        long dht = -1;
        try {
            dht = ((Number) btSession.getClass().getMethod("dhtNodes").invoke(btSession)).longValue();
        } catch (Throwable ignore) { }
        try {
            Object st = cHandle.getMethod("status").invoke(handle);
            if (st == null) return "dht=" + dht + " s=null";
            int np = ((Number) st.getClass().getMethod("numPeers").invoke(st)).intValue();
            int ns = ((Number) st.getClass().getMethod("numSeeds").invoke(st)).intValue();
            int lp = ((Number) st.getClass().getMethod("listPeers").invoke(st)).intValue();
            return "dht=" + dht + " seed=" + ns + "/peer=" + np + "/已知=" + lp;
        } catch (Throwable e) {
            return "dht=" + dht + " 读失败 " + e.getClass().getSimpleName();
        }
    }

    private TrackerBoost() { }
}
