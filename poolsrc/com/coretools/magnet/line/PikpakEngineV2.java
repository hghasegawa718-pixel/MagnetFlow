package com.coretools.magnet.line;

import android.content.Context;
import android.util.Log;

import com.coretools.magnet.LiveTask;
import com.coretools.magnet.PikpakPick;
import com.coretools.magnet.Settings;
import com.coretools.magnet.engine.DownloadListener;
import com.coretools.magnet.engine.LineEngine;
import com.coretools.magnet.model.LineProbe;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.Proxy;
import java.net.URL;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/**
 * pikpak 线路的新实现：直接复用 {@link PikpakPick}。
 *
 * <p>为什么需要它：老的 {@code PikpakEngine.smali} 是另一套独立实现，
 * 里面**完全没有 X-Captcha-Token**（它自己的注释都写了这件事）。
 * pikpak 的 drive 接口只要缺这个头就会被服务端卡住/拒绝，
 * 表现就是 resolve 一路拖到看门狗 90 秒判死 —— 「pikpak 下载起不来」。
 *
 * <p>{@code PikpakPick} 那套是验证过的：captcha 用 chained-MD5 现算，
 * 带 X-Captcha-Token + x-user-id，about/tasks 都实测 200。
 * 这里只做一层同步包装，把它的异步回调转成 LineEngine 的同步 boolean。
 */
public final class PikpakEngineV2 implements LineEngine {

    private static final String TAG = "CoreTools";
    private List<Map<String, String>> pool;
    private Proxy proxy;

    public String name() {
        return "pikpak";
    }

    public void setCredential(Map<String, String> m) {
    }

    public void setCredentialPool(List<Map<String, String>> l) {
        this.pool = l;
    }

    public void setProxy(Proxy p) {
        this.proxy = p;
    }

    public LineProbe probe(String magnet) {
        LineProbe p = new LineProbe("pikpak");
        int n = (pool == null) ? 0 : pool.size();
        p.hit = n > 0;
        p.detail = p.hit ? ("token 池内 " + n + " 个") : "无账号";
        return p;
    }

