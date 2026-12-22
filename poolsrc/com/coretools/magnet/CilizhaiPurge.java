package com.coretools.magnet;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * cilizhai 单任务清理：按文件名在云盘根目录找到 fid → cloud/delete_file 硬删除。
 *
 * <p>为什么单独写：cilizhai 的清理以前只挂在 CloudCleanup 上，
 * 而 CloudCleanup 只在 PoolMaint/PoolAlarm 里跑（每天一次），
 * 于是「下载完就删云端」这件事在 cilizhai 这条线上等于没做。
 *
 * <p>delete_file 是硬删除（CilizhaiV1 注释：实测删完 get_files_h5 里立刻消失，不进回收站）。
 */
public final class CilizhaiPurge {

    private static final String TAG = "CloudPurge";

    private CilizhaiPurge() {
    }

    public static int purgeByName(Context ctx, String name) {
        if (ctx == null) return 0;
        // 29.27：和 SeedrPurge 同样的问题——LiveTask.name 可能是 URL 编码（%20 等）或含扩展名，
        // 云端文件名可能被截断/空格不同 → 解码后小写双向匹配。
        name = dec(name);
        List<String> toks = tokens(ctx);
        if (toks.isEmpty()) {
            Log.w(TAG, "cilizhai 号池为空");
            return 0;
        }
        int total = 0;
        String wantH = "";
        try { wantH = com.coretools.magnet.PikpakPick.hexOf(com.coretools.magnet.LiveTask.sMagnet); } catch (Throwable ignore) { }
        for (String tok : toks) {
            Log.i(TAG, "cilizhai 用 token=" + (tok.length() > 10 ? tok.substring(0, 10) + "…" : tok));
            try {
                JSONObject r = CilizhaiV1.callPublic(tok, "cloud/get_files_h5",
                        new String[]{"offset", "0", "limit", "200", "path", "/"});
                if (r == null) { Log.w(TAG, "cilizhai get_files_h5 无响应"); continue; }
                String code = r.optString("code", "");
                if (!"SUCCESS".equals(code)) {
                    Log.w(TAG, "cilizhai get_files_h5 code=" + code + " msg=" + r.optString("msg", "-"));
                    continue;
                }
                JSONArray files = r.optJSONArray("files");
                if (files == null || files.length() == 0) continue;
                Log.i(TAG, "cilizhai 云端 " + files.length() + " 个文件");
                for (int i = 0; i < files.length(); i++) {
                    JSONObject f = files.optJSONObject(i);
                    if (f == null) continue;
                    String fn = f.optString("filename", f.optString("name", ""));
                    long fid = f.optLong("fid", 0);
                    if (fid <= 0) continue;
                    // 磁力宅云端目录名可能是种子里最大文件名（如“三人娘”），和种子 dn（援助交際白書）对不上；
                    // 云端条目带 btih，用 infohash 也能命中并清掉。
                    String fnd = dec(fn);
                    String a = fnd.toLowerCase(java.util.Locale.ROOT).trim();
                    String b = name == null ? "" : name.toLowerCase(java.util.Locale.ROOT).trim();
                    boolean hit = b.length() < 2
                            || (a.length() > 0 && (a.contains(b) || b.contains(a) || b.contains(stripExt(a))))
                            || (wantH != null && wantH.length() == 40
                                && wantH.equalsIgnoreCase(f.optString("btih", "")));
                    if (!hit) continue;
                    JSONObject d = CilizhaiV1.callPublic(tok, "cloud/delete_file",
                            new String[]{"fid", String.valueOf(fid), "isAnalyze", "false"});
                    boolean ok = d != null && "SUCCESS".equals(d.optString("code", ""));
                    Log.i(TAG, "cilizhai 删 fid=" + fid + " (" + fn + ") ok=" + ok);
                    if (ok) total++;
                }
            } catch (Throwable t) {
                Log.w(TAG, "cilizhai purge " + t);
            }
        }
        return total;
    }

    private static String dec(String s0) {
        if (s0 == null || s0.length() == 0) return s0 == null ? "" : s0;
        try { return java.net.URLDecoder.decode(s0.replace("+", "%2B"), "UTF-8"); }
        catch (Throwable ignore) { return s0; }
    }

    private static String stripExt(String n) {
        int i = n.lastIndexOf('.');
        return i > 0 ? n.substring(0, i) : n;
    }

    /** 号池：files 优先，再 assets。 */
    private static List<String> tokens(Context ctx) {
        List<String> out = new ArrayList<String>();
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), "cilizhai_accounts.jsonl");
            if (f.exists()) readJsonl(f, out);
            if (out.isEmpty()) {
                java.io.InputStream in = ctx.getAssets().open("accounts/cilizhai_token.txt");
                BufferedReader br = new BufferedReader(new InputStreamReader(in, "UTF-8"));
                String line;
                while ((line = br.readLine()) != null) {
                    line = line.trim();
                    if (line.length() >= 10) out.add(line);
                }
                br.close();
            }
        } catch (Throwable t) {
            Log.w(TAG, "cilizhai tokens " + t);
        }
        return out;
    }

    private static void readJsonl(File f, List<String> out) {
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(
                    new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) {
                s = s.trim();
                if (!s.startsWith("{")) continue;
                JSONObject o = new JSONObject(s);
                String t = o.optString("token", "");
                if (t.length() >= 10) out.add(t);
            }
            br.close();
        } catch (Throwable t) {
            Log.w(TAG, "cilizhai readJsonl " + t);
        }
    }
}
