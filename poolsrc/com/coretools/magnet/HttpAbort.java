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
    private static final List<HttpURLConnection> LIVE =
            Collections.synchronizedList(new ArrayList<HttpURLConnection>());

    private HttpAbort() {
    }

    public static void register(HttpURLConnection c) {
        if (c == null) return;
        LIVE.add(c);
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

    /** 关掉所有在用连接，让阻塞的 read 立刻抛异常。 */
    public static void abortAll() {
        int n;
        try {
            n = LIVE.size();
        } catch (Throwable t) {
            return;
        }
        if (n == 0) return;
        List<HttpURLConnection> copy;
        try {
            copy = new ArrayList<HttpURLConnection>(LIVE);
        } catch (Throwable t) {
            return;
        }
        for (int i = 0; i < copy.size(); i++) {
            try {
                copy.get(i).disconnect();
            } catch (Throwable ignore) {
            }
        }
        try {
            LIVE.clear();
        } catch (Throwable ignore) {
        }
        Log.i(TAG, "[httpabort] 已断开 " + copy.size() + " 个连接");
    }
}
