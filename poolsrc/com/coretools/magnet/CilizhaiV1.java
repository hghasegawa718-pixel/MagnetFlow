package com.coretools.magnet;

import android.content.Context;

import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.List;
import java.util.Map;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * 磁力宅（cilizhai）web_api 完整实现。
 *
 * <p>协议全部从客户端 smali 还原 + 线上实测确认：
 * <ul>
 *   <li>请求体是「加密后的 JSON」，不是 form-urlencoded</li>
 *   <li>加密：seed = 20 位随机字母数字；key = sha256(seed[0:15])；
 *       iv = sha256(seed[5:20]) 前 16 字节；输出 seed + base64(AES-CBC-PKCS7)</li>
 *   <li>必填字段：os_type/os_version/device_type/app_version/app_name/channel/
 *       device_id(大写UUID)/token/timestamp(秒)/request_type</li>
 *   <li><b>request_type 必须等于 API 路径本身</b>，例如 "cloud/add_magnet_5329"。
 *       这一条卡了很久：试 "1"/1/"web" 全部 E_INVALID_FIELDS</li>
 *   <li>get_files_h5 必须带 path="/"，否则 E_INVALID_PATH</li>
 * </ul>
 *
 * <p>四步已线上实测通过：add_magnet_5329 → fid；get_files_h5 → files[]；
 * play_video → video_url（923 字符）；直链 HTTP 206 + video/mp4 + ftyp。
 */
public final class CilizhaiV1 {

    private static final String TAG = "CoreTools";
    // 磁力宅只给低清版（30MB≠种子原片）的种子：本次进程内记住，选路时不再反复试
    // btih -> 判低清的时刻。以前是永久 HashSet：一次拿到 830MB 的转码链就把整个种子拉黑，
    // 之后就算 high_res 拿到 7GB 原片也会直接 skip（实测 21:27 就这样整轮换线耗尽）。
    // 改成 30 分钟过期，重新选路/重试时会再给一次机会。
    private static final java.util.Map<String, Long> LOW_RES_SEEDS =
            new java.util.concurrent.ConcurrentHashMap<String, Long>();

    private static boolean isLowResSeed(String btih) {
        if (btih == null) return false;
        Long t = LOW_RES_SEEDS.get(btih);
        if (t == null) return false;
        if (System.currentTimeMillis() - t > 30 * 60_000L) {
            LOW_RES_SEEDS.remove(btih);
            return false;
        }
        return true;
    }

    private static void markLowResSeed(String btih) {
        if (btih != null) LOW_RES_SEEDS.put(btih, System.currentTimeMillis());
    }
    private static final String BASE = "https://web.miao2021.cn/web_api/";
    private static final String UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            + "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36";
    private static final String APP_VER = "1.9.2";
    private static final String APP_NAME = "cilizhai_pc";
    private static final String ALPHA =
            "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

    private static final int CONNECT_MS = 15000;
    private static final int READ_MS = 30000;
    private static final long POLL_MS = 5000L;
    private static final long TRANSFER_TIMEOUT_MS = 8 * 60 * 1000L;

    private static final SecureRandom RND = new SecureRandom();

    private CilizhaiV1() {
    }

