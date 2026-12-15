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
        new Thread(new Runnable() {
            public void run() {
                try {
                    purge(ctx, line, name);
                } catch (Throwable t) {
                    Log.w(TAG, "purge " + line + " 失败 " + t);
                }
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
