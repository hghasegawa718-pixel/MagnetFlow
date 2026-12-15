package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import java.io.File;

/**
 * 任务结束后清理下载目录里的空壳。
 *
 * <p>背景：多文件种子（BT 线路）会下到 {@code downloads/<片子名>/xxx.mp4}，
 * 取消或失败时只删了文件，留下空目录。实测残留过 3.1MB 的目录。
 * 这里在每次任务结束时把空目录递归扫掉，覆盖所有线路。
 */
public final class DirCleanup {

    private DirCleanup() {
    }

    public static void sweepAsync(final Context ctx) {
        if (ctx == null) return;
        new Thread(new Runnable() {
            public void run() {
                try {
                    File priv = new File(ctx.getFilesDir(), "downloads");
                    sweep(priv);
                    File ext = ctx.getExternalFilesDir("downloads");
                    if (ext != null && !ext.getAbsolutePath().equals(priv.getAbsolutePath())) {
                        sweep(ext);
                    }
                } catch (Throwable t) {
                    Log.w("CoreTools", "[dircleanup] " + t);
                }
            }
        }, "dir-cleanup").start();
    }

    /** 递归删掉 root 下所有空目录，root 本身保留。 */
    public static int sweep(File root) {
        if (root == null || !root.isDirectory()) return 0;
        return sweepInner(root);
    }

    private static int sweepInner(File dir) {
        int n = 0;
        File[] kids = dir.listFiles();
        if (kids == null) return 0;
        for (File k : kids) {
            if (!k.isDirectory()) continue;
            n += sweepInner(k);
            String[] left = k.list();
            if (left == null || left.length == 0) {
                if (k.delete()) n++;
            }
        }
        return n;
    }
}
