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
import java.util.List;

/** 下载任务记录（files/tasks.jsonl）：给下载页的「已完成」列表用，点一下能打开文件。 */
public final class TaskStore {
    private static final String TAG = "TaskStore";
    private static final int MAX = 100;

    private TaskStore() { }

    /** 失败任务也留个记录，界面上标红。 */
    public static synchronized void addFailed(Context ctx, String source, String name, String reason) {
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            List<String> rows = readRows(f);
            JSONObject o = new JSONObject();
            o.put("name", name == null ? "未知任务" : name);
            o.put("size", 0);
            o.put("uri", "");
            o.put("source", source);
            o.put("ts", System.currentTimeMillis());
            o.put("failed", reason == null ? "失败" : reason);
            rows.add(0, o.toString());
            while (rows.size() > MAX) rows.remove(rows.size() - 1);
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "failed recorded " + name);
        } catch (Throwable t) { Log.w(TAG, "addFailed " + t); }
    }

    public static synchronized void add(Context ctx, String source, List<PubMove.Moved> moved) {
        if (moved == null || moved.isEmpty()) return;
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            List<String> rows = readRows(f);
            long now = System.currentTimeMillis();
            for (PubMove.Moved m : moved) {
                JSONObject o = new JSONObject();
                o.put("name", m.name);
                o.put("size", m.size);
                o.put("uri", m.uri);
                o.put("source", source);
                o.put("ts", now);
                rows.add(0, o.toString());   // 最近在前
            }
            while (rows.size() > MAX) rows.remove(rows.size() - 1);
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "added " + moved.size() + " rows=" + rows.size());
        } catch (Throwable t) { Log.w(TAG, "add " + t); }
    }

    /** 单文件完成记录：先搬到公开下载目录，再写 tasks.jsonl（下载页「已完成」用）。 */
    /** 递归找 dir 下最大的文件；找不到返回 dir 本身。 */
    private static File findBiggest(File root) {
        File best = root;
        long bestLen = 0;
        java.util.ArrayDeque<File> q = new java.util.ArrayDeque<>();
        q.add(root);
        while (!q.isEmpty()) {
            File x = q.poll();
            if (x == null) continue;
            if (x.isFile()) {
                long n = x.length();
                if (n > bestLen) { bestLen = n; best = x; }
            } else if (x.isDirectory()) {
                File[] kids = x.listFiles();
                if (kids != null) for (File k : kids) q.add(k);
            }
        }
        return best;
    }

    public static synchronized void addFile(Context ctx, String source, File f) {
        // 有些线路（含 xunlei 的 doDownload 成功分支）传的是目录，
        // f.length() 会拿到 3~4KB 的目录元数据。这里统一换成目录里最大的那个文件。
        if (f != null && f.isDirectory()) {
            File big = findBiggest(f);
            if (big != null && big.isFile()) f = big;
        }
        if (f == null || !f.exists() || f.length() <= 0) {
            Log.w(TAG, "addFile skip " + (f == null ? "null" : f.getName() + " size=" + f.length()));
            return;
        }
        long size = f.length();
        String name = f.getName();
        if (name.startsWith(".") || name.endsWith(".js") || name.endsWith(".wsstate")) { Log.i(TAG, "skip state " + name); return; }
        // 防 651B 假完成：WsResume 的 .wsstate 内容（total\nstart,end,pos…）被改名成 hash 名混进产物
        if (size <= 8192 && looksLikeWsState(f)) { Log.i(TAG, "skip wsstate-like " + name); return; }
        // 占位名（dl-xxx / 纯 hash / uuid）才需要查映射；真实文件名直接用，
        // 别再被 LiveTask.name（上个任务残留）覆盖成种子名。
        boolean placeholder = name.startsWith("dl-")
                || (name.length() >= 12 && name.matches("[0-9a-fA-F-]{12,}"))
                || name.endsWith(".wsstate") || name.endsWith(".js");
        String real = realNameOf(name);
        if ((real == null || real.length() == 0) && placeholder) {
            try {
                Object rn = Class.forName("com.coretools.magnet.line.TeraboxEngine")
                        .getField("lastRealName").get(null);
                if (rn instanceof String && ((String) rn).length() > 0) real = (String) rn;
            } catch (Throwable ignore) { }
        }
        if ((real == null || real.length() == 0) && placeholder && LiveTask.name != null
                && LiveTask.name.length() > 0 && !LiveTask.name.equals(name)) {
            real = LiveTask.name;   // resolve 阶段公布的真名
        }
        if (real != null && real.length() > 0) {
            name = real;
        } else if (name.startsWith("dl-") && name.length() > 14) {
            name = name.substring(3, 15);   // 兜底：至少能区分是哪个种子
        }
        // 去重：同名同大小 5 分钟内已记录过就跳过（doDownload 与 onDone 双路径）
        try {
            File db = new File(ctx.getFilesDir(), "tasks.jsonl");
            for (String row : readRows(db)) {
                JSONObject o = new JSONObject(row);
                if (o.optLong("size", -1) == size
                        && System.currentTimeMillis() - o.optLong("ts", 0) < 300000L) {
                    Log.i(TAG, "addFile dedup " + name);
                    return;
                }
            }
        } catch (Throwable ignore) { }
        String uri = PubMove.moveOne(ctx, f, name);
        if (uri == null) uri = "file://" + f.getAbsolutePath();
        List<PubMove.Moved> one = new ArrayList<PubMove.Moved>();
        one.add(new PubMove.Moved(name, size, uri));
        add(ctx, source, one);
        Log.i(TAG, "addFile " + name + " " + size + " -> " + uri);
    }

    /** 把目录里"本次任务产物"逐个入库（真实文件名）：按 lastModified>=minMtime 过滤，
     *  跳过隐藏文件/元数据。多文件选中任务的收尾用，避免把 downloads 里旧残留扫进来。 */
    public static synchronized void addFiles(Context ctx, String source, File dir, long minMtime) {
        if (ctx == null || dir == null) return;
        java.util.ArrayDeque<File> q = new java.util.ArrayDeque<File>();
        q.add(dir);
        while (!q.isEmpty()) {
            File f = q.poll();
            if (f == null) continue;
            if (f.isFile()) {
                String n = f.getName();
                if (n.startsWith(".")) continue;
                if (n.endsWith(".js") || n.endsWith(".wsstate") || n.endsWith(".picked")) continue;
                if (f.length() <= 0 || f.lastModified() < minMtime) continue;
                addFile(ctx, source, f);
            } else if (f.isDirectory()) {
                File[] kids = f.listFiles();
                if (kids != null) for (File k : kids) q.add(k);
            }
        }
    }

    /** 只把目录里"名字命中清单"的文件入库（本次种子产物），无视文件时间。
     *  resume 秒完成场景文件是旧时间戳，addFiles 的 minMtime 过滤会把它滤掉。 */
    public static synchronized void addFilesByName(Context ctx, String source, File dir,
                                                   java.util.Set<String> names) {
        if (ctx == null || dir == null || names == null || names.isEmpty()) return;
        java.util.ArrayDeque<File> q = new java.util.ArrayDeque<File>();
        q.add(dir);
        while (!q.isEmpty()) {
            File f = q.poll();
            if (f == null) continue;
            if (f.isFile()) {
                String n = f.getName();
                if (!names.contains(n)) continue;
                if (f.length() <= 0) continue;
                addFile(ctx, source, f);
            } else if (f.isDirectory()) {
                File[] kids = f.listFiles();
                if (kids != null) for (File k : kids) q.add(k);
            }
        }
    }

    /** hash -> 真名（由线路 resolve 阶段写入，addFile 取名字用）。 */
    private static final java.util.Map<String, String> NAMES = new java.util.HashMap<String, String>();

    /** 线路解析出真实文件名时登记，例如 dd8255ecdc7c -> Big Buck Bunny.mp4 */
    public static synchronized void noteName(String key, String realName) {
        if (key == null || realName == null) return;
        String k = key.startsWith("dl-") ? key.substring(3) : key;
        if (k.length() > 12) k = k.substring(0, 12);
        NAMES.put(k.toLowerCase(), realName);
        Log.i(TAG, "noteName " + k.toLowerCase() + " -> " + realName);
        if (NAMES.size() > 200) NAMES.clear();
    }

    private static String realNameOf(String fileName) {
        if (fileName == null) return null;
        String k = fileName.startsWith("dl-") ? fileName.substring(3) : fileName;
        if (k.length() > 12) k = k.substring(0, 12);
        String r = NAMES.get(k.toLowerCase());
        Log.i(TAG, "realNameOf " + k.toLowerCase() + " -> " + r);
        return r;
    }

    /** 兜底：扫描下载目录，把已落盘的成品文件全部入账并搬到公开目录。
     *  不依赖任何单条线路的回调，云端/本地 BT/离线都走这里。 */
    public static synchronized void sweep(Context ctx) {
        if (ctx == null) return;
        // 有任务在下载时绝对不能扫：sweep 会把"大小 9 秒不变"的文件当成已完成，
        // 搬进 MediaStore 并删掉源文件；下载中途卡顿一下（切 peer/等 tracker）就会
        // 被误判完成，半截文件被搬走、下载彻底中断（实测 479MB 时被搬走）。
        if (LiveTask.running) {
            Log.i(TAG, "sweep skip: 有任务在下载");
            return;
        }
        // 下载目录已经改到内部存储（绕开 /sdcard 的 FUSE 开销），
        // 所以两处都要扫，否则内部存储下完的文件永远进不了 tasks.jsonl
        java.util.List<File> dirs = new java.util.ArrayList<File>();
        File in = ctx.getFilesDir();
        if (in != null) dirs.add(new File(in, "downloads"));
        File ext = ctx.getExternalFilesDir("downloads");
        if (ext != null) dirs.add(ext);
        for (File dir : dirs) sweepDir(ctx, dir);
    }

    private static void sweepDir(Context ctx, File dir) {
        try {
            if (dir == null || !dir.exists()) return;
            File[] fs = dir.listFiles();
            if (fs == null) return;
            for (File f : fs) {
                if (f == null || !f.isFile()) continue;
                String n = f.getName();
                if (n.endsWith(".json") || n.endsWith(".jsonl") || n.endsWith(".md")
                        || n.endsWith(".log") || n.endsWith(".txt") || n.endsWith(".tmp")
                        || n.endsWith(".part")) continue;
                // 稀疏文件的 length() 恒等于完整大小（libtorrent 预分配），
                // 用它判断「大小稳定」会让下载中的任务立刻被当成完成。
                // 取实际占用块数（st_blocks*512）才是真实写入量。
                long a = actualBytes(f);
                if (a <= 0) continue;
                // 刚被写过的文件一律跳过：下载失败/中断时引擎会留下半成品，
                // 只看"9 秒大小不变"会把 203MB / 3GB 的残片当成成品搬进公开目录。
                // 5 分钟内修改过的不算成品，交给 onDone 那条正规路径处理。
                if (System.currentTimeMillis() - f.lastModified() < 5 * 60_000L) {
                    Log.i(TAG, "sweep skip recent " + f.getName());
                    continue;
                }
                // 还在写的文件大小会变：连续 3 次、每次间隔 3s 都不变才算成品
                // （原来只隔 1.2s 复测一次，下载限速暂停时会误判成已完成）
                boolean stable = true;
                for (int k = 0; k < 3; k++) {
                    try { Thread.sleep(3000L); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); return; }
                    if (!f.exists() || actualBytes(f) != a) { stable = false; break; }
                }
                if (!stable) { Log.i(TAG, "sweep skip unstable " + n); continue; }
                Log.i(TAG, "sweep stable " + n + " " + a + "B");
                // source 用当前任务实际走的线路；sweep 是兜底路径，
                // onDone 那条会自带 val$line，这里补上同样的信息
                addFile(ctx, com.coretools.magnet.LiveTask.lineOrLast(), f);
            }
        } catch (Throwable t) { Log.w(TAG, "sweep " + t); }
    }

    /** 延迟扫盘：下载刚报 100% 时最后一块可能还在写，等 3 秒再搬。 */
    /** 文件实际写入的字节数；稀疏文件用 st_blocks*512，普通文件退回 length()。 */
    private static long actualBytes(File f) {
        try {
            android.system.StructStat st = android.system.Os.stat(f.getAbsolutePath());
            long blocks = st.st_blocks * 512L;
            if (blocks > 0) return Math.min(blocks, f.length());
        } catch (Throwable ignore) { }
        return f.length();
    }

    public static void sweepDelayed(final Context ctx) {
        if (ctx == null) return;
        final Context app = ctx.getApplicationContext();
        new Thread(new Runnable() {
            public void run() {
                try { Thread.sleep(3000L); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
                sweep(app);
            }
        }, "sweep-delayed").start();
    }

    /** 任务开始：立刻落一条 running=true，界面「下载中」直接读这个，不靠内存变量。 */
    public static synchronized void startTask(Context ctx, String name) {
        if (ctx == null) return;
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            List<String> rows = readRows(f);
            JSONObject o = new JSONObject();
            o.put("name", name == null ? "" : name);
            o.put("size", 0);
            o.put("uri", "");
            o.put("source", "");
            o.put("ts", System.currentTimeMillis());
            o.put("running", true);
            rows.add(0, o.toString());
            while (rows.size() > MAX) rows.remove(rows.size() - 1);
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "startTask " + name);
        } catch (Throwable t) { Log.w(TAG, "startTask " + t); }
    }

    /** 任务收尾：把 running=true 的这条去掉（成功的由 addFile 另写一条）。 */
    public static synchronized void endTask(Context ctx) {
        if (ctx == null) return;
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            List<String> rows = readRows(f);
            List<String> keep = new ArrayList<String>();
            for (String r : rows) {
                try {
                    JSONObject o = new JSONObject(r);
                    if (o.optBoolean("running", false)) continue;
                } catch (Throwable ignore) { }
                keep.add(r);
            }
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : keep) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "endTask rows " + rows.size() + " -> " + keep.size());
        } catch (Throwable t) { Log.w(TAG, "endTask " + t); }
    }

    /** 正在下载的任务（tasks.jsonl 里 running=true 的）。 */
    public static List<JSONObject> listRunning(Context ctx) {
        List<JSONObject> out = new ArrayList<JSONObject>();
        for (JSONObject o : list(ctx)) {
            if (o.optBoolean("running", false)) out.add(o);
        }
        return out;
    }

    public static List<JSONObject> list(Context ctx) {
        List<JSONObject> out = new ArrayList<JSONObject>();
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            if (!f.exists()) return out;
            for (String s : readRows(f)) {
                try {
                    JSONObject o = new JSONObject(s);
                    if (o.optBoolean("running", false)) continue;   // 下载中的不算已完成
                    out.add(o);
                } catch (Throwable ignore) { }
            }
        } catch (Throwable t) { Log.w(TAG, "list " + t); }
        return out;
    }

    /** 只删记录，不动已经下载好的文件。 */
    public static synchronized void remove(Context ctx, long ts, String name) {
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            List<String> rows = readRows(f);
            List<String> keep = new ArrayList<String>();
            for (String s : rows) {
                boolean hit = false;
                try {
                    JSONObject o = new JSONObject(s);
                    hit = o.optLong("ts", -1) == ts && name.equals(o.optString("name", ""));
                } catch (Throwable ignore) { }
                if (!hit) keep.add(s);
            }
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : keep) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "removed, left=" + keep.size());
        } catch (Throwable t) { Log.w(TAG, "remove " + t); }
    }

    /**
     * 把所有 running=true 的记录改成 running=false。
     *
     * <p>原来 LiveTask.finish() 只清内存标志，tasks.jsonl 里
     * {@code "running":true} 的记录永远留着，NewUi 的 listRunning()
     * 会一直返回它 —— 表现就是「点了取消，数据层停了，但卡片还在」。
     */
    public static synchronized void clearRunning(Context ctx) {
        try {
            File f = new File(ctx.getFilesDir(), "tasks.jsonl");
            if (!f.exists()) return;
            List<String> rows = readRows(f);
            List<String> out = new ArrayList<String>();
            int n = 0;
            for (String s : rows) {
                try {
                    JSONObject o = new JSONObject(s);
                    if (o.optBoolean("running", false)) {
                        o.put("running", false);
                        n++;
                        out.add(o.toString());
                    } else {
                        out.add(s);
                    }
                } catch (Throwable ignore) { out.add(s); }
            }
            if (n == 0) return;
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : out) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "clearRunning 清了 " + n + " 条");
        } catch (Throwable t) { Log.w(TAG, "clearRunning " + t); }
    }

    public static synchronized void clear(Context ctx) {
        try {
            new File(ctx.getFilesDir(), "tasks.jsonl").delete();
            Log.i(TAG, "cleared");
        } catch (Throwable t) { Log.w(TAG, "clear " + t); }
    }

    private static List<String> readRows(File f) {
        List<String> rows = new ArrayList<String>();
        if (f == null || !f.exists()) return rows;
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) if (s.trim().length() > 0) rows.add(s);
            br.close();
        } catch (Throwable t) { Log.w(TAG, "read " + t); }
        return rows;
    }

    /** 内容是不是 WsResume 的 .wsstate：首行纯数字(total)，后续行是 a,b,c 三段数字。 */
    private static boolean looksLikeWsState(java.io.File f) {
        try {
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String l1 = br.readLine();
            if (l1 == null || !l1.trim().matches("\\d+")) { br.close(); return false; }
            int ok = 0;
            String ln;
            while ((ln = br.readLine()) != null && ok < 5) {
                ln = ln.trim();
                if (ln.length() == 0) continue;
                if (!ln.matches("\\d+,\\d+,\\d+")) { br.close(); return false; }
                ok++;
            }
            br.close();
            return ok > 0;
        } catch (Throwable t) { return false; }
    }
}