    public boolean download(String magnet, File target, DownloadListener l) {
        final Context ctx = LiveTask.appCtx;
        if (ctx == null) {
            l.onError("pikpak: 没有 Context");
            return false;
        }
        String hex = "";
        try {
            hex = PikpakPick.hexOf(magnet);
        } catch (Throwable ignore) {
        }
        l.onStart("pikpak", target, 0);
        final CountDownLatch latch = new CountDownLatch(1);
        final List<PikpakPick.Item>[] out = new List[1];
        final String[] err = new String[1];
        try {
            PikpakPick.resolve(ctx, magnet, new PikpakPick.Listener() {
                public void onStage(String s) {
                    Log.i(TAG, "[pikpak-v2] " + s);
                }

                public void onFiles(List<PikpakPick.Item> files) {
                    out[0] = files;
                    latch.countDown();
                }

                public void onError(String m) {
                    err[0] = m;
                    latch.countDown();
                }
            });
        } catch (Throwable t) {
            l.onError("pikpak: " + t);
            return false;
        }
        try {
            if (!latch.await(200, TimeUnit.SECONDS)) {
                l.onError("pikpak: 云端解析超时");
                return false;
            }
        } catch (InterruptedException ie) {
            return false;
        }
        if (out[0] == null || out[0].isEmpty()) {
            l.onError("pikpak: " + (err[0] == null ? "没有可用文件" : err[0]));
            return false;
        }
        // 选文件：null=整包（取最大文件）；否则按 1-based 索引过滤
        int[] picks = Settings.selectedFiles();
        java.util.List<PikpakPick.Item> chosen = new java.util.ArrayList<PikpakPick.Item>();
        LiveTask.Run activeRun = LiveTask.cur();
        if (activeRun != null && activeRun.selection != null) {
            java.util.List<String> names = new java.util.ArrayList<>();
            java.util.List<Long> sizes = new java.util.ArrayList<>();
            for (PikpakPick.Item item : out[0]) {
                names.add(item.name == null ? "" : new File(item.name).getName());
                sizes.add((long) item.size);
            }
            try {
                for (int i : com.coretools.magnet.SelectedOutputs.indices(activeRun.selection, names, sizes))
                    chosen.add(out[0].get(i));
            } catch (IllegalArgumentException invalid) {
                l.onError("PikPak 文件列表和选择不一致");
                return false;
            }
        } else if (picks == null) {
            PikpakPick.Item pick = out[0].get(0);
            for (PikpakPick.Item it : out[0]) {
                if (it.size > pick.size) pick = it;
            }
            chosen.add(pick);
        } else {
            // ① 先按“文件名+大小”匹配：索引是按预览列表（其他线路给的）存的，
            //    云端复用列表的顺序/条数可能不同，拿索引直接取会错位（取到别的文件或越界）。
            String namesCsv = null;
            try { namesCsv = Settings.selectedNames(LiveTask.appCtx); } catch (Throwable ignore) { }
            int wantN = 0;
            if (namesCsv != null && namesCsv.length() > 0) {
                for (String row : namesCsv.split("\n")) {
                    if (row.length() == 0) continue;
                    wantN++;
                    int tab = row.lastIndexOf('\t');
                    String nm = tab > 0 ? row.substring(0, tab) : row;
                    long sz = -1;
                    try { if (tab > 0) sz = Long.parseLong(row.substring(tab + 1)); } catch (Throwable ignore) { }
                    for (PikpakPick.Item it : out[0]) {
                        if (it.name == null || !it.name.equals(nm)) continue;
                        if (sz >= 0 && it.size > 0 && it.size != sz) continue;
                        if (!chosen.contains(it)) chosen.add(it);
                        break;
                    }
                }
            }
            // ①b 名字对不上时按“大小”兜底（同一集/同一文件，云端名字可能被改写）
            if (chosen.isEmpty() && namesCsv != null && namesCsv.length() > 0) {
                for (String row : namesCsv.split("\n")) {
                    int tab = row.lastIndexOf('\t');
                    long sz = -1;
                    try { if (tab > 0) sz = Long.parseLong(row.substring(tab + 1)); } catch (Throwable ignore) { }
                    if (sz <= 0) continue;
                    for (PikpakPick.Item it : out[0]) {
                        if (it.size == sz && !chosen.contains(it)) { chosen.add(it); break; }
                    }
                }
            }
            // ①c 选中了 N 个，但云端列表只匹配到其中几个 → 不能静默只下这几个就报完成
            //（实测：全选 5 个文件，云端列表只有 123.jpg，结果下了 515KB 的 jpg 就“完成”了）。
            if (wantN > 0 && chosen.size() > 0 && chosen.size() < wantN) {
                Log.w(TAG, "[pikpak-v2] 云端文件不全：匹配到 " + chosen.size() + "/" + wantN
                        + "，拒绝只下一部分");
                l.onError("pikpak: 云端文件不全（" + chosen.size() + "/" + wantN + " 个选中文件）");
                return false;
            }
            // ② 只有没存名字（老任务/整包）时才允许按索引兜底。
            //    有 sel_names 却名字、大小都对不上时，用索引去云端列表取会取到别的文件
            //    （实测：选了 430MB 的 mp4，云端列表里没它，索引 1 取到了 406KB 的图片）。
            if (chosen.isEmpty() && wantN == 0) {
                for (int p : picks) {
                    if (p >= 1 && p <= out[0].size()) chosen.add(out[0].get(p - 1));
                }
            }
            if (chosen.isEmpty() && wantN > 0) {
                Log.w(TAG, "[pikpak-v2] 名字/大小都匹配不到选中文件 wantN=" + wantN
                        + " picks=" + Settings.selIdxStatic + " selNames=" + namesCsv);
            }
            if (chosen.isEmpty()) {
                StringBuilder cn = new StringBuilder();
                for (PikpakPick.Item it : out[0]) {
                    if (cn.length() > 0) cn.append(" | ");
                    cn.append(it.name).append("=").append(it.size);
                }
                Log.w(TAG, "[pikpak-v2] 选中匹配失败 picks=" + Settings.selIdxStatic
                        + " selNames=" + namesCsv + " cloud=" + cn);
                l.onError("pikpak: 选中文件不在种子内");
                return false;
            }
        }
        for (PikpakPick.Item it : chosen) {
            if (it.url == null || it.url.length() < 20) {
                l.onError("pikpak: 直链为空（" + it.name + "）");
                return false;
            }
        }
        if (chosen.size() == 1) {
            PikpakPick.Item pick = chosen.get(0);
            // 显示名用文件名（不是种子名），完成列表能区分
            String nm = pick.name;
            if (nm != null && nm.length() > 0) {
                int sl = nm.lastIndexOf('/');
                nm = sl >= 0 ? nm.substring(sl + 1) : nm;
                try {
                    com.coretools.magnet.TaskStore.noteName(target.getName(), nm);
                    LiveTask.setName(nm);
                } catch (Throwable ignore) { }
            }
            // ★ target 是 dl-<hash> 目录（DownloadService 传的）；单文件直接 fetch 会 EISDIR。
            //   落到目录下的 <文件名>。
            File dest = target;
            if (dest.isDirectory() || (nm == null || nm.length() == 0)) {
                dest = new File(target, sanitizeName(nm == null || nm.length() == 0 ? "file" : nm));
            }
            return fetch(pick, dest, l);
        }
        // 多文件：target 当目录逐个 fetch
        LiveTask.setName(chosen.size() + " 个文件");
        File dir = target;
        if (dir.exists() && !dir.isDirectory()) { l.onError("下载目录与文件冲突"); return false; }
        if (!dir.exists() && !dir.mkdirs()) {
            l.onError("pikpak: 建目录失败 " + dir);
            return false;
        }
        long totalAll = 0;
        for (PikpakPick.Item it : chosen) totalAll += it.size;
        final long totalAllF = totalAll;
        l.onStart("pikpak", dir, totalAllF);
        final long[] doneAll = {0L};
        for (int i = 0; i < chosen.size(); i++) {
            final PikpakPick.Item it = chosen.get(i);
            String nm = it.name;
            if (nm == null || nm.length() == 0) nm = "file_" + i;
            File sub = Settings.subPath(dir, nm);
            final long base = doneAll[0];
            final long[] acc = {0L};
            Log.i(TAG, "[pikpak-v2] 多文件 " + (i + 1) + "/" + chosen.size() + " " + nm);
            boolean ok = fetch(it, sub, new DownloadListener() {
                public void onStart(String line, File t, long s) { }
                public void onProgress(long d, long t, double bps) {
                    acc[0] = d;
                    l.onProgress(base + d, totalAllF, bps);
                }
                public void onDone(File t, long b) { acc[0] = b; }
                public void onError(String e) { l.onError("pikpak: " + it.name + ": " + e); }
            });
            if (!ok) return false;
            doneAll[0] = base + acc[0];
        }
        try { com.coretools.magnet.TaskStore.addFiles(LiveTask.appCtx, "pikpak", dir, 0); } catch (Throwable ignore) { }
        if (activeRun != null && activeRun.selection != null && !activeRun.allPublished()) {
            l.onError("本地保存未完成，已保留云端文件");
            return false;
        }
        // 下载完成即永久删除云端文件，释放 6GB 配额让号循环复用（历史闭环结论）
        try {
            for (PikpakPick.Item it : chosen) {
                com.coretools.magnet.CloudPurge.purgeAsync(LiveTask.appCtx, "pikpak", it.name);
            }
        } catch (Throwable ignore) { }
        l.onDone(dir, doneAll[0]);
        return true;
    }

