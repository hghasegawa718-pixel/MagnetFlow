package com.coretools.magnet;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.HttpURLConnection;
import java.net.Proxy;
import java.net.URL;
import java.util.ArrayList;

import com.coretools.magnet.engine.DownloadListener;

/**
 * 多段 Range 下载（按 IDM+ 的做法：threadnum 分段 + 每段进度持久化）：
 *  - 按 threads 切段，每段 [start,end] + pos 存到 <file>.wsstate
 *  - 每段一个线程：Range: bytes=pos-end，断了从 pos 重连
 *  - 连接 5 秒内 <300KB → 断开重连（低速重连）
 *  - 取消/暂停走 LiveTask.cancelled()/gate()
 */
public final class WsResume {
    private WsResume() { }

    private static final String UA =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";

    private static final int MAX_SEGS = 32;   // IDM+ 硬上限 32

    private static final class State {
        long total;
        long[] start;
        long[] end;
        long[] pos;
        volatile boolean failed;
        volatile boolean abort;
        volatile boolean r416;
    }

    private static State load(File sf) {
        if (!sf.exists()) return null;
        try {
            java.io.BufferedReader r = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(sf), "UTF-8"));
            String h = r.readLine();
            if (h == null) { r.close(); return null; }
            State s = new State();
            s.total = Long.parseLong(h.trim());
            ArrayList<long[]> list = new ArrayList<long[]>();
            String line;
            while ((line = r.readLine()) != null) {
                if (line.trim().length() == 0) continue;
                String[] p = line.split(",");
                if (p.length < 3) { r.close(); return null; }
                list.add(new long[]{Long.parseLong(p[0]), Long.parseLong(p[1]), Long.parseLong(p[2])});
            }
            r.close();
            int n = list.size();
            if (n <= 0) return null;
            s.start = new long[n];
            s.end = new long[n];
            s.pos = new long[n];
            for (int i = 0; i < n; i++) {
                long[] a = list.get(i);
                s.start[i] = a[0];
                s.end[i] = a[1];
                s.pos[i] = a[2];
            }
            return s;
        } catch (Throwable t) {
            return null;
        }
    }

    private static void save(State s, File sf) {
        try {
            StringBuilder sb = new StringBuilder();
            sb.append(s.total).append('\n');
            for (int i = 0; i < s.start.length; i++) {
                sb.append(s.start[i]).append(',').append(s.end[i]).append(',').append(s.pos[i]).append('\n');
            }
            FileOutputStream o = new FileOutputStream(sf);
            o.write(sb.toString().getBytes("UTF-8"));
            o.getFD().sync();
            o.close();
        } catch (Throwable ignore) { }
    }

    private static long probe(String url, Proxy proxy) {
        HttpURLConnection c = null;
        try {
            URL u = new URL(url);
            c = (HttpURLConnection) ((proxy != null && proxy != Proxy.NO_PROXY)
                    ? u.openConnection(proxy) : u.openConnection());
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Range", "bytes=0-0");
            int code = c.getResponseCode();
            if (code == 206) {
                String cr = c.getHeaderField("Content-Range");
                if (cr != null) {
                    int k = cr.lastIndexOf('/');
                    if (k > 0) return Long.parseLong(cr.substring(k + 1).trim());
                }
            }
            return -1L;
        } catch (Throwable t) {
            return -1L;
        } finally {
            if (c != null) c.disconnect();
        }
    }

    private static void segLoop(String url, File file, State st, int idx,
                                DownloadListener l, Proxy proxy) {
        byte[] buf = new byte[64 * 1024];  // 30.11: 8K → 64K，减少 read 次数（吞吐瓶颈在应用层）
        int retries = 0;                    // IDM+：单段最多 13 次重试
        int r200 = 0;                       // Range 被忽略(回200) 最多再试 4 次
        while (true) {
            if (st.abort || st.failed) return;
            if (LiveTask.cancelled()) return;
            if (st.pos[idx] > st.end[idx]) return;

            HttpURLConnection c = null;
            InputStream in = null;
            RandomAccessFile raf = null;
            try {
                URL u = new URL(url);
                c = (HttpURLConnection) ((proxy != null && proxy != Proxy.NO_PROXY)
                        ? u.openConnection(proxy) : u.openConnection());
                c.setConnectTimeout(60000);   // IDM+ 默认 connect=read=60s
                c.setReadTimeout(60000);
                c.setRequestProperty("User-Agent", UA);
                c.setRequestProperty("Accept", "*/*");
                c.setRequestProperty("Accept-Encoding", "identity");
                c.setRequestProperty("Cache-Control", "no-cache, no-store, must-revalidate");
                c.setRequestProperty("Pragma", "no-cache");
                c.setRequestProperty("Range", "bytes=" + st.pos[idx] + "-" + st.end[idx]);
                int code = c.getResponseCode();
                android.util.Log.i("WsResume", "seg" + idx + " code=" + code + " pos=" + st.pos[idx] + " end=" + st.end[idx]);
                if (code == 416) {
                    st.r416 = true;
                    st.failed = true;
                    return;
                }
                if (code == 200) {
                    if (++r200 > 4) { st.failed = true; return; }
                    try { Thread.sleep(5000L + (long) (Math.random() * 5000)); } catch (InterruptedException ie) { return; }
                    continue;
                }
                if (code != 206) {
                    if (++retries > 13) { st.failed = true; return; }
                    // 30.11: 429/503 优先按 Retry-After 等，等不到用 1~3s 抖动退避（原来固定 5~10s 太慢）
                    long waitMs = 1000L + (long) (Math.random() * 2000);
                    try {
                        String ra = c.getHeaderField("Retry-After");
                        if (ra != null) {
                            waitMs = Math.max(1000L, Math.min(20000L, Long.parseLong(ra.trim()) * 1000L));
                        }
                    } catch (Throwable ignore) { }
                    try { Thread.sleep(waitMs); } catch (InterruptedException ie) { return; }
                    continue;
                }
                raf = new RandomAccessFile(file, "rw");
                in = c.getInputStream();
                int n;
                while (st.pos[idx] <= st.end[idx] && (n = in.read(buf)) > 0) {
                    if (st.abort || st.failed) return;
                    if (LiveTask.cancelled()) return;
                    LiveTask.gate();
                    int w = (int) Math.min(n, st.end[idx] - st.pos[idx] + 1);
                    raf.seek(st.pos[idx]);
                    raf.write(buf, 0, w);
                    synchronized (st) {
                        st.pos[idx] += w;
                    }
                    retries = 0;   // 有进展 → 重试预算清零
                }
            } catch (Throwable t) {
                android.util.Log.i("WsResume", "seg" + idx + " err=" + t);
                if (LiveTask.cancelled()) return;
                if (++retries > 13) { st.failed = true; return; }
                try { Thread.sleep(5000L + (long) (Math.random() * 5000)); } catch (InterruptedException ie) { return; }
            } finally {
                try { if (in != null) in.close(); } catch (Throwable ignore) { }
                try { if (raf != null) raf.close(); } catch (Throwable ignore) { }
                try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
            }
        }
    }

    /** webseed 用：单段 + Range 续传 */
    public static boolean download(String url, File file, DownloadListener l, Proxy proxy) {
        return download(url, file, 0L, 1, l, proxy);
    }

    /** 29.24：onStart 的 name 原来传的是 url → 卡片标题变成整条直链；改成文件名，并把 %20 等解码。 */
    private static String decName(String nm) {
        if (nm == null || nm.length() == 0) return nm == null ? "" : nm;
        try { return java.net.URLDecoder.decode(nm.replace("+", "%2B"), "UTF-8"); }
        catch (Throwable ignore) { return nm; }
    }

    /** 直链 HTTP 用：threads 段（IDM+ 式），每段 Range + 续传 */
    public static boolean download(String url, File file, long size, int threads,
                                   DownloadListener l, Proxy proxy) {
        android.util.Log.i("WsResume", "called file=" + file + " threads=" + threads + " url=" + url);
        if (l == null || file == null) return false;

        // 传进来的可能是任务目录（dl-<hash>）：取 URL 的文件名放进目录
        try {
            if (file.isDirectory()) {
                String nm = url;
                int sl = nm.lastIndexOf('/');
                if (sl >= 0) nm = nm.substring(sl + 1);
                int q = nm.indexOf('?');
                if (q >= 0) nm = nm.substring(0, q);
                if (nm.length() == 0) nm = "webseed.bin";
                file = new File(file, nm);
            }
        } catch (Throwable ignore) { }

        File sf = new File(file.getAbsolutePath() + ".wsstate");
        State st = load(sf);
        long total = st != null ? st.total : probe(url, proxy);
        if (st == null) {
            android.util.Log.i("WsResume", "probe total=" + total);
            if (total <= 0L) return single(url, file, l, proxy);
        }

        // IDM+ 段数规则：用户值(默认10)、上限32、≥32MB 翻倍、每段≥1MB
        int segs = threads <= 0 ? 10 : threads;
        if (segs > MAX_SEGS) segs = MAX_SEGS;
        if (threads > 1) {
            if (total >= 32L * 1024 * 1024) segs *= 2;
            int maxSeg = (int) ((total + 1048575L) / 1048576L);
            if (segs > maxSeg) segs = maxSeg;
            if (segs < 1) segs = 1;
            if (segs > MAX_SEGS) segs = MAX_SEGS;
        }
        if (st != null && st.start.length != segs) st = null;

        if (st == null) {
            st = new State();
            st.total = total;
            st.start = new long[segs];
            st.end = new long[segs];
            st.pos = new long[segs];
            // IDM+ 切段：base = T/n - n；前 n-1 段长 base+i，最后一段吃剩余
            long base = total / segs - segs;
            long off = 0;
            for (int i = 0; i < segs; i++) {
                st.start[i] = off;
                if (i == segs - 1) {
                    st.end[i] = total - 1;
                } else {
                    long len = base + i;
                    if (len < 1) len = 1;
                    st.end[i] = off + len - 1;
                }
                st.pos[i] = st.start[i];
                off = st.end[i] + 1;
            }
            // 单段时接上之前留下的已下载部分
            if (segs == 1) {
                long have = file.exists() ? file.length() : 0L;
                if (have > 0L && have < total) st.pos[0] = have;
            }
            save(st, sf);
        }

        l.onStart(decName(file.getName()), file, st.total);
        android.util.Log.i("WsResume", "start total=" + st.total + " segs=" + st.start.length + " pos0=" + (st.pos.length > 0 ? st.pos[0] : -1));

        try {
            RandomAccessFile pre = new RandomAccessFile(file, "rw");
            pre.setLength(st.total);
            pre.close();
        } catch (Throwable ignore) { }

        final State fst = st;
        final File ffile = file;
        final int nseg = st.start.length;
        final int step = nseg <= 8 ? 200 : nseg <= 12 ? 180 : nseg <= 16 ? 160
                : nseg <= 20 ? 140 : nseg <= 24 ? 120 : 100;
        for (int i = 0; i < nseg; i++) {
            final int idx = i;
            Thread t = new Thread(new Runnable() {
                public void run() {
                    try { Thread.sleep((long) idx * step); } catch (InterruptedException ie) { }
                    segLoop(url, ffile, fst, idx, l, proxy);
                }
            });
            t.setDaemon(true);
            t.start();
        }

        long lastTs = System.currentTimeMillis();
        long lastSave = lastTs;
        long lastDone = -1L;
        while (true) {
            if (LiveTask.cancelled()) {
                l.onError("已取消");
                return false;
            }
            long done = 0L;
            boolean all = true;
            for (int i = 0; i < nseg; i++) {
                done += st.pos[i] - st.start[i];
                if (st.pos[i] <= st.end[i]) all = false;
            }
            if (st.failed) {
                if (st.r416 && nseg > 1 && done == 0L) {
                    st.abort = true;
                    try { sf.delete(); } catch (Throwable ignore) { }
                    android.util.Log.i("WsResume", "416 → 降级单连接");
                    return single(url, file, l, proxy);
                }
                save(st, sf);
                l.onError("下载失败");
                return false;
            }
            long now = System.currentTimeMillis();
            if (now - lastTs >= 300L) {
                double sp = lastDone < 0 ? 0.0 : (done - lastDone) * 1000.0 / Math.max(1L, now - lastTs);
                l.onProgress(done, st.total, sp);
                lastTs = now;
                lastDone = done;
            }
            if (all) break;
            if (now - lastSave >= 1000L) {
                save(st, sf);
                lastSave = now;
            }
            try { Thread.sleep(300L); } catch (InterruptedException ie) { }
        }

        save(st, sf);
        try { sf.delete(); } catch (Throwable ignore) { }
        l.onProgress(st.total, st.total, 0.0);
        l.onDone(file, st.total);
        return true;
    }

    /** 服务端不支持 Range 时的退化路径：从头下完 */
    private static boolean single(String url, File file, DownloadListener l, Proxy proxy) {
        HttpURLConnection c = null;
        InputStream in = null;
        RandomAccessFile raf = null;
        try {
            URL u = new URL(url);
            c = (HttpURLConnection) ((proxy != null && proxy != Proxy.NO_PROXY)
                    ? u.openConnection(proxy) : u.openConnection());
            c.setConnectTimeout(20000);
            c.setReadTimeout(30000);
            c.setRequestProperty("User-Agent", UA);
            int code = c.getResponseCode();
            if (code != 200) { l.onError("HTTP " + code); return false; }
            long total = (long) c.getContentLength();
            l.onStart(decName(file.getName()), file, total);
            raf = new RandomAccessFile(file, "rw");
            raf.setLength(0);
            in = c.getInputStream();
            byte[] buf = new byte[64 * 1024];
            long pos = 0L, lastPos = 0L, lastTs = System.currentTimeMillis();
            int n;
            while ((n = in.read(buf)) > 0) {
                if (LiveTask.cancelled()) { l.onError("已取消"); return false; }
                LiveTask.gate();
                raf.write(buf, 0, n);
                pos += n;
                long now = System.currentTimeMillis();
                if (now - lastTs >= 300L) {
                    l.onProgress(pos, total > 0 ? total : pos,
                            (pos - lastPos) * 1000.0 / Math.max(1L, now - lastTs));
                    lastTs = now;
                    lastPos = pos;
                }
            }
            l.onProgress(pos, total > 0 ? total : pos, 0.0);
            l.onDone(file, pos);
            return true;
        } catch (Throwable t) {
            if (LiveTask.cancelled()) { l.onError("已取消"); return false; }
            l.onError("下载失败：" + t);
            return false;
        } finally {
            try { if (in != null) in.close(); } catch (Throwable ignore) { }
            try { if (raf != null) raf.close(); } catch (Throwable ignore) { }
            try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
        }
    }
}