    public static boolean run(Object engine, String magnet, File target,
                              com.coretools.magnet.engine.DownloadListener listener) {
        try {
            // 旧任务的线程还在跑时，别让它把新任务的 LiveTask.name/total 覆盖掉（跨任务污染）
            String curMag = LiveTask.g_sMagnet();
            if (curMag != null && curMag.length() > 0 && magnet != null && !curMag.equals(magnet)) {
                SubmitLog.log("cilizhai run: stale task -> abort (" + SubmitLog.shortOf(magnet) + ")");
                return false;
            }
            String realName = null;
            proxyDead = false;
            SubmitLog.log("cilizhai run enter");
            String token = pickToken(engine);
            SubmitLog.log("cilizhai token len=" + (token == null ? -1 : token.length()));
            if (token == null) {
                Log.w(TAG, "[cilizhai-v1] 号池里没有 token");
                SubmitLog.log("cilizhai no token -> fail");
                return false;
            }
            String btih = parseBtih(magnet);
            if (btih == null) {
                Log.w(TAG, "[cilizhai-v1] 解析 infohash 失败");
                SubmitLog.log("cilizhai parse btih fail");
                return false;
            }
            // 29.36：ParallelCloud 传进来的 target 是目录（downloads/<id>/cilizhai），
            // 而 CilizhaiV1 把它当文件写 → FileNotFoundException EISDIR（第 21 轮实测：
            // picked=cilizhai 800,871 后 20 秒因 EISDIR 0 字节，TaskRunner 换到 pikpak）。
            if (target != null && target.isDirectory()) {
                String nm0 = "";
                try {
                    int di = magnet.indexOf("dn=");
                    if (di >= 0) {
                        nm0 = magnet.substring(di + 3);
                        int amp = nm0.indexOf('&');
                        if (amp >= 0) nm0 = nm0.substring(0, amp);
                        nm0 = java.net.URLDecoder.decode(nm0.replace("+", "%2B"), "UTF-8");
                    }
                } catch (Throwable ignore) { }
                nm0 = nm0.replace('/', '_').replace('\\', '_').trim();
                if (nm0.length() == 0) {
                    // 29.50：同样别用 btih.mp4 这种占位名，用选中文件名兜底
                    try {
                        String sn0 = com.coretools.magnet.LiveTask.sSelNames;
                        if (sn0 != null && sn0.length() > 0) {
                            String ln = sn0.split("\n")[0];
                            int sp = ln.lastIndexOf('\t');
                            String sn = (sp > 0 ? ln.substring(0, sp) : ln).trim();
                            sn = sn.replace('/', '_').replace('\\', '_');
                            if (sn.length() >= 3) nm0 = sn;
                        }
                    } catch (Throwable ignore) { }
                }
                if (nm0.length() == 0) nm0 = btih + ".mp4";
                target = new File(target, nm0);
                Log.i(TAG, "[cilizhai-v1] target 是目录 → 改用文件 " + target.getPath());
            }

            if (isLowResSeed(btih)) {
                SubmitLog.log("cilizhai skip: 已知磁力宅只给低清版，直接换线 ("
                        + SubmitLog.shortOf(btih) + ")");
                return false;
            }

            // 开跑之前先把该账号云端里遗留的文件清一遍。
            // 免费号只有 100GB，CloudCleanup 不一定会被触发到，
            // 这里自己兜底，保证每次任务都从干净状态开始。
            try {
                int pre = purgeOld(token, 5 * 60 * 1000L);
                SubmitLog.log("cilizhai purgeOld start");
                if (pre > 0) Log.i(TAG, "[cilizhai-v1] 开跑前清掉 " + pre + " 个旧文件");
                SubmitLog.log("cilizhai purgeOld done removed=" + pre);
            } catch (Throwable t) {
                Log.w(TAG, "[cilizhai-v1] 预清理异常 " + t);
            }
            Log.i(TAG, "[cilizhai-v1] begin btih=" + btih);

            // 1. 预检：拿到文件名和大小（顺带判断是否秒传）
            JSONObject pre = call(token, "cloud/up_magnet_520",
                    new String[]{"btih", btih, "source", ""});
            SubmitLog.log("cilizhai up_magnet_520 returned " + (pre == null ? "null" : "ok"));
            if (pre == null) {
                // 可能这个号的 up_magnet 接口异常（http 非 200 / 超时）；池里还有别的号就换一个再试
                java.util.List<String> ts2 = engineTokens(engine);
                for (String t2 : ts2) {
                    if (t2 == null || t2.equals(token)) continue;
                    SubmitLog.log("cilizhai up_magnet 备用号重试");
                    token = t2;
                    pre = call(token, "cloud/up_magnet_520",
                            new String[]{"btih", btih, "source", ""});
                    if (pre != null) break;
                }
            }
            if (pre == null) {
                Log.w(TAG, "[cilizhai-v1] up_magnet_520 失败");
                SubmitLog.log("cilizhai up_magnet_520 null -> fail");
                return false;
            }
            // 29.58：被举报/屏蔽的链接也报 E_PARSING_VIDEO_LIST（prompt 写明被举报）。
            // 直接带着 prompt 失败，别继续 add_magnet 让用户只看到“未收到有效下载结果”。
            String preCode = pre.optString("code", "");
            String prePrompt = pre.optString("prompt", "");
            if (!"SUCCESS".equals(preCode) && preCode.length() > 0
                    && (prePrompt.contains("举报") || prePrompt.contains("屏蔽"))) {
                Log.w(TAG, "[cilizhai-v1] up_magnet 被拒 " + preCode + " " + prePrompt);
                SubmitLog.log("cilizhai up_magnet rejected " + preCode + " " + prePrompt);
                return false;
            }
            String name = pre.optString("filename", "");
            long size = pre.optLong("filesize", 0);
            boolean fast = pre.optBoolean("fast_transfer", false);
            SubmitLog.log("cilizhai pre name=" + name + " size=" + size + " fast=" + fast);
            Log.i(TAG, "[cilizhai-v1] 预检 name=" + name + " size=" + size
                    + " fast=" + fast);
            if (name.length() > 0 && target != null) {
                // 只记映射，不在这里改名。
                // 因为 DownloadService 手里还握着原始的 File 对象（占位名），
                // 这里 rename 会让它移走那个空文件 —— 实测出现过
                // 「完成 68/68 块，文件 0 字节」。
                // 真正的改名放到下载完成之后做。
                TaskStore.noteName(target.getName(), name);
                realName = name;
                LiveTask.setName(name);
            }

            // 2. 真正入库，拿 fid
            long fid = 0;
            JSONObject add = call(token, "cloud/add_magnet_5329",
                    new String[]{"btih", btih, "path", "/"});
            SubmitLog.log("cilizhai add_magnet returned " + (add == null ? "null" : add.optString("code", "")));
            if (add != null && "SUCCESS".equals(add.optString("code", ""))) {
                fid = add.optLong("fid", 0);
            }
            Log.i(TAG, "[cilizhai-v1] add fid=" + fid);
            SubmitLog.log("cilizhai add fid=" + fid);

            // 3. 入库结果不一定马上给 fid，回列表按 btih 找
            if (fid <= 0) {
                fid = findFid(token, btih);
                Log.i(TAG, "[cilizhai-v1] 列表找到 fid=" + fid);
                SubmitLog.log("cilizhai findFid=" + fid);
            }
            if (fid <= 0) {
                Log.w(TAG, "[cilizhai-v1] 拿不到 fid");
                SubmitLog.log("cilizhai no fid -> fail");
                return false;
            }

            // 诊断：种子内最大子文件 fid 再调一次 high_res，看是否原片大小
            try {
                String dn = null;
                JSONObject t0 = call(token, "cloud/get_files_h5",
                        new String[]{"offset", "0", "limit", "200", "path", "/"});
                if (t0 != null) {
                    JSONArray tf = t0.optJSONArray("files");
                    SubmitLog.log("cilizhai diag top n=" + (tf == null ? -1 : tf.length()));
                    if (t0 != null) { String tj = t0.toString(); SubmitLog.log("cilizhai diag topjson=" + tj.substring(0, Math.min(400, tj.length()))); }
                    if (tf != null) for (int i = 0; i < tf.length() && i < 8; i++) {
                        JSONObject f0 = tf.optJSONObject(i);
                        if (f0 != null) SubmitLog.log("cilizhai diag top[" + i + "] filename="
                                + f0.optString("filename", "") + " btih=" + f0.optString("btih", "")
                                + " fid=" + f0.optLong("fid", 0) + " filesize=" + f0.optLong("filesize", 0));
                    }
                    if (tf != null) for (int i = 0; i < tf.length(); i++) {
                        JSONObject f = tf.optJSONObject(i);
                        if (f != null && btih.equalsIgnoreCase(f.optString("btih", ""))) {
                            dn = f.optString("filename", f.optString("name", ""));
                            break;
                        }
                    }
                }
                SubmitLog.log("cilizhai diag dn=" + dn);
                JSONArray fs = null;
                if (dn != null && dn.length() > 0) {
                    JSONObject r = call(token, "cloud/get_files_h5",
                            new String[]{"offset", "0", "limit", "200", "path", "/" + dn});
                    fs = r == null ? null : r.optJSONArray("files");
                    if (fs == null || fs.length() == 0) {
                        JSONObject r2 = call(token, "cloud/get_files_h5",
                                new String[]{"offset", "0", "limit", "200", "path", "/" + dn + "/"});
                        fs = r2 == null ? null : r2.optJSONArray("files");
                    }
                }
                if (fs == null || fs.length() == 0) {
                    // 顶层 name 为空 → 试按 fid/parent_id 列子文件
                    String[][] tries = {{"parent_id", String.valueOf(fid)}, {"fid", String.valueOf(fid)}};
                    for (String[] kv : tries) {
                        try {
                            JSONObject rr = call(token, "cloud/get_files_h5",
                                    new String[]{"offset", "0", "limit", "200", kv[0], kv[1]});
                            JSONArray ff = rr == null ? null : rr.optJSONArray("files");
                            SubmitLog.log("cilizhai diag list " + kv[0] + "=" + kv[1]
                                    + " -> n=" + (ff == null ? -1 : ff.length())
                                    + " resp=" + (rr == null ? "null"
                                        : rr.toString().substring(0, Math.min(120, rr.toString().length()))));
                            if (ff != null && ff.length() > 0) { fs = ff; break; }
                        } catch (Throwable ignore) { }
                    }
                }
                SubmitLog.log("cilizhai diag fs=" + (fs == null ? -1 : fs.length()));
                if (fs != null) {
                    long bestFid = 0, bestSize = 0; String bestName = "";
                    for (int i = 0; i < fs.length(); i++) {
                        JSONObject f = fs.optJSONObject(i);
                        if (f == null) continue;
                        SubmitLog.log("cilizhai sub " + f.optString("filename", f.optString("name", "")) + " size="
                                + f.optLong("filesize", f.optLong("size", 0)) + " fid=" + f.optLong("fid", 0));
                        long sz = f.optLong("filesize", f.optLong("size", 0));
                        if (sz > bestSize) { bestSize = sz; bestName = f.optString("filename", f.optString("name", "")); bestFid = f.optLong("fid", 0); }
                    }
                    if (bestFid > 0 && bestFid != fid) {
                        String u9 = highResOnce(token, bestFid);
                        long pl = u9 == null ? -1 : probeLength(u9, proxyOf(engine));
                        SubmitLog.log("cilizhai child high_res fid=" + bestFid + " name=" + bestName
                                + " size=" + bestSize + " len=" + pl);
                    }
                }
            } catch (Throwable ignore) { }

            // 4x. 选文件路径：勾选了部分文件时，列种子内文件逐个下载
            int[] picks = Settings.selectedFiles();
            // 选中的是第 1 个文件也要走“选文件”路径：以前 singlePick（只选1号）直接落到根 fid 的单文件路径，
            // 会把种子根条目（往往是转码预览/别的文件）当目标下，名字都对不上。
            if (picks != null) {
                int r = downloadPicked(token, engine, btih, fid, name, picks, target, listener);
                if (r > 0) return r == 2;   // 2=成功 1=失败已回调
                // r==0：该资源单文件，回退到下面的单文件下载路径
            }

            // 3.5 先走 app_api 的 download action：
            // 免费号的 action=play 会被 E_PLAY_LIMITATION_REACHED 拦住，
            // 但 action=download 不受限次，而且直接返回内层 mypikpak 直链
            // （没有 ?q= 外层代理，省掉一次解码）。
            String url = takeProbed(btih);
            if (url != null) {
                SubmitLog.log("cilizhai reuse probed url len=" + url.length());
                Log.i(TAG, "[cilizhai-v1] 复用选路测速那条直链");
            } else {
                url = tryDownloadAction(token, fid);
            }
            Log.i(TAG, "[cilizhai-v1] download action -> "
                    + (url == null ? "未命中" : ("命中 len=" + url.length())));
            SubmitLog.log("cilizhai download action url=" + (url == null ? "null" : ("len=" + url.length())));

            if (url == null) {
                // 只要原片直链（high_res）；拿不到就判本线失败，不下载转码预览
                SubmitLog.log("cilizhai no original link (high_res miss) -> fail line");
                Log.w(TAG, "[cilizhai-v1] 原片直链未命中，不下载预览");
                return false;
            }
            boolean highRes = url.indexOf("qiankun6.com") > 0
                    || (lastHighResUrl != null && lastHighResUrl.equals(url));
            String cookie = null;
            boolean xor1 = false;
            boolean bigBlock = false;

            Log.i(TAG, "[cilizhai-v1] 直链就绪 len=" + url.length()
                    + " cookie=" + (cookie == null ? "无" : "有(" + cookie.length() + ")"));
            SubmitLog.log("cilizhai url ready len=" + url.length() + " cookie=" + (cookie == null ? 0 : cookie.length()));

            // play_video 给的是转码后的预览文件（实测约 330MB），
            // 而 up_magnet 报的是原始种子的 1.02GB。按 1.02GB 切 4 块的话
            // 后两块必然 416 REQUESTED RANGE NOT SATISFIABLE，整单失败。
            // 下载前必须用直链自己的长度。
            long real = probeLength(url, proxyOf(engine));
            // 抓包（2026-12-13）：官方下载走 cilizhai-changxian-b.qiankun6.com，
            // 同一 path 给 2,079,213,852（原片）；而我们拿到的是 a1-b01 的 30MB。
            // 逐 host 探 Content-Range，取最大的（原片）。
            // 只有「拿不到长度」或「像低清版(real 明显小于种子)」才值得去逐 host 探；
            // 正常 high_res（real==size）跳过：之前 8 个 host 全 0 时白等 40 秒才开始下载。
            try {
                if (real <= 0 || (size > 0 && real < size * 9 / 10)) {
                String bestU = url; long bestL = real;
                for (String hh : HOST_POOL) {
                    String hu = withHost(url, hh);
                    long hl = probeLength(hu, proxyOf(engine));
                    SubmitLog.log("cilizhai hostprobe " + hh + " len=" + hl);
                    if (hl > bestL) { bestL = hl; bestU = hu; }
                }
                if (bestL > real) { url = bestU; real = bestL; }
                }
            } catch (Throwable ignore) { }
            if (real > 0 && size > 0 && real < size * 9 / 10) {
                // zip 报告（START_HERE L14）：磁力宅影视种子只给低清转码（BBB 28.9MB）也算落盘成功。
                // 之前“低清版拒收换线”让它永远走不到下载/补齐区间 → 改为接受（仍记 markLowResSeed 供选路参考）
                if (btih != null) markLowResSeed(btih);
                SubmitLog.log("cilizhai 低清版(转码)接受: link=" + real + " seed=" + size);
                Log.w(TAG, "[cilizhai-v1] 磁力宅给低清版 种子=" + size + " 直链=" + real + " → 接受(报告口径)");
            }
            if (real > 0) {
                Log.i(TAG, "[cilizhai-v1] 直链实际长度=" + real
                        + "（种子标注 " + size + "）");
                SubmitLog.log("cilizhai real len=" + real + " (seed " + size + ")");
                size = real;
            } else {
                Log.w(TAG, "[cilizhai-v1] 探测直链长度失败，沿用 " + size);
            }

            boolean mypik = url.indexOf("mypikpak.com") > 0;
            // ?q= 代理直链（http://43.248.x.x:13000?q=xxx）：一直按 4KB 块跑 → 十几 K/s。
            // 先探一块 1MB：能给整块就按大块跑（快很多），只能给几千字节就继续 4KB。
            boolean bigQ = false;
            if (url.indexOf("?q=") > 0) {
                try {
                    byte[] one = getRange(url, proxyOf(engine), 0, 1024 * 1024 - 1, cookie);
                    bigQ = one != null && one.length >= 1024 * 1024;
                    Log.i(TAG, "[cilizhai-v1] ?q= 直链大块试探: "
                            + (bigQ ? "支持 1MB，按大块跑" : "不吃大块，保持 4KB"));
                    SubmitLog.log("cilizhai qproxy bigblock=" + bigQ);
                } catch (Throwable ignore) { }
            }
            if (highRes) {
                xor1 = true;
                bigBlock = true;
                Log.i(TAG, "[cilizhai-v1] high_res 路径：xor1=true bigBlock=true host="
                        + hostOf(url));
            } else if (mypik) {
                // zhangfei_download action=download 给的是 mypikpak CDN 直链（同样支持 Range）
                // 之前只按 qiankun6 判 highRes，mypikpak 直链就掉进 4KB 小块 × 4 线程 → 龟速
                bigBlock = true;
                Log.i(TAG, "[cilizhai-v1] mypikpak 直链：bigBlock=true（不 xor1）host="
                        + hostOf(url));
            } else if (bigQ) {
                bigBlock = true;
                Log.i(TAG, "[cilizhai-v1] ?q= 直链：bigBlock=true（不 xor1）host=" + hostOf(url));
            }

            // 磁力宅的 body 走的是 amon 本地代理 XOR1 混淆（逐字节 ^1）。
            // SocketDownloader 在这条 URL 上一个字节都写不出来（探针 206 正常），
            // 所以这里按报告里的方案自己切 1MB 小块 × 4 线程，
            // 每块写盘前调 LiveTask.gate()，暂停/取消照旧生效。
            // 大块 CDN（amon / high_res / ltp_ifh）走长连接：
            // 实测 1MB 分块只有 1.2 MB/s，长连接能到 10~21 MB/s，
            // 差的全是「每块新建一次 TCP 连接」的开销。
            boolean done;
            if (bigBlock) {
                long t0 = System.currentTimeMillis();
                done = fetchBlocks(url, target, size, 8, listener,
                        proxyOf(engine), cookie, xor1);
                Log.i(TAG, "[cilizhai-v1] 块队列耗时 "
                        + (System.currentTimeMillis() - t0) + "ms，done=" + done);
                if (!done && !LiveTask.cancelled()) {
                    Log.w(TAG, "[cilizhai-v1] 块队列未完成，回退 1MB 分块");
                    done = fetchChunks(url, target, size, 4, listener,
                            proxyOf(engine), cookie, xor1, bigBlock);
                }
            } else {
                done = fetchChunks(url, target, size, 4, listener,
                        proxyOf(engine), cookie, xor1, bigBlock);
            }

            if (!done && (LiveTask.cancelled() || LiveTask.pausedNow() == false && !done)) {
                // 取消/失败时删掉半成品，否则 144MB 的残 file 一直占空间。
                // 暂停不删（还要接着下）。
                if (LiveTask.cancelled()) {
                    try {
                        // 多文件种子会下到 downloads/<片子名>/ 子目录里，
                        // 只删文件会留下空壳目录（实测残留 3.1MB）。
                        // 所以先判断是不是子目录，是就整个递归删掉。
                        File par = (target == null) ? null : target.getParentFile();
                        File gp = (par == null) ? null : par.getParentFile();
                        if (par != null && gp != null && "downloads".equals(gp.getName())) {
                            long freed = dirSize(par);
                            deleteRecursive(par);
                            Log.i(TAG, "[cilizhai-v1] 取消，删掉半成品目录 "
                                    + par.getName() + "（" + freed + " 字节）");
                        } else if (target != null && target.exists() && target.delete()) {
                            Log.i(TAG, "[cilizhai-v1] 取消，删掉半成品 " + target.getName());
                        }
                        // 兜底：把 downloads 下已经空掉的目录再扫一遍
                        if (gp != null && "downloads".equals(gp.getName())) {
                            removeEmptyDirs(gp);
                        }
                    } catch (Throwable t) {
                        Log.w(TAG, "[cilizhai-v1] 删半成品失败 " + t);
                    }
                }
            }

            // 下载结束（无论成功失败）都把刚转存的云端文件彻底删掉：
            // 磁力宅免费号只有 100GB 配额，不清理会很快撞空间墙。
            // delete_file 是硬删除（实测删完 get_files_h5 里立刻消失，不进回收站）。
            purgeFid(token, fid);
            if (done && realName != null) {
                // 下载完成后才改名：此时 DownloadService 已经拿到返回的 true，
                // 会按原 File 对象去搬文件，所以要在它搬之前把名字换好，
                // 并让 noteName 的映射把 UI 也带过去。
                try {
                    File dst = new File(target.getParentFile(), realName);
                    if (!dst.getAbsolutePath().equals(target.getAbsolutePath())) {
                        if (dst.exists()) dst.delete();
                        if (target.renameTo(dst)) {
                            Log.i(TAG, "[cilizhai-v1] 已改名为 " + dst.getName()
                                    + " (" + dst.length() + " 字节)");
                        } else {
                            Log.w(TAG, "[cilizhai-v1] 改名失败，保留 " + target.getName());
                        }
                    }
                } catch (Throwable t) {
                    Log.w(TAG, "[cilizhai-v1] 改名异常 " + t);
                }
            }
            if (done) {
                // 单文件完成也立刻写“已完成”记录（之前只有 downloadPicked 才写，
                // 单文件走 fetchChunks 完成后要等 sweep 5 分钟才出现，像是「跑完没任务」）
                try {
                    File rec = target;
                    if (realName != null) {
                        File dst2 = new File(target.getParentFile(), realName);
                        if (dst2.exists()) rec = dst2;
                    }
                    TaskStore.addFile(LiveTask.appCtx, "cilizhai", rec);
                } catch (Throwable ignore) { }
            }
            return done;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] 异常 " + t);
            SubmitLog.log("cilizhai ex " + t);
            return false;
        }
    }

    /**
     * 用裸 socket 发 Range 请求。
     *
     * <p>不能用 HttpURLConnection：实测同一条 URL、同一个 Range，
     * 裸 socket 拿到 206 + 完整 1MB，而 HttpURLConnection 直接
     * {@code ProtocolException: unexpected end of stream}（4 个线程全挂，0 字节落盘）。
     */
    /**
     * 选文件下载：列种子内文件，按选中序号逐个 play_video 拿直链下载。
     *
     * @return 2=全部成功 1=失败(已回调) 0=该资源单文件（回退单文件路径）
     */
    private static int downloadPicked(String token, Object engine, String btih, long rootFid,
            String seedName, int[] picks, File target,
            com.coretools.magnet.engine.DownloadListener listener) {
        try {
            // 1. 找种子条目名（目录名）
            String dirName = seedName;
            JSONObject r0 = call(token, "cloud/get_files_h5",
                    new String[]{"offset", "0", "limit", "200", "path", "/"});
            JSONArray top = r0 == null ? null : r0.optJSONArray("files");
            if (top != null) {
                for (int i = 0; i < top.length(); i++) {
                    JSONObject f = top.optJSONObject(i);
                    if (f == null) continue;
                    if (btih.equalsIgnoreCase(f.optString("btih", ""))) {
                        String nm = f.optString("name", "");
                        if (nm.length() > 0) dirName = nm;
                        break;
                    }
                }
            }
            Log.i(TAG, "[cilizhai-v1] 选文件：种子条目=" + dirName);
            // 2. 列子文件
            JSONArray files = null;
            for (int attempt = 0; attempt < 2 && (files == null || files.length() == 0); attempt++) {
                String p = attempt == 0 ? "/" + dirName : "/" + dirName + "/";
                JSONObject sub = call(token, "cloud/get_files_h5",
                        new String[]{"offset", "0", "limit", "500", "path", p});
                if (sub != null) files = sub.optJSONArray("files");
                if (files == null || files.length() == 0) {
                    String rs = String.valueOf(sub);
                    if (rs.length() > 160) rs = rs.substring(0, 160);
                    Log.w(TAG, "[cilizhai-v1] 列子文件失败 path=" + p + " resp=" + rs);
                }
            }
            if (files == null || files.length() == 0) {
                Log.w(TAG, "[cilizhai-v1] 该资源无子文件列表（单文件），回退单文件路径");
                return 0;
            }
            Log.i(TAG, "[cilizhai-v1] 子文件 " + files.length() + " 个");
            // 3. 逐个下载选中文件：先按“文件名”匹配（云端目录顺序和预览列表顺序不一致，
            //    按序号会选错文件），匹配不上再退回按序号
            java.util.List<JSONObject> chosen = new java.util.ArrayList<JSONObject>();
            java.util.List<String> want = new java.util.ArrayList<String>();
            try {
                String sn = Settings.selectedNames(null);
                if (sn != null && sn.length() > 0) {
                    for (String ln : sn.split("\n")) {
                        int t = ln.lastIndexOf('\t');
                        String nm = (t > 0 ? ln.substring(0, t) : ln).trim();
                        if (nm.length() > 0) want.add(nm);
                    }
                }
            } catch (Throwable ignore) { }
            if (!want.isEmpty()) {
                for (String wn : want) {
                    for (int i = 0; i < files.length(); i++) {
                        JSONObject f = files.optJSONObject(i);
                        if (f == null) continue;
                        String fn = f.optString("filename", f.optString("name", ""));
                        String base = fn.contains("/") ? fn.substring(fn.lastIndexOf('/') + 1) : fn;
                        if (wn.equals(fn) || wn.equals(base)) {
                            if (!chosen.contains(f)) chosen.add(f);
                            break;
                        }
                    }
                }
            }
            if (chosen.isEmpty() && want.isEmpty()) {
                for (int p : picks) {
                    if (p >= 1 && p <= files.length()) {
                        JSONObject f = files.optJSONObject(p - 1);
                        if (f != null) chosen.add(f);
                    }
                }
            }
            if (chosen.isEmpty()) {
                listener.onError("[cilizhai-v1] 选中文件不在种子内");
                return 1;
            }
            File dir = target;
            if (chosen.size() > 1) {
                if (dir.exists() && !dir.isDirectory()) dir.delete();
                if (!dir.exists() && !dir.mkdirs()) {
                    listener.onError("[cilizhai-v1] 建目录失败 " + dir);
                    return 1;
                }
            }
            com.coretools.magnet.LiveTask.setName(chosen.size() + " \u4e2a\u6587\u4ef6");
            long totalAll = 0;
            for (JSONObject f : chosen) totalAll += f.optLong("filesize", f.optLong("size", 0));
            final long totalAllF = totalAll;
            listener.onStart((chosen.size() > 1 ? dir : target).getName(), chosen.size() > 1 ? dir : target, totalAllF);
            long doneAll = 0;
            for (int i = 0; i < chosen.size(); i++) {
                JSONObject f = chosen.get(i);
                long subFid = f.optLong("fid", 0);
                String fname = f.optString("filename", f.optString("name", "file_" + i));
                long fsz = f.optLong("filesize", f.optLong("size", 0));
                Log.i(TAG, "[cilizhai-v1] 多文件 " + (i + 1) + "/" + chosen.size()
                        + " " + fname + " fid=" + subFid);
                String url = null;
                String cookie = null;
                boolean xor1 = false, bigBlock = false;
                long deadline = System.currentTimeMillis() + TRANSFER_TIMEOUT_MS;
                while (System.currentTimeMillis() < deadline && url == null) {
                    if (LiveTask.cancelled()) { listener.onError("[cilizhai-v1] 已取消"); return 1; }
                    url = tryDownloadAction(token, subFid);
                    if (url == null) { try { Thread.sleep(POLL_MS); } catch (InterruptedException ie) { return 1; } }
                }
                if (url == null) { listener.onError("[cilizhai-v1] 原片直链未命中 " + fname); return 1; }
                if (url.indexOf("qiankun6.com") > 0) { xor1 = true; bigBlock = true; }
                long real = probeLength(url, proxyOf(engine));
                if (real > 0 && fsz > 0 && real < fsz * 9 / 10) {
                    markLowResSeed(btih);
                    SubmitLog.log("cilizhai 低清版(picked): link=" + real + " != seed=" + fsz + " → 拒收换线");
                    listener.onError("[cilizhai-v1] 磁力宅只给低清版 种子=" + fsz + " 直链=" + real + "，已拒收换线");
                    return 1;
                }
                if (real > 0) fsz = real;
                File sub = chosen.size() > 1 ? Settings.subPath(dir, fname) : target;
                final long base = doneAll;
                final long[] acc = {0L};
                com.coretools.magnet.engine.DownloadListener subL =
                        new com.coretools.magnet.engine.DownloadListener() {
                    public void onStart(String ln, File t, long s) { }
                    public void onProgress(long d, long t, double bps) {
                        acc[0] = d;
                        listener.onProgress(base + d, totalAllF, bps);
                    }
                    public void onDone(File t, long b) { acc[0] = b; }
                    public void onError(String e) { listener.onError("[cilizhai-v1] " + e); }
                };
                boolean ok = fetchChunks(url, sub, fsz, 4, subL, proxyOf(engine), cookie, xor1, bigBlock);
                if (LiveTask.cancelled()) { listener.onError("[cilizhai-v1] 已取消"); return 1; }
                if (!ok) {
                    listener.onError("[cilizhai-v1] 下载失败 " + fname);
                    return 1;
                }
                doneAll = base + acc[0];
                purgeFid(token, subFid);
            }
            purgeFid(token, rootFid);
            try { TaskStore.addFiles(LiveTask.appCtx, "cilizhai", dir, 0); } catch (Throwable ignore) { }   // 单文件也入库
            if (chosen.size() == 1) listener.onDone(target, doneAll);
            else {
                try { TaskStore.addFiles(LiveTask.appCtx, "cilizhai", dir, 0); } catch (Throwable ignore) { }
                listener.onDone(dir, doneAll);
            }
            return 2;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] downloadPicked " + t);
            listener.onError("[cilizhai-v1] 选文件下载异常 " + t);
            return 1;
        }
    }

    private static String sanitizeName(String n) {
        if (n == null) return "file";
        String s = n.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
        return s.length() == 0 ? "file" : s;
    }

    private static byte[] getRange(String url, java.net.Proxy proxy,
                                   long st, long en, String cookie) {
        String cur = url;
        for (int hop = 0; hop < 5; hop++) {
            Object[] r = getRangeOnce(cur, proxy, st, en, cookie);
            int code = (Integer) r[0];
            String loc = (String) r[1];
            if (code == 200 || code == 206) return (byte[]) r[2];
            if ((code == 301 || code == 302 || code == 303
                    || code == 307 || code == 308) && loc != null && loc.length() > 5) {
                try {
                    cur = loc.startsWith("http") ? loc
                            : new java.net.URL(new java.net.URL(cur), loc).toString();
                } catch (Throwable t) {
                    return null;
                }
                if (st < 3L * 1024 * 1024) {
                    Log.i(TAG, "[cilizhai-v1] 跟随 " + code + " -> " + cur.substring(0, Math.min(60, cur.length())));
                }
                continue;
            }
            return null;
        }
        return null;
    }

    /** 单次请求，返回 {code, Location, data}。 */
    private static Object[] getRangeOnce(String url, java.net.Proxy proxy,
                                         long st, long en, String cookie) {
        if (proxyDead && proxy != null) proxy = null;
        java.net.Socket sock = null;
        try {
            java.net.URL u = new URL(url);
            String host = u.getHost();
            int port = u.getPort() > 0 ? u.getPort() : 80;
            // 磁力宅的直链形如 http://43.248.100.23:13000?q=xxx，
            // 此时 getPath() 返回空串，拼出来就是 "?q=xxx"，
            // 请求行变成 "GET ?q=xxx HTTP/1.1" —— 畸形，服务端回 308。
            String path = u.getPath();
            if (path == null || path.length() == 0) path = "/";
            if (u.getQuery() != null && u.getQuery().length() > 0) {
                path = path + "?" + u.getQuery();
            }

            // 取消要能立刻打断：把 socket 登记到全局表，
            // LiveTask.watchdog 会调 abortAll 把它们关掉。
            final java.net.Socket fs = sock;
            if (proxy != null && proxy.type() == java.net.Proxy.Type.HTTP) {
                // 走 HTTP 代理：先 CONNECT 建隧道
                java.net.InetSocketAddress pa =
                        (java.net.InetSocketAddress) proxy.address();
                sock = new java.net.Socket();
                try {
                    sock.connect(pa, CONNECT_MS);
                } catch (Throwable ce) {
                    // 代理挂了（用户关 Clash 后 proxy 字段还留着），
                    // 直接降级成直连重试一次，否则每个块都 ConnectException。
                    Log.w(TAG, "[cilizhai-v1] 代理不可用，改直连重试 " + ce);
                    proxyDead = true;
                    try { sock.close(); } catch (Throwable ignore) { }
                    return getRangeOnce(url, null, st, en, cookie);
                }
                sock.setSoTimeout(15000);
                java.io.OutputStream po = sock.getOutputStream();
                po.write(("CONNECT " + host + ":" + port + " HTTP/1.1\r\nHost: "
                        + host + ":" + port + "\r\n\r\n").getBytes("UTF-8"));
                po.flush();
                java.io.InputStream pi = sock.getInputStream();
                StringBuilder sb = new StringBuilder();
                int c;
                int nl = 0;
                while ((c = pi.read()) >= 0) {
                    sb.append((char) c);
                    if (c == '\n') {
                        nl++;
                        if (nl >= 1 && sb.toString().endsWith("\r\n\r\n")) break;
                    }
                }
                if (sb.indexOf("200") < 0) {
                    Log.w(TAG, "[cilizhai-v1] CONNECT 失败 " + sb.toString().trim());
                    return new Object[]{0, null, null};
                }
            } else {
                sock = new java.net.Socket();
                sock.connect(new java.net.InetSocketAddress(host, port), CONNECT_MS);
                sock.setSoTimeout(15000);
            }

            java.io.OutputStream os = sock.getOutputStream();
            String req = "GET " + path + " HTTP/1.1\r\n"
                    + "Host: " + host + "\r\n"
                    + "User-Agent: " + UA + "\r\n"
                    + "Range: bytes=" + st + "-" + en + "\r\n"
                    + (cookie == null || cookie.length() == 0 ? "" : ("Cookie: " + cookie + "\r\n"))
                    + "Accept: */*\r\n"
                    + "Connection: close\r\n\r\n";
            os.write(req.getBytes("UTF-8"));
            os.flush();

            java.io.InputStream in = sock.getInputStream();
            // 读完响应头
            java.io.ByteArrayOutputStream hb = new java.io.ByteArrayOutputStream();
            int prev3 = -1, prev2 = -1, prev1 = -1, cur;
            while ((cur = in.read()) >= 0) {
                hb.write(cur);
                if (prev3 == '\r' && prev2 == '\n' && prev1 == '\r' && cur == '\n') break;
                prev3 = prev2; prev2 = prev1; prev1 = cur;
                if (hb.size() > 16384) break;
            }
            String head = new String(hb.toByteArray(), "UTF-8");
            int firstLineEnd = head.indexOf("\r\n");
            String statusLine = firstLineEnd > 0 ? head.substring(0, firstLineEnd) : head;
            int code = 0;
            try {
                String[] parts = statusLine.split(" ");
                if (parts.length > 1) code = Integer.parseInt(parts[1]);
            } catch (Throwable ignore) { }
            String loc = null;
            for (String line : head.split("\r\n")) {
                String l = line.trim();
                if (l.regionMatches(true, 0, "Location:", 0, 9)) {
                    loc = l.substring(9).trim();
                    break;
                }
            }
            if (code != 200 && code != 206) {
                return new Object[]{code, loc, null};
            }

            int want = (int) (en - st + 1);
            byte[] buf = new byte[want];
            int off = 0;
            while (off < want) {
                // 暂停/取消必须能在块内打断，否则 1MB 块会一直读完，
                // 实测暂停 18 秒还能涨 4MB。
                if (LiveTask.cancelled() || LiveTask.pausedNow()) break;
                int n = in.read(buf, off, Math.min(262144, want - off));
                if (n <= 0) break;
                off += n;
            }
            if (off < want && st < 3L * 1024 * 1024) {
                Log.w(TAG, "[cilizhai-v1] range " + st + "-" + en
                        + " 只收到 " + off + "/" + want);
            }
            return new Object[]{code, loc, off == want ? buf : null};
        } catch (Throwable t) {
            if (st < 3L * 1024 * 1024) {
                Log.w(TAG, "[cilizhai-v1] range " + st + "-" + en + " ex " + t);
            }
            return new Object[]{0, null, null};
        } finally {
            if (sock != null) {
                try { sock.close(); } catch (Throwable ignore) { }
            }
        }
    }

    /**
     * 建立到目标 URL 的连接：有 HTTP 代理就先 CONNECT 打隧道，代理不可用则标记
     * proxyDead 并直连（用户关掉 Clash 后配置还留着，不降级会每个连接都失败）。
     */
    private static java.net.Socket openConn(String url, java.net.Proxy proxy)
            throws java.io.IOException {
        java.net.URL u = new java.net.URL(url);
        String host = u.getHost();
        int port = u.getPort() > 0 ? u.getPort() : 80;
        if (proxy != null && !proxyDead
                && proxy.type() == java.net.Proxy.Type.HTTP
                && proxy.address() instanceof java.net.InetSocketAddress) {
            java.net.InetSocketAddress pa = (java.net.InetSocketAddress) proxy.address();
            java.net.Socket s = new java.net.Socket();
            try {
                s.connect(pa, CONNECT_MS);
            } catch (Throwable ce) {
                Log.w(TAG, "[cilizhai-v1] 代理不可用，长连接改直连 " + ce);
                proxyDead = true;
                try { s.close(); } catch (Throwable ignore) { }
                return openConn(url, null);
            }
            s.setSoTimeout(20000);
            java.io.OutputStream po = s.getOutputStream();
            po.write(("CONNECT " + host + ":" + port + " HTTP/1.1\r\nHost: "
                    + host + ":" + port + "\r\n\r\n").getBytes("UTF-8"));
            po.flush();
            java.io.InputStream pi = s.getInputStream();
            java.io.ByteArrayOutputStream hb = new java.io.ByteArrayOutputStream();
            int c;
            while ((c = pi.read()) >= 0) {
                hb.write(c);
                byte[] a = hb.toByteArray();
                int n = a.length;
                if (n >= 4 && a[n-4]==13 && a[n-3]==10 && a[n-2]==13 && a[n-1]==10) break;
                if (n > 4096) break;
            }
            String head = new String(hb.toByteArray(), "UTF-8");
            if (head.indexOf(" 200") < 0) {
                Log.w(TAG, "[cilizhai-v1] 代理 CONNECT 失败 " + firstLine(head));
                try { s.close(); } catch (Throwable ignore) { }
                proxyDead = true;
                return openConn(url, null);
            }
            return s;
        }
        java.net.Socket s = new java.net.Socket();
        s.connect(new java.net.InetSocketAddress(host, port), CONNECT_MS);
        s.setSoTimeout(20000);
        return s;
    }

    /**
     * 长连接顺序下载：把文件切成 threads 段，每段一条 TCP 连接，Range 从段起点一路读到段终点。
     *
     * <p>为什么要有这个：原来的 fetchChunks 是「1MB 一块、每块新建一次连接」，
     * 实测同样的 CDN（changxian-shw / a1-b02）用一条长连接能跑 10~21 MB/s，
     * 而 1MB 分块只有 1.2 MB/s —— 建连 + 首字节延迟把带宽全吃掉了。
     *
     * <p>断线续传：每段记住已写入的偏移，重连时 Range 从断点继续，最多重试 4 次。
     */
    private static boolean fetchRanges(String url, final File target, final long total,
                                       int threads,
                                       final com.coretools.magnet.engine.DownloadListener listener,
                                       final java.net.Proxy proxy,
                                       final String cookie,
                                       final boolean xor1) {
        try {
            // 只在这里把文件撑到目标长度，然后立刻关掉：
            // 之前共享一个 raf 给所有段，主线程 join 超时后 close，
            // 段线程还在写 → "lseek failed: EBADF"，整段数据白下。
            {
                java.io.RandomAccessFile init = new java.io.RandomAccessFile(target, "rw");
                init.setLength(total);
                init.close();
            }
            final int nSeg = Math.max(2, Math.min(8, threads * 2));
            final long segLen = (total + nSeg - 1) / nSeg;
            Log.i(TAG, "[cilizhai-v1] 长连接下载 " + (total / 1048576) + "MB / "
                    + nSeg + " 段 × 长连接");
            final java.util.concurrent.atomic.AtomicLong doneBytes =
                    new java.util.concurrent.atomic.AtomicLong(0);
            // 运行中可换节点：整段速率偏低时，监管线程改写这里并断开所有段，
            // 让它们重连到新 host（已下载的偏移不受影响）。
            final String[] curUrl = new String[]{url};
            final String[] curHost = new String[]{hostOf(url)};
            // 慢段迁移：记录每段的位置、连接和最近一次收到字节的时间，
            // 被监管线程发现 5 秒不动就强行断掉，让 worker 重连。
            final long[] segPos = new long[nSeg];
            final long[] segBeat = new long[nSeg];
            final java.net.Socket[] segSock = new java.net.Socket[nSeg];
            final boolean[] segLive = new boolean[nSeg];
            final long[] segEnd = new long[nSeg];
            for (int i = 0; i < nSeg; i++) segBeat[i] = System.currentTimeMillis();

            Runnable worker = new Runnable() {
                public void run() {
                    int idx = 0;
                    synchronized (SEG_IDX) { idx = SEG_IDX[0]++; }
                    long st = idx * segLen;
                    long en = Math.min(total, st + segLen) - 1;
                    if (st > en) return;
                    segEnd[idx] = en;
                    long pos = st;
                    int attempt = 0;
                    java.io.RandomAccessFile raf = null;
                    try {
                        raf = new java.io.RandomAccessFile(target, "rw");
                    } catch (Throwable t) {
                        Log.w(TAG, "[cilizhai-v1] 段 " + idx + " 打不开文件 " + t);
                        return;
                    }
                    try {
                    while (pos <= en) {
                        if (LiveTask.cancelled()) return;
                        try { LiveTask.gate(); } catch (Throwable ignore) { return; }
                        java.net.Socket sock = null;
                        java.io.InputStream in = null;
                        try {
                            String cur = curUrl[0];
                            sock = openConn(cur, proxy);
                            try { sock.setReceiveBufferSize(512 * 1024); } catch (Throwable ignore) { }
                            segSock[idx] = sock;
                            segLive[idx] = true;
                            segBeat[idx] = System.currentTimeMillis();
                            StringBuilder sb = new StringBuilder();
                            sb.append("GET ").append(pathOf(cur)).append(" HTTP/1.1\r\n");
                            sb.append("Host: ").append(hostOf(cur)).append("\r\n");
                            sb.append("User-Agent: ").append(UA).append("\r\n");
                            sb.append("Accept: */*\r\n");
                            sb.append("Range: bytes=").append(pos).append('-').append(en).append("\r\n");
                            if (cookie != null && cookie.length() > 0) {
                                sb.append("Cookie: ").append(cookie).append("\r\n");
                            }
                            sb.append("Connection: close\r\n\r\n");
                            java.io.OutputStream out = sock.getOutputStream();
                            out.write(sb.toString().getBytes("UTF-8"));
                            out.flush();
                            in = sock.getInputStream();
                            // 读响应头
                            java.io.ByteArrayOutputStream hb = new java.io.ByteArrayOutputStream();
                            int c;
                            while ((c = in.read()) >= 0) {
                                hb.write(c);
                                byte[] a = hb.toByteArray();
                                int n = a.length;
                                if (n >= 4 && a[n-4]==13 && a[n-3]==10 && a[n-2]==13 && a[n-1]==10) break;
                                if (n > 8192) break;
                            }
                            String head = new String(hb.toByteArray(), "UTF-8");
                            if (head.indexOf(" 206") < 0 && head.indexOf(" 200") < 0) {
                                Log.w(TAG, "[cilizhai-v1] 段 " + idx + " HTTP " + firstLine(head));
                                attempt++;
                                if (attempt > 12) return;
                                sleepQuiet(600);
                                continue;
                            }
                            byte[] buf = new byte[262144];
                            raf.seek(pos);
                            while (pos <= en) {
                                if (LiveTask.cancelled()) return;
                                int want = (int) Math.min(buf.length, en - pos + 1);
                                int n = in.read(buf, 0, want);
                                if (n <= 0) break;
                                if (xor1) for (int k = 0; k < n; k++) buf[k] ^= 1;
                                raf.seek(pos);
                                raf.write(buf, 0, n);
                                pos += n;
                                segPos[idx] = pos;
                                segBeat[idx] = System.currentTimeMillis();
                                long d = doneBytes.addAndGet(n);
                                if (listener != null) {
                                    double bps = 0;
                                    long el = System.currentTimeMillis() - SEG_T0[0];
                                    if (el > 300) bps = d * 1000.0 / el;
                                    listener.onProgress(d, total, bps);
                                }
                            }
                            attempt = 0;
                        } catch (Throwable t) {
                            attempt++;
                            if (attempt <= 2) {
                                Log.w(TAG, "[cilizhai-v1] 段 " + idx + " 重连 "
                                        + attempt + " @" + pos + " " + t);
                            }
                            if (attempt > 12) return;
                            sleepQuiet(800);
                        } finally {
                            if (in != null) { try { in.close(); } catch (Throwable ignore) { } }
                            if (sock != null) { try { sock.close(); } catch (Throwable ignore) { } }
                        }
                    }
                    } finally {
                        try { if (raf != null) raf.close(); } catch (Throwable ignore) { }
                        segLive[idx] = false;
                    }
                }
            };

            Thread[] ts = new Thread[nSeg];
            SEG_IDX[0] = 0;
            SEG_T0[0] = System.currentTimeMillis();
            Thread watchdog = new Thread(new Runnable() {
                public void run() {
                    long lastDoneAt = 0;
                    long lastCheckAt = System.currentTimeMillis();
                    int hostIdx = 0;
                    try {
                        while (!Thread.currentThread().isInterrupted()) {
                            Thread.sleep(2000L);
                            long now = System.currentTimeMillis();
                            long d = doneBytes.get();
                            if (d >= total) return;
                            if (LiveTask.cancelled()) return;
                            // 整段速率评估：3 秒窗口低于 8 MB/s 且还没到收尾，
                            // 说明当前节点这阵子不行，换下一台重连。
                            long el = now - lastCheckAt;
                            // 前 8 秒是 TCP 慢启动 + 建连阶段，速率天然低，
                            // 这时候换节点只会打断刚起来的连接。
                            boolean warmed = now - SEG_T0[0] > 8000;
                            if (warmed && d > 0 && el >= 3000 && d < total * 95 / 100) {
                                double mbps = (d - lastDoneAt) / 1048576.0 / (el / 1000.0);
                                lastDoneAt = d;
                                lastCheckAt = now;
                                if (mbps < 8.0) {
                                    hostIdx++;
                                    String nh = HOST_POOL[hostIdx % HOST_POOL.length];
                                    if (!nh.equals(curHost[0])) {
                                        Log.w(TAG, "[cilizhai-v1] 整体 " + String.format("%.1f", mbps)
                                                + " MB/s 偏低，切换 " + curHost[0] + " -> " + nh);
                                        curUrl[0] = withHost(url, nh);
                                        curHost[0] = nh;
                                        for (int i = 0; i < nSeg; i++) {
                                            java.net.Socket sk = segSock[i];
                                            if (sk != null) { try { sk.close(); } catch (Throwable ignore) { } }
                                        }
                                    }
                                }
                            }
                            for (int i = 0; i < nSeg; i++) {
                                if (!segLive[i]) continue;
                                if (now - segBeat[i] > 5000) {
                                    java.net.Socket sk = segSock[i];
                                    if (sk != null) {
                                        Log.w(TAG, "[cilizhai-v1] 段 " + i
                                                + " 静默 5s，断开重连 @" + segPos[i]);
                                        try { sk.close(); } catch (Throwable ignore) { }
                                    }
                                    segBeat[i] = now;   // 避免立刻重复触发
                                }
                            }
                        }
                    } catch (InterruptedException ignore) { }
                }
            }, "cilizhai-wd");
            watchdog.setDaemon(true);
            watchdog.start();
            for (int i = 0; i < nSeg; i++) {
                ts[i] = new Thread(worker, "cilizhai-r" + i);
                ts[i].start();
            }
            for (int i = 0; i < nSeg; i++) {
                try {
                    ts[i].join(30000L);
                    if (ts[i].isAlive()) Log.w(TAG, "[cilizhai-v1] 段线程 " + i + " 未在 30s 内退出");
                } catch (InterruptedException ie) { break; }
            }
            try { watchdog.interrupt(); } catch (Throwable ignore) { }
            long got = doneBytes.get();
            Log.i(TAG, "[cilizhai-v1] 长连接完成 " + got + "/" + total
                    + " 字节（取消=" + LiveTask.cancelled() + "）");

            // 按段补齐：只补没写完的区间，绝不整包重下（1.98GB 重下太贵）。
            for (int round = 0; round < 3 && got < total; round++) {
                if (LiveTask.cancelled()) break;
                long from = -1, to = -1;
                for (int i = 0; i < nSeg; i++) {
                    long e = segEnd[i];
                    if (e <= 0) continue;
                    long have = segPos[i];
                    if (have <= 0) have = (long) i * segLen;
                    if (have <= e) {
                        if (from < 0) { from = have; to = e; }
                        else if (have <= to + 1) { to = Math.max(to, e); }
                        else { to = Math.max(to, e); }
                    }
                }
                if (from < 0) break;
                Log.w(TAG, "[cilizhai-v1] 第 " + (round + 1) + " 轮补 " + from + "-" + to);
                long add = fetchOneRange(url, target, from, to, proxy, cookie, xor1,
                        listener, total, null);
                got += add;
                if (add <= 0) break;
            }
            // 必须一个字节都不少：之前用 99% 判成功，
            // 1.98GB 的文件末尾会缺 1.1MB（ftyp/moov 在头部所以还能播，
            // 但尾部 moof 会坏）。缺的部分由调用方回退分块补齐。
            if (got < total) {
                Log.w(TAG, "[cilizhai-v1] 长连接缺 " + (total - got) + " 字节，交给分块补齐");
            }
            return got >= total;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] fetchRanges " + t);
            return false;
        }
    }

    /**
     * 块队列下载：把文件切成较大的块（≥8MB），线程抢着领块，领完就下下一块。
     *
     * <p>为什么不用固定分段：8 段定长切分时，收尾阶段只剩 1~2 段在跑，
     * 总速率必然从 35 MB/s 掉到 3~6 MB/s，还会被自适应误判成「节点不行」
     * 而反复切 host。块队列让所有线程一直干到最后一个块，收尾不掉速。
     */
    private static boolean fetchBlocks(String url, final File target, final long total,
                                       int threads,
                                       final com.coretools.magnet.engine.DownloadListener listener,
                                       final java.net.Proxy proxy,
                                       final String cookie,
                                       final boolean xor1) {
        try {
            {
                java.io.RandomAccessFile init = new java.io.RandomAccessFile(target, "rw");
                init.setLength(total);
                init.close();
            }
            final long BLOCK = Math.max(16L * 1024 * 1024, total / Math.max(1, threads * 3));
            final int nBlocks = (int) ((total + BLOCK - 1) / BLOCK);
            final java.util.concurrent.atomic.AtomicInteger nextIdx =
                    new java.util.concurrent.atomic.AtomicInteger(0);
            final java.util.concurrent.atomic.AtomicLong doneBytes =
                    new java.util.concurrent.atomic.AtomicLong(0);
            final String[] curUrl = new String[]{url};
            final String[] curHost = new String[]{hostOf(url)};
            final long t0 = System.currentTimeMillis();
            Log.i(TAG, "[cilizhai-v1] 块队列下载 " + (total / 1048576) + "MB / "
                    + nBlocks + " 块 × " + threads + " 线程（块 " + (BLOCK / 1048576) + "MB）");

            Thread[] ts = new Thread[threads];
            for (int t = 0; t < threads; t++) {
                ts[t] = new Thread(new Runnable() {
                    public void run() {
                        int i;
                        while ((i = nextIdx.getAndIncrement()) < nBlocks) {
                            if (LiveTask.cancelled()) return;
                            try { LiveTask.gate(); } catch (Throwable e) { return; }
                            long st = i * BLOCK;
                            long en = Math.min(total, st + BLOCK) - 1;
                            long want = en - st + 1;
                            long got = 0;
                            int attempt = 0;
                            while (got < want && attempt < 8) {
                                if (LiveTask.cancelled()) return;
                                long add = fetchOneRange(curUrl[0], target, st + got, en,
                                        proxy, cookie, xor1, listener, total, doneBytes);
                                if (add <= 0) {
                                    attempt++;
                                    sleepQuiet(500);
                                    if (attempt == 3) {
                                        Log.w(TAG, "[cilizhai-v1] 块 " + i + " 重试中 @" + (st + got));
                                    }
                                } else {
                                    got += add;
                                }
                            }
                            if (got < want) {
                                Log.w(TAG, "[cilizhai-v1] 块 " + i + " 未完成 "
                                        + got + "/" + want);
                            }
                        }
                    }
                }, "cilizhai-b" + t);
                ts[t].start();
            }

            Thread reporter = new Thread(new Runnable() {
                public void run() {
                    long last = 0;
                    long lastAt = System.currentTimeMillis();
                    try {
                        while (!Thread.currentThread().isInterrupted()) {
                            Thread.sleep(500L);
                            long d = doneBytes.get();
                            if (d < last) d = last;
                            long now = System.currentTimeMillis();
                            long el = now - lastAt;
                            // 之前这里写死 0，界面上速度永远是 0 B/s。
                            double bps = el > 0 ? (d - last) * 1000.0d / el : 0d;
                            last = d;
                            lastAt = now;
                            if (listener != null) listener.onProgress(d, total, bps);
                            if (d >= total) return;
                        }
                    } catch (InterruptedException ignore) { }
                }
            }, "cilizhai-rep");
            reporter.setDaemon(true);
            reporter.start();

            Thread watchdog = new Thread(new Runnable() {
                public void run() {
                    long lastDone = 0;
                    long lastAt = System.currentTimeMillis();
                    int hostIdx = 0;
                    int lowStreak = 0;
                    // 慢网络下每 3 秒都判"偏低"，一直切节点反而更慢
                    //（每次切换要断开所有段重连）。限制总次数 + 30 秒冷却。
                    int switchCount = 0;
                    long lastSwitchAt = 0;
                    try {
                        while (!Thread.currentThread().isInterrupted()) {
                            Thread.sleep(3000L);
                            long now = System.currentTimeMillis();
                            long d = doneBytes.get();
                            if (d >= total) return;
                            if (LiveTask.cancelled()) return;
                            long el = now - lastAt;
                            boolean warmed = now - t0 > 10000;
                            if (warmed && d > 0 && el >= 3000 && d < total * 95 / 100) {
                                double mbps = (d - lastDone) / 1048576.0 / (el / 1000.0);
                                lastDone = d;
                                lastAt = now;
                                if (mbps < 5.0) lowStreak++; else lowStreak = 0;
                                boolean canSwitch = switchCount < 3
                                        && now - lastSwitchAt > 30000L;
                                if (lowStreak >= 2 && canSwitch) {
                                    lowStreak = 0;
                                    switchCount++;
                                    lastSwitchAt = now;
                                    hostIdx++;
                                    String nh = HOST_POOL[hostIdx % HOST_POOL.length];
                                    if (!nh.equals(curHost[0])) {
                                        Log.w(TAG, "[cilizhai-v1] 整体 "
                                                + String.format("%.1f", mbps)
                                                + " MB/s 偏低，切换 " + curHost[0] + " -> " + nh);
                                        curUrl[0] = withHost(url, nh);
                                        curHost[0] = nh;
                                        bestHost = nh;
                                        bestHostAt = now;
                                    }
                                }
                            } else {
                                lastAt = now;
                                lastDone = d;
                            }
                        }
                    } catch (InterruptedException ignore) { }
                }
            }, "cilizhai-bwd");
            watchdog.setDaemon(true);
            watchdog.start();

            for (int i = 0; i < threads; i++) {
                try {
                    ts[i].join(120000L);
                    if (ts[i].isAlive()) Log.w(TAG, "[cilizhai-v1] 块线程 " + i + " 超时未退出");
                } catch (InterruptedException ie) { break; }
            }
            try { watchdog.interrupt(); } catch (Throwable ignore) { }
            try { reporter.interrupt(); } catch (Throwable ignore) { }
            long got = doneBytes.get();
            if (listener != null) listener.onProgress(got, total, 0);
            Log.i(TAG, "[cilizhai-v1] 块队列完成 " + got + "/" + total
                    + " 字节（取消=" + LiveTask.cancelled() + "）");
            return got >= total;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] fetchBlocks " + t);
            // 取消导致的异常要把内存标志置上：外部 ctl_cancel 可能先被清掉，
            // 只靠文件判断会让「取消后删半成品」这一步被跳过，留下残文件。
            if (LiveTask.cancelled() || String.valueOf(t).toLowerCase().contains("cancel")) {
                LiveTask.markCancelled();
            }
            return false;
        }
    }

    /** 单连接顺序读一个区间并写盘，用于补齐长连接漏掉的尾部。返回写入字节数。 */
    private static long fetchOneRange(String url, File target, long from, long to,
                                      java.net.Proxy proxy, String cookie, boolean xor1,
                                      com.coretools.magnet.engine.DownloadListener listener,
                                      long total,
                                      final java.util.concurrent.atomic.AtomicLong counter) {
        long wrote = 0;
        java.net.Socket sock = null;
        java.io.RandomAccessFile raf = null;
        try {
            raf = new java.io.RandomAccessFile(target, "rw");
            sock = openConn(url, proxy);
            StringBuilder sb = new StringBuilder();
            sb.append("GET ").append(pathOf(url)).append(" HTTP/1.1\r\n");
            sb.append("Host: ").append(hostOf(url)).append("\r\n");
            sb.append("User-Agent: ").append(UA).append("\r\n");
            sb.append("Accept: */*\r\n");
            sb.append("Range: bytes=").append(from).append('-').append(to).append("\r\n");
            if (cookie != null && cookie.length() > 0) sb.append("Cookie: ").append(cookie).append("\r\n");
            sb.append("Connection: close\r\n\r\n");
            sock.getOutputStream().write(sb.toString().getBytes("UTF-8"));
            java.io.InputStream in = sock.getInputStream();
            // 跳响应头
            int state = 0, c;
            while ((c = in.read()) >= 0) {
                if (state == 0 && c == 13) state = 1;
                else if (state == 1 && c == 10) state = 2;
                else if (state == 2 && c == 13) state = 3;
                else if (state == 3 && c == 10) break;
                else state = 0;
            }
            byte[] buf = new byte[262144];
            long pos = from;
            while (pos <= to) {
                if (LiveTask.cancelled()) return wrote;
                int want = (int) Math.min(buf.length, to - pos + 1);
                int n = in.read(buf, 0, want);
                if (n <= 0) break;
                if (xor1) for (int k = 0; k < n; k++) buf[k] ^= 1;
                raf.seek(pos);
                raf.write(buf, 0, n);
                pos += n;
                wrote += n;
                if (counter != null) counter.addAndGet(n);
            }
            Log.i(TAG, "[cilizhai-v1] 补齐区间完成 " + from + "-" + to + " 写入 " + wrote);
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] fetchOneRange " + t);
        } finally {
            try { if (raf != null) raf.close(); } catch (Throwable ignore) { }
            try { if (sock != null) sock.close(); } catch (Throwable ignore) { }
        }
        // ★ raw socket 读不到 body（写入 0）时，降级走和探测同一套 HttpURLConnection Range 206。
        //   实测：探测 3.9MB/s，下载却每块“补齐区间完成 … 写入 0”并不断切 host。
        if (wrote == 0) {
            try {
                wrote = fetchOneRangeHttp(url, target, from, to, proxy, cookie, xor1,
                        listener, total, counter);
            } catch (Throwable ignore) { }
        }
        return wrote;
    }

    /** fetchOneRange 的降级实现：标准 HttpURLConnection + Range（和探测的 probeLength 同一路）。 */
    private static long fetchOneRangeHttp(String url, File target, long from, long to,
                                         java.net.Proxy proxy, String cookie, boolean xor1,
                                         com.coretools.magnet.engine.DownloadListener listener,
                                         long total,
                                         final java.util.concurrent.atomic.AtomicLong counter) {
        long wrote = 0;
        java.net.HttpURLConnection hc = null;
        java.io.RandomAccessFile raf = null;
        java.io.InputStream in = null;
        try {
            java.net.URL u = new java.net.URL(url);
            hc = (java.net.HttpURLConnection) (proxy == null ? u.openConnection() : u.openConnection(proxy));
            hc.setRequestMethod("GET");
            hc.setRequestProperty("Range", "bytes=" + from + "-" + to);
            hc.setRequestProperty("User-Agent", UA);
            hc.setRequestProperty("Accept", "*/*");
            if (cookie != null && cookie.length() > 0) hc.setRequestProperty("Cookie", cookie);
            hc.setConnectTimeout(15000);
            hc.setReadTimeout(30000);
            int code = hc.getResponseCode();
            Log.i(TAG, "[cilizhai-v1] http-range 降级 code=" + code + " " + from + "-" + to);
            if (code != 200 && code != 206) return 0;
            in = hc.getInputStream();
            raf = new java.io.RandomAccessFile(target, "rw");
            byte[] buf = new byte[262144];
            long pos = from;
            while (pos <= to) {
                if (LiveTask.cancelled()) break;
                int want = (int) Math.min(buf.length, to - pos + 1);
                int n = in.read(buf, 0, want);
                if (n <= 0) break;
                if (xor1) for (int k = 0; k < n; k++) buf[k] ^= 1;
                raf.seek(pos);
                raf.write(buf, 0, n);
                pos += n;
                wrote += n;
                if (counter != null) counter.addAndGet(n);
            }
            Log.i(TAG, "[cilizhai-v1] http-range 降级完成 " + from + "-" + to + " 写入 " + wrote);
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] fetchOneRangeHttp " + t);
        } finally {
            try { if (raf != null) raf.close(); } catch (Throwable ignore) { }
            try { if (in != null) in.close(); } catch (Throwable ignore) { }
            try { if (hc != null) hc.disconnect(); } catch (Throwable ignore) { }
        }
        return wrote;
    }

    private static final int[] SEG_IDX = new int[]{0};
    private static final long[] SEG_T0 = new long[]{0};

    private static String firstLine(String head) {
        int i = head.indexOf("\r\n");
        return i > 0 ? head.substring(0, i) : head;
    }

    private static void sleepQuiet(long ms) {
        try { Thread.sleep(ms); } catch (InterruptedException ignore) { }
    }

    /** 分块下载：1MB 一块、4 线程，边下边写盘；每块前过 gate()。 */
    private static boolean fetchChunks(String url, final File target, final long total,
                                       int threads,
                                       final com.coretools.magnet.engine.DownloadListener listener,
                                       final java.net.Proxy proxy,
                                       final String cookie,
                                       final boolean xor1,
                                       final boolean bigBlock) {
        try {
            // amon 走 offline.qiankun6.com、ltp_ifh 走 mypikpak CDN，都支持大块；
            // kk 是流式切片，每次只给几千字节，必须用极小块。
            final int BLOCK = bigBlock ? 1024 * 1024 : 4 * 1024;
            final int nBlocks = (int) ((total + BLOCK - 1) / BLOCK);
            Log.i(TAG, "[cilizhai-v1] 分块下载 " + (total / 1048576) + "MB / "
                    + nBlocks + " 块 × " + threads + " 线程");

            android.util.Log.e(TAG, "[cilizhai-v1] STEP1 open raf total=" + total);
            final java.io.RandomAccessFile raf = new java.io.RandomAccessFile(target, "rw");
            android.util.Log.e(TAG, "[cilizhai-v1] STEP2 setLength");
            raf.setLength(total);
            android.util.Log.e(TAG, "[cilizhai-v1] STEP3 setLength ok");

            final java.util.concurrent.atomic.AtomicInteger idx =
                    new java.util.concurrent.atomic.AtomicInteger(0);
            final java.util.concurrent.atomic.AtomicInteger okCount =
                    new java.util.concurrent.atomic.AtomicInteger(0);
            final java.util.concurrent.atomic.AtomicInteger fails =
                    new java.util.concurrent.atomic.AtomicInteger(0);
            final long t0 = System.currentTimeMillis();

            // 注意：绝不能把 nBlocks 个块都攒在内存里（331MB 直接 OOM），
            // 每块拿到就 seek 写盘。
            Runnable worker = new Runnable() {
                public void run() {
                    while (true) {
                        int i = idx.getAndIncrement();
                        if (i >= nBlocks) return;
                        if (fails.get() >= 8) return;   // 连续多块失败：直链已 dead，别傻等
                        if (i < 4) android.util.Log.e(TAG, "[cilizhai-v1] W" + i
                                + " cancelled=" + LiveTask.cancelled()
                                + " paused=" + LiveTask.paused());
                        if (LiveTask.cancelled()) return;
                        try {
                            LiveTask.gate();      // 暂停阻塞、取消抛 Cancelled
                        } catch (Throwable t) {
                            if (i < 4) Log.w(TAG, "[cilizhai-v1] gate 抛出 " + t);
                            return;
                        }
                        long st = (long) i * BLOCK;
                        long en = Math.min(st + BLOCK - 1, total - 1);
                        byte[] data = null;
                        // 块 0 装的是容器头（ftyp/moov/EBML），少一个字节整文件就废。
                        // 实测 amon 后端块 0 会失败，块 1/2 却正常，
                        // 结果前 1MB 全 0、ffprobe 读不出流。
                        // 所以块 0 单独加密重试，拿不到就让整单失败，别留半残文件。
                        int tries = (i == 0) ? 10 : 3;
                        for (int a = 0; a < tries && data == null; a++) {
                            if (LiveTask.cancelled()) return;
                            data = getRange(url, proxy, st, en, cookie);
                            if (data == null && i == 0) {
                                try { Thread.sleep(400); } catch (InterruptedException ignore) { }
                            }
                        }
                        if (data == null || data.length == 0) {
                            Log.w(TAG, "[cilizhai-v1] 块" + i + " 空"
                                    + (i == 0 ? "（块 0 是容器头，放弃整单）" : ""));
                            if (i == 0) return;
                            if (fails.incrementAndGet() >= 8) {
                                Log.w(TAG, "[cilizhai-v1] 连续 " + fails.get() + " 块失败，提前放弃（直链不可用）");
                                return;
                            }
                            continue;
                        }
                        fails.set(0);
                        if (xor1) {
                            for (int b = 0; b < data.length; b++) data[b] ^= 1;
                        }
                        if (i < 4) Log.i(TAG, "[cilizhai-v1] 块" + i + " got=" + data.length);
                        synchronized (raf) {
                            try {
                                raf.seek(st);
                                raf.write(data);
                            } catch (Throwable t) {
                                return;
                            }
                        }
                        int done = okCount.incrementAndGet();
                        if (listener != null) {
                            try {
                                long at = (long) done * BLOCK;
                                if (at > total) at = total;
                                long el = System.currentTimeMillis() - t0;
                                // 第三个参数是速度，之前写死 0，界面就不显示。
                                double bps = el > 500 ? (at * 1000.0d / el) : 0.0d;
                                listener.onProgress(at, total, bps);
                            } catch (Throwable ignore) { }
                        }
                    }
                }
            };

            Thread[] ts = new Thread[threads];
            for (int i = 0; i < threads; i++) {
                ts[i] = new Thread(worker, "cilizhai-" + i);
                ts[i].start();
                android.util.Log.e(TAG, "[cilizhai-v1] STEP4 thread " + i + " started");
            }
            // join 不能无限等：某个 worker 可能卡在 DNS/connect/read 上，
            // 即使有 15 秒 socket 超时，connect 阶段也可能更久。
            // 超时就放弃等待，直接往下走（worker 是 daemon 语义，取消时自己会退）。
            // 29.49：原来每个 worker 串行 join(20s)：4 线程 = 80 秒就"放弃等待"。
            // 但 worker 在正常下载（126/162 块还在写）也被当成“超时未退出” →
            // 有速度却判失败换线（用户报的那次 10:07 cilizhai→pikpak）。
            // 改成：只要还有新块在完成就继续等；连续 60s 没有任何新块才算卡死。
            long lastProgAt = System.currentTimeMillis();
            int lastOkSeen = okCount.get();
            long waitStart = System.currentTimeMillis();
            while (true) {
                boolean alive = false;
                for (int i = 0; i < threads; i++) {
                    if (ts[i].isAlive()) { alive = true; break; }
                }
                if (!alive) break;
                if (System.currentTimeMillis() - waitStart > 30 * 60_000L) break;
                try { Thread.sleep(500L); } catch (InterruptedException ie) { break; }
                int curOk = okCount.get();
                if (curOk != lastOkSeen) {
                    lastOkSeen = curOk;
                    lastProgAt = System.currentTimeMillis();
                }
                if (System.currentTimeMillis() - lastProgAt > 60_000L) {
                    Log.w(TAG, "[cilizhai-v1] 连续 60s 没有新块完成，判定卡住，放弃等待");
                    break;
                }
            }
            try { raf.close(); } catch (Throwable ignore) { }

            int ok = okCount.get();
            Log.i(TAG, "[cilizhai-v1] 完成 " + ok + "/" + nBlocks + " 块，文件 "
                    + target.length() + " 字节（取消=" + LiveTask.cancelled() + "）");
            return ok >= nBlocks;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] fetchChunks " + t);
            return false;
        }
    }

    /** 用 Range: bytes=0-0 拿 Content-Range 里的真实总长。 */
    private static long probeLength(String url, java.net.Proxy proxy) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) (proxy == null
                    ? new URL(url).openConnection()
                    : new URL(url).openConnection(proxy));
            HttpAbort.register(c);
            c.setConnectTimeout(CONNECT_MS);
            c.setReadTimeout(READ_MS);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Range", "bytes=0-0");
            int code = c.getResponseCode();
            String cr = c.getHeaderField("Content-Range");
            String cl2 = c.getHeaderField("Content-Length");
            SubmitLog.log("cilizhai probeLength code=" + code + " CR=" + cr + " CL=" + cl2
                    + " url=" + (url.length() > 90 ? url.substring(0, 90) : url));
            c.disconnect();
            if (cr != null) {
                int slash = cr.lastIndexOf('/');
                if (slash > 0) {
                    String t = cr.substring(slash + 1).trim();
                    if (t.length() > 0 && !"*".equals(t)) {
                        return Long.parseLong(t);
                    }
                }
            }
            String cl = c.getHeaderField("Content-Length");
            if (cl != null) return Long.parseLong(cl.trim());
            return 0;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] probeLength " + t);
            return 0;
        } finally {
            if (c != null) {
                HttpAbort.unregister(c);
                try { c.disconnect(); } catch (Throwable ignore) { }
            }
        }
    }

    /**
     * app_api 的下载专用端点。
     *
     * <p>免费号走 {@code cloud/play_video} 或 {@code action=play} 都会被
     * {@code E_PLAY_LIMITATION_REACHED} 拦住（每日预览次数），
     * 但 {@code action=download} 不受限次，且直接给内层 mypikpak 直链。
     * 实测免费号与会员号拿到的文件 sha256 完全一致。
     */
    private static String tryDownloadAction(String token, long fid) {
        // 优先走 get_down_files_high_res —— 这是官方 App 点「下载」真正用的端点。
        // HAR 实测（官方 v5.5.19）：fids="1007540268,1007540270," 批量查，
        // 返回 cilizhai-a1-b01/b02.qiankun6.com 的直链，
        // HEAD 实测 Content-Length = 2,079,213,852（原片完整大小），Accept-Ranges: bytes。
        // 而 get_play_link_zhangfei_download 给的是 offline.qiankun6.com 的转码版
        // （144,017,334，无 moov，ffprobe 读不出）。
        // 抓包（2026-12-13，磁力宅 5.5.19 解密）：官方点“下载”真正的调用是
        // cloud/get_play_link_zhangfei_download (app_api, action=download, fid) →
        // video_url=原片(changxian 域名, 2,079,213,852)，low_url=低清
        try {
            JSONObject z = callPlat(token, "app", "cloud/get_play_link_zhangfei_download",
                    new String[]{"action", "download", "fid", String.valueOf(fid)});
            if (z != null && "SUCCESS".equals(z.optString("code", ""))) {
                String vu = z.optString("video_url", "");
                if (vu.length() > 20) {
                    SubmitLog.log("cilizhai zhangfei_download video_url len=" + vu.length()
                            + " low=" + z.optString("low_url", "").length());
                    return vu.replace("\\/", "/");
                }
            } else if (z != null) {
                SubmitLog.log("cilizhai zhangfei_download code=" + z.optString("code", ""));
            }
        } catch (Throwable ignore) { }
        String u = highResUri(token, fid);
        if (u != null) {
            Log.i(TAG, "[cilizhai-v1] high_res 命中 len=" + u.length());
            return u;
        }
        return null;
    }

    /**
     * cloud/get_down_files_high_res：官方下载端点，返回 cilizhai-*.qiankun6.com 原片直链。
     *
     * <p>实测（60+12 次调用）：CDN 主机不是固定的。
     * <ul>
     *   <li>supreme + 部分文件：约 33% 概率给 {@code cilizhai-changxian-shw}
     *       （2.99 MB/s），其余给 {@code cilizhai-a1-b01}（1.00 MB/s）</li>
     *   <li>member：12/12 全给 {@code a1-*}，从不给 changxian</li>
     * </ul>
     * 所以对 supreme 账号多试几次就能撞到快节点，白白多出 3 倍带宽。
     * member 账号试多少次都是 a1，只是浪费 1 秒，可以接受。
     */
    private static String highResUri(String token, long fid) {
        // 只调 1~2 次就开跑。
        // 原来为了撞 changxian-* 会连调 12 次（每次约 1 秒，启动白等 12 秒），
        // 但实测 a1-b02 同样能跑 22~25 MB/s —— 节点不是瓶颈，
        // 真正的差别在取流方式。所以拿到第一个可用直链就立刻下。
        String best = null;
        String bestHost = null;
        for (int attempt = 0; attempt < 2; attempt++) {
            if (com.coretools.magnet.LiveTask.cancelled()) {
                Log.i(TAG, "[cilizhai-v1] 准备阶段取消，停止取直链");
                return null;
            }
            String u = highResOnce(token, fid);
            if (u == null) { sleepQuiet(250); continue; }
            best = u;
            bestHost = hostOf(u);
            break;
        }
        if (best == null) return null;
        Log.i(TAG, "[cilizhai-v1] high_res 直链 host=" + bestHost + "，直接开跑");
        return pickFastest(best);
    }

    /**
     * 把 CDN host 换成实测最快的那个。
     *
     * <p>实测（同一 path、同一文件 144,017,334 字节、4 线程 6 秒）：
     * <pre>
     *   cilizhai-a1-b01        1.00 MB/s   ← 服务端默认给这个
     *   cilizhai-a1-b02        1.99 MB/s
     *   cilizhai-a1-b03        2.66 MB/s
     *   cilizhai-changxian-sh  2.66 MB/s
     *   cilizhai-changxian-shw 2.83 MB/s   ← 最快
     *   aliyun.qiankun6.com    0.00 MB/s   ← 死链
     * </pre>
     * 服务端不校验 Host 是否与签发时一致 —— 同一 path 换任意 cilizhai-* 域名
     * 都能拿到同样的字节（Content-Length 全部 144017334）。所以免费号被分到
     * a1-b01 时，把 host 换成 changxian-shw 就能拿到 2.83 倍带宽。
     */
    private static final String[] FAST_HOSTS = {
            "cilizhai-changxian-shw.qiankun6.com",
            "cilizhai-changxian-sh.qiankun6.com",
            "cilizhai-a1-b03.qiankun6.com",
            "cilizhai-changxian-w.qiankun6.com",
            "cilizhai-a1-b02.qiankun6.com",
    };

    /** 候选节点池：正式竞速用。 */
    private static final String[] HOST_POOL = {
            "cilizhai-changxian-shw.qiankun6.com",
            "cilizhai-changxian-sh.qiankun6.com",
            "cilizhai-changxian-b.qiankun6.com",
            "cilizhai-changxian-s.qiankun6.com",
            "cilizhai-changxian-w.qiankun6.com",
            "cilizhai-a1-b01.qiankun6.com",
            "cilizhai-a1-b02.qiankun6.com",
            "cilizhai-a1-b03.qiankun6.com",
    };
    /** 上一次 high_res 接口原样返回的 URL：host 可能是 IP（不是 qiankun6.com），
     *  靠这个标记照样走大块 + xor1，别又掉回 4KB 小块。 */
    private static volatile String lastHighResUrl;
    private static volatile String bestHost;
    private static volatile long bestHostAt;

    /** 选路测速时拿到的那条直链：下载开跑优先复用，别重新调 tryDownloadAction 再抽一条。 */
    private static volatile String probeBtih;
    private static volatile String probeUrl;
    private static volatile long probeAt;

    public static void rememberProbe(String btih, long fid, String url) {
        if (btih != null && btih.length() == 40 && url != null && url.length() > 20) {
            probeBtih = btih; probeUrl = url; probeAt = System.currentTimeMillis();
        }
    }

    /** 29.30：试提交测完会 purgeFid，但 rememberProbe 还留着那条直链 → 下载阶段复用死链必失败换线。
     *  清 fid 的同时把 probeUrl 清掉。 */
    public static void clearProbe(String btih) {
        try {
            if (btih == null || btih.equalsIgnoreCase(probeBtih)) { probeUrl = null; probeBtih = null; }
        } catch (Throwable ignore) { }
    }

    private static String takeProbed(String btih) {
        try {
            if (btih != null && btih.equalsIgnoreCase(probeBtih) && probeUrl != null
                    && probeUrl.length() > 20
                    && System.currentTimeMillis() - probeAt < 10 * 60_000L) {
                String u = probeUrl;
                probeUrl = null;   // 一次性
                return u;
            }
        } catch (Throwable ignore) { }
        return null;
    }

    /** 把 URL 的 host 换成指定节点，其它部分（path/query）原样保留。 */
    private static String withHost(String url, String host) {
        try {
            java.net.URL u = new java.net.URL(url);
            String old = u.getHost();
            if (old == null) return url;
            return url.replaceFirst(java.util.regex.Pattern.quote(old), host);
        } catch (Throwable t) { return url; }
    }

    /**
     * 开局竞速：对候选节点各拉 256KB，取吞吐最高的那台。
     * 10 分钟内复用结果，避免每个任务都花 2MB 流量做探测。
     */
    private static String pickFastest(String url) {
        long now = System.currentTimeMillis();
        if (bestHost != null && now - bestHostAt < 30 * 60 * 1000L) {
            Log.i(TAG, "[cilizhai-v1] 复用上次最优节点 " + bestHost);
            return withHost(url, bestHost);
        }
        // 不做「开局挨个探 256KB」了：样本太小，测到的是 TCP 慢启动，
        // 常常选错（探测显示 1.5 MB/s 的节点实际能跑 22 MB/s），还白花 2MB 流量。
        // 改为直接开跑，由 fetchRanges 的运行中自适应负责换节点。
        Log.i(TAG, "[cilizhai-v1] 直接开跑 host=" + hostOf(url) + "（不做预探测）");
        return url;
    }

    private static String retarget(String url) {
        if (url == null || url.length() < 20) return url;
        try {
            java.net.URL u = new java.net.URL(url);
            String h = u.getHost();
            if (h == null) return url;
            for (String f : FAST_HOSTS) {
                if (f.equalsIgnoreCase(h)) return url;   // 已经是最快的之一
            }
            String rep = FAST_HOSTS[0];
            String out = url.replaceFirst(
                    java.util.regex.Pattern.quote(h), rep);
            Log.i(TAG, "[cilizhai-v1] host 重定向 " + h + " -> " + rep);
            return out;
        } catch (Throwable t) {
            return url;
        }
    }

    private static String highResOnce(String token, long fid) {
        try {
            // 抓包（2026-12-13，磁力宅 5.5.19）：单文件调用 fids 是 "1007509626"（无尾逗号），并带 route=0
            JSONObject r = callPlat(token, "app", "cloud/get_down_files_high_res",
                    new String[]{"fids", String.valueOf(fid), "route", "0"});
            if (r == null) return null;
            String code = r.optString("code", "");
            if (!"SUCCESS".equals(code)) {
                Log.i(TAG, "[cilizhai-v1] high_res code=" + code);
                SubmitLog.log("cilizhai high_res code=" + code);
                return null;
            }
            org.json.JSONArray ds = r.optJSONArray("datas");
            if (ds == null || ds.length() == 0) {
                Log.i(TAG, "[cilizhai-v1] high_res datas 空");
                SubmitLog.log("cilizhai high_res datas empty");
                return null;
            }
            JSONObject d = ds.optJSONObject(0);
            if (d == null) return null;
            String u = d.optString("uri", "");
            if (u.length() < 20) return null;
            long fs = d.optLong("filesize", 0);
            try { String dj = d.toString(); SubmitLog.log("cilizhai high_res d0=" + dj.substring(0, Math.min(300, dj.length()))); } catch (Throwable ignore) { }
            SubmitLog.log("cilizhai high_res datas n=" + ds.length() + " filesize=" + fs
                    + " name=" + d.optString("name", "") + " fid=" + d.optLong("fid", 0)
                    + " host=" + hostOf(u));
            Log.i(TAG, "[cilizhai-v1] high_res filesize=" + fs
                    + " host=" + hostOf(u));
            lastHighResUrl = u.replace("\\/", "/");
            return lastHighResUrl;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] highResUri " + t);
            return null;
        }
    }

    /** 解析 "2026-12-13 08:25:48" 为毫秒时间戳，失败返回 0。 */
    private static long parseTime(String s) {
        if (s == null || s.length() < 19) return 0;
        try {
            java.text.SimpleDateFormat f =
                    new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            java.util.Date d = f.parse(s);
            return d == null ? 0 : d.getTime();
        } catch (Throwable t) {
            return 0;
        }
    }

    /** 递归统计目录占用，只用于日志。 */
    private static long dirSize(File f) {
        if (f == null || !f.exists()) return 0;
        if (f.isFile()) return f.length();
        long n = 0;
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) n += dirSize(k);
        return n;
    }

    /** 递归删除文件与目录。 */
    private static void deleteRecursive(File f) {
        if (f == null || !f.exists()) return;
        if (f.isDirectory()) {
            File[] kids = f.listFiles();
            if (kids != null) for (File k : kids) deleteRecursive(k);
        }
        f.delete();
    }

    /** 删掉 downloads 下所有空目录（不删 downloads 本身）。 */
    private static void removeEmptyDirs(File dir) {
        if (dir == null || !dir.isDirectory()) return;
        File[] kids = dir.listFiles();
        if (kids == null) return;
        for (File k : kids) {
            if (!k.isDirectory()) continue;
            removeEmptyDirs(k);
            String[] left = k.list();
            if (left == null || left.length == 0) k.delete();
        }
    }

    private static String pathOf(String u) {
        try {
            java.net.URL x = new java.net.URL(u);
            String q = x.getQuery();
            return q == null || q.length() == 0 ? x.getPath() : x.getPath() + "?" + q;
        } catch (Throwable t) { return "/"; }
    }

    private static int portOf(String u) {
        try {
            int p = new java.net.URL(u).getPort();
            return p > 0 ? p : 80;
        } catch (Throwable t) { return 80; }
    }

    private static String hostOf(String u) {
        try {
            java.net.URL x = new java.net.URL(u);
            return x.getHost();
        } catch (Throwable t) {
            return "?";
        }
    }

    /**
     * 清空该账号云端的全部文件（硬删除）。
     *
     * <p>给 CloudCleanup 后台线程用：磁力宅免费号只有 100GB，
     * 每次下完不清理会撞 E_INSUFFICIENT_SPACE。
     *
     * @return 删除成功的个数
     */
    public static int purgeAll(String token) {
        return purgeOld(token, 0);
    }

    /**
     * 只删创建时间早于 {@code minAgeMs} 的文件。
     *
     * <p>原来 purgeAll 无条件清空云端，结果 CloudCleanup 每 40 秒跑一次，
     * 把正在下载的文件的云端副本也删了 —— 表现是刚 add 完任务就没了。
     * 这里加年龄门槛：默认只清 30 分钟前的遗留。
     */
    public static int purgeOld(String token, long minAgeMs) {
        int ok = 0;
        long now = System.currentTimeMillis();
        try {
            JSONObject r = call(token, "cloud/get_files_h5",
                    new String[]{"offset", "0", "limit", "200", "path", "/"});
            if (r == null) return 0;
            org.json.JSONArray files = r.optJSONArray("files");
            if (files == null) return 0;
            for (int i = 0; i < files.length(); i++) {
                if (com.coretools.magnet.LiveTask.cancelled()) {
                    Log.i(TAG, "[cilizhai-v1] 清理阶段取消");
                    return ok;
                }
                JSONObject f = files.optJSONObject(i);
                if (f == null) continue;
                long fid = f.optLong("fid", 0);
                if (fid <= 0) continue;
                if (minAgeMs > 0) {
                    String ct = f.optString("create_time", "");
                    long t = parseTime(ct);
                    if (t > 0 && now - t < minAgeMs) {
                        continue;   // 还新，可能正在用，别动
                    }
                }
                JSONObject d = call(token, "cloud/delete_file",
                        new String[]{"fid", String.valueOf(fid), "isAnalyze", "false"});
                String code = d == null ? "no-resp" : d.optString("code", "?");
                if (d != null && "SUCCESS".equals(code)) {
                    ok++;
                } else {
                    // 以前这里静默失败，日志只显示 "删了 0/1"，查不出原因。
                    Log.w(TAG, "[cilizhai-v1] delete_file 失败 fid=" + fid
                            + " code=" + code + " msg="
                            + (d == null ? "-" : d.optString("msg", d.optString("message", "-"))));
                }
            }
            Log.i(TAG, "[cilizhai-v1] purgeAll 删了 " + ok + "/" + files.length());
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] purgeAll " + t);
        }
        return ok;
    }

    /**
     * 彻底删除云端文件（不是回收站）。
     *
     * <p>实测：delete_file {fid, isAnalyze:"false"} → SUCCESS，
     * 之后 get_files_h5 里立刻查不到该 fid。免费号只有 100GB 配额，
     * 每次下完必须清，否则越积越满最后 E_INSUFFICIENT_SPACE。
     */
    private static void purgeFid(String token, long fid) {
        if (fid <= 0) return;
        // 取消时也要能删：否则用户点了取消，云端文件会一直占着空间。
        // 只有这一个请求绕过取消检查，别的照旧。
        boolean prev = bypassCancelCheck;
        bypassCancelCheck = true;
        try {
            JSONObject r = call(token, "cloud/delete_file",
                    new String[]{"fid", String.valueOf(fid), "isAnalyze", "false"});
            if (r != null) {
                Log.i(TAG, "[cilizhai-v1] 云端清理 fid=" + fid
                        + " -> " + r.optString("code", "?"));
            } else {
                Log.w(TAG, "[cilizhai-v1] 云端清理 fid=" + fid + " 无响应");
            }
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] purgeFid " + t);
        } finally {
            bypassCancelCheck = prev;
        }
    }

    /** 从 play_video 的 headers 数组里取 cookie。 */
    private static String pickCookie(JSONObject pv) {
        try {
            JSONArray hs = pv.optJSONArray("headers");
            if (hs == null) return null;
            for (int i = 0; i < hs.length(); i++) {
                JSONObject h = hs.optJSONObject(i);
                if (h == null) continue;
                if ("cookie".equalsIgnoreCase(h.optString("key", ""))) {
                    return h.optString("value", "");
                }
            }
        } catch (Throwable ignore) { }
        return null;
    }

    /** 把占位文件名换成真实文件名；同目录，失败就保持原名。 */
    private static File renameTarget(File target, String realName) {
        try {
            String safe = realName.replace('/', '_').replace('\\', '_').trim();
            if (safe.length() == 0) return null;
            File dir = target.getParentFile();
            if (dir == null) return null;
            File dst = new File(dir, safe);
            if (dst.getAbsolutePath().equals(target.getAbsolutePath())) return target;
            // 已经存在同名（上次残留）就先删掉，避免 append 出错
            if (dst.exists() && dst.length() > 0) return dst;
            if (target.exists()) {
                if (!target.renameTo(dst)) return null;
            }
            return dst;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] renameTarget " + t);
            return null;
        }
    }

    private static long findFid(String token, String btih) {
        JSONObject r = call(token, "cloud/get_files_h5",
                new String[]{"offset", "0", "limit", "100", "path", "/"});
        if (r == null) return 0;
        JSONArray files = r.optJSONArray("files");
        if (files == null) return 0;
        for (int i = 0; i < files.length(); i++) {
            JSONObject f = files.optJSONObject(i);
            if (f == null) continue;
            if (btih.equalsIgnoreCase(f.optString("btih", ""))) {
                return f.optLong("fid", 0);
            }
        }
        return 0;
    }

    private static String parseBtih(String magnet) {
        if (magnet == null) return null;
        String m = magnet.toLowerCase();
        int i = m.indexOf("urn:btih:");
        if (i < 0) return null;
        String h = magnet.substring(i + 9);
        int amp = h.indexOf('&');
        if (amp > 0) h = h.substring(0, amp);
        return h.length() == 40 ? h : null;
    }

    @SuppressWarnings("unchecked")
    /** 取出 credPool 里全部 cilizhai 号（up_magnet 失败时换号重试用）。 */
    private static java.util.List<String> engineTokens(Object engine) {
        java.util.List<String> out = new java.util.ArrayList<String>();
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("credPool");
            f.setAccessible(true);
            Object pool = f.get(engine);
            if (pool instanceof List) {
                for (Object o : (List<Object>) pool) {
                    if (!(o instanceof Map)) continue;
                    String t = (String) ((Map<String, String>) o).get("token");
                    if (t != null && t.length() > 10) out.add(t);
                }
            }
        } catch (Throwable ignore) { }
        return out;
    }

    private static String pickToken(Object engine) {
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("credPool");
            f.setAccessible(true);
            Object pool = f.get(engine);
            if (!(pool instanceof List)) return null;
            for (Object o : (List<Object>) pool) {
                if (!(o instanceof Map)) continue;
                String t = (String) ((Map<String, String>) o).get("token");
                if (t != null && t.length() > 10) return t;
            }
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] 读 credPool " + t);
        }
        return null;
    }

    private static java.net.Proxy proxyOf(Object engine) {
        try {
            java.lang.reflect.Field f = engine.getClass().getDeclaredField("proxy");
            f.setAccessible(true);
            return (java.net.Proxy) f.get(engine);
        } catch (Throwable ignore) {
            return null;
        }
    }

    // ================= 协议层 =================

    /** 代理一旦连不上就记住，后续所有块直接直连，省掉每块一次的失败尝试。 */
    private static volatile boolean proxyDead = false;

    private static final String BASE_APP = "https://api.miao2021.cn/app_api/";

    /** web_api 版（pc 字段）。 */
    /** 供 CilizhaiPurge 复用（同一套加密与 device_id）。 */
    public static JSONObject callPublic(String token, String path, String[] kv) {
        return call(token, path, kv);
    }

    private static JSONObject call(String token, String path, String[] kv) {
        return callPlat(token, "web", path, kv);
    }

    /**
     * plat=app 走 api.miao2021.cn/app_api/ + Android 字段；
     * plat=web 走 web.miao2021.cn/web_api/ + pc 字段。
     * 部分端点（get_play_link_zhangfei_download）只有 app_api 有。
     */
    /** 取消后仍要发的那一个请求（删云端文件）用它绕过取消检查。 */
    private static volatile boolean bypassCancelCheck;

    private static JSONObject callPlat(String token, String plat, String path, String[] kv) {
        // 每个 API 调用前先看取消：准备阶段（up_magnet / add_magnet /
        // high_res 撞节点）都是串行 HTTP，不检查的话用户点取消要等整段跑完。
        if (!bypassCancelCheck && com.coretools.magnet.LiveTask.cancelled()) {
            Log.i(TAG, "[cilizhai-v1] 已取消，跳过 " + path);
            return null;
        }
        HttpURLConnection c = null;
        try {
            boolean isApp = "app".equals(plat);
            JSONObject body = new JSONObject();
            if (isApp) {
                body.put("os_type", "Android");
                body.put("os_version", "17");
                body.put("device_type", "2510DRK44C");
                body.put("app_version", "5.4.3");
                body.put("app_name", "cilizhai");
                body.put("channel", "ziying2_yunying");
                body.put("version_code", 199);
            } else {
                body.put("os_type", "pc");
                body.put("os_version", "Windows 10");
                body.put("device_type", "pc");
                body.put("app_version", APP_VER);
                body.put("app_name", APP_NAME);
                body.put("channel", "webstore");
            }
            // ★ 原来每次请求都随机生成 UUID 当 device_id。
            //   cilizhai 的 token 是绑设备的：换 device_id 就 E_INVALID_TOKEN。
            //   改成首次生成后持久化，之后一直用同一个。
            body.put("device_id", deviceId(com.coretools.magnet.LiveTask.appCtx));
            body.put("token", token);
            body.put("timestamp", System.currentTimeMillis() / 1000L);
            // 关键：request_type 就是 API 路径本身
            body.put("request_type", path);
            for (int i = 0; i + 1 < kv.length; i += 2) {
                body.put(kv[i], kv[i + 1]);
            }

            String enc = encrypt(body.toString());
            byte[] payload = enc.getBytes("UTF-8");

            c = (HttpURLConnection) new URL((isApp ? BASE_APP : BASE) + path).openConnection();
            // 取消后仍要发的删除请求不能登记到 HttpAbort，否则 abortAll 会
            // 把它一起 disconnect（日志：delete_file SocketException: Socket closed）。
            if (!bypassCancelCheck) HttpAbort.register(c);
            c.setConnectTimeout(CONNECT_MS);
            c.setReadTimeout(READ_MS);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
            c.setRequestProperty("Accept", "*/*");
            OutputStream os = c.getOutputStream();
            os.write(payload);
            os.close();

            int code = c.getResponseCode();
            String raw = readAll(code >= 400 ? c.getErrorStream() : c.getInputStream());
            if (code != 200 || raw.length() <= 20) {
                Log.w(TAG, "[cilizhai-v1] " + path + " http=" + code + " len=" + raw.length());
                SubmitLog.log("cilizhai " + path + " http=" + code + " len=" + raw.length());
                return null;
            }
            String plain = decrypt(raw);
            if (plain == null) {
                Log.w(TAG, "[cilizhai-v1] " + path + " 解密失败");
                SubmitLog.log("cilizhai " + path + " decrypt fail");
                return null;
            }
            JSONObject j = new JSONObject(plain);
            String rc = j.optString("code", "");
            if (!"SUCCESS".equals(rc)) {
                Log.w(TAG, "[cilizhai-v1] " + path + " code=" + rc
                        + " err=" + j.optString("err", ""));
                SubmitLog.log("cilizhai " + path + " code=" + rc + " err=" + j.optString("err", ""));
            }
            return j;
        } catch (Throwable t) {
            Log.w(TAG, "[cilizhai-v1] " + path + " 异常 " + t);
            return null;
        } finally {
            if (c != null) HttpAbort.unregister(c);
        }
    }

    private static volatile String DEV_ID = null;

    /** 稳定的设备号：首次生成大写 UUID 并落盘，之后复用。 */
    private static String deviceId(Context ctx) {
        if (DEV_ID != null) return DEV_ID;
        synchronized (CilizhaiV1.class) {
            if (DEV_ID != null) return DEV_ID;
            try {
                if (ctx != null) {
                    java.io.File f = new java.io.File(ctx.getFilesDir(), "cilizhai_device_id.txt");
                    if (f.exists()) {
                        java.io.BufferedReader br = new java.io.BufferedReader(
                                new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                        String t = br.readLine();
                        br.close();
                        if (t != null && t.trim().length() >= 32) {
                            DEV_ID = t.trim();
                            Log.i(TAG, "[cilizhai-v1] 复用 device_id " + DEV_ID.substring(0, 8) + "…");
                            return DEV_ID;
                        }
                    }
                    String id = java.util.UUID.randomUUID().toString().toUpperCase();
                    java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
                    fo.write(id.getBytes("UTF-8"));
                    fo.flush();
                    fo.close();
                    DEV_ID = id;
                    Log.i(TAG, "[cilizhai-v1] 新 device_id " + id.substring(0, 8) + "…");
                    return DEV_ID;
                }
            } catch (Throwable t) {
                Log.w(TAG, "[cilizhai-v1] deviceId " + t);
            }
            DEV_ID = java.util.UUID.randomUUID().toString().toUpperCase();
            return DEV_ID;
        }
    }

    private static String encrypt(String plain) throws Exception {
        StringBuilder sb = new StringBuilder(20);
        for (int i = 0; i < 20; i++) {
            sb.append(ALPHA.charAt(RND.nextInt(ALPHA.length())));
        }
        String seed = sb.toString();
        byte[] key = sha256(seed.substring(0, 15).getBytes("UTF-8"));
        byte[] iv = copy16(sha256(seed.substring(5, 20).getBytes("UTF-8")));
        Cipher c = Cipher.getInstance("AES/CBC/PKCS5Padding");
        c.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(key, "AES"), new IvParameterSpec(iv));
        byte[] ct = c.doFinal(plain.getBytes("UTF-8"));
        return seed + android.util.Base64.encodeToString(ct, android.util.Base64.NO_WRAP);
    }

    private static String decrypt(String raw) {
        try {
            if (raw == null || raw.length() <= 20) return null;
            String seed = raw.substring(0, 20);
            String b = raw.substring(20);
            byte[] key = sha256(seed.substring(0, 15).getBytes("UTF-8"));
            byte[] iv = copy16(sha256(seed.substring(5, 20).getBytes("UTF-8")));
            byte[] ct = android.util.Base64.decode(b, android.util.Base64.DEFAULT);
            if (ct == null || ct.length == 0 || ct.length % 16 != 0) return null;
            Cipher c = Cipher.getInstance("AES/CBC/PKCS5Padding");
            c.init(Cipher.DECRYPT_MODE, new SecretKeySpec(key, "AES"), new IvParameterSpec(iv));
            return new String(c.doFinal(ct), "UTF-8");
        } catch (Throwable t) {
            return null;
        }
    }

    private static byte[] sha256(byte[] in) throws Exception {
        return MessageDigest.getInstance("SHA-256").digest(in);
    }

    private static byte[] copy16(byte[] in) {
        byte[] out = new byte[16];
        System.arraycopy(in, 0, out, 0, 16);
        return out;
    }

    private static String readAll(InputStream in) throws Exception {
        if (in == null) return "";
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        int total = 0;
        while ((n = in.read(buf)) > 0) {
            bos.write(buf, 0, n);
            total += n;
            if (total > 512 * 1024) break;
        }
        in.close();
        return new String(bos.toByteArray(), "UTF-8");
    }
}