    private static String sanitizeName(String n) {
        if (n == null) return "file";
        String s = n.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
        return s.length() == 0 ? "file" : s;
    }

    private boolean fetch(PikpakPick.Item it, File target, DownloadListener l) {
        final int MAX_ATTEMPTS = 6;
        File parent = target.getParentFile();
        if (parent != null && !parent.exists()) parent.mkdirs();
        Throwable lastErr = null;
        for (int attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
            if (LiveTask.cancelled()) return false;
            HttpURLConnection c = null;
            InputStream in = null;
            FileOutputStream fo = null;
            boolean shortRead = false;
            try {
                long have = target.exists() ? target.length() : 0L;
                if (it.size > 0 && have >= it.size) break;
                URL u = new URL(it.url);
                c = (HttpURLConnection) (proxy == null ? u.openConnection() : u.openConnection(proxy));
                c.setConnectTimeout(20000);
                c.setReadTimeout(45000);
                c.setRequestProperty("User-Agent", "Mozilla/5.0");
                if (have > 0) c.setRequestProperty("Range", "bytes=" + have + "-");
                int code = c.getResponseCode();
                boolean resume = have > 0 && code == 206;
                if (code != 200 && code != 206) {
                    if (code == 416 && have > 0) break;
                    // 直链过期/失效：按 file_id 重新拿直链再试，别直接判死或死磕旧 url。
                    String fresh = PikpakPick.refreshUrl(LiveTask.appCtx, it.id);
                    if (fresh != null && fresh.length() > 0) {
                        it.url = fresh;
                        lastErr = new java.io.IOException("直链过期(HTTP " + code + ")，已刷新重试");
                    } else {
                        l.onError("pikpak: 直链 HTTP " + code);
                        return false;
                    }
                }
                long total = (it.size > 0) ? it.size : c.getContentLength();
                in = c.getInputStream();
                fo = new FileOutputStream(target, resume);
                byte[] buf = new byte[262144];
                long done = resume ? have : 0;
                long t0 = System.currentTimeMillis();
                long lastAt = t0, lastDone = done;
                int n;
                while ((n = in.read(buf)) > 0) {
                    if (LiveTask.cancelled()) {
                        Log.i(TAG, "[pikpak-v2] 取消，删半成品");
                        try { fo.close(); fo = null; target.delete(); } catch (Throwable ignore) { }
                        return false;
                    }
                    fo.write(buf, 0, n);
                    done += n;
                    long now = System.currentTimeMillis();
                    if (now - lastAt >= 500) {
                        double bps = (done - lastDone) * 1000.0 / Math.max(1, now - lastAt);
                        l.onProgress(done, total, bps);
                        lastAt = now;
                        lastDone = done;
                    }
                }
                fo.flush();
                if (total > 0 && done < total) {
                    shortRead = true;
                    lastErr = new java.io.IOException("short read " + done + "/" + total);
                } else {
                    l.onProgress(done, total, 0);
                    try {
                        com.coretools.magnet.CloudPurge.purgeAsync(LiveTask.appCtx, "pikpak",
                                target.getName());
                    } catch (Throwable ignore) { }
                    l.onDone(target, done);
                    return true;
                }
            } catch (Throwable t) {
                lastErr = t;
                Log.w(TAG, "[pikpak-v2] fetch attempt " + attempt + "/" + MAX_ATTEMPTS + " fail: " + t);
                // 读超时/断连大概率是直链过期：刷新一次 url 再进下一轮
                try {
                    String fresh = PikpakPick.refreshUrl(LiveTask.appCtx, it.id);
                    if (fresh != null && fresh.length() > 0) it.url = fresh;
                } catch (Throwable ignore) { }
            } finally {
                try { if (fo != null) fo.close(); } catch (Throwable ignore) { }
                try { if (in != null) in.close(); } catch (Throwable ignore) { }
                if (c != null) c.disconnect();
            }
            if (shortRead) {
                Log.w(TAG, "[pikpak-v2] short read, resume attempt " + (attempt + 1));
            }
            try { Thread.sleep(Math.min(4000L, 500L * attempt)); }
            catch (InterruptedException ie) { return false; }
        }
        if (lastErr != null) l.onError("pikpak: " + lastErr);
        else if (!LiveTask.cancelled()) l.onError("pikpak: 下载未完成");
        return false;
    }
}
