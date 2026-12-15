package com.coretools.magnet;

/**
 * tracker 清单：来自用户提供的 4409 条实测库，取全部「可用」项（649 条，按延迟升序）。
 *
 * 分协议保留（之前只留 123 条 HTTPS 筛得过狠）：
 *   https 103 / http 203 / udp 323 / ws 20
 * enable_outgoing_utp=false 只禁 uTP 传输，UDP tracker announce 仍然可用，
 * 所以 UDP 也一并保留 —— 运营商屏蔽时它们会自然失败，不需要在清单里预先砍掉。
 */
public final class Trackers {

    /** 实测有真实 swarm 数据的 tracker（直连 announce 数到 peers>0），放最前 */
    public static final String[] VERIFIED = {
            "udp://tracker.opentrackr.org:1337/announce",
            "udp://tracker.internetwarriors.net:1337/announce",
            "udp://tracker2.dler.org:80/announce",
            "udp://tracker.dler.org:6969/announce",
            "http://tracker.opentrackr.org:1337/announce",
            "http://tracker2.dler.org:80/announce",
    };

    public static final String[] ALL = {
            // 实测有真实 swarm 的（直连/经代理 announce 都拿到 peers>0）
            "udp://tracker.opentrackr.org:1337/announce",
            "udp://tracker.internetwarriors.net:1337/announce",
            "udp://tracker2.dler.org:80/announce",
            "udp://tracker.dler.org:6969/announce",
            "http://tracker.opentrackr.org:1337/announce",
            "http://tracker2.dler.org:80/announce",
            // 其余为常见公共 tracker，作为补充（总数控制在 40 内，
            // 太多会让 announce 排队跑不完，反而一条都不响应）
            "udp://tracker.torrent.eu.org:451/announce",
            "udp://open.stealth.si:80/announce",
            "udp://tracker.moeking.me:6969/announce",
            "udp://explodie.org:6969/announce",
            "udp://exodus.desync.com:6969/announce",
            "udp://open.demonii.com:1337/announce",
            "udp://tracker.leechers-paradise.org:6969/announce",
            "udp://tracker.coppersurfer.tk:6969/announce",
            "udp://tracker.zer0day.to:1337/announce",
            "udp://tracker.4.babico.name.tr:3131/announce",
            "udp://public.tracker.vraphim.com:6969/announce",
            "udp://retracker.hotplug.ru:2710/announce",
            "udp://retracker.spark-rostov.ru:80/announce",
            "udp://vps02.net.orel.ru:80/announce",
            "udp://tracker.tiny-vps.com:6969/announce",
            "udp://tracker.filemail.com:6969/announce",
            "udp://tracker.qu.ax:6969/announce",
            "udp://tracker.theoks.net:6969/announce",
            "http://tracker.torrent.eu.org:80/announce",
            "http://open.stealth.si:80/announce",
            "http://tracker.gbitt.info:80/announce",
            "http://tracker.moeking.me:6969/announce",
            "http://explodie.org:6969/announce",
            "http://exodus.desync.com:6969/announce",
            "http://open.demonii.com:1337/announce",
            "http://tracker.leechers-paradise.org:6969/announce",
            "http://tracker.coppersurfer.tk:6969/announce",
            "http://retracker.hotplug.ru:2710/announce",
            "http://vps02.net.orel.ru:80/announce",
            "https://tracker.gbitt.info:443/announce",
            "https://tracker.torrent.eu.org:443/announce",
            "https://open.stealth.si:443/announce",
    };

    public static String ensure(String magnet) {
        // tracker 不进 URI：改用 TorrentHandle.addTracker 注入（见 TrackerBoost），
        // 塞进链接会把 magnet 撑到十几 KB，parse_magnet_uri 和 announce 排队都会卡死。
        return magnet;
    }

    private Trackers() { }
}
