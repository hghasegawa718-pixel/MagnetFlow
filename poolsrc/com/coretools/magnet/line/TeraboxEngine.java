package com.coretools.magnet.line;

import com.coretools.magnet.engine.DownloadListener;
import com.coretools.magnet.engine.SocketDownloader;
import com.coretools.magnet.engine.LineEngine;
import com.coretools.magnet.engine.RouteEngine;
import com.coretools.magnet.LiveTask;
import com.coretools.magnet.TaskSelection;
import com.coretools.magnet.SelectedOutputs;
import com.coretools.magnet.model.LineProbe;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.Proxy;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.Charset;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * TeraBox（百度网盘国际版）账号池离线线路（移植自 core-tools 的
 * {@code terabox/terabox_resolve.py} 与 {@code terabox/tb_get.py}）。
 *
 * <p>HTTP 流程（需 ndus cookie + jsToken + bdstoken）：</p>
 * <ol>
 *   <li>{@code POST /rest/2.0/services/cloud_dl method=query_magnetinfo type=4} 解析磁力文件列表；</li>
 *   <li>{@code POST ... method=add_task type=4 task_from=1} 带
 *       {@code selected_idx=逗号分隔从1开始的文件索引} 提交离线（★缺失 selected_idx 会导致
 *       status=5 永不落盘）；</li>
 *   <li>轮询 {@code method=query_task} 到 status=0 真完成落盘（status=1=缺 jsToken 假完成，
 *       status=5=异步下载中属正常态）；</li>
 *   <li>{@code GET /api/list} 递归 walk 找到落盘文件路径/fs_id；</li>
 *   <li>{@code GET /api/filemetas?target=["path"]&dlink=1&origin=dlna} 取 dlink 直链。</li>
 * </ol>
 *
 * <p>凭据键（账号池 jsonl 字段名）：{@code ndus}（cookie）+ {@code jsToken} + {@code bdstoken}。</p>
 *
 * <p>probe 只做「ndus/jsToken 有效」（{@code GET /api/quota} 200 + errno=0）的轻量探测，
 * 不真提交离线；download 走完整链路，轮询有时间上限（离线任务可能几分钟）。</p>
 *
 * <p>线程约定：probe / download 都做网络 IO，禁止在主线程调用；
 * download 复用 {@link SocketDownloader} 多线程 Range。</p>
 */
public class TeraboxEngine implements LineEngine {

