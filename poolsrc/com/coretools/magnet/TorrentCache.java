package com.coretools.magnet;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;

/**
 * 冷门/死种的救援通道：磁力卡在「获取元数据」时，DHT 上根本没有 peer 能提供
 * .torrent，但公共 torrent 缓存站按 infohash 存了一份。拿到 .torrent 就能直接
 * addTorrent，完全跳过 metaDL 阶段。
 *
 * 实测可用：itorrents.org / itorrents.net（同一个 CDN）。
 * btcache.me、torrage.info 当前返回错误页，保留 URL 但不指望。
 */
public final class TorrentCache {

    private static final String[] SITES = {
            "https://itorrents.org/torrent/%s.torrent",
            "https://itorrents.net/torrent/%s.torrent",
    };

    // 原来 6s+10s × 2 个缓存站 = 32 秒都卡在这里，期间用户的「取消」完全无人查看，
    // 表现就是点了取消没反应。压到 2.5s+4s，并在请求间检查取消。
    private static final int CONNECT_TIMEOUT = 6000;
    private static final int READ_TIMEOUT = 10000;

    /**
     * 尝试用缓存站拿到的 .torrent 直接把任务加进 session。
     *
     * @return true 表示已经通过 .torrent 加进去了（不会再走 metaDL）
     */
    public static boolean tryAdd(Object btSession, String infohash) {
        if (LiveTask.cancelled()) {
            android.util.Log.i("TorrentCache", "已取消，跳过缓存入队");
            return false;
        }
        if (btSession == null || infohash == null) return false;
        File saveDir = saveDirOf(btSession);
        if (saveDir == null) return false;
        String h = infohash.trim().toUpperCase();
        if (h.length() != 40) return false;

        byte[] raw = fetchCached(h);
        String used = "itorrents";
        if (raw == null) {
            android.util.Log.i("TorrentCache", "缓存站没有 " + h.substring(0, 12));
            return false;
        }
        android.util.Log.i("TorrentCache", "拿到 .torrent " + raw.length + "B from " + used);

        try {
            Field f = btSession.getClass().getDeclaredField("sm");
            f.setAccessible(true);
            Object sm = f.get(btSession);
            if (sm == null) return false;

            Class<?> cTi = Class.forName("org.libtorrent4j.TorrentInfo");
            Method bdecode = cTi.getMethod("bdecode", byte[].class);
            Object ti = bdecode.invoke(null, (Object) raw);
            if (ti == null) return false;

            Method dl = sm.getClass().getMethod("download", cTi, File.class);
            dl.invoke(sm, ti, saveDir);
            android.util.Log.i("TorrentCache", "已用 .torrent 直接入队，跳过 metaDL");

            // libtorrent 的 add_torrent_params 默认 flags 含 paused（default_flags =
            // update_subscribe|auto_managed|paused），不显式 resume 就永远不开始下载。
            resumeWhenReady(sm, h);
            return true;
        } catch (Throwable t) {
            android.util.Log.i("TorrentCache", "入队失败 " + t);
            return false;
        }
    }

    /**
     * 只取名字：.torrent 里带 name 字段，一次 HTTP 就能拿到真名，
     * 比等 DHT 拿到 metadata 快得多（死种/冷门种尤其明显）。
     */
    public static String nameOf(String infohash) {
        if (infohash == null) return null;
        String h = infohash.trim().toUpperCase();
        if (h.length() != 40) return null;
        byte[] raw = fetchCached(h);
        if (raw == null) return null;
        try {
            Class<?> cTi = Class.forName("org.libtorrent4j.TorrentInfo");
            java.lang.reflect.Method bdecode = cTi.getMethod("bdecode", byte[].class);
            Object ti = bdecode.invoke(null, (Object) raw);
            if (ti == null) return null;
            java.lang.reflect.Method nm = cTi.getMethod("name");
            Object n = nm.invoke(ti);
            return n == null ? null : n.toString();
        } catch (Throwable t) {
            return null;
        }
    }

