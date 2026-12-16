package com.coretools.magnet;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;

import java.net.HttpURLConnection;
import java.net.URL;

/** App 内网络自检：各线路域名在当前网络（含 VPN）下是否可达。 */
public final class NetSelfCheck {
    private static final String[][] SITES = {
            {"pikpak", "https://user.mypikpak.com/"},
            {"torbox", "https://api.torbox.app/"},
            {"seedr", "https://www.seedr.cc/"},
            {"mail.tm（注册收信）", "https://api.mail.tm/"}
    };

    private NetSelfCheck() { }

    public static String vpnState(Context ctx) {
        try {
            ConnectivityManager cm = (ConnectivityManager)
                    ctx.getSystemService(Context.CONNECTIVITY_SERVICE);
            boolean vpn = false;
            if (cm != null) {
                for (Network n : cm.getAllNetworks()) {
                    NetworkCapabilities c = cm.getNetworkCapabilities(n);
                    if (c != null && c.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) {
                        vpn = true;
                        break;
                    }
                }
            }
            return vpn ? "VPN 已开启" : "未检测到 VPN（系统 VPN 未接管本机）";
        } catch (Throwable t) {
            return "VPN 状态未知";
        }
    }

    public static String run(Context ctx) {
        StringBuilder sb = new StringBuilder();
        sb.append(vpnState(ctx)).append("\n");
        for (String[] s : SITES) {
            long t0 = System.currentTimeMillis();
            String r;
            HttpURLConnection c = null;
            try {
                c = (HttpURLConnection) new URL(s[1]).openConnection();
                c.setConnectTimeout(8000);
                c.setReadTimeout(8000);
                c.setRequestMethod("GET");
                int code = c.getResponseCode();
                // 有 HTTP 响应（哪怕是 401/403/404）就说明域名可达、链路通
                r = (code > 0) ? "可达 (HTTP " + code + ")" : "失败 无响应";
            } catch (Throwable t) {
                r = "失败 " + t.getClass().getSimpleName();
            } finally {
                if (c != null) c.disconnect();
            }
            sb.append(s[0]).append(": ").append(r).append(" (")
                    .append(System.currentTimeMillis() - t0).append("ms)\n");
        }
        sb.append("说明：有 HTTP 响应即算可达（401/403/404 也是站点在线）；只有超时/连接失败才算不通。\n");
        sb.append("若某项失败：VPN 规则模式请把该域名加入代理（或临时全局）。");
        return sb.toString();
    }
}
