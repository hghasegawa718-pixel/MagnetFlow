package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;

/**
 * 违规负缓存：某条线路对某个 infohash 被判违规后记下来，之后选路直接跳过它。
 *
 * <p>红队第 7/9 点：违规只有「提交后」服务端才知道，探测阶段的文案里永远没有违规词。
 * 所以这里做「事后学习」——把真实下载/提交失败里识别到的违规记成负缓存，
 * 下次同一个种子就不会再往这条线路上撞。</p>
 */
public final class RouteViolation {
    private static final String TAG = "RouteViolation";
    private static final String FILE = "violations.json";
    private static final long TTL = 7L * 24 * 3600 * 1000;   // 7 天

    private RouteViolation() { }

    /** 错误文案是否属于"资源违规"（区别于账号故障/网络故障）。 */
    public static boolean looksViolation(String msg) {
        if (msg == null) return false;
        String m = msg.toLowerCase(java.util.Locale.ROOT);
        return m.contains("copyright") || m.contains("violation") || m.contains("侵权")
                || m.contains("违规") || m.contains("infring") || m.contains("dmca")
                || m.contains("banned resource") || m.contains("内容不可用")
                || m.contains("not allowed to download");
    }

    private static synchronized JSONObject load(Context ctx) {
        try {
            File f = new File(ctx.getFilesDir(), FILE);
            if (!f.exists()) return new JSONObject();
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            StringBuilder sb = new StringBuilder();
            String s;
            while ((s = br.readLine()) != null) sb.append(s);
            br.close();
            return new JSONObject(sb.toString());
        } catch (Throwable t) { return new JSONObject(); }
    }

    private static synchronized void save(Context ctx, JSONObject j) {
        try {
            File tmp = new File(ctx.getFilesDir(), FILE + ".tmp");
            FileOutputStream fo = new FileOutputStream(tmp, false);
            fo.write(j.toString().getBytes("UTF-8"));
            fo.flush();
            fo.close();
            if (!tmp.renameTo(new File(ctx.getFilesDir(), FILE))) tmp.delete();
        } catch (Throwable t) { Log.w(TAG, "save " + t); }
    }

    /** 记一条：line + infohash → 违规时间。 */
    public static synchronized void mark(Context ctx, String line, String hash) {
        if (ctx == null || line == null || hash == null || hash.length() < 8) return;
        try {
            JSONObject all = load(ctx);
            JSONObject one = all.optJSONObject(line);
            if (one == null) one = new JSONObject();
            one.put(hash, System.currentTimeMillis());
            all.put(line, one);
            save(ctx, all);
            Log.i(TAG, "violation marked " + line + " " + hash.substring(0, 8));
        } catch (Throwable t) { Log.w(TAG, "mark " + t); }
    }

    /** 这条线路对这个 hash 是否有未过期的违规记录。 */
    public static boolean isBlocked(Context ctx, String line, String hash) {
        if (ctx == null || line == null || hash == null) return false;
        try {
            JSONObject one = load(ctx).optJSONObject(line);
            if (one == null) return false;
            long ts = one.optLong(hash, 0);
            return ts > 0 && System.currentTimeMillis() - ts < TTL;
        } catch (Throwable t) { return false; }
    }

    /** 从下载错误里学习：命中违规词就记下来。 */
    public static void learn(Context ctx, String line, String hash, String errMsg) {
        if (looksViolation(errMsg)) mark(ctx, line, hash);
    }
}
