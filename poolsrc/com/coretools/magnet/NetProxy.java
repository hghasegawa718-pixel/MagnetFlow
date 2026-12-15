package com.coretools.magnet;

import android.util.Log;

import java.io.IOException;
import java.net.InetSocketAddress;
import java.net.Proxy;
import java.net.ProxySelector;
import java.net.SocketAddress;
import java.net.URI;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * 让 App 的国外请求强制走本地代理（一云梯 / Clash 的 HTTP 端口），国内域名照常直连。
 *
 * <p>为什么需要：VPN 用「规则模式」时，只有规则表里的域名走代理。
 * App 依赖的那批域名（pikpak / terabox / torbox / seedr / miao2021）
 * 一旦不在规则里就会直连，表现是 401、区域受限或注册风控。
 *
 * <p>做法：把默认 {@link ProxySelector} 换掉，按 host 决定走不走代理。
 * 对 {@code HttpURLConnection} 全局生效；{@code SeedrPurge} 那种自己握手 SSLSocket 的
 * 直连路径不受影响（它本来就设计成绕开 DNS）。
 */
public final class NetProxy {

    private static final String TAG = "NetProxy";
    /** 一云梯/Clash 的 HTTP 代理端口，实测 127.0.0.1:7890 在监听。 */
    private static final int[] PORTS = {7890, 7891, 7892, 10809, 1080, 8080};
    private static volatile int livePort = -1;
    private static volatile boolean installed = false;

    /** 需要走代理的域名后缀（全是国外服务）。 */
    private static final Set<String> FOREIGN = new HashSet<String>(Arrays.asList(
            "mypikpak.com", "pikpak.me", "pikpakdrive.com", "mypikpak.net",
            "terabox.com", "terabox.jp", "1024tera.com", "4funbox.com", "mirrobox.com",
            "torbox.app", "supabase.co",
            "seedr.cc", "seedr.com",
            "miao2021.cn", "yuwennet.club", "qiankun6.com",
            "google.com", "googleapis.com", "gstatic.com",
            "cloudflare.com", "cloudflare-dns.com"
    ));

    private NetProxy() {
    }

    /** 探测可用端口并安装全局 ProxySelector。重复调用安全。 */
    public static synchronized void install() {
        if (installed) return;
        int port = probe();
        if (port < 0) {
            Log.w(TAG, "没找到本地代理端口，跳过");
            return;
        }
        livePort = port;
        ProxySelector.setDefault(new ProxySelector() {
            public List<Proxy> select(URI uri) {
                try {
                    String host = uri == null ? null : uri.getHost();
                    if (host == null) return Collections.singletonList(Proxy.NO_PROXY);
                    host = host.toLowerCase();
                    if (!needProxy(host)) return Collections.singletonList(Proxy.NO_PROXY);
                    return Collections.singletonList(new Proxy(Proxy.Type.HTTP,
                            new InetSocketAddress("127.0.0.1", livePort)));
                } catch (Throwable t) {
                    return Collections.singletonList(Proxy.NO_PROXY);
                }
            }

            public void connectFailed(URI uri, SocketAddress sa, IOException ioe) {
                Log.w(TAG, "proxy connectFailed " + uri + " " + ioe);
            }
        });
        installed = true;
        Log.i(TAG, "已安装全局代理 127.0.0.1:" + port + "（只对国外域名生效）");
    }

    /** 该域名要不要走代理。 */
    public static boolean needProxy(String host) {
        if (host == null) return false;
        String h = host.toLowerCase();
        // 局域网 / 回环 / 本机一律直连
        if (h.equals("localhost") || h.startsWith("127.") || h.startsWith("192.168.")
                || h.startsWith("10.") || h.endsWith(".local")) {
            return false;
        }
        for (String d : FOREIGN) {
            if (h.equals(d) || h.endsWith("." + d)) return true;
        }
        return false;
    }

    /** 当前使用的端口，-1 表示没有。 */
    public static int port() {
        return livePort;
    }

    private static int probe() {
        for (int p : PORTS) {
            java.net.Socket s = new java.net.Socket();
            try {
                s.connect(new InetSocketAddress("127.0.0.1", p), 400);
                s.close();
                return p;
            } catch (Throwable ignore) {
                try { s.close(); } catch (Throwable ignore2) { }
            }
        }
        return -1;
    }
}
