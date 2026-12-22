package com.coretools.magnet;

import android.util.Log;

import java.net.HttpURLConnection;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * HTTP 连接注册表：让「准备中」阶段也能被取消。
 *
 * <p>问题背景：取消靠 LiveTask 的看门狗调 {@code workThread.interrupt()}，
 * 但准备阶段（云端转存、列文件、拿直链）阻塞在
 * {@code HttpURLConnection.getResponseCode()} / {@code read()} 上，
 * {@code interrupt()} 对它们完全无效 —— 于是任务卡在「准备中」，
 * 点取消没有任何反应，要等 30~40 秒的 readTimeout 才自己退出。
 *
 * <p>把 JDK 的 HttpURLConnection 注册进来，取消时逐个 disconnect()，
 * 阻塞的 read 会立刻抛异常，准备阶段就能马上停。
 */
public final class HttpAbort {

    private static final String TAG = "CoreTools";
    private static final java.util.Map<HttpURLConnection, LiveTask.Run> LIVE =
            Collections.synchronizedMap(new java.util.IdentityHashMap<HttpURLConnection, LiveTask.Run>());

    private HttpAbort() {
    }

    public static void register(HttpURLConnection c) {
        if (c == null) return;
        LiveTask.Run owner = LiveTask.cur();
        LIVE.put(c, owner);
        if (owner != null && (owner.cancel || owner.finished)) unregister(c);
    }

    public static void unregister(HttpURLConnection c) {
        if (c == null) return;
        try {
            LIVE.remove(c);
        } catch (Throwable ignore) {
        }
        try {
            c.disconnect();
        } catch (Throwable ignore) {
        }
    }

    /** 兼容旧调用：只中止调用者名下的连接，未绑定时只处理旧服务。 */
    public static void abortAll() {
        abort(LiveTask.cur());
    }

    static void abort(LiveTask.Run owner) {
        List<HttpURLConnection> copy = new ArrayList<>();
        synchronized (LIVE) {
            java.util.Iterator<java.util.Map.Entry<HttpURLConnection, LiveTask.Run>> it = LIVE.entrySet().iterator();
            while (it.hasNext()) {
                java.util.Map.Entry<HttpURLConnection, LiveTask.Run> entry = it.next();
                if (entry.getValue() == owner) { copy.add(entry.getKey()); it.remove(); }
            }
        }
        for (HttpURLConnection c : copy) try { c.disconnect(); } catch (Exception ignored) { }
        if (copy.isEmpty()) return;
        Log.i(TAG, "[httpabort] 已断开 " + copy.size() + " 个连接");
    }
}
