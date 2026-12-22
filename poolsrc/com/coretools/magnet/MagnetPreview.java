package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import java.io.File;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;

/**
 * 磁力预览：只连 DHT/peer 抓 metadata，拿到种子里的文件列表就停，不下载。
 * 这样粘贴磁力也能先看内容、勾选要下的文件。
 */
public final class MagnetPreview {
    private static final String TAG = "MgPreview";

    public static final class Item {
        public String path = "";
        public long size = 0;
        public String toString() { return path + "  " + human(size); }
    }

    public interface Listener {
        void onStage(String s);
        void onFiles(List<Item> files);
        void onError(String m);
    }

    private MagnetPreview() { }

    private static Listener branch(final PreviewGate gate, final PreviewGate.Source source, final Listener l) {
        return new Listener() {
            public void onStage(String s) {
                if (!gate.done()) { try { l.onStage(s); } catch (Throwable ignore) { } }
            }
            public void onFiles(java.util.List<Item> f) {
                if (f == null || f.isEmpty()) { onError("empty"); return; }
                if (gate.win(source)) {
                    SubmitLog.log("preview first-win source=" + source + " n=" + f.size());
                    try { l.onFiles(f); } catch (Throwable ignore) { } }
            }
            public void onError(String e) {
                if (gate.miss(source)) {
                    try { l.onError("各解析来源均未获得文件列表，请稍后重试"); } catch (Throwable ignore) { } }
            }
        };
    }

    public static void start(final Context ctx, final String magnetOrHash, final Listener l) {
        SubmitLog.log("MagnetPreview.start " + SubmitLog.shortOf(magnetOrHash));
        final String hex0 = hexOfStatic(magnetOrHash);
        final PreviewGate gate = new PreviewGate(hex0 != null);
        Thread timeout = new Thread(new Runnable() { public void run() {
            try {
                if (gate.timeout(50000L)) l.onError("解析超时，未获得文件列表，请稍后重试");
            } catch (InterruptedException interrupted) { Thread.currentThread().interrupt(); }
        }}, "pv-deadline");
        timeout.setDaemon(true);
        timeout.start();
        if (hex0 != null) {
            new Thread(new Runnable() { public void run() {
                Listener once = branch(gate, PreviewGate.Source.CACHE, l);
                try {
                    java.util.List<Item> fs = TorrentCache.listFiles(hex0, true);
                    if (fs != null && !fs.isEmpty()) {
                        Log.i(TAG, "HTTP 缓存站秒出 " + fs.size() + " 个文件");
                        SubmitLog.log("preview path1 itorrents hit n=" + fs.size());
                        once.onFiles(fs);
                    } else SubmitLog.log("preview path1 miss");
                } catch (Throwable ignore) { } finally { once.onError("cache"); }
            }}, "pv-cache").start();
        }
        new Thread(new Runnable() { public void run() {
            Listener once = branch(gate, PreviewGate.Source.XUNLEI, l);
            try {
                java.util.List<Item> fs = com.coretools.magnet.line.XunleiEngine
                        .magnetFiles(ctx, magnetOrHash);
                if (fs != null && !fs.isEmpty()) {
                    Log.i(TAG, "迅雷云端解析出 " + fs.size() + " 个文件");
                    SubmitLog.log("preview path2 xunlei hit n=" + fs.size());
                    once.onFiles(fs);
                } else SubmitLog.log("preview path2 miss");
            } catch (Throwable ignore) { } finally { once.onError("xunlei"); }
        }}, "pv-xunlei").start();
        // 路 5：TeraBox query_magnetinfo（纯查询，不提交离线、不占空间）
        new Thread(new Runnable() { public void run() {
            Listener once = branch(gate, PreviewGate.Source.TERABOX, l);
            try {
                java.util.List<Item> fs = com.coretools.magnet.line.TeraboxEngine.previewFiles(magnetOrHash);
                if (fs != null && !fs.isEmpty()) {
                    SubmitLog.log("preview path5 terabox hit n=" + fs.size());
                    once.onFiles(fs);
                } else SubmitLog.log("preview path5 terabox miss");
            } catch (Throwable ignore) { } finally { once.onError("terabox"); }
        }}, "pv-terabox").start();
        // 路 4：PikPak 云端解析（纯 HTTP；DHT/UDP 被网络掐掉时的兜底）
        new Thread(new Runnable() { public void run() {
            try { Thread.sleep(4000); } catch (Throwable ignore) { }
            if (gate.done()) return;
            final Listener once = branch(gate, PreviewGate.Source.PIKPAK, l);
            try {
                PikpakPick.resolve(ctx, magnetOrHash, new PikpakPick.Listener() {
                    public void onStage(String s) { once.onStage(s); }
                    public void onFiles(java.util.List<PikpakPick.Item> fs) {
                        if (fs == null || fs.isEmpty()) { once.onError("empty"); return; }
                        java.util.ArrayList<Item> out = new java.util.ArrayList<Item>();
                        for (PikpakPick.Item it : fs) {
                            Item m = new Item();
                            m.path = it.name;
                            m.size = it.size;
                            out.add(m);
                        }
                        SubmitLog.log("preview path4 pikpak hit n=" + out.size());
                        once.onFiles(out);
                    }
                    public void onError(String e) { once.onError(e); }
                });
            } catch (Throwable ignore) { once.onError("pikpak"); }
        }}, "pv-pikpak").start();
        dhtRun(ctx, magnetOrHash, branch(gate, PreviewGate.Source.DHT, l));
    }

