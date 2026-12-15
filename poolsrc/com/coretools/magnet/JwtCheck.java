package com.coretools.magnet;

import android.util.Log;

import org.json.JSONObject;

import java.util.Base64;

/**
 * 通用 JWT 过期检测。
 *
 * <p>为什么需要：torbox / seedr 这些线路的 access_token 是 JWT，
 * 过期后接口一律 401，但体检只看「token 字段非空」就报有效，
 * 于是 {@code dead=0} → 永远不补号，8 个号全废了还显示正常。
 *
 * <p>这里直接解 exp，提前 {@link #SKEW_MS} 判失效，让体检能触发补号/刷新。
 */
public final class JwtCheck {

    private static final String TAG = "JwtCheck";
    /** 提前量：剩不到 30 分钟就当作要过期。 */
    public static final long SKEW_MS = 30 * 60 * 1000L;

    private JwtCheck() {
    }

    /** 解 exp（毫秒）。不是 JWT 或解不出来返回 -1。 */
    public static long expMs(String token) {
        if (token == null) return -1;
        int p = token.indexOf('.');
        if (p < 0) return -1;
        int q = token.indexOf('.', p + 1);
        if (q < 0) return -1;
        try {
            String body = token.substring(p + 1, q);
            byte[] raw;
            try {
                raw = Base64.getUrlDecoder().decode(pad(body));
            } catch (Throwable t) {
                raw = android.util.Base64.decode(pad(body), android.util.Base64.URL_SAFE);
            }
            JSONObject o = new JSONObject(new String(raw, "UTF-8"));
            long exp = o.optLong("exp", 0);
            return exp > 0 ? exp * 1000L : -1;
        } catch (Throwable t) {
            return -1;
        }
    }

    /** 是否已过期（或即将过期）。解不出 exp 时按「没过期」处理，不误杀。 */
    public static boolean expired(String token) {
        long e = expMs(token);
        if (e < 0) return false;
        return e - SKEW_MS <= System.currentTimeMillis();
    }

    /** 剩余小时数，用于日志。 */
    public static String left(String token) {
        long e = expMs(token);
        if (e < 0) return "?";
        return String.format(java.util.Locale.US, "%.1fh",
                (e - System.currentTimeMillis()) / 3600000.0);
    }

    private static String pad(String s) {
        int m = s.length() % 4;
        return m == 0 ? s : s + "====".substring(m);
    }
}
