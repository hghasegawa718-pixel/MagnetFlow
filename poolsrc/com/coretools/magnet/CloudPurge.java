package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

/**
 * 单任务云端清理：下载完成 / 中途取消时，立刻把这条任务在云端的那份删掉。
 *
 * <p>为什么要它：以前 {@code PikpakPick.purgeRecent} / {@code CilizhaiV1.purgeFid}
 * 只在 AutoTest 里被调用过，**生产路径一次都没调**，所以下载完云端文件一直留着；
 * terabox / seedr / torbox 连删除实现都没有。
 *
 * <p>删除用的是「彻底删」而不是进回收站：
 * <ul>
 *   <li>pikpak: {@code POST /drive/v1/files:batchDelete}（服务端直接移除，不进回收站）</li>
 *   <li>terabox: 先按路径 delete，再 {@code /api/recycle/clear} 清空回收站</li>
 * </ul>
 */
public final class CloudPurge {

    private static final String TAG = "CloudPurge";

    private CloudPurge() {
    }

    /** 已处理过的 line|name，避免 finish() 被多次调用时重复发起删除。 */
    private static final java.util.Set<String> DONE =
            java.util.Collections.synchronizedSet(new java.util.HashSet<String>());

    /** 名字归一化：只留小写字母数字。magnet 的 dn 里空格常被写成 '+'，云端名可能带括号/点号。 */
    static String alnum(String s) {
        if (s == null) return "";
        s = s.replaceAll("\\(\\d+\\)", "");   // 29.48: 去掉 PikPak 重名后缀 "(1)"
        StringBuilder b = new StringBuilder();
        String t = s.toLowerCase(java.util.Locale.ROOT);
        for (int i = 0; i < t.length(); i++) {
            char c = t.charAt(i);
            if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) b.append(c);
        }
        return b.toString();
    }

    private static String[] selNames() {
        try {
            String ns = null;
            LiveTask.Run r = LiveTask.cur();
            if (r == null) { try { r = UiTaskControls.primary(); } catch (Throwable ignore) { } }
            if (r != null && r.selection != null && r.selection.names != null
                    && r.selection.names.length() > 0) ns = r.selection.names;
            if (ns == null || ns.length() == 0) ns = LiveTask.sSelNames;
            if (ns == null || ns.length() == 0) return new String[0];
            java.util.List<String> out = new java.util.ArrayList<String>();
            String[] lines = ns.split("\n");
            for (int i = 0; i < lines.length && out.size() < 40; i++) {
                String ln = lines[i];
                int sp = ln.lastIndexOf('\t');
                String nm = sp > 0 ? ln.substring(0, sp) : ln;
                nm = nm.trim();
                if (nm.length() >= 2) out.add(nm);
            }
            return out.toArray(new String[0]);
        } catch (Throwable t) { return new String[0]; }
    }

    private static String dnOfMagnet() {
        try {
            String m = LiveTask.g_sMagnet();
            if (m == null) return "";
            int i = m.indexOf("dn=");
            if (i < 0) return "";
            String s = m.substring(i + 3);
            int amp = s.indexOf('&');
            if (amp >= 0) s = s.substring(0, amp);
            return java.net.URLDecoder.decode(s.replace("+", "%2B"), "UTF-8");
        } catch (Throwable t) { return ""; }
    }

    /** 异步清理，不阻塞任务收尾。 */
    public static void purgeAsync(final Context ctx, final String line, final String name) {
        if (ctx == null || line == null || line.length() == 0) return;
        // finish() 实测会被调用 2~3 次（取消 + 引擎退出各一次），
        // 同一任务只清一次，别浪费请求。
        String key = line + "|" + (name == null ? "" : name);
        if (!DONE.add(key)) {
            Log.i(TAG, "跳过重复清理 " + key);
            return;
        }
        // 清理线程是新建的 ThreadLocal 里没有 Run → 在调用方线程先快照选中文件名
        final String[] selSnap = selNames();
        final String dnSnap = dnOfMagnet();
        new Thread(new Runnable() {
            public void run() {
              // 29.46：seedr 试提交的云条目有时要过一会儿才出现在 list 里（实测第一次清 0、下一轮才清掉）
              // → 重试窗口从 65s 拉长到 ~6.5 分钟（15/30/60/120/180s）。
              long[] delays = {0L, 15000L, 30000L, 60000L, 120000L, 180000L};
              for (int attempt = 0; attempt < delays.length; attempt++) {
                try {
                    if (delays[attempt] > 0L) Thread.sleep(delays[attempt]);
                    boolean ok = purge(ctx, line, name);
                    // 29.33：换线后（如 torbox 429 → seedr）在“准备中”取消时，LiveTask.name 往往不是
                    // 种子名（"抓取元数据中"/"2 个文件"）→ 按名删 0；用磁力 dn 兜底再清一次
                    // （seedr 云端文件夹名就是 dn；第 13 轮 Metropolis 残留即此因）。
                    if (!ok) {
                        String dn = dnSnap;
                        if (dn.length() >= 2 && !dn.equals(name)) {
                            boolean ok2 = purge(ctx, line, dn);
                            Log.i(TAG, "dn 兜底清理 line=" + line + " name=" + dn + " ok=" + ok2);
                            ok = ok2;
                        }
                    }
                    // 29.42：云端名不一定是 dn（实测 dn "Sherlock.Jr.1924.REMASTERED..." → 云端
                    // "Sherlock Jr 1924 MoC Bluray BDrip 1080p..."，字面/归一化都匹配不上）。
                    // 用预览里选中的真实文件名（TaskSelection.names）再兜底。
                    if (!ok) {
                        String[] sns = selSnap;
                        for (int i = 0; i < sns.length; i++) {
                            if (sns[i].equals(name)) continue;
                            boolean ok3 = purge(ctx, line, sns[i]);
                            Log.i(TAG, "选名兜底清理 line=" + line + " name=" + sns[i] + " ok=" + ok3);
                            if (ok3) { ok = true; break; }
                        }
                    }
                    if (ok) break;
                } catch (Throwable t) {
                    Log.w(TAG, "purge " + line + " 失败 " + t);
                }
              }
              DONE.remove(key);
            }
        }, "cloud-purge").start();
    }

    /** 同步清理（评测脚本可直接调）。返回是否确认清理过。 */
    public static boolean purge(Context ctx, String line, String name) {
        Log.i(TAG, "purge 开始 line=" + line + " name=" + name);
        if ("pikpak".equals(line)) {
            // batchDelete 是按 id 删的，先按名字找 id
            int n = PikpakPick.purgeByName(ctx, name);
            Log.i(TAG, "pikpak 已删 " + n + " 个");
            return n > 0;
        }
        if ("terabox".equals(line)) {
            int n = TeraboxPurge.purgeByName(ctx, name);
            Log.i(TAG, "terabox 已删 " + n + " 个");
            return n > 0;
        }
        if ("cilizhai".equals(line)) {
            // 以前这里是「交给引擎内部 purgeFid」的空实现，
            // 而 CloudCleanup 只在 PoolMaint/PoolAlarm 里跑（每天一次），
            // 结果云端文件长期不退。这里改成 finish 时直接清这个号。
            int n = CilizhaiPurge.purgeByName(ctx, name);
            Log.i(TAG, "cilizhai 已清 " + n + " 个（" + name + "）");
            return n >= 0;
        }
        if ("seedr".equals(line)) {
            int n = SeedrPurge.purgeByName(ctx, name);
            Log.i(TAG, "seedr 已删 " + n + " 个任务");
            return n > 0;
        }
        if ("torbox".equals(line)) {
            int n = TorboxPurge.purgeByName(ctx, name);
            Log.i(TAG, "torbox 已删 " + n + " 个任务");
            return n > 0;
        }
        return false;
    }
}
