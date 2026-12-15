package com.coretools.magnet;

/** 调 libscudofix.so 关掉 Scudo 的内存标记/加固，规避 libtorrent 的 heap corruption abort。 */
public final class NativeFix {
    private static volatile boolean done = false;
    private static volatile int result = -999;

    private NativeFix() { }

    public static synchronized void apply() {
        if (done) return;
        done = true;
        try {
            System.loadLibrary("scudofix");
            result = patch();
            android.util.Log.i("NativeFix", "android_mallopt patch result=" + result);
        } catch (Throwable t) {
            result = -1000;
            android.util.Log.w("NativeFix", "patch failed " + t.getClass().getSimpleName()
                    + ": " + t.getMessage());
        }
    }

    private static native int patch();
}