    private static final String BASE = "https://www.terabox.com";
    private static final String UA =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) "
            + "Chrome/131.0.0.0 Safari/537.36";

    private static final Charset UTF8 = Charset.forName("UTF-8");

    private static final int CONNECT_TIMEOUT_MS = 15000;
    private static final int READ_TIMEOUT_MS = 25000;
    /** 落盘等待总预算（.py 默认 wait=600s） */
    private static final int POLL_TIMEOUT_MS = 600000;
    /** >0 时覆盖 resolve 的轮询超时（测速/探针时每个号只等几十秒，4 个号才不会各等 10 分钟）。 */
    public static volatile long SHORT_TIMEOUT_MS = 0L;
    private static final int POLL_INTERVAL_MS = 5000;
    /** 递归 walk 目录深度上限（防环/防爆栈） */
    private static final int MAX_DEPTH = 8;

    private Proxy proxy;

    private String ndus;
    private String jsToken;
    private String bdstoken;
    private boolean credentialCheckUncertain;
    private String credentialCheckDetail;

    private List<Map<String, String>> credPool;
    private int activeCredIdx = -1;  // 当前生效的号索引

    public TeraboxEngine() {
        this(null);
    }

    public TeraboxEngine(Proxy proxy) {
        this.proxy = proxy;
    }

    /** 注入账号池凭据。键：ndus（cookie）/ jsToken / bdstoken。 */
    public void setCredential(Map<String, String> cred) {
        if (cred == null) {
            return;
        }
        if (!isEmpty(cred.get("ndus")) && !cred.get("ndus").equals(ndus)) {
            jsToken = null;
            bdstoken = null;
            activeCredIdx = -1;
        }
        this.ndus = firstNonEmpty(cred.get("ndus"), ndus);
        this.jsToken = firstNonEmpty(cred.get("jsToken"), jsToken);
        this.bdstoken = firstNonEmpty(cred.get("bdstoken"), bdstoken);
    }

    /** 注入账号池（多号轮换）。失效自动换池内下一个号。 */
    @Override
    public void setCredentialPool(List<Map<String, String>> creds) {
        this.credPool = creds == null ? null : new ArrayList<Map<String, String>>(creds);
        this.activeCredIdx = -1;
    }

    /** 把池内第 idx 个号的字段赋给单号字段。 */
    private boolean applyCred(int idx) {
        if (credPool == null || idx < 0 || idx >= credPool.size()) {
            return false;
        }
        Map<String, String> c = credPool.get(idx);
        if (c == null) {
            return false;
        }
        this.ndus = c.get("ndus");
        this.jsToken = c.get("jsToken");
        this.bdstoken = c.get("bdstoken");
        // 池子来自 assets（打包时那份），里面的 terabox 号往往只有 ndus，
        // 没有 jsToken/bdstoken —— 于是 /api/quota 带着空令牌发出去必然失败。
        // 补号写的是 files/accounts/terabox_accounts.jsonl，这里按 email 补齐。
        if (isEmpty(this.jsToken) || isEmpty(this.bdstoken)) {
            Map<String, String> fresh = fromFiles(c.get("email"));
            if (fresh != null) {
                if (isEmpty(this.jsToken) && !isEmpty(fresh.get("jsToken"))) {
                    this.jsToken = fresh.get("jsToken");
                }
                if (isEmpty(this.bdstoken) && !isEmpty(fresh.get("bdstoken"))) {
                    this.bdstoken = fresh.get("bdstoken");
                }
                if (isEmpty(this.ndus) && !isEmpty(fresh.get("ndus"))) {
                    this.ndus = fresh.get("ndus");
                }
            }
        }
        // 池里号来自 assets，只有 ndus；jsToken 为空 → common() 签名不全 → add_task
        // 返回 Param error(36001)。用 CloudCleanup.tbSession（/main 页面正则）抓 jsToken。
        if (isEmpty(this.jsToken) || isEmpty(this.bdstoken)) {
            try {
                Class<?> cc = Class.forName("com.coretools.magnet.CloudCleanup");
                java.lang.reflect.Method m = cc.getDeclaredMethod("tbSession", String.class);
                m.setAccessible(true);
                String[] sess = (String[]) m.invoke(null, this.ndus);
                if (sess != null && sess.length > 1 && !isEmpty(sess[1])) {
                    this.jsToken = sess[1];
                    android.util.Log.i("CoreTools", "[terabox] applyCred 补到 jsToken len=" + sess[1].length());
                }
                if (sess != null && sess.length > 2 && !isEmpty(sess[2])) {
                    this.bdstoken = sess[2];
                    android.util.Log.i("CoreTools", "[terabox] applyCred 补到 bdstoken len=" + sess[2].length());
                }
            } catch (Throwable t) { android.util.Log.w("CoreTools", "[terabox] jsToken tbSession " + t); }
        }
        return true;
    }

    /** 从 files/accounts/terabox_accounts.jsonl 按 email 查一条。 */
    private Map<String, String> fromFiles(String email) {
        if (isEmpty(email)) return null;
        try {
            java.io.File f = new java.io.File(
                    com.coretools.magnet.LiveTask.appCtx.getFilesDir(),
                    "accounts/terabox_accounts.jsonl");
            if (!f.exists()) return null;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            String line;
            while ((line = br.readLine()) != null) {
                if (!line.contains(email)) continue;
                org.json.JSONObject o = new org.json.JSONObject(line);
                Map<String, String> m = new java.util.HashMap<String, String>();
                java.util.Iterator<String> it = o.keys();
                while (it.hasNext()) {
                    String k = it.next();
                    m.put(k, String.valueOf(o.opt(k)));
                }
                br.close();
                return m;
            }
            br.close();
        } catch (Throwable t) {
            android.util.Log.i("CoreTools", "[terabox] fromFiles " + t);
        }
        return null;
    }

    /** quota 的明确未登录响应才认定凭据失效，网络错误保留为待确认。 */
    private boolean checkActiveCred() {
        credentialCheckUncertain = false;
        credentialCheckDetail = "缺 ndus";
        if (isEmpty(ndus)) return false;
        Resp response = get("/api/quota", common());
        if (response == null || response.code != 200) {
            credentialCheckUncertain = true;
            credentialCheckDetail = response == null ? "网络请求失败" : "HTTP " + response.code;
            return false;
        }
        try {
            JSONObject body = new JSONObject(response.body);
            if (!body.has("errno")) {
                credentialCheckUncertain = true;
                credentialCheckDetail = "quota 响应缺少 errno";
                return false;
            }
            int error = body.getInt("errno");
            if (error == 0 && body.optLong("total", 0) > 0) return true;
            credentialCheckUncertain = error != -6;
            credentialCheckDetail = "quota errno=" + error;
        } catch (Exception error) {
            credentialCheckUncertain = true;
            credentialCheckDetail = "quota 返回非预期内容";
        }
        return false;
    }

    /** 兼容池中仅带 ndus 的旧账号，为下载补取当前登录页的动态令牌。 */
    private boolean ensureDownloadContext() {
        if (!isEmpty(jsToken) && !isEmpty(bdstoken)) return true;
        // 必须 GET：POST /main 现在返回 404（页面文字 "we can't find the page"）
        Resp response = request("GET", BASE + "/main", null, null);
        if (response == null || response.code != 200) return false;
        android.util.Log.i("CoreTools", "[terabox] /main HTTP=" + (response == null ? -1 : response.code)
                + " chars=" + (response == null || response.body == null ? 0 : response.body.length()));
        Matcher js = Pattern.compile("window\\.jsToken%20%3D%20a%7D%3Bfn%28%22([^%]+)%22%29")
                .matcher(response.body);
        boolean jsOk = js.find();
        if (!jsOk) {  // 兜底：直接抓 fn%28%22<HEX>%22%29
            js = Pattern.compile("fn%28%22([A-Fa-f0-9]{40,})%22%29").matcher(response.body);
            jsOk = js.find();
        }
        Matcher bds = Pattern.compile("\"bdstoken\"\\s*:\\s*\"([^\"]+)\"").matcher(response.body);
        if (!jsOk || !bds.find()) return false;
        jsToken = js.group(1);
        bdstoken = bds.group(1);
        if (credPool != null && activeCredIdx >= 0 && activeCredIdx < credPool.size()) {
            Map<String, String> credential = new LinkedHashMap<String, String>(credPool.get(activeCredIdx));
            credential.put("jsToken", jsToken);
            credential.put("bdstoken", bdstoken);
            credPool.set(activeCredIdx, credential);
        }
        return true;
    }

    @Override
    public String name() {
        return "terabox";
    }

    @Override
    public LineProbe probe(String magnetOrHash) {
        LineProbe p = new LineProbe("terabox");
        long t0 = System.currentTimeMillis();
        try {
            if (credPool != null && !credPool.isEmpty()) {
                activeCredIdx = -1;
                boolean uncertain = false;
                String uncertainty = "";
                for (int i = 0; i < credPool.size(); i++) {
                    if (!applyCred(i)) {
                        continue;
                    }
                    if (checkActiveCred()) {
                        activeCredIdx = i;
                        p.hit = true;
                        p.detail = "TeraBox 账号有效（池内第 " + (i + 1) + " 号）";
                        return p;
                    }
                    if (credentialCheckUncertain) {
                        uncertain = true;
                        uncertainty = credentialCheckDetail;
                    }
                }
                p.hit = false;
                p.detail = uncertain ? "账号状态待确认（" + uncertainty + "）" : "池内所有账号失效";
                return p;
            }
            // 原有单号逻辑
            if (isEmpty(ndus)) {
                p.hit = false;
                p.detail = "缺账号凭据";
                return p;
            }
            if (checkActiveCred()) {
                p.hit = true;
                p.detail = "TeraBox 账号有效";
            } else {
                p.hit = false;
                p.detail = credentialCheckUncertain ? "账号状态待确认（" + credentialCheckDetail + "）" : "凭证校验失败";
            }
            return p;
        } catch (Throwable t) {
            p.hit = false;
            p.detail = t.getClass().getSimpleName()
                    + (t.getMessage() == null ? "" : (": " + t.getMessage()));
            return p;
        } finally {
            p.probeMs = System.currentTimeMillis() - t0;
        }
    }

    /** download 前确保池内有生效号：probe 没跑过（activeCredIdx<0）就先 probe 选号。 */
    private boolean ensurePoolCred(String magnetOrHash, DownloadListener l) {
        if (credPool == null || credPool.isEmpty()) {
            return true; // 走单号逻辑
        }
        if (activeCredIdx >= 0 && activeCredIdx < credPool.size()) {
            applyCred(activeCredIdx);
            return true;
        }
        LineProbe p = probe(magnetOrHash);
        if (!p.hit) {
            if (l != null) {
                l.onError("TeraBox 账号池无可用账号：" + p.detail);
            }
            return false;
        }
        applyCred(activeCredIdx);
        return true;
    }

    @Override
    public boolean download(String magnetOrHash, File target, DownloadListener listener) {
        DownloadListener l = listener == null ? NONE : listener;
        if (!ensurePoolCred(magnetOrHash, l)) {
            return false;
        }
        if (isEmpty(ndus)) {
            l.onError("缺账号凭据");
            return false;
        }
        try {
            if (!ensureDownloadContext()) {
                l.onError("TeraBox 登录页动态令牌获取失败");
                return false;
            }
            String magnet = toMagnet(magnetOrHash);
            List<TbFile> files = resolve(magnet);
            if (files.isEmpty()) {
                l.onError("TeraBox 离线未产出可下载文件");
                return false;
            }
            if (LiveTask.cur() != null && LiveTask.cur().selection != null) {
                return downloadSelection(files, target, l);
            }
            Collections.sort(files, (a, b) -> Long.compare(b.size, a.size));
            TbFile main = files.get(0);
            if (isEmpty(main.dlink)) {
                l.onError("TeraBox 直链为空");
                return false;
            }
            // 真名：登记到 TaskStore + LiveTask，并把落盘文件名换成真名
            String realBase = basename(main.path);
            if (!isEmpty(realBase)) {
                com.coretools.magnet.TaskStore.noteName(target.getName(), realBase);
                com.coretools.magnet.LiveTask.setName(realBase);
                // target 可能是 dl-<hash> 目录：重命名后的真名文件要放进这个目录里；
                // 原来写 getParentFile() → 文件落到了 downloads 根、而 onDone 传的是 dl 目录，
                // TaskStore.addFile(findBiggest(空目录)) → "addFile skip … size=0" 没入库。
                File renamed = target.isDirectory()
                        ? new File(target, realBase)
                        : new File(target.getParentFile(), realBase);
                if (target.isDirectory() || target.getParentFile() != null) {
                    target = renamed;
                }
            } else {
                com.coretools.magnet.TaskStore.noteName(target.getName(), basename(main.path));
            }
            SocketDownloader hd = new SocketDownloader(proxy);
            return hd.download(main.dlink, target, main.size, SocketDownloader.DEFAULT_THREADS, l);
        } catch (Throwable t) {
            l.onError("TeraBox 下载异常：" + t.getClass().getSimpleName()
                    + (t.getMessage() == null ? "" : (": " + t.getMessage())));
            return false;
        }
    }

    @Override
    public void setProxy(Proxy proxy) {
        this.proxy = proxy;
    }

    // ======================================================================
    // 离线链路
    // ======================================================================

    /**
     * 只做 query_magnetinfo 拿文件列表（不提交离线、不占空间）——给「预览元数据」用。
     * 读 files/accounts/terabox_accounts.jsonl 里的凭据逐个试。
     */
    public static List<com.coretools.magnet.MagnetPreview.Item> previewFiles(String magnet) {
        List<com.coretools.magnet.MagnetPreview.Item> out =
                new ArrayList<com.coretools.magnet.MagnetPreview.Item>();
        if (isEmpty(magnet)) return out;
        List<Map<String, String>> creds = new ArrayList<Map<String, String>>();
        try {
            java.io.File f = new java.io.File(
                    com.coretools.magnet.LiveTask.appCtx.getFilesDir(),
                    "accounts/terabox_accounts.jsonl");
            if (f.exists()) {
                java.io.BufferedReader br = new java.io.BufferedReader(
                        new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                String line;
                while ((line = br.readLine()) != null && creds.size() < 8) {
                    try {
                        JSONObject o = new JSONObject(line);
                        Map<String, String> m = new HashMap<String, String>();
                        java.util.Iterator<String> it = o.keys();
                        while (it.hasNext()) { String k = it.next(); m.put(k, String.valueOf(o.opt(k))); }
                        if (!isEmpty(m.get("ndus"))) creds.add(m);
                    } catch (Throwable ignore) { }
                }
                br.close();
            }
        } catch (Throwable ignore) { }
        for (Map<String, String> c : creds) {
            try {
                TeraboxEngine e = new TeraboxEngine();
                e.setCredential(c);
                if (isEmpty(e.jsToken) || isEmpty(e.bdstoken)) e.ensureDownloadContext();
                Map<String, String> miForm = new LinkedHashMap<String, String>();
                miForm.put("method", "query_magnetinfo");
                miForm.put("source_url", magnet);
                miForm.put("type", "4");
                Resp mi = e.postForm("/rest/2.0/services/cloud_dl", e.common(), miForm);
                if (mi == null || mi.code != 200) {
                    android.util.Log.i("CoreTools", "[terabox] preview code=" + (mi == null ? -1 : mi.code));
                    continue;
                }
                JSONArray arr = new JSONObject(mi.body).optJSONArray("magnet_info");
                if (arr == null) continue;
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject f2 = arr.optJSONObject(i);
                    if (f2 == null) continue;
                    String fn = f2.optString("file_name", "");
                    if (fn.length() == 0) continue;
                    com.coretools.magnet.MagnetPreview.Item it =
                            new com.coretools.magnet.MagnetPreview.Item();
                    it.path = fn;
                    it.size = f2.optLong("file_size", f2.optLong("size", 0));
                    out.add(it);
                }
                if (!out.isEmpty()) break;
            } catch (Throwable ignore) { }
        }
        return out;
    }

    private boolean downloadSelection(List<TbFile> files, File dir, final DownloadListener listener) throws Exception {
        List<String> names = new ArrayList<>();
        List<Long> sizes = new ArrayList<>();
        for (TbFile file : files) { names.add(basename(file.path)); sizes.add((long) file.size); }
        List<Integer> selected = SelectedOutputs.indices(LiveTask.cur().selection, names, sizes);
        long sum = 0;
        java.util.Set<String> seen = new java.util.HashSet<>();
        for (int i : selected) {
            String name = names.get(i);
            if (isEmpty(name) || !name.equals(com.coretools.magnet.Settings.sanitizeSeg(name))
                    || !seen.add(name.toLowerCase(Locale.ROOT)) || sizes.get(i) <= 0 || isEmpty(files.get(i).dlink))
                throw new IllegalArgumentException("文件名冲突或文件未就绪");
            sum += sizes.get(i);
        }
        final long total = sum;
        listener.onStart(selected.size() == 1 ? names.get(selected.get(0)) : selected.size() + " 个文件", dir, total);
        long completed = 0;
        for (int i : selected) {
            LiveTask.gate();
            final long base = completed;
            File file = new File(dir, names.get(i));
            if (!file.getCanonicalFile().getParentFile().equals(dir.getCanonicalFile()))
                throw new IllegalArgumentException("下载路径无效");
            boolean ok = new SocketDownloader(proxy).download(files.get(i).dlink, file, sizes.get(i),
                    SocketDownloader.DEFAULT_THREADS, new DownloadListener() {
                        public void onStart(String n, File f, long bytes) { }
                        public void onProgress(long bytes, long ignored, double rate) { listener.onProgress(base + bytes, total, rate); }
                        public void onDone(File f, long bytes) { }
                        public void onError(String reason) { listener.onError(reason); }
                    });
            if (!ok || !file.isFile() || file.length() != sizes.get(i)) { listener.onError("文件传输不完整"); return false; }
            completed += file.length();
        }
        LiveTask.gate();
        for (int i : selected) com.coretools.magnet.TaskStore.addFile(LiveTask.appCtx, "terabox", new File(dir, names.get(i)));
        listener.onDone(dir, completed);
        return true;
    }

    private List<TbFile> resolve(String magnet) {
        List<TbFile> out = new ArrayList<TbFile>();

        // ---- 1) query_magnetinfo ----
        Map<String, String> miForm = new LinkedHashMap<String, String>();
        miForm.put("method", "query_magnetinfo");
        miForm.put("source_url", magnet);
        miForm.put("type", "4");
        Resp mi = postForm("/rest/2.0/services/cloud_dl", common(), miForm);
        android.util.Log.i("CoreTools", "[terabox] query_magnetinfo " + (mi == null ? "网络失败"
                : ("HTTP=" + mi.code + " body=" + (mi.body == null ? "" : mi.body.substring(0, Math.min(300, mi.body.length()))))));

        List<String> wanted = new ArrayList<String>();
        List<Long> sizes = new ArrayList<>();
        List<Integer> originalIndices = new ArrayList<>();
        if (mi != null && mi.code == 200) {
            try {
                JSONArray arr = new JSONObject(mi.body).optJSONArray("magnet_info");
                if (arr != null) {
                    for (int i = 0; i < arr.length(); i++) {
                        JSONObject f = arr.optJSONObject(i);
                        if (f == null) {
                            continue;
                        }
                        String fn = f.optString("file_name", "");
                        String base = basename(fn);
                        if (base.length() > 0) {
                            wanted.add(base);
                            sizes.add(f.optLong("file_size", f.optLong("size", 0)));
                            originalIndices.add(i + 1);
                        }
                    }
                }
            } catch (Throwable ignored) {
            }
        }
        if (wanted.isEmpty()) {
            return out;
        }

        TaskSelection selection = LiveTask.cur() == null ? null : LiveTask.cur().selection;
        StringBuilder mapped = new StringBuilder();
        if (selection != null) {
            List<String> chosen = new ArrayList<>();
            for (int i : SelectedOutputs.indices(selection, wanted, sizes)) {
                if (mapped.length() > 0) mapped.append(',');
                mapped.append(originalIndices.get(i));
                chosen.add(wanted.get(i));
            }
            wanted = chosen;
        }
        // ---- 2) 先看网盘是否已落盘（find_matches 预检查，权威判据=文件真实存在）----
        List<TbFile> matches = findMatches(wanted);

        if (matches.size() < wanted.size()) {
            // ---- 3) selected_idx（用户在「预览文件」里勾选的优先，空=全选）----
            String userPick = selection == null ? com.coretools.magnet.Settings.selectedIdx(LiveTask.appCtx) : mapped.toString();
            String selectedIdx;
            if (!isEmpty(userPick)) {
                selectedIdx = userPick;
            } else {
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < wanted.size(); i++) {
                    if (sb.length() > 0) {
                        sb.append(',');
                    }
                    sb.append(i + 1);
                }
                selectedIdx = sb.toString();
            }
            android.util.Log.i("CoreTools", "[terabox] selected_idx=" + selectedIdx + " wanted=" + wanted.size());

            // ---- 4) add_task（★必须带 selected_idx + jsToken）----
            Map<String, String> atForm = new LinkedHashMap<String, String>();
            atForm.put("method", "add_task");
            atForm.put("type", "4");
            atForm.put("task_from", "1");
            atForm.put("source_url", magnet);
            atForm.put("selected_idx", selectedIdx);
            atForm.put("save_path", "/Remote Upload");
            atForm.put("timeout", "86400000");
            Resp at = postForm("/rest/2.0/services/cloud_dl", common(), atForm);
            android.util.Log.i("CoreTools", "[terabox] add_task " + (at == null ? "网络失败"
                    : ("HTTP=" + at.code + " body=" + (at.body == null ? "" : at.body.substring(0, Math.min(200, at.body.length()))))));

            // ---- 5) 轮询：以「文件真实出现在网盘」为判据，status 只作诊断不作放弃依据 ----
            long tStart = System.currentTimeMillis();
            long deadline = tStart
                    + (SHORT_TIMEOUT_MS > 0 ? SHORT_TIMEOUT_MS : POLL_TIMEOUT_MS);
            String lastStatus = "";
            while (System.currentTimeMillis() < deadline && matches.size() < wanted.size()) {
                // 取消后必须立刻跳出：原先这里完全不看取消标志，
                // 用户点取消要一直转到 POLL_TIMEOUT_MS 才停，
                // 表现就是卡片卡在「准备中 · terabox」取消不掉。
                if (com.coretools.magnet.LiveTask.cancelled()) {
                    android.util.Log.i("CoreTools", "[terabox] 用户取消，停止轮询");
                    return matches;
                }
                sleepQuiet(POLL_INTERVAL_MS);
                if (com.coretools.magnet.LiveTask.cancelled()) {
                    android.util.Log.i("CoreTools", "[terabox] 用户取消，停止轮询");
                    return matches;
                }
                matches = findMatches(wanted);
                String status = queryTaskStatus(at, taskIdOrNull(at));
                if (status != null && !status.equals(lastStatus)) {
                    lastStatus = status;
                    android.util.Log.i("CoreTools", "[terabox] 落盘轮询 status=" + status
                            + " 匹配文件=" + matches.size());
                }
                // C324 权威：带 jsToken 时 status=5 是“异步中正常态”，300s 未落盘要如实记录、不妄断。
                // （之前的 instant/90s 假完成判定已被 C324 删除，这里只记一次观察日志。）
                if (matches.isEmpty() && System.currentTimeMillis() - tStart > 300000L
                        && tStart > 0) {
                    try {
                        org.json.JSONObject ti = queryTaskInfo(at, taskIdOrNull(at));
                        if (ti != null) {
                            android.util.Log.i("CoreTools", "[terabox] 已等300s未落盘：status="
                                    + ti.optString("status") + " result=" + ti.optString("result")
                                    + " fin=" + ti.optString("finished_size") + "/" + ti.optString("file_size")
                                    + "（如实记录，不妄断）");
                        }
                    } catch (Throwable ignore) { }
                    tStart = System.currentTimeMillis();   // 每 300s 记一次，不 break
                }
            }
        }

        if (selection != null && matches.size() < wanted.size()) return out;
        // ---- 5.5) 一拿到匹配文件就把真名推给界面，别等下载开始 ----
        if (!matches.isEmpty()) {
            TbFile best = matches.get(0);
            for (TbFile m : matches) {
                if (m.size > best.size) best = m;
            }
            String realBase = basename(best.path);
            if (!isEmpty(realBase)) {
                com.coretools.magnet.LiveTask.setName(realBase);
                android.util.Log.i("CoreTools", "[terabox] 真名发布 " + realBase);
            }
        }

        // ---- 6) 对匹配文件取直链 ----
        for (TbFile f : matches) {
            String dlink = getDlink(f.path);
            if (!isEmpty(dlink)) {
                f.dlink = dlink;
                out.add(f);
            }
        }
        if (out.isEmpty()) {
            android.util.Log.i("CoreTools", "[terabox] 落盘未产出可下载文件，wanted=" + wanted);
        }
        return out;
    }

    /** 按 basename 匹配网盘里已存在的目标文件（最可靠判据，与 status 无关）。 */
    private List<TbFile> findMatches(List<String> wanted) {
        List<TbFile> matches = new ArrayList<TbFile>();
        for (TbFile f : walk("/", 0)) {
            if (wanted.contains(basename(f.path))) {
                matches.add(f);
            }
        }
        return matches;
    }

    private String taskIdOrNull(Resp at) {
        if (at == null || at.code != 200) return null;
        try {
            return new JSONObject(at.body).optString("task_id", null);
        } catch (Throwable ignored) {
            return null;
        }
    }

    private String queryTaskStatus(Resp at, String taskId) {
        if (taskId == null || taskId.isEmpty()) return null;
        Map<String, String> qtForm = new LinkedHashMap<String, String>();
        qtForm.put("method", "query_task");
        qtForm.put("task_ids", taskId);
        qtForm.put("op_type", "0");
        Resp qt = postForm("/rest/2.0/services/cloud_dl", common(), qtForm);
        if (qt != null) {
            String bb = qt.body == null ? "" : qt.body;
            android.util.Log.i("CoreTools", "[terabox] query_task body="
                    + bb.substring(0, Math.min(600, bb.length())));
        }
        if (qt == null || qt.code != 200) return null;
        try {
            JSONObject ti = new JSONObject(qt.body).optJSONObject("task_info");
            if (ti == null) return null;
            JSONObject t = ti.optJSONObject(taskId);
            return t == null ? null : String.valueOf(t.opt("status"));
        } catch (Throwable ignored) {
            return null;
        }
    }

    private org.json.JSONObject queryTaskInfo(Resp at, String taskId) {
        if (taskId == null || taskId.isEmpty()) return null;
        Map<String, String> qtForm = new LinkedHashMap<String, String>();
        qtForm.put("method", "query_task");
        qtForm.put("task_ids", taskId);
        qtForm.put("op_type", "0");
        Resp qt = postForm("/rest/2.0/services/cloud_dl", common(), qtForm);
        if (qt == null || qt.code != 200) return null;
        try {
            org.json.JSONObject ti = new org.json.JSONObject(qt.body).optJSONObject("task_info");
            return ti == null ? null : ti.optJSONObject(taskId);
        } catch (Throwable ignored) { return null; }
    }

    private List<TbFile> walk(String path, int depth) {
        List<TbFile> out = new ArrayList<TbFile>();
        if (depth > MAX_DEPTH) {
            return out;
        }
        for (Entry e : listDir(path)) {
            String full = "/".equals(path) ? ("/" + e.name) : (path + "/" + e.name);
            if (e.isDir) {
                out.addAll(walk(full, depth + 1));
            } else {
                out.add(new TbFile(full, e.fsid, e.size));
            }
        }
        return out;
    }

    private List<Entry> listDir(String path) {
        List<Entry> out = new ArrayList<Entry>();
        Map<String, String> q = common();
        q.put("dir", path);
        q.put("num", "1000");
        q.put("order", "time");
        q.put("desc", "1");
        Resp r = get("/api/list", q);
        if (r == null || r.code != 200) {
            return out;
        }
        try {
            JSONArray arr = new JSONObject(r.body).optJSONArray("list");
            if (arr != null) {
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject e = arr.optJSONObject(i);
                    if (e == null) {
                        continue;
                    }
                    String name = e.optString("server_filename", "");
                    if (name.length() == 0) {
                        continue;
                    }
                    String fsid = e.optString("fs_id", "");
                    long size = asLong(e.opt("size"));
                    Object isd = e.opt("isdir");
                    String isdStr = isd == null ? "" : String.valueOf(isd);
                    boolean isDir = "1".equals(isdStr) || "true".equalsIgnoreCase(isdStr);
                    out.add(new Entry(name, fsid, size, isDir));
                }
            }
        } catch (Throwable ignored) {
        }
        return out;
    }

    private String getDlink(String path) {
        Map<String, String> q = common();
        JSONArray targetArr = new JSONArray();
        targetArr.put(path);
        q.put("target", targetArr.toString());
        q.put("dlink", "1");
        q.put("origin", "dlna");
        Resp r = get("/api/filemetas", q);
        if (r == null || r.code != 200) {
            return null;
        }
        try {
            JSONArray info = new JSONObject(r.body).optJSONArray("info");
            if (info != null && info.length() > 0) {
                JSONObject i0 = info.optJSONObject(0);
                if (i0 != null) {
                    String d = i0.optString("dlink", "");
                    if (d.length() > 0) {
                        return d;
                    }
                }
            }
        } catch (Throwable ignored) {
        }
        return null;
    }

    // ======================================================================
    // HTTP 基建
    // ======================================================================

    /** 与 .py common() 对齐的公共参数。 */
    private Map<String, String> common() {
        Map<String, String> m = new LinkedHashMap<String, String>();
        m.put("app_id", "250528");
        m.put("web", "1");
        m.put("channel", "dubox");
        m.put("clienttype", "0");
        m.put("jsToken", jsToken == null ? "" : jsToken);
        m.put("bdstoken", bdstoken == null ? "" : bdstoken);
        return m;
    }

    private Map<String, String> sessionHeaders() {
        Map<String, String> h = new LinkedHashMap<String, String>();
        h.put("User-Agent", UA);
        h.put("Referer", BASE + "/main");
        h.put("Accept", "application/json, text/plain, */*");
        h.put("X-Requested-With", "XMLHttpRequest");
        return h;
    }

    private Resp get(String path, Map<String, String> query) {
        // GET 在部分 Android/代理组合下会在 HttpURLConnection 直接抛异常，统一走 POST
        return request("POST", BASE + path + qs(query), "a=1", "application/x-www-form-urlencoded");
    }

    private Resp postForm(String path, Map<String, String> query, Map<String, String> form) {
        String bodyStr = encodeForm(form);
        if (path != null && path.contains("cloud_dl")) {
            android.util.Log.i("CoreTools", "[terabox] form " + bodyStr.substring(0, Math.min(400, bodyStr.length())));
        }
        return request("POST", BASE + path + qs(query), bodyStr,
                "application/x-www-form-urlencoded; charset=UTF-8");
    }

    private Resp request(String method, String url, String body, String contentType) {
        HttpURLConnection c = null;
        OutputStream os = null;
        InputStream in = null;
        try {
            URL u = new URL(url);
            c = (HttpURLConnection) (proxy != null ? u.openConnection(proxy) : u.openConnection());
            c.setRequestMethod(method);
            c.setConnectTimeout(CONNECT_TIMEOUT_MS);
            c.setReadTimeout(READ_TIMEOUT_MS);
            c.setInstanceFollowRedirects(true);
            c.setUseCaches(false);
            for (Map.Entry<String, String> e : sessionHeaders().entrySet()) {
                c.setRequestProperty(e.getKey(), e.getValue());
            }
            if (!isEmpty(ndus)) {
                c.setRequestProperty("Cookie", "ndus=" + ndus);
            }
            if (body != null) {
                c.setDoOutput(true);
                if (contentType != null) {
                    c.setRequestProperty("Content-Type", contentType);
                }
                os = c.getOutputStream();
                os.write(body.getBytes(UTF8));
                os.flush();
            }
            int code = c.getResponseCode();
            String ce = c.getHeaderField("Content-Encoding");
            in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            // 实测 add_task HTTP=200 但 body 读出来是空 → 服务器回了 gzip（HttpURLConnection 不会自动解）
            if (in != null && ce != null && ce.toLowerCase().contains("gzip")) {
                in = new java.util.zip.GZIPInputStream(in);
            }
            String body0 = readAll(in);
            android.util.Log.i("CoreTools", "[terabox] " + method + " " + (url.contains("?") ? url.substring(0, Math.min(url.length(), 120)) : url) + " code=" + code + " ce=" + ce + " len=" + (body0 == null ? -1 : body0.length()));
            return new Resp(code, body0);
        } catch (Throwable t) {
            android.util.Log.i("CoreTools", "[terabox] request FAIL " + method + " " + url
                    + " -> " + t.getClass().getSimpleName() + ": " + t.getMessage());
            return null;
        } finally {
            closeQuietly(in);
            closeQuietly(os);
            disconnect(c);
        }
    }

    // ======================================================================
    // 模型 / 小工具
    // ======================================================================

    private static final class Resp {
        final int code;
        final String body;

        Resp(int code, String body) {
            this.code = code;
            this.body = body;
        }
    }

    private static final class Entry {
        final String name;
        final String fsid;
        final long size;
        final boolean isDir;

        Entry(String name, String fsid, long size, boolean isDir) {
            this.name = name;
            this.fsid = fsid;
            this.size = size;
            this.isDir = isDir;
        }
    }

    private static final class TbFile {
        final String path;
        final String fsid;
        final long size;
        String dlink;

        TbFile(String path, String fsid, long size) {
            this.path = path;
            this.fsid = fsid;
            this.size = size;
        }
    }

    private static String readAll(InputStream in) {
        if (in == null) {
            return "";
        }
        try {
            ByteArrayOutputStream bos = new ByteArrayOutputStream(8192);
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) {
                bos.write(buf, 0, n);
                if (bos.size() > 4 * 1024 * 1024) {
                    break;
                }
            }
            return new String(bos.toByteArray(), UTF8);
        } catch (Throwable t) {
            return "";
        }
    }

    private static String qs(Map<String, String> q) {
        if (q == null || q.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : q.entrySet()) {
            if (sb.length() > 0) {
                sb.append('&');
            }
            sb.append(encQuery(e.getKey())).append('=')
                    .append(encQuery(e.getValue() == null ? "" : e.getValue()));
        }
        return "?" + sb.toString();
    }

    private static String encodeForm(Map<String, String> form) {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : form.entrySet()) {
            if (sb.length() > 0) {
                sb.append('&');
            }
            sb.append(encForm(e.getKey())).append('=')
                    .append(encForm(e.getValue() == null ? "" : e.getValue()));
        }
        return sb.toString();
    }

    private static String encQuery(String s) {
        try {
            return URLEncoder.encode(s == null ? "" : s, "UTF-8").replace("+", "%20");
        } catch (Throwable t) {
            return s == null ? "" : s;
        }
    }

    private static String encForm(String s) {
        try {
            // 表单里空格也按 %20（URLEncoder 默认给 '+'，和 curl 的 --data 不一致；
            // save_path=/Remote Upload 会变 %2FRemote+Upload → add_task 200 但 body 空）
            return URLEncoder.encode(s == null ? "" : s, "UTF-8").replace("+", "%20");
        } catch (Throwable t) {
            return s == null ? "" : s;
        }
    }

    /** 取 basename（file_name 可能带目录前缀）。 */
    private static String basename(String p) {
        if (p == null) {
            return "";
        }
        int slash = p.lastIndexOf('/');
        return slash >= 0 ? p.substring(slash + 1) : p;
    }

    /** 裸 infohash 包成 magnet，magnet/URL 原样透传。 */
    private static String toMagnet(String s) {
        String t = s == null ? "" : s.trim();
        String lower = t.toLowerCase(Locale.US);
        if (lower.startsWith("magnet:") || lower.startsWith("http://") || lower.startsWith("https://")) {
            return t;
        }
        String ih = RouteEngine.parseInfoHash(t);
        if (ih != null) {
            return "magnet:?xt=urn:btih:" + ih;
        }
        return t;
    }

    private static long asLong(Object o) {
        if (o instanceof Number) {
            return ((Number) o).longValue();
        }
        if (o instanceof String) {
            try {
                return Long.parseLong(((String) o).trim());
            } catch (Throwable ignored) {
            }
        }
        return 0L;
    }

    private static boolean isEmpty(String s) {
        return s == null || s.trim().length() == 0;
    }

    private static String firstNonEmpty(String a, String fallback) {
        return isEmpty(a) ? fallback : a;
    }

    private static void sleepQuiet(long ms) {
        if (ms <= 0) {
            return;
        }
        try {
            Thread.sleep(ms);
        } catch (InterruptedException ie) {
            // 不重新置位：置位会让后续每次 sleep 都立刻抛，
            // 变成忙转把 CPU 跑满、并且拖到超时才退出。
            android.util.Log.i("CoreTools", "[terabox] sleep 被中断，继续走取消检查");
        }
    }

    private static void closeQuietly(InputStream in) {
        if (in != null) {
            try {
                in.close();
            } catch (Throwable ignored) {
            }
        }
    }

    private static void closeQuietly(OutputStream os) {
        if (os != null) {
            try {
                os.close();
            } catch (Throwable ignored) {
            }
        }
    }

    private static void disconnect(HttpURLConnection c) {
        if (c != null) {
            try {
                c.disconnect();
            } catch (Throwable ignored) {
            }
        }
    }

    private static final DownloadListener NONE = new DownloadListener() {
        @Override
        public void onStart(String url, File target, long totalBytes) {
        }

        @Override
        public void onProgress(long doneBytes, long totalBytes, double bytesPerSec) {
        }

        @Override
        public void onDone(File target, long bytes) {
        }

        @Override
        public void onError(String message) {
        }
    };
}
