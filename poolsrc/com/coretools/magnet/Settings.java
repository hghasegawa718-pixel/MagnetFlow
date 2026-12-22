package com.coretools.magnet;

import android.content.Context;
import android.content.SharedPreferences;

/** 用户可调设置（侧栏 → 设置）。全部落在 cfg。 */
public final class Settings {
    private Settings() { }

    private static SharedPreferences sp(Context c) {
        return c.getApplicationContext().getSharedPreferences("cfg", Context.MODE_PRIVATE);
    }

    /** 下载完成弹通知。 */
    public static boolean notifyDone(Context c) { return sp(c).getBoolean("notify_done", true); }
    public static void setNotifyDone(Context c, boolean v) { sp(c).edit().putBoolean("notify_done", v).apply(); }

    /** 每轮维护结束时自动清理云端（真删 + 清回收站）。 */
    public static boolean autoClean(Context c) { return sp(c).getBoolean("auto_clean", true); }
    public static void setAutoClean(Context c, boolean v) { sp(c).edit().putBoolean("auto_clean", v).apply(); }

    /** 允许自动补号（关掉后只体检+清死号，不注册新号）。 */
    public static boolean autoRefill(Context c) { return sp(c).getBoolean("auto_refill", true); }
    public static void setAutoRefill(Context c, boolean v) { sp(c).edit().putBoolean("auto_refill", v).apply(); }

    /** pikpak 目标账号数（风控严时可调小，默认 4）。 */
    public static int pikpakTarget(Context c) { return sp(c).getInt("pk_target", 8); }
    public static void setPikpakTarget(Context c, int v) { sp(c).edit().putInt("pk_target", v).apply(); }

    /** 本地 BT 是否走 HTTP 代理（默认直连：DHT/UDP tracker 走 socks5 基本不通）。 */
    public static boolean btProxy(Context c) { return sp(c).getBoolean("bt_proxy", false); }
    public static void setBtProxy(Context c, boolean v) { sp(c).edit().putBoolean("bt_proxy", v).apply(); }

    /** 只在 Wi-Fi 下下载（避免跑流量）。 */
    public static boolean onlyWifi(Context c) { return sp(c).getBoolean("only_wifi", false); }
    public static void setOnlyWifi(Context c, boolean v) { sp(c).edit().putBoolean("only_wifi", v).apply(); }

    /** 进程内静态镜像：线路引擎没有 Context，直接读这个。空=全部文件。 */
    public static volatile String selIdxStatic = "";
    /** 种子内文件总数（选文件时由预览列表写入；0=未知）。 */
    public static volatile int selTotalStatic = 0;

    /** 用户勾选的离线文件序号（从 1 开始，逗号分隔；空=全部）。 */
    private static TaskSelection bound() {
        LiveTask.Run r = LiveTask.cur();
        return r == null ? null : r.selection;
    }
    public static String selectedIdx(Context c) {
        TaskSelection s = bound();
        return s != null ? s.csv : (c == null ? selIdxStatic : sp(c).getString("sel_idx", ""));
    }
    public static void setSelectedIdx(Context c, String v) {
        selIdxStatic = v == null ? "" : v;
        sp(c).edit().putString("sel_idx", selIdxStatic).apply();
    }

    /** 选中文件的「文件名 + 大小」列表（每行 name\tsize），跨线路按名字匹配用：
     *  索引是按预览列表存的，云端复用列表的顺序/条数可能不同，索引会错位。 */
    public static volatile String selNamesStatic = "";

    public static String selectedNames(Context c) {
        TaskSelection s = bound();
        if (s != null) return s.names;
        if (c == null) return selNamesStatic;
        String v = sp(c).getString("sel_names", "");
        if (v != null && v.length() > 0) selNamesStatic = v;
        return selNamesStatic == null ? "" : selNamesStatic;
    }

    public static void setSelectedNames(Context c, String v) {
        selNamesStatic = v == null ? "" : v;
        if (c != null) sp(c).edit().putString("sel_names", selNamesStatic).apply();
    }

