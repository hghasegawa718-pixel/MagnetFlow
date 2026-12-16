package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * seedr 彻底删除：登录拿 RSESS_session cookie → 列 tasks → 按名字匹配 → DELETE /tasks/{id}。
 *
 * <p>实测（2026-12-13）：
 * <pre>
 * DELETE /tasks/202709447 -> 200 {"success":true}
 * DELETE /fs/folder/{id}  -> 405 Method Not Allowed（文件夹接口不提供删除）
 * POST   /fs/folder/{id}/delete -> 404
 * </pre>
 * 也就是说 seedr 只开放「删任务」这一个入口；文件是否随之释放由它自己决定。
 */
public final class SeedrPurge {

    private static final String TAG = "CloudPurge";
    private static final String HOST = "www.seedr.cc";
    private static final String BASE = "https://" + HOST + "/api/v0.1";
    /**
     * 实测：本地 DNS 把 seedr.cc 解析成 0.0.0.0（一云梯的屏蔽规则），
     * 但真实 IP 直连是通的（95.211.204.172 + SNI -> 302）。
     * 所以这里绕开 DNS，直接连 IP 再做带 SNI 的 TLS 握手。
     */
    private static final String IP = "95.211.204.172";
    /** OAuth token 端点（实测：password + client_id=seedr_chrome -> 29 天 token）。 */
    private static final String TOKEN_URL = "/oauth_test/token.php";
    /** V1 资源端点：func=list_contents / func=delete，必须 multipart。 */
    private static final String RES = "/oauth_test/resource.php";
    private static final String CLIENT_ID = "seedr_chrome";

    private SeedrPurge() {
    }

    public static int purgeByName(Context ctx, String name) {
        if (name == null || name.length() < 2) return 0;
        List<Map<String, String>> accs = accounts(ctx);
        for (Map<String, String> a : accs) {
            String tok = token(a.get("email"), a.get("password"));
            if (tok == null) {
                Log.w(TAG, "seedr token 失败 " + a.get("email"));
                continue;
            }
            try {
                String list = mp(new String[][]{
                        {"func", "list_contents"}, {"content", "0"}, {"access_token", tok}});
                if (list == null) {
                    Log.w(TAG, "seedr list_contents 无响应");
                    continue;
                }
                JSONObject root = jf(list);
                if (root == null) {
                    Log.w(TAG, "seedr list_contents 解析失败: "
                            + list.substring(0, Math.min(160, list.length())));
                    continue;
                }
                Log.i(TAG, "seedr 云端 folders=" + (root.optJSONArray("folders") == null ? 0
                        : root.optJSONArray("folders").length())
                        + " files=" + (root.optJSONArray("files") == null ? 0
                        : root.optJSONArray("files").length()));
                JSONArray folders = root.optJSONArray("folders");
                JSONArray files = root.optJSONArray("files");
                int n = 0;
                n += delEach(tok, folders, "folder", name);
                n += delEach(tok, files, "file", name);
                if (n > 0) {
                    Log.i(TAG, "seedr 删了 " + n + " 项（" + name + "）");
                    return n;
                }
            } catch (Throwable t) {
                Log.w(TAG, "seedr purge " + t);
            }
        }
        return 0;
    }

    /** 兜底：把一个账号云端的所有文件夹/文件全部删掉（下载遗留的清零）。 */
    public static int purgeAll(Context ctx) {
        int total = 0;
        List<Map<String, String>> accs = accounts(ctx);
        for (Map<String, String> a : accs) {
            String tok = token(a.get("email"), a.get("password"));
            if (tok == null) continue;
            try {
                String list = mp(new String[][]{
                        {"func", "list_contents"}, {"content", "0"}, {"access_token", tok}});
                JSONObject root = jf(list);
                if (root == null) continue;
                JSONArray folders = root.optJSONArray("folders");
                JSONArray files = root.optJSONArray("files");
                org.json.JSONArray arr = new org.json.JSONArray();
                for (int i = 0; folders != null && i < folders.length(); i++) {
                    JSONObject o = folders.optJSONObject(i);
                    if (o == null) continue;
                    org.json.JSONObject d = new org.json.JSONObject();
                    d.put("type", "folder"); d.put("id", o.optLong("id", 0));
                    arr.put(d);
                }
                for (int i = 0; files != null && i < files.length(); i++) {
                    JSONObject o = files.optJSONObject(i);
                    if (o == null) continue;
                    org.json.JSONObject d = new org.json.JSONObject();
                    d.put("type", "file"); d.put("id", o.optLong("id", 0));
                    arr.put(d);
                }
                if (arr.length() == 0) continue;
                String r = mp(new String[][]{
                        {"func", "delete"}, {"access_token", tok},
                        {"delete_arr", arr.toString()}});
                boolean ok = r != null && r.contains("\"result\":true");
                Log.i(TAG, "seedr purgeAll n=" + arr.length() + " ok=" + ok);
                if (ok) total += arr.length();
            } catch (Throwable t) {
                Log.w(TAG, "seedr purgeAll " + t);
            }
        }
        return total;
    }

