package com.coretools.magnet;

import android.util.Log;

import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;

/**
 * BT 线路的真实可达性判断（替代「能解析 infohash 就算能用」）。
 *
 * <p>判断顺序：磁力里的 http(s) tracker 能不能应答 → 有没有 UDP tracker。
 * 全都不可达就判不可用，让选路去挑云端线路，而不是无脑选 bt 然后 0 字节。</p>
 */
public final class BtProbe {
    private static final String TAG = "BtProbe";
    private static final int TIMEOUT = 2500;

    private BtProbe() { }

    /** 给 smali 的 BtEngine.probe 调用：能不能真的下（粗判）。 */
    public static boolean quick(String magnet) {
        try {
            List<String> http = new ArrayList<String>();
            List<String> udp = new ArrayList<String>();
            String m = magnet == null ? "" : magnet;
            int i = 0;
            while ((i = m.indexOf("tr=", i)) >= 0) {
                int end = m.indexOf('&', i);
                String tr = end > 0 ? m.substring(i + 3, end) : m.substring(i + 3);
                try { tr = java.net.URLDecoder.decode(tr, "UTF-8"); } catch (Throwable ignore) { }
                if (tr.startsWith("http")) http.add(tr);
                else if (tr.startsWith("udp")) udp.add(tr);
                i += 3;
            }
            // magnet 里没带 tr= 时，用内置清单兜底探测。
            // 这些 tracker 会在 torrent 建好后由 TrackerBoost 用 addTracker 注入，
            // 探测阶段看不到它们，但不能因此把 BT 判成不可用（否则永远选不上 bt）。
            if (http.isEmpty()) {
                // 优先用实测有 swarm 的 tracker 探测（VERIFIED 放最前）
                int cap = 0;
                for (String t : Trackers.VERIFIED) {
                    if (cap >= 8) break;
                    if (t.startsWith("http")) { http.add(t); cap++; }
                    else if (t.startsWith("udp") && udp.size() < 2) udp.add(t);
                }
                for (String t : Trackers.ALL) {
                    if (cap >= 8) break;
                    if (t.startsWith("http")) { http.add(t); cap++; }
                    else if (t.startsWith("udp") && udp.size() < 2) udp.add(t);
                }
                if (http.isEmpty() && udp.isEmpty()) {
                    Log.i(TAG, "no tracker (含内置清单为空) -> unusable");
                    return false;
                }
                Log.i(TAG, "magnet 无 http tracker（或没 tr），改用内置清单探测 http=" + http.size());
            }
            for (String t : http) {
                if (announceOk(t)) {
                    Log.i(TAG, "http tracker ok: " + t);
                    return true;
                }
            }
            Log.i(TAG, "all http trackers failed, udp=" + udp.size());
            return false;
        } catch (Throwable t) {
            Log.w(TAG, "quick " + t);
            return false;
        }
    }

    private static boolean announceOk(String tracker) {
        HttpURLConnection c = null;
        try {
            String url = tracker;
            if (!url.contains("?")) url = url + "?info_hash=%00%00&peer_id=-CT0001-000000000000";
            c = (HttpURLConnection) new URL(url).openConnection();
            c.setConnectTimeout(TIMEOUT);
            c.setReadTimeout(TIMEOUT);
            c.setRequestProperty("User-Agent", "CoreTools/1.0");
            int code = c.getResponseCode();
            return code >= 200 && code < 500;   // 有应答就算通（400 也说明 tracker 活着）
        } catch (Throwable t) {
            return false;
        } finally {
            try { if (c != null) c.disconnect(); } catch (Throwable ignore) { }
        }
    }
}