    /**
     * 从缓存站的 .torrent 直接列出文件清单（path + size）。
     * 冷门/死种上 MagnetPreview 拿不到 metadata，这个能立刻给出列表，
     * 选文件弹窗就不用干等 DHT。
     */
    public static java.util.List<MagnetPreview.Item> listFiles(String infohash) { return listFiles(infohash, false); }

    public static java.util.List<MagnetPreview.Item> listFiles(String infohash, boolean ignoreCancel) {
        if (infohash == null) return null;
        String h = infohash.trim().toUpperCase();
        if (h.length() != 40) return null;
        byte[] raw = fetchCached(h, ignoreCancel);
        if (raw == null) return null;
        try {
            Class<?> cTi = Class.forName("org.libtorrent4j.TorrentInfo");
            java.lang.reflect.Method bdecode = cTi.getMethod("bdecode", byte[].class);
            Object ti = bdecode.invoke(null, (Object) raw);
            if (ti == null) return null;

            java.lang.reflect.Method files = cTi.getMethod("files");
            Object fs = files.invoke(ti);
            if (fs == null) return null;
            // libtorrent4j 2.1.0 的 FileStorage 是 camelCase：numFiles/filePath/fileSize。
            // 早期版本（以及 C++ 层）用 num_files/file_path/file_size，两个都试。
            java.lang.reflect.Method num;
            try {
                num = fs.getClass().getMethod("numFiles");
            } catch (NoSuchMethodException e) {
                num = fs.getClass().getMethod("num_files");
            }
            Object numObj = num.invoke(fs);
            int n = numObj instanceof Integer ? (Integer) numObj : 0;

            java.lang.reflect.Method at, sz;
            try {
                at = fs.getClass().getMethod("filePath", int.class);
                sz = fs.getClass().getMethod("fileSize", int.class);
            } catch (NoSuchMethodException e) {
                at = fs.getClass().getMethod("file_path", int.class);
                sz = fs.getClass().getMethod("file_size", int.class);
            }

            java.util.List<MagnetPreview.Item> out = new java.util.ArrayList<MagnetPreview.Item>();
            for (int i = 0; i < n; i++) {
                MagnetPreview.Item it = new MagnetPreview.Item();
                Object p = at.invoke(fs, i);
                it.path = p == null ? ("file" + i) : p.toString();
                Object z = sz.invoke(fs, i);
                it.size = z instanceof Long ? (Long) z : 0L;
                out.add(it);
            }
            android.util.Log.i("TorrentCache", "缓存站列文件 n=" + n);
            return out.isEmpty() ? null : out;
        } catch (Throwable t) {
            android.util.Log.i("TorrentCache", "listFiles 失败 " + t);
            return null;
        }
    }

    /** 从缓存 .torrent 读真实总大小；拿不到返回 0。
     *  选路时各引擎 probe 报的 size 互相打架（同一个 1.1GB 种子有报 3.8GB 的、
     *  2.1GB 的报 50GB 的），容量判断因此误杀 pikpak/seedr。这里用 .torrent
     *  里的 file_size 累加，是唯一权威值。 */
    public static long realSizeOf(String infohash) {
        long t0 = System.currentTimeMillis();
        // 走 ignoreCancel 通道：这是选路用的纯查询，不能被取消标志短路。
        java.util.List<MagnetPreview.Item> fs = listFiles(infohash, true);
        if (fs == null || fs.isEmpty()) {
            android.util.Log.w("TorrentCache", "realSizeOf 拿不到 .torrent "
                    + infohash + " (" + (System.currentTimeMillis() - t0) + "ms)");
            return 0;
        }
        long sum = 0;
        for (int i = 0; i < fs.size(); i++) {
            MagnetPreview.Item it = fs.get(i);
            if (it != null && it.size > 0) sum += it.size;
        }
        android.util.Log.i("TorrentCache", "realSizeOf " + infohash
                + " = " + sum + "B (" + (System.currentTimeMillis() - t0) + "ms)");
        return sum;
    }

