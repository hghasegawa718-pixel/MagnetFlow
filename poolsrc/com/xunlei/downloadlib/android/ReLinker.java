package com.xunlei.downloadlib.android;

import android.content.Context;

/** 编译期存根：真实实现是 dec3/smali 里的 ReLinker（把 so 解压到私有目录再 load）。 */
public class ReLinker {
    public static void loadLibrary(Context ctx, String name) { }
    public static void loadLibrary(Context ctx, String name, LoadListener l) { }
    public interface LoadListener {
        void success();
        void failure(Throwable t);
    }
}
