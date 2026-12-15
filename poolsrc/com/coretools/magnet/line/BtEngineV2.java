package com.coretools.magnet.line;

import android.content.Context;
import android.util.Log;

import com.coretools.magnet.BtDownload;
import com.coretools.magnet.BtProbe;
import com.coretools.magnet.LiveTask;
import com.coretools.magnet.Settings;
import com.coretools.magnet.engine.DownloadListener;
import com.coretools.magnet.engine.LineEngine;
import com.coretools.magnet.model.LineProbe;

import java.io.File;
import java.net.Proxy;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/**
 * 本地 BT 线路 V2：支持「只下选中文件」。
 *
 * <p>老 {@code BtEngine.smali} 只会整包下载。这里复用 {@link BtDownload}
 * （libtorrent4j prioritizeFiles：没勾的 IGNORE，勾了的 DEFAULT），
 * 把它的异步 Listener 包装成 LineEngine 的同步 download。
 */
public final class BtEngineV2 implements LineEngine {
    private static final String TAG = "BtV2";

    public String name() {
        return "bt";
    }

    public void setProxy(Proxy p) {
    }

    public void setCredentialPool(List<Map<String, String>> l) {
    }

    public LineProbe probe(String magnet) {
        LineProbe p = new LineProbe("bt");
        try {
            p.hit = BtProbe.quick(magnet);
            p.detail = "BT/DHT（有 peer 即可下）";
        } catch (Throwable t) {
            p.hit = false;
            p.detail = "无法解析 infohash";
        }
        return p;
    }

    public boolean download(String magnet, File target, DownloadListener l) {
        final Context ctx = LiveTask.appCtx;
        if (ctx == null) {
            l.onError("bt: 没有 Context");
            return false;
        }
        // 选文件：把 1-based 选中索引转成 libtorrent4j 的 priority 数组（0=跳过 1=要）
        final int[] picks = Settings.selectedFiles();
        final int totalFiles = Settings.selTotalStatic;
        final int[] prio;
        if (picks != null && totalFiles > 0 && picks.length < totalFiles) {
            prio = new int[totalFiles];
            for (int p : picks) if (p >= 1 && p <= totalFiles) prio[p - 1] = 1;
            Log.i(TAG, "选文件下载 " + Settings.selIdxStatic + " / " + totalFiles);
        } else {
            prio = null;   // 整包
        }
        // bt 的 target 是目录（DownloadService 传 files/downloads）
        final File dir = target.isDirectory() || !target.exists() ? target : target.getParentFile();
        final CountDownLatch latch = new CountDownLatch(1);
        final boolean[] ok = {false};
        BtDownload.start(ctx, magnet, prio, dir, new BtDownload.Listener() {
            public void onState(String s) {
                Log.i(TAG, s);
            }

            public void onProgress(long done, long total, long bps) {
                l.onProgress(done, total, bps);
            }

            public void onDone(File d) {
                ok[0] = true;
                l.onDone(d, 0);
                latch.countDown();
            }

            public void onError(String msg) {
                l.onError("bt: " + msg);
                latch.countDown();
            }
        });
        try {
            // BT 下载可能很久（等 peer），同步等到结束；取消/看门狗由 LiveTask 管理
            while (!latch.await(2, TimeUnit.SECONDS)) {
                if (LiveTask.cancelled()) {
                    Log.i(TAG, "取消，等待 BtDownload 线程退出");
                    // BtDownload 轮询里自己检查 cancelled，会自行结束
                }
            }
        } catch (InterruptedException ie) {
            Thread.currentThread().interrupt();
        }
        return ok[0];
    }
}
