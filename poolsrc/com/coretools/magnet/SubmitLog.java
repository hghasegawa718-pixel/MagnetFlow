package com.coretools.magnet;

import android.util.Log;

/** 提交链路打点：写 files/submit.log（logcat 会被刷掉）。 */
public final class SubmitLog {
    private SubmitLog() { }

    public static String shortOf(String s) {
        if (s == null) return "null";
        return s.length() > 90 ? s.substring(0, 90) + "…" : s;
    }

    public static void log(String s) {
        try {
            String line = new java.text.SimpleDateFormat("MM-dd HH:mm:ss.SSS", java.util.Locale.US)
                    .format(new java.util.Date()) + " " + s + "\n";
            java.io.File f = null;
            try {
                Object app = Class.forName("android.app.ActivityThread")
                        .getMethod("currentApplication").invoke(null);
                if (app instanceof android.content.Context) {
                    f = new java.io.File(((android.content.Context) app).getFilesDir(), "submit.log");
                }
            } catch (Throwable ignore) { }
            if (f == null) f = new java.io.File("/data/data/org.magnetflow.app/files/submit.log");
            java.io.FileOutputStream fo = new java.io.FileOutputStream(f, true);
            fo.write(line.getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i("SubmitLog", s);
        } catch (Throwable ignore) { }
    }

    public static void onRouteThread(String magnet) { log("MainActivity$5.run enter magnet=" + shortOf(magnet)); }
    public static void onThrowable(Throwable t) { log("MainActivity$5 catch " + t); }
}
