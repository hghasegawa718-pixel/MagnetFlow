package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.HttpURLConnection;
import java.net.InetSocketAddress;
import java.net.Proxy;
import java.net.URL;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** 侧栏小工具：代理连通性测试、日志导出。 */
public final class Tools {
    private static final String TAG = "Tools";

    private Tools() { }

    /** 代理连通性测试：直连 + 走代理各测一次，返回可读结果。 */
    public static String testProxy(Context ctx) {
        String proxy = ctx.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "");
        StringBuilder sb = new StringBuilder();
        sb.append("直连：").append(probe(null)).append('\n');
        if (proxy == null || proxy.trim().length() == 0) {
            sb.append("代理：未配置（保存代理后再测）");
            return sb.toString();
        }
        Proxy p = parse(proxy.trim());
        if (p == null) { sb.append("代理：格式不对，应为 host:port"); return sb.toString(); }
        sb.append("代理 ").append(proxy.trim()).append("：").append(probe(p));
        return sb.toString();
    }

    private static Proxy parse(String s) {
        try {
            int c = s.lastIndexOf(':');
            if (c <= 0) return null;
            String host = s.substring(0, c);
            int port = Integer.parseInt(s.substring(c + 1).trim());
            return new Proxy(Proxy.Type.HTTP, new InetSocketAddress(host, port));
        } catch (Throwable t) { return null; }
    }

    private static String probe(Proxy p) {
        String[] urls = {"https://www.gstatic.com/generate_204", "https://api.ip.sb/ip"};
        for (String u : urls) {
            HttpURLConnection c = null;
            long t0 = System.currentTimeMillis();
            try {
                c = (HttpURLConnection) (p == null ? new URL(u).openConnection() : new URL(u).openConnection(p));
                c.setConnectTimeout(8000);
                c.setReadTimeout(8000);
                c.setRequestProperty("User-Agent", "CoreTools/1.0");
                int code = c.getResponseCode();
                long ms = System.currentTimeMillis() - t0;
                if (code > 0) return "通（HTTP " + code + "，" + ms + "ms）";
            } catch (Throwable e) {
                long ms = System.currentTimeMillis() - t0;
                if (u.equals(urls[urls.length - 1])) return "不通（" + ms + "ms，" + shortErr(e) + "）";
            } finally { if (c != null) c.disconnect(); }
        }
        return "不通";
    }

    private static String shortErr(Throwable e) {
        String m = e.getMessage();
        if (m == null) m = e.getClass().getSimpleName();
        return m.length() > 60 ? m.substring(0, 60) : m;
    }

    /** 清缓存（WebView/图片等），返回释放字节。 */
    public static long clearCache(Context ctx) {
        long before = dirSize(ctx.getCacheDir());
        deleteContents(ctx.getCacheDir());
        try {
            new android.os.Handler(android.os.Looper.getMainLooper()).post(new Runnable() {
                public void run() {
                    try { new android.webkit.WebView(ctx).clearCache(true); } catch (Throwable ignore) { }
                }
            });
        } catch (Throwable ignore) { }
        long after = dirSize(ctx.getCacheDir());
        return Math.max(0, before - after);
    }

    private static void deleteContents(java.io.File dir) {
        if (dir == null || !dir.exists()) return;
        java.io.File[] fs = dir.listFiles();
        if (fs == null) return;
        for (java.io.File f : fs) {
            if (f.isDirectory()) { deleteContents(f); f.delete(); }
            else f.delete();
        }
    }

    /** 存储明细：应用数据 / 缓存 / 已下载。 */
    public static String storageSummary(Context ctx) {
        long data = dirSize(ctx.getFilesDir());
        long cache = dirSize(ctx.getCacheDir());
        long pub = 0;
        try {
            android.database.Cursor cur = ctx.getContentResolver().query(
                    android.provider.MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                    new String[]{android.provider.MediaStore.Downloads.SIZE},
                    android.provider.MediaStore.Downloads.RELATIVE_PATH + " LIKE ?",
                    new String[]{"%" + PubMove.SUB + "%"}, null);
            if (cur != null) {
                while (cur.moveToNext()) pub += cur.getLong(0);
                cur.close();
            }
        } catch (Throwable ignore) { }
        return "应用数据 " + humanSize(data) + "\n缓存 " + humanSize(cache)
                + "\n已下载 " + humanSize(pub);
    }

    private static long dirSize(java.io.File dir) {
        long n = 0;
        if (dir == null || !dir.exists()) return 0;
        java.io.File[] fs = dir.listFiles();
        if (fs == null) return 0;
        for (java.io.File f : fs) n += f.isDirectory() ? dirSize(f) : fileUse(f);
        return n;
    }

    /** 文件实际占用（稀疏文件按块算，别把预分配的 GB 当已用）。 */
    private static long fileUse(java.io.File f) {
        try {
            android.system.StructStat st = android.system.Os.lstat(f.getAbsolutePath());
            long b = st.st_blocks * 512L;
            if (b > 0) return b;
        } catch (Throwable ignore) { }
        return f.length();
    }

    private static String humanSize(long b) {
        if (b >= 1L << 30) return String.format(java.util.Locale.US, "%.2f GB", b / 1073741824.0);
        if (b >= 1L << 20) return String.format(java.util.Locale.US, "%.1f MB", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + " KB";
        return b + " B";
    }

    /** 清理下载目录里的半截文件（.part/.tmp/.download 和 0 字节残留），返回释放字节数。 */
    public static long cleanTemp(Context ctx) {
        long freed = 0;
        try {
            java.io.File dir = ctx.getExternalFilesDir("downloads");
            if (dir == null) dir = new java.io.File(ctx.getFilesDir(), "downloads");
            freed = cleanTempIn(dir);
            // 磁力预览会在 cache/preview 留空壳目录与残留
            java.io.File pv = new java.io.File(ctx.getCacheDir(), "preview");
            freed += cleanTempIn(pv);
        } catch (Throwable t) { Log.w(TAG, "cleanTemp " + t); }
        return freed;
    }

    private static long cleanTempIn(java.io.File dir) {
        long freed = 0;
        if (dir == null || !dir.exists()) return 0;
        java.io.File[] fs = dir.listFiles();
        if (fs == null) return 0;
        for (java.io.File f : fs) {
            if (f.isDirectory()) { freed += cleanTempIn(f); continue; }
            String n = f.getName().toLowerCase();
            boolean junk = n.endsWith(".part") || n.endsWith(".tmp") || n.endsWith(".download");
            if (junk || f.length() == 0) {
                long len = f.length();
                if (f.delete()) freed += len;
            }
        }
        return freed;
    }

    /** 一键诊断：设备 / 网络 / 代理 / 号池 / 体检 / 最近日志，写成一段可复制文本。 */
    public static String diagnose(Context ctx) {
        StringBuilder sb = new StringBuilder();
        try {
            sb.append("CoreTools 诊断\n");
            sb.append("时间: ").append(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date())).append('\n');
            sb.append("版本: ").append(ver(ctx)).append('\n');
            sb.append("设备: ").append(android.os.Build.MANUFACTURER).append(' ')
                    .append(android.os.Build.MODEL).append(" / Android ")
                    .append(android.os.Build.VERSION.RELEASE).append('\n');

            boolean vpn = false, wifi = false;
            String iface = "";
            try {
                android.net.ConnectivityManager cm = (android.net.ConnectivityManager)
                        ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
                android.net.Network n = cm.getActiveNetwork();
                android.net.NetworkCapabilities cap = cm.getNetworkCapabilities(n);
                if (cap != null) {
                    vpn = cap.hasTransport(android.net.NetworkCapabilities.TRANSPORT_VPN);
                    wifi = cap.hasTransport(android.net.NetworkCapabilities.TRANSPORT_WIFI);
                }
            } catch (Throwable ignore) { }
            String proxy = ctx.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "");
            sb.append("网络: ").append(wifi ? "Wi-Fi" : "移动网络")
                    .append(vpn ? " + VPN" : " 无 VPN").append('\n');
            sb.append("BT 代理: ").append(proxy.length() == 0 ? "未配置" : proxy).append('\n');
            sb.append("仅 Wi-Fi 下载: ").append(Settings.onlyWifi(ctx) ? "开" : "关").append('\n');

            sb.append("\n号池: ");
            File ps = new File(ctx.getFilesDir(), "poolstatus.json");
            sb.append(readFile(ps)).append('\n');
            sb.append("体检报告(最近3轮):\n").append(HealthReport.summary(ctx, 3)).append('\n');
            sb.append("最近日志:\n").append(tail(new File(ctx.getFilesDir(), "poolmaint.log"), 15));
            return sb.toString();
        } catch (Throwable t) {
            return "诊断生成失败：" + t;
        }
    }

    private static String ver(Context c) {
        try {
            return c.getPackageManager().getPackageInfo(c.getPackageName(), 0).versionName;
        } catch (Throwable t) { return "?"; }
    }

    /** 把号池日志、状态、最近 logcat 打包成一个 txt，返回文件路径。 */
    public static String exportLogs(Context ctx) {
        File dir = ctx.getExternalFilesDir("logs");
        if (dir == null) dir = new File(ctx.getFilesDir(), "logs");
        if (!dir.exists()) dir.mkdirs();
        String ts = new SimpleDateFormat("MMdd-HHmmss", Locale.US).format(new Date());
        File out = new File(dir, "coretools-" + ts + ".txt");
        FileOutputStream fo = null;
        try {
            fo = new FileOutputStream(out);
            OutputStreamWriter w = new OutputStreamWriter(fo, "UTF-8");
            w.write("CoreTools 磁力 诊断日志\n");
            w.write("时间: " + new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date()) + "\n");
            w.write("设备: " + android.os.Build.MANUFACTURER + " " + android.os.Build.MODEL
                    + " / Android " + android.os.Build.VERSION.RELEASE + "\n");
            w.write("池状态: " + readFile(new File(ctx.getFilesDir(), "poolstatus.json")) + "\n\n");
            w.write("==== poolmaint.log（末尾 200 行）====\n");
            w.write(tail(new File(ctx.getFilesDir(), "poolmaint.log"), 200));
            w.write("\n==== logcat（近期，可能被系统限制）====\n");
            w.write(logcat(600));
            w.flush(); w.close();
            return out.getAbsolutePath();
        } catch (Throwable t) {
            Log.w(TAG, "export " + t);
            return "导出失败: " + t;
        } finally {
            try { if (fo != null) fo.close(); } catch (Throwable ignore) { }
        }
    }

    private static String readFile(File f) {
        try {
            if (!f.exists()) return "(无)";
            byte[] b = new byte[(int) f.length()];
            FileInputStream in = new FileInputStream(f);
            int n = in.read(b);
            in.close();
            return n > 0 ? new String(b, 0, n, "UTF-8") : "(空)";
        } catch (Throwable t) { return "(读取失败)"; }
    }

    private static String tail(File f, int lines) {
        try {
            if (!f.exists()) return "(无 poolmaint.log)\n";
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            java.util.ArrayDeque<String> q = new java.util.ArrayDeque<String>();
            String s;
            while ((s = br.readLine()) != null) {
                q.addLast(s);
                if (q.size() > lines) q.removeFirst();
            }
            br.close();
            StringBuilder b = new StringBuilder();
            for (String x : q) b.append(x).append('\n');
            return b.toString();
        } catch (Throwable t) { return "(读取失败: " + t + ")\n"; }
    }

    private static String logcat(int lines) {
        try {
            Process p = Runtime.getRuntime().exec(new String[]{"logcat", "-d", "-t", String.valueOf(lines),
                    "-v", "time", "PoolMaint:I", "PoolService:I", "PoolAlarm:I", "CloudCleanup:I",
                    "DelAudit:I", "SeedrTS:I", "DlWatch:I", "Tools:W", "*:S"});
            BufferedReader br = new BufferedReader(new InputStreamReader(p.getInputStream(), "UTF-8"));
            StringBuilder b = new StringBuilder();
            String s;
            int n = 0;
            while ((s = br.readLine()) != null && n < lines) { b.append(s).append('\n'); n++; }
            br.close();
            if (b.length() == 0) return "(系统未返回日志，用电脑 adb logcat 可看全量)\n";
            return b.toString();
        } catch (Throwable t) {
            return "(logcat 不可用: " + t + ")\n";
        }
    }
}