    /** 预览时种子内文件总数（0=未知）；进程重启后从持久化读回。 */
    public static int selectedTotal() {
        TaskSelection s = bound();
        if (s != null) return s.total;
        if (selTotalStatic == 0 && LiveTask.appCtx != null) {
            try { selTotalStatic = sp(LiveTask.appCtx).getInt("sel_total", 0); } catch (Throwable ignore) { }
        }
        return selTotalStatic;
    }

    public static void setSelectedTotal(Context c, int total) {
        selTotalStatic = total;
        sp(c).edit().putInt("sel_total", total).apply();
    }

    /** 解析选中文件序号（1-based，升序）。null=整包（未选或全选）。 */
    public static int[] selectedFiles() {
        TaskSelection snapshot = bound();
        if (snapshot != null) return snapshot.files();
        String s = selIdxStatic == null ? "" : selIdxStatic.trim();
        // 进程重启后 static 是空的，从持久化读回（host 侧改 cfg.xml 也能生效）
        if (s.length() == 0 && LiveTask.appCtx != null) {
            s = selectedIdx(LiveTask.appCtx);
            selIdxStatic = s;
            selTotalStatic = sp(LiveTask.appCtx).getInt("sel_total", 0);
        }
        if (s.length() == 0) return null;
        java.util.List<Integer> out = new java.util.ArrayList<Integer>();
        for (String p : s.split(",")) {
            try {
                int v = Integer.parseInt(p.trim());
                if (v > 0 && !out.contains(v)) out.add(v);
            } catch (Throwable ignore) { }
        }
        if (out.isEmpty()) return null;
        java.util.Collections.sort(out);
        int[] a = new int[out.size()];
        for (int i = 0; i < a.length; i++) a[i] = out.get(i);
        return a;
    }

    /** 用户是否勾选了"部分文件"（非整包）。 */
    /** 用户选中文件的总大小（selectedNames 每行 "name\tsize" 求和）；0=未知/没选部分文件。 */
    public static long selectedBytes() {
        TaskSelection snapshot = bound();
        if (snapshot != null) return snapshot.bytes();
        try {
            String sn = selNamesStatic;
            if (sn == null || sn.length() == 0) return 0;
            long sum = 0;
            for (String ln : sn.split("\n")) {
                String[] p = ln.split("\t");
                if (p.length > 1) {
                    try { sum += Long.parseLong(p[p.length - 1].trim()); } catch (Throwable ignore) { }
                }
            }
            return sum;
        } catch (Throwable t) { return 0; }
    }

    public static boolean partialPick() {
        TaskSelection snapshot = bound();
        if (snapshot != null) return snapshot.partial();
        if (LiveTask.appCtx != null && selTotalStatic == 0) {
            selTotalStatic = sp(LiveTask.appCtx).getInt("sel_total", 0);
        }
        int[] f = selectedFiles();
        return f != null && selTotalStatic > 0 && f.length < selTotalStatic;
    }

    /** 清洗单个路径段（去非法字符）。 */
    public static String sanitizeSeg(String n) {
        if (n == null) return "file";
        String s = n.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
        return s.isEmpty() || s.equals(".") || s.equals("..") ? "file" : s;
    }

    /** 把种子内相对路径（如 "Movie/Subs/en.srt"）落到 dir 下，保留目录层级。 */
    public static java.io.File subPath(java.io.File dir, String relPath) {
        java.io.File f = dir;
        String p = relPath == null ? "" : relPath;
        String[] parts = p.split("/");
        for (int i = 0; i < parts.length - 1; i++) {
            if (parts[i].length() == 0) continue;
            f = new java.io.File(f, sanitizeSeg(parts[i]));
        }
        String last = parts.length > 0 ? sanitizeSeg(parts[parts.length - 1]) : "file";
        return new java.io.File(f, last);
    }

    /** 后台巡检间隔（分钟）：10 / 15 / 30。 */
    public static int intervalMin(Context c) { return sp(c).getInt("maint_min", 10); }
    public static void setIntervalMin(Context c, int v) { sp(c).edit().putInt("maint_min", v).apply(); }

    public static long intervalMs(Context c) {
        int m = intervalMin(c);
        if (m < 5) m = 5;
        if (m > 120) m = 120;
        return m * 60 * 1000L;
    }
}