    /** 只算 infohash（40 位 hex），失败返回 null。 */
    private static String hexOfStatic(String magnetOrHash) {
        try {
            Class<?> bc = Class.forName("com.coretools.magnet.bt.BtSession");
            return (String) bc.getMethod("hexOf", String.class).invoke(null, Trackers.ensure(magnetOrHash));
        } catch (Throwable t) {
            return null;
        }
    }

    private static void dhtRun(final Context ctx, final String magnetOrHash, final Listener l) {
        new Thread(new Runnable() {
            public void run() {
                Object session = null;
                final File dir = new File(ctx.getCacheDir(), "preview");
                try {
                    Class<?> bc = Class.forName("com.coretools.magnet.bt.BtSession");
                    session = bc.getConstructor().newInstance();
                    if (!dir.exists()) dir.mkdirs();
                    String p = Settings.btProxy(ctx)
                            ? ctx.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "") : "";
                    String host = "";
                    int port = 0;
                    if (p != null && p.contains(":")) {
                        host = p.substring(0, p.lastIndexOf(':'));
                        try { port = Integer.parseInt(p.substring(p.lastIndexOf(':') + 1).trim()); } catch (Throwable ignore) { }
                    }
                    bc.getMethod("start", File.class, String.class, int.class).invoke(session, dir, host, port);
                    try { BtTune.apply(session); } catch (Throwable ignore) { }
                    String magnet = Trackers.ensure(magnetOrHash);
                    Log.i(TAG, "magnet=" + (magnet.length() > 180 ? magnet.substring(0, 180) + "…" : magnet));
                    String hex = (String) bc.getMethod("hexOf", String.class).invoke(null, magnet);
                    if (hex == null) { l.onError("解析不出 infohash"); return; }
                    Object ok = bc.getMethod("addMagnet", String.class).invoke(session, magnet);
                    if (!Boolean.TRUE.equals(ok)) { l.onError("加入 DHT 失败"); return; }

                    Method status = bc.getMethod("status", String.class);
                    long t0 = System.currentTimeMillis();
                    Object st = null;
                    boolean hasMeta = false;
                    Method hasMd = null;
                    // status() 是 JNI 调用，handle 还没注册好时会阻塞，把每次调用包进带超时的任务
                    java.util.concurrent.ExecutorService one =
                            java.util.concurrent.Executors.newSingleThreadExecutor();
                    int rounds = 0;
                    while (System.currentTimeMillis() - t0 < 30000L) {
                        rounds++;
                        final Method stM = status;
                        final Object sess = session;
                        boolean gotMeta = false;
                        try {
                            java.util.concurrent.Future<Object> f = one.submit(new java.util.concurrent.Callable<Object>() {
                                public Object call() throws Exception { return stM.invoke(sess, hex); }
                            });
                            st = f.get(2, java.util.concurrent.TimeUnit.SECONDS);
                        } catch (java.util.concurrent.TimeoutException te) {
                            Log.i(TAG, "status() 超时（第 " + rounds + " 次），继续等");
                            l.onStage("等 torrent handle 注册… " + ((System.currentTimeMillis() - t0) / 1000) + "s");
                            Thread.sleep(1000);
                            continue;
                        } catch (Throwable te) {
                            Log.i(TAG, "status() 异常 " + te.getClass().getSimpleName());
                            l.onStage("status 异常，继续等… " + ((System.currentTimeMillis() - t0) / 1000) + "s");
                            Thread.sleep(1500);
                            continue;
                        }
                        if (st != null) {
                            if (hasMd == null) {
                                try { hasMd = st.getClass().getMethod("hasMetadata"); } catch (Throwable ignore) { }
                            }
                            hasMeta = hasMd != null && Boolean.TRUE.equals(hasMd.invoke(st));
                            gotMeta = hasMeta;
                        }
                        if (gotMeta) break;
                        l.onStage((st == null ? "handle 还没注册… " : "正在从 DHT 抓元数据… ")
                                + ((System.currentTimeMillis() - t0) / 1000) + "s");
                        Thread.sleep(1000);
                    }
                    try { one.shutdownNow(); } catch (Throwable ignore) { }
                    if (!hasMeta) { l.onError("30 秒没拿到元数据：已自动补公共 HTTP tracker 仍无响应，通常是 tracker 暂时挂了或这个种子没人做种。稍后重试，或换带 tr=http 的磁力"); return; }

                    List<Item> files = new ArrayList<Item>();
                    String why = "";
                    for (int attempt = 0; attempt < 10 && files.isEmpty(); attempt++) {
                        files = readFiles(session, hex);
                        if (files.isEmpty()) {
                            why = lastError;
                            Thread.sleep(1500);
                        }
                    }
                    if (files.isEmpty()) l.onError("拿到元数据但读不出文件列表" + (why.length() > 0 ? "（" + why + "）" : ""));
                    else l.onFiles(files);
                    try { bc.getMethod("stop").invoke(session); } catch (Throwable ignore) { }
                } catch (Throwable t) {
                    Throwable c = t;
                    while (c instanceof java.lang.reflect.InvocationTargetException
                            && ((java.lang.reflect.InvocationTargetException) c).getCause() != null) {
                        c = ((java.lang.reflect.InvocationTargetException) c).getCause();
                    }
                    Log.w(TAG, "preview " + t + " cause=" + c.getClass().getName()
                            + ": " + c.getMessage(), c);
                    l.onError(String.valueOf(t.getMessage() == null ? t : t.getMessage()));
                } finally {
                    // 预览只借元数据，落盘的占位/分片文件马上删掉，别让缓存涨成几个 GB
                    try {
                        File[] left = dir.listFiles();
                        if (left != null) for (File f : left) {
                            if (f.isDirectory()) deleteTree(f); else f.delete();
                        }
                    } catch (Throwable ignore) { }
                }
            }
        }, "mg-dht").start();
    }

    private static void deleteTree(File f) {
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) {
            if (k.isDirectory()) deleteTree(k); else k.delete();
        }
        f.delete();
    }

    private static volatile String lastError = "";

    /** 反射 TorrentHandle.torrentFile().files() 枚举文件名与大小。 */
    public static List<Item> readFiles(Object session, String hex) {
        List<Item> out = new ArrayList<Item>();
        try {
            Field f = session.getClass().getDeclaredField("sm");
            f.setAccessible(true);
            Object sm = f.get(session);
            Object hash = Class.forName("org.libtorrent4j.Sha1Hash").getMethod("parseHex", String.class)
                    .invoke(null, hex);
            Object handle = sm.getClass().getMethod("find", Class.forName("org.libtorrent4j.Sha1Hash"))
                    .invoke(sm, hash);
            if (handle == null) { lastError = "handle null"; return out; }
            Object info = handle.getClass().getMethod("torrentFile").invoke(handle);
            if (info == null) { lastError = "torrentFile null"; return out; }
            Object storage = info.getClass().getMethod("files").invoke(info);
            int n = (Integer) info.getClass().getMethod("numFiles").invoke(info);
            Method filePath = storage.getClass().getMethod("filePath", int.class);
            Method fileSize = storage.getClass().getMethod("fileSize", int.class);
            for (int i = 0; i < n; i++) {
                Item it = new Item();
                it.path = String.valueOf(filePath.invoke(storage, i));
                it.size = ((Number) fileSize.invoke(storage, i)).longValue();
                out.add(it);
            }
            Log.i(TAG, "files=" + n);
        } catch (Throwable t) {
            lastError = String.valueOf(t);
            Log.w(TAG, "readFiles " + t);
        }
        return out;
    }

    public static String human(long b) {
        if (b >= 1L << 30) return String.format("%.2f GB", b / 1073741824.0);
        if (b >= 1L << 20) return String.format("%.1f MB", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + " KB";
        return b + " B";
    }
}
