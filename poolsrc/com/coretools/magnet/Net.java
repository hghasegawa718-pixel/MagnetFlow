package com.coretools.magnet;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;

/** 网络类型判断（流量保护用）。 */
public final class Net {
    private Net() { }

    public static boolean wifi(Context c) {
        try {
            ConnectivityManager cm = (ConnectivityManager) c.getSystemService(Context.CONNECTIVITY_SERVICE);
            Network n = cm.getActiveNetwork();
            if (n == null) return false;
            NetworkCapabilities cap = cm.getNetworkCapabilities(n);
            return cap != null && cap.hasTransport(NetworkCapabilities.TRANSPORT_WIFI);
        } catch (Throwable t) { return false; }
    }

    /** 需要下载时是否允许：只有用户开了「仅 Wi-Fi」且当前不是 Wi-Fi 才拒绝。 */
    public static boolean allowedNow(Context c) {
        return !(Settings.onlyWifi(c) && !wifi(c));
    }
}