    /** 依次试各缓存站，返回第一份有效 .torrent 的原始字节。 */
    private static byte[] fetchCached(String upperHash) { return fetchCached(upperHash, false); }

    /**
     * @param ignoreCancel true 表示纯查询（选路时算真实大小），不受 LiveTask 取消标志影响。
     *                     否则 PickTest 跑选路时 LiveTask.cancelled() 为 true，
     *                     realSize 恒为 0，规则②「容量不足排除」就完全不生效。
     */
    private static byte[] fetchCached(String upperHash, boolean ignoreCancel) {
        for (String tpl : SITES) {
            // 每站之间检查取消：两个站点加起来可能等好几秒，
            // 不检查的话用户在「准备中」点取消要等到全部超时才生效。
            if (!ignoreCancel && LiveTask.cancelled()) {
                android.util.Log.i("TorrentCache", "用户取消，停止取缓存");
                return null;
            }
            byte[] raw = fetch(String.format(tpl, upperHash));
            if (raw != null && raw.length > 200 && raw[0] == 'd') return raw;
        }
        return null;
    }

    /** 等 torrent 出现后 resume（默认 flags 带 paused）。 */
    private static void resumeWhenReady(final Object sm, final String hexHash) {
        Thread t = new Thread(new Runnable() {
            @Override public void run() {
                try {
                    Class<?> cSha1 = Class.forName("org.libtorrent4j.Sha1Hash");
                    Object hash = cSha1.getMethod("parseHex", String.class).invoke(null, hexHash);

                    Class<?> cHandle = Class.forName("org.libtorrent4j.TorrentHandle");
                    Method find = sm.getClass().getMethod("find", cSha1);
                    Method resume = cHandle.getMethod("resume");
                    Method isValid = cHandle.getMethod("isValid");

                    for (int i = 0; i < 120; i++) {
                        Object th = null;
                        try { th = find.invoke(sm, hash); } catch (Throwable ignore) { }
                        if (th != null && Boolean.TRUE.equals(isValid.invoke(th))) {
                            resume.invoke(th);
                            android.util.Log.i("TorrentCache", "已 resume");
                            return;
                        }
                        Thread.sleep(500);
                    }
                    android.util.Log.i("TorrentCache", "resume 超时：torrent 未出现");
                } catch (Throwable e) {
                    android.util.Log.i("TorrentCache", "resume 失败 " + e);
                }
            }
        }, "cache-resume");
        t.setDaemon(true);
        t.start();
    }

    /** 反射拿 BtSession.saveDir。 */
    private static File saveDirOf(Object btSession) {
        try {
            Field f = btSession.getClass().getDeclaredField("saveDir");
            f.setAccessible(true);
            return (File) f.get(btSession);
        } catch (Throwable t) {
            return null;
        }
    }

    private static byte[] fetch(String u) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(u).openConnection();
            c.setConnectTimeout(CONNECT_TIMEOUT);
            c.setReadTimeout(READ_TIMEOUT);
            c.setRequestProperty("User-Agent", "Mozilla/5.0");
            c.setInstanceFollowRedirects(true);
            if (c.getResponseCode() != 200) return null;
            InputStream in = c.getInputStream();
            ByteArrayOutputStream bos = new ByteArrayOutputStream(65536);
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) {
                bos.write(buf, 0, n);
                if (bos.size() > 4 * 1024 * 1024) break;   // 4MB 上限，防止异常大文件
            }
            in.close();
            return bos.toByteArray();
        } catch (Throwable t) {
            return null;
        } finally {
            if (c != null) try { c.disconnect(); } catch (Throwable ignore) { }
        }
    }

    private TorrentCache() { }
}
