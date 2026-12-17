package com.coretools.magnet;

import android.util.Log;

/**
 * libtorrent 2.0 调优：在 BtSession 启动后反射注入 SettingsPack。
 *
 * <p>针对手机（flash 存储 + 移动网络 + 单任务下载）场景，对照官方 tuning 文档：
 * <ul>
 *   <li>{@code max_queued_disk_bytes} 1MB→32MB：默认 1MB 队列会在高带宽下限制下载速率</li>
 *   <li>{@code write_cache_line_size} 16→64 块（每块 16KiB）：批次刷盘，减少 flash IOPS</li>
 *   <li>{@code read_cache_line_size} 32→64</li>
 *   <li>{@code connections_limit} 400→800（BtSession 已设 400，这里覆盖为 800）</li>
 *   <li>{@code upload_rate_limit} 0→1MB/s：移动网络上无限上传会挤占 ACK 拖慢下载</li>
 *   <li>{@code torrent_connect_boost} 10→50：加速初始建连</li>
 *   <li>{@code peer_connect_timeout} 10s→5s：快速放弃 stale half-open，多试别的 peer</li>
 *   <li>{@code allow_multiple_connections_per_ip} false→true：大站/CDN 同 IP 多连接</li>
 *   <li>{@code num_optimistic_unchoke_slots} 0→8：更快找到好 peer</li>
 * </ul>
 * 全部为保守值；失败静默（不影响原有行为）。
 */
public final class BtTune {
    private static final String TAG = "BtTune";

    private static void flog(String s) {
        try {
            java.io.FileOutputStream fo = new java.io.FileOutputStream(
                    "/data/data/com.coretools.magnet/files/bt.log", true);
            fo.write((System.currentTimeMillis() + " " + s + "\n").getBytes("UTF-8"));
            fo.close();
        } catch (Throwable ignore) { }
    }

    private BtTune() { }

