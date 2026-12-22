package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.List;

/**
 * 令牌落盘：refresh_token 是一次性的，刷完必须立刻写回，
 * 否则下次刷新就是 4126 invalid_grant（账号等于废掉）。
 *
 * <p>老号来自 assets，files 里没有对应行，所以「命中就改、没命中就追加」。</p>
 */
public final class TokenStore {
    private static final String TAG = "TokenStore";

    private TokenStore() { }

    /** 读文件里最新的 refresh_token（可能比调用方手里的新）。 */
    public static synchronized String latestRefresh(Context ctx, String line, String email) {
        if (email == null || email.length() < 5) return null;
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), line + "_accounts.jsonl");
            if (!f.exists()) return null;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                if (!s.contains("\"" + email + "\"")) continue;
                try {
                    JSONObject o = new JSONObject(s);
                    String rt = o.optString("refresh_token", "");
                    br.close();
                    return rt.length() > 0 ? rt : null;
                } catch (Throwable ignore) { }
            }
            br.close();
        } catch (Throwable t) {
            Log.w(TAG, "latestRefresh " + t);
        }
        return null;
    }

    /**
     * 把某个账号标成失效（token_valid=false）。
     *
     * <p>为什么需要：pikpakAlive() 是靠 token_valid 判断"还有几个活号"的。
     * refresh_token 实际已经返回 invalid_grant，但文件里仍写着 true，
     * 于是以为有 9 个活号 → 永远不触发补号。实测就是这样卡住的。
     */
    public static synchronized void markInvalid(Context ctx, String line, String email) {
        if (email == null || email.length() < 5) return;
        try {
            File dir = new File(ctx.getFilesDir(), "accounts");
            File f = new File(dir, line + "_accounts.jsonl");
            if (!f.exists()) return;
            List<String> rows = new ArrayList<String>();
            boolean hit = false;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                if (s.trim().length() == 0) continue;
                if (s.contains("\"" + email + "\"")) {
                    s = s.replace("\"token_valid\":\"true\"", "\"token_valid\":\"false\"");
                    s = s.replace("\"token_valid\": true", "\"token_valid\":\"false\"");
                    s = s.replace("\"rt_status\":\"ok\"", "\"rt_status\":\"dead\"");
                    hit = true;
                }
                rows.add(s);
            }
            br.close();
            if (!hit) return;
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.w(TAG, "markInvalid " + line + " " + email);
        } catch (Throwable t) {
            Log.w(TAG, "markInvalid " + t);
        }
    }

    public static synchronized void save(Context ctx, String line, String email,
                                         String accessToken, String refreshToken) {
        save(ctx, line, email, accessToken, refreshToken, null);
    }

    /** 带 password 的保存：新号追加时必须把密码一起落盘，否则池文件里的号无法重登（revive 依赖 password）。 */
    public static synchronized void save(Context ctx, String line, String email,
                                         String accessToken, String refreshToken, String pwd) {
        if (email == null || email.length() < 5) return;
        try {
            File dir = new File(ctx.getFilesDir(), "accounts");
            if (!dir.exists()) dir.mkdirs();
            File f = new File(dir, line + "_accounts.jsonl");
            List<String> rows = new ArrayList<String>();
            boolean hit = false;
            if (f.exists()) {
                BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
                String s;
                while ((s = br.readLine()) != null) {
                    if (s.trim().length() == 0) continue;
                    if (s.contains("\"" + email + "\"")) {
                        JSONObject o = new JSONObject(s);
                        if (accessToken != null && accessToken.length() > 20) o.put("access_token", accessToken);
                        if (refreshToken != null && refreshToken.length() > 20) o.put("refresh_token", refreshToken);
                        rows.add(o.toString());
                        hit = true;
                    } else {
                        rows.add(s);
                    }
                }
                br.close();
            }
            if (!hit) {
                JSONObject o = new JSONObject();
                o.put("email", email);
                if (accessToken != null) o.put("access_token", accessToken);
                if (refreshToken != null) o.put("refresh_token", refreshToken);
                if (pwd != null && pwd.length() >= 6) o.put("password", pwd);
                o.put("source", "TokenStore");
                rows.add(o.toString());
            }
            // 先写临时文件再原子改名：直接截断原文件，写到一半被杀就整池作废（refresh_token 一次性）
            File tmp = new File(f.getAbsolutePath() + ".tmp");
            FileOutputStream fo = new FileOutputStream(tmp, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            try { fo.getFD().sync(); } catch (Throwable ignore) { }
            fo.close();
            if (!tmp.renameTo(f)) {
                // rename 失败（跨挂载点等）退回复制再删
                java.io.FileInputStream in = new java.io.FileInputStream(tmp);
                FileOutputStream out2 = new FileOutputStream(f, false);
                byte[] b = new byte[8192];
                int n;
                while ((n = in.read(b)) > 0) out2.write(b, 0, n);
                out2.flush();
                out2.close();
                in.close();
                tmp.delete();
            }
            Log.i(TAG, line + " saved " + mask(email) + " hit=" + hit);
        } catch (Throwable t) {
            Log.w(TAG, "save " + t);
        }
    }

    /** 去掉完全重复的行（同一个号被反复追加时会长出多条）。 */
    public static synchronized int dedupe(Context ctx, String line, String keyField) {
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), line + "_accounts.jsonl");
            if (!f.exists()) return 0;
            List<String> rows = new ArrayList<String>();
            java.util.Set<String> seen = new java.util.HashSet<String>();
            int removed = 0;
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s2;
            while ((s2 = br.readLine()) != null) {
                if (s2.trim().length() == 0) continue;
                String key = s2;
                try { key = new JSONObject(s2).optString(keyField, s2); } catch (Throwable ignore) { }
                if (key.length() == 0) key = s2;
                if (!seen.add(key)) { removed++; continue; }
                rows.add(s2);
            }
            br.close();
            if (removed == 0) return 0;
            FileOutputStream fo = new FileOutputStream(f, false);
            for (String r : rows) fo.write((r + "\n").getBytes("UTF-8"));
            fo.flush();
            fo.close();
            Log.i(TAG, "dedupe " + line + " removed=" + removed);
            return removed;
        } catch (Throwable t) { Log.w(TAG, "dedupe " + t); return 0; }
    }

    private static String mask(String e) {
        int at = e.indexOf('@');
        return at > 3 ? e.substring(0, 3) + "…" + e.substring(at) : e;
    }
}