    /** 从 folders/files 数组里按名字挑出来，逐个 delete。 */
    private static int delEach(String tok, JSONArray arr, String type, String name) {
        if (arr == null) return 0;
        int n = 0;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o == null) continue;
            String nm = o.optString("name", "");
            long id = o.optLong("id", 0);
            if (nm.length() == 0 || id <= 0) continue;
            if (!nm.contains(name) && !name.contains(stripExt(nm))) continue;
            String r = mp(new String[][]{
                    {"func", "delete"}, {"access_token", tok},
                    {"delete_arr", "[{\"type\":\"" + type + "\",\"id\":" + id + "}]"}});
            boolean ok = r != null && r.contains("\"result\":true");
            Log.i(TAG, "seedr 删 " + type + " " + id + " (" + nm + ") ok=" + ok + " resp=" + cut(r));
            if (ok) n++;
        }
        return n;
    }

    private static String cut(String s) {
        if (s == null) return "-";
        return s.length() > 90 ? s.substring(0, 90) : s;
    }

    /** password 换 OAuth token（29 天有效）。 */
    private static String token(String email, String pw) {
        if (email == null || pw == null) return null;
        try {
            String form = "grant_type=password&client_id=" + CLIENT_ID
                    + "&username=" + java.net.URLEncoder.encode(email, "UTF-8")
                    + "&password=" + java.net.URLEncoder.encode(pw, "UTF-8");
            String r = send(TOKEN_URL, "POST", form, null, "application/x-www-form-urlencoded");
            JSONObject o = jf(r);
            String t = o == null ? "" : o.optString("access_token", "");
            return t.length() > 20 ? t : null;
        } catch (Throwable t) {
            Log.w(TAG, "seedr token " + t);
            return null;
        }
    }

    /** resource.php 走 multipart。 */
    private static String mp(String[][] kv) {
        String b = "----dsh" + Long.toHexString(System.currentTimeMillis());
        StringBuilder sb = new StringBuilder();
        for (String[] one : kv) {
            sb.append("--").append(b).append("\r\n")
              .append("Content-Disposition: form-data; name=\"").append(one[0]).append("\"\r\n\r\n")
              .append(one[1]).append("\r\n");
        }
        sb.append("--").append(b).append("--\r\n");
        return send(RES, "POST", sb.toString(), null, "multipart/form-data; boundary=" + b);
    }

    private static JSONObject jf(String t) {
        if (t == null) return null;
        int i = t.indexOf('{');
        if (i < 0) return null;
        try {
            return new JSONObject(t.substring(i));
        } catch (Throwable e) {
            return null;
        }
    }

    private static String login(String email, String pw) {
        if (email == null || pw == null) return null;
        try {
            String body = "username=" + URLEncoder.encode(email, "UTF-8")
                    + "&password=" + URLEncoder.encode(pw, "UTF-8");
            String r = send(BASE + "/auth/login", "POST", body, null, "application/x-www-form-urlencoded");
            if (r == null) return null;
            JSONArray cks = new JSONObject(r).optJSONArray("cookies");
            if (cks == null || cks.length() == 0) return null;
            String c = cks.optString(0, "");
            int i = c.indexOf(';');
            return i > 0 ? c.substring(0, i) : c;
        } catch (Throwable t) {
            return null;
        }
    }

    /** 直连 IP + SNI 手工发 HTTP/1.1，绕开被劫持的 DNS。 */
    /** 先走系统 DNS/代理（尊重 VPN 规则），失败再退回写死 IP 的直连。 */
    private static String send(String url, String method, String form, String cookie, String ctype) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(url).openConnection();
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestMethod(method);
            c.setRequestProperty("User-Agent", "Mozilla/5.0");
            c.setRequestProperty("Accept", "application/json");
            if (cookie != null) c.setRequestProperty("Cookie", cookie);
            if (form != null && !"GET".equals(method)) {
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", ctype == null ? "application/x-www-form-urlencoded" : ctype);
                byte[] body = form.getBytes("UTF-8");
                c.setFixedLengthStreamingMode(body.length);
                OutputStream os = c.getOutputStream();
                os.write(body);
                os.flush();
                os.close();
            }
            int code = c.getResponseCode();
            InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            if (in == null) return null;
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = in.read(b)) > 0) bo.write(b, 0, n);
            in.close();
            return new String(bo.toByteArray(), "UTF-8");
        } catch (Throwable t) {
            Log.w(TAG, "seedr host " + method + " 失败，回退 IP 直连: " + t);
        } finally {
            if (c != null) c.disconnect();
        }
        return sendViaIp(url, method, form, cookie, ctype);
    }

    private static String sendViaIp(String url, String method, String form, String cookie, String ctype) {
        String path = url.startsWith("https://" + HOST) ? url.substring(("https://" + HOST).length()) : url;
        javax.net.ssl.SSLSocket s = null;
        try {
            javax.net.ssl.SSLSocketFactory f =
                    (javax.net.ssl.SSLSocketFactory) javax.net.ssl.SSLSocketFactory.getDefault();
            java.net.Socket raw = new java.net.Socket();
            raw.connect(new java.net.InetSocketAddress(IP, 443), 15000);
            s = (javax.net.ssl.SSLSocket) f.createSocket(raw, HOST, 443, true);
            s.setSoTimeout(20000);
            s.startHandshake();
            StringBuilder h = new StringBuilder();
            h.append(method).append(' ').append(path).append(" HTTP/1.1\r\n");
            h.append("Host: ").append(HOST).append("\r\n");
            h.append("User-Agent: Mozilla/5.0\r\n");
            h.append("Accept: application/json\r\n");
            if (cookie != null) h.append("Cookie: ").append(cookie).append("\r\n");
            byte[] body = (form == null) ? null : form.getBytes("UTF-8");
            if (body != null) {
                // ★ 原来这里把 Content-Type 写死成 form-urlencoded，
                //   mp() 传进来的 multipart boundary 被当成 Cookie 发出去了，
                //   于是 resource.php 收到的不是 multipart，list_contents 恒返回 0。
                h.append("Content-Type: ").append(ctype == null
                        ? "application/x-www-form-urlencoded" : ctype).append("\r\n");
                h.append("Content-Length: ").append(body.length).append("\r\n");
            }
            h.append("Connection: close\r\n\r\n");
            OutputStream os = s.getOutputStream();
            os.write(h.toString().getBytes("UTF-8"));
            if (body != null) os.write(body);
            os.flush();
            InputStream in = s.getInputStream();
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = in.read(b)) > 0) bo.write(b, 0, n);
            String resp = new String(bo.toByteArray(), "UTF-8");
            int i = resp.indexOf("\r\n\r\n");
            if (i < 0) return resp;
            String head = resp.substring(0, i).toLowerCase();
            String body2 = resp.substring(i + 4);
            // seedr 返回 Transfer-Encoding: chunked，不拆开会拿到 "195\r\n{...}"
            if (head.contains("transfer-encoding: chunked")) {
                StringBuilder out = new StringBuilder();
                while (body2.length() > 0) {
                    int j = body2.indexOf("\r\n");
                    if (j < 0) break;
                    int n2;
                    try {
                        n2 = Integer.parseInt(body2.substring(0, j).trim(), 16);
                    } catch (Throwable t) {
                        break;
                    }
                    if (n2 <= 0) break;
                    int from = j + 2;
                    int to = Math.min(from + n2, body2.length());
                    out.append(body2, from, to);
                    body2 = body2.substring(Math.min(to + 2, body2.length()));
                }
                body2 = out.toString();
            }
            return body2;
        } catch (Throwable t) {
            Log.w(TAG, "seedr http " + method + " " + path + " 失败 " + t);
            return null;
        } finally {
            try { if (s != null) s.close(); } catch (Throwable ignore) { }
        }
    }

    private static String stripExt(String n) {
        int i = n.lastIndexOf('.');
        return i > 0 ? n.substring(0, i) : n;
    }

    private static List<Map<String, String>> accounts(Context ctx) {
        List<Map<String, String>> out = new ArrayList<Map<String, String>>();
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), "seedr_accounts.jsonl");
            if (!f.exists()) return out;
            BufferedReader br = new BufferedReader(new InputStreamReader(
                    new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (!s.startsWith("{")) continue;
                JSONObject o = new JSONObject(s);
                Map<String, String> m = new HashMap<String, String>();
                java.util.Iterator<String> it = o.keys();
                while (it.hasNext()) {
                    String k = it.next();
                    m.put(k, String.valueOf(o.opt(k)));
                }
                out.add(m);
            }
            br.close();
        } catch (Throwable t) {
            Log.w(TAG, "seedr accounts " + t);
        }
        return out;
    }
}