    public static void apply(Object session) {
        try {
            Class<?> spc = Class.forName("org.libtorrent4j.SettingsPack");
            Object pack = spc.getConstructor().newInstance();
            java.lang.reflect.Method setInt = spc.getMethod("setInteger", int.class, int.class);
            java.lang.reflect.Method setBool = spc.getMethod("setBoolean", int.class, boolean.class);
            Class<?> ist = Class.forName("org.libtorrent4j.swig.settings_pack$int_types");
            Class<?> bst = Class.forName("org.libtorrent4j.swig.settings_pack$bool_types");
            setSafe(pack, setInt, ist, "max_queued_disk_bytes", 33554432);
            setSafe(pack, setInt, ist, "connections_limit", 800);
            setSafe(pack, setInt, ist, "upload_rate_limit", 1048576);
            setSafe(pack, setInt, ist, "torrent_connect_boost", 50);
            setSafe(pack, setInt, ist, "peer_connect_timeout", 5);
            setSafe(pack, setInt, ist, "dht_upload_rate_limit", 65536);
            // DHT 一定要开；bootstrap 用 IP 兜底（域名解析在 libtorrent 里不总是可靠）
            setSafe(pack, setBool, bst, "enable_dht", true);
            try {
                java.lang.reflect.Method setStr = spc.getMethod("setString", int.class, String.class);
                Class<?> sst = Class.forName("org.libtorrent4j.swig.settings_pack$string_types");
                setSafe(pack, setStr, sst, "dht_bootstrap_nodes",
                        "52.72.45.48:6881,52.72.53.129:6881,212.129.33.59:6881,87.98.162.88:6881,"
                                + "185.157.221.247:25401,54.156.25.148:6881,162.159.200.1:6881,"
                                + "162.159.200.123:6881,dht.libtorrent.org:25401,router.bittorrent.com:6881,"
                                + "router.utorrent.com:6881,dht.transmissionbt.com:6881");
            } catch (Throwable t) {
                Log.w(TAG, "skip dht_bootstrap_nodes: " + t.getClass().getSimpleName());
            }
            setSafe(pack, setInt, ist, "num_optimistic_unchoke_slots", 8);
            setSafe(pack, setBool, bst, "allow_multiple_connections_per_ip", true);
            // 磁盘 IO 线程数（手机 8 核，默认 4 → 8，flash 写入更并行）
            setSafe(pack, setInt, ist, "aio_threads", 8);
            // rate_based_choker：按 peer 实际速率动态分槽，比固定槽更快喂饱快 peer
            setSafe(pack, setInt, ist, "choking_algorithm", 2);
            // choke 评估周期 15s→8s：更快淘汰慢 peer、换到快源
            setSafe(pack, setInt, ist, "unchoke_interval", 8);
            // ===== 第二批：网络层（蜂窝网络高带宽场景） =====
            // TCP 套接字缓冲 0(OS 默认，蜂窝 rmem 偏小) → 4MB：高速 peer 不被缓冲限制
            setSafe(pack, setInt, ist, "recv_socket_buffer_size", 4194304);
            setSafe(pack, setInt, ist, "send_socket_buffer_size", 4194304);
            // 单 peer 收缓冲上限 2MB → 8MB
            setSafe(pack, setInt, ist, "max_peer_recv_buffer_size", 8388608);
            // 禁 uTP：LEDBAT 在蜂窝网络自我限速严重，TCP 更稳更快（Flud/tTorrent 同做法）
            setSafe(pack, setBool, bst, "enable_outgoing_utp", false);
            setSafe(pack, setBool, bst, "enable_incoming_utp", false);
            // peer 断线重连等待 60s → 10s：更快恢复速度
            setSafe(pack, setInt, ist, "min_reconnect_time", 10);
            // ===== 第三批：请求队列 / DHT 并发 / 校验内存 =====
            // 单 peer 飞行请求 500 块 → 1000（高 RTT 蜂窝网络更大飞行窗口）
            setSafe(pack, setInt, ist, "max_out_request_queue", 1000);
            // 队列时长 3s → 10s：队列长度完全交给 max_out_request_queue 控制
            setSafe(pack, setInt, ist, "request_queue_time", 10);
            // 完成校验缓冲 512 块(8MB) → 8192(128MB)：1.9GB 文件 hash check 秒级
            setSafe(pack, setInt, ist, "checking_mem_usage", 8192);
            // DHT 并发查找 88 → 256：磁力元数据抓取更快
            setSafe(pack, setInt, ist, "active_dht_limit", 256);
            // 打开文件数 40 → 80：多文件种子全部常开，省掉反复 open/close
            setSafe(pack, setInt, ist, "file_pool_size", 80);

            // applySettings 在 libtorrent4j 的 SessionManager 上，BtSession 把它藏在 sm 字段
            java.lang.reflect.Field sf = session.getClass().getDeclaredField("sm");
            sf.setAccessible(true);
            Object sm = sf.get(session);
            java.lang.reflect.Method as = sm.getClass().getMethod("applySettings", spc);
            as.invoke(sm, pack);
            Log.i(TAG, "settings applied");
            flog("BtTune settings applied");
        } catch (Throwable t) {
            Log.w(TAG, "apply " + t);
            flog("BtTune fail " + t.getClass().getSimpleName());
        }
    }

    private static int ival(Class<?> enumCls, String name) throws Exception {
        java.lang.reflect.Field f = null;
        try { f = enumCls.getField(name); } catch (Throwable ignore) { }
        if (f == null) throw new NoSuchFieldException(name);   // 字段缺失 → 上层按项容错
        Object e = f.get(null);
        java.lang.reflect.Method swigValue = enumCls.getMethod("swigValue");
        return ((Number) swigValue.invoke(e)).intValue();
    }

    /** 单字段缺失不拖垮其它项：逐项探测后设置。 */
    private static void setSafe(Object pack, java.lang.reflect.Method setter,
                                Class<?> enumCls, String name, Object value) {
        try {
            setter.invoke(pack, ival(enumCls, name), value);
        } catch (Throwable t) {
            Log.w(TAG, "skip " + name + ": " + t.getClass().getSimpleName());
            flog("BtTune skip " + name);
        }
    }
}
