package com.coretools.magnet;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.util.Log;

/**
 * 把下载 socket 绑到 WiFi 上。
 *
 * <p>问题背景：Android 用 {@code fwmark} 决定 socket 走哪张路由表，
 * 应用默认跟随「系统默认网络」。当 WiFi 连通性探测失败（{@code isUsable=false}）
 * 而移动数据还在时，默认网络就是 {@code rmnet_data4}，于是下载看着像走 WiFi，
 * 实际全程烧手机流量（实测 App 下 600MB 全走了移动数据）。
 *
 * <p>{@code bindProcessToNetwork(wifi)} 会给本进程所有 socket 打上 WiFi 的 mark，
 * 绕开默认网络的选择，从根上解决。
 */
public final class NetBind {

    private static final String TAG = "CoreTools";

    /** 当前绑定的网络；null 表示没绑（跟随系统默认）。 */
    private static volatile Network bound;

    private NetBind() {
    }

    /**
     * 优先绑 WiFi；没有 WiFi 就保持系统默认。
     *
     * @return 实际绑上的网络类型描述，"wifi" / "mobile" / "none"
     */
    public static String preferWifi(Context ctx) {
        if (ctx == null) return "none";
        try {
            ConnectivityManager cm =
                    (ConnectivityManager) ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return "none";

            // VPN 在跑时不要绑 WiFi：bindProcessToNetwork(wifi) 会把进程默认网络换成 WiFi，
            // 直接绕过 VPN（规则/全局模式都被绕过）→ 境外线路打不开。
            try {
                for (Network n : cm.getAllNetworks()) {
                    NetworkCapabilities c = cm.getNetworkCapabilities(n);
                    if (c != null && c.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) {
                        cm.bindProcessToNetwork(null);
                        bound = null;
                        Log.i(TAG, "[netbind] 检测到 VPN，跳过 WiFi 绑定，走系统默认（VPN）");
                        return "vpn";
                    }
                }
            } catch (Throwable ignore) { }

            Network wifi = null;
            Network mobile = null;
            for (Network n : cm.getAllNetworks()) {
                NetworkCapabilities c = cm.getNetworkCapabilities(n);
                if (c == null) continue;
                if (c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) {
                    wifi = n;
                } else if (c.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) {
                    mobile = n;
                }
            }

            if (wifi != null) {
                if (cm.bindProcessToNetwork(wifi)) {
                    bound = wifi;
                    Log.i(TAG, "[netbind] 已绑定 WiFi，下载不再走移动数据");
                    return "wifi";
                }
                // 普通 App 没有 CHANGE_NETWORK_STATE，被拒是常态，不是故障。
                // 打成 info，避免日志里出现误导性的 W。
                Log.i(TAG, "[netbind] bindProcessToNetwork(wifi) 被拒（无权限，回落系统默认）");
            }

            // 没有 WiFi 就明确解绑，让系统默认（通常是移动数据）接管，
            // 而不是留着一个失效的绑定把网络掐死。
            cm.bindProcessToNetwork(null);
            bound = null;
            Log.i(TAG, "[netbind] 无 WiFi，回落到系统默认"
                    + (mobile != null ? "（移动数据）" : ""));
            return mobile != null ? "mobile" : "none";
        } catch (Throwable t) {
            Log.w(TAG, "[netbind] 异常 " + t);
            return "none";
        }
    }

    /** 解绑，恢复系统默认。任务结束时调，避免影响 App 其他部分。 */
    public static void release(Context ctx) {
        if (ctx == null) return;
        try {
            ConnectivityManager cm =
                    (ConnectivityManager) ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm != null) cm.bindProcessToNetwork(null);
        } catch (Throwable ignore) {
        }
        bound = null;
    }

    /** 当前实际出口的描述，给状态栏显示用。 */
    public static String describe(Context ctx) {
        if (ctx == null) return "未知";
        try {
            ConnectivityManager cm =
                    (ConnectivityManager) ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return "未知";
            Network n = bound;
            if (n == null) {
                n = cm.getActiveNetwork();
            }
            if (n == null) return "无网络";
            NetworkCapabilities c = cm.getNetworkCapabilities(n);
            if (c == null) return "未知";
            boolean wifi = c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI);
            boolean cell = c.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR);
            boolean vpn = c.hasTransport(NetworkCapabilities.TRANSPORT_VPN);
            StringBuilder sb = new StringBuilder();
            if (wifi) sb.append("WiFi");
            else if (cell) sb.append("移动数据");
            else sb.append("其他");
            if (bound != null) sb.append("（已绑定）");
            if (vpn) sb.append(" · VPN 叠加");
            // 只有真的走蜂窝才警告。之前判断条件写成 cell && bound==null，
            // 但 c 已经是当前网络的能力，wifi 为真时 cell 也可能为真（双栈），
            // 于是 WiFi 下也误报"正在消耗流量"。
            if (!wifi && cell) sb.append(" ⚠ 正在消耗流量");
            return sb.toString();
        } catch (Throwable t) {
            return "未知";
        }
    }
}
