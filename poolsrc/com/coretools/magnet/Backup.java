package com.coretools.magnet;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.MediaStore;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;

/**
 * 账号池备份/恢复：把 files/accounts/*.jsonl 打包成 Download/CoreTools/accounts-backup-*.json，
 * 恢复时读公共目录里最新的一份合并回来。
 *
 * <p>⚠ 备份里有 access_token / refresh_token，属于敏感文件，导出前会提示。</p>
 */
public final class Backup {
    private static final String TAG = "Backup";
    private static final String PREFIX = "accounts-backup-";

    private Backup() { }

    /** 导出到公共 Download/CoreTools，返回可读结果。 */
    public static String export(Context ctx) {
        try {
            JSONObject root = new JSONObject();
            root.put("ts", System.currentTimeMillis());
            File dir = new File(ctx.getFilesDir(), "accounts");
            JSONObject pools = new JSONObject();
            File[] fs = dir.listFiles();
            int total = 0;
            if (fs != null) {
                for (File f : fs) {
                    if (!f.getName().endsWith("_accounts.jsonl")) continue;
                    String line = f.getName().substring(0, f.getName().length() - "_accounts.jsonl".length());
                    JSONArray arr = new JSONArray();
                    for (String s : rows(f)) {
                        try { arr.put(new JSONObject(s)); total++; } catch (Throwable ignore) { }
                    }
                    pools.put(line, arr);
                }
            }
            root.put("pools", pools);

            // 黑名单（哪个号被判死的历史）
            JSONObject deny = new JSONObject();
            if (fs != null) for (File f : fs) {
                if (!f.getName().startsWith("denylist_") || !f.getName().endsWith(".jsonl")) continue;
                String line = f.getName().substring("denylist_".length(),
                        f.getName().length() - ".jsonl".length());
                JSONArray arr = new JSONArray();
                for (String s2 : rows(f)) {
                    try { arr.put(new JSONObject(s2)); } catch (Throwable ignore) { }
                }
                deny.put(line, arr);
            }
            root.put("denylists", deny);

            // 下载记录
            JSONArray tasks = new JSONArray();
            for (String s2 : rows(new File(ctx.getFilesDir(), "tasks.jsonl"))) {
                try { tasks.put(new JSONObject(s2)); } catch (Throwable ignore) { }
            }
            root.put("tasks", tasks);

            // 先删旧的备份，只留最新一份，避免 Download 目录堆积
            try {
                if (Build.VERSION.SDK_INT >= 29) {
                    ctx.getContentResolver().delete(MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                            MediaStore.Downloads.DISPLAY_NAME + " LIKE ?", new String[]{PREFIX + "%"});
                } else {
                    File pubDir = new File(Environment.getExternalStoragePublicDirectory(
                            Environment.DIRECTORY_DOWNLOADS), PubMove.SUB);
                    File[] old = pubDir.listFiles();
                    if (old != null) for (File f : old) {
                        if (f.getName().startsWith(PREFIX)) f.delete();
                    }
                }
            } catch (Throwable ignore) { }

            // 文件名直接把风险写出来：这个 json 里是明文 access/refresh token
            String name = PREFIX + System.currentTimeMillis() + "-TOKENS-DO-NOT-SHARE.json";
            try { root.put("_warning", "含明文 access_token / refresh_token，只用于本机恢复，别分享或上传"); }
            catch (Throwable ignore) { }
            byte[] data = root.toString().getBytes("UTF-8");
            if (Build.VERSION.SDK_INT >= 29) {
                ContentResolver r = ctx.getContentResolver();
                ContentValues v = new ContentValues();
                v.put(MediaStore.Downloads.DISPLAY_NAME, name);
                v.put(MediaStore.Downloads.MIME_TYPE, "application/json");
                v.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/" + PubMove.SUB);
                v.put(MediaStore.Downloads.IS_PENDING, 1);
                Uri uri = r.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
                if (uri == null) return "导出失败：无法创建文件";
                OutputStream out = r.openOutputStream(uri);
                out.write(data);
                out.flush();
                out.close();
                v.clear();
                v.put(MediaStore.Downloads.IS_PENDING, 0);
                r.update(uri, v, null, null);
            } else {
                File pub = new File(Environment.getExternalStoragePublicDirectory(
                        Environment.DIRECTORY_DOWNLOADS), PubMove.SUB);
                if (!pub.exists()) pub.mkdirs();
                java.io.FileOutputStream fo = new java.io.FileOutputStream(new File(pub, name));
                fo.write(data);
                fo.flush();
                fo.close();
            }
            return "已导出 " + total + " 个账号\nDownload/" + PubMove.SUB + "/" + name
                    + "\n注意：文件里含令牌，别乱传";
        } catch (Throwable t) {
            Log.w(TAG, "export " + t);
            return "导出失败：" + t;
        }
    }

    /** 从公共目录恢复最新一份备份。 */
    public static String restoreLatest(Context ctx) {
        InputStream in = null;
        String picked = "";
        try {
            if (Build.VERSION.SDK_INT >= 29) {
                ContentResolver r = ctx.getContentResolver();
                Cursor c = r.query(MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                        new String[]{MediaStore.Downloads._ID, MediaStore.Downloads.DISPLAY_NAME,
                                MediaStore.Downloads.DATE_ADDED},
                        MediaStore.Downloads.DISPLAY_NAME + " LIKE ?",
                        new String[]{PREFIX + "%"}, MediaStore.Downloads.DATE_ADDED + " DESC");
                if (c != null) {
                    if (c.moveToFirst()) {
                        long id = c.getLong(0);
                        picked = c.getString(1);
                        Uri uri = Uri.withAppendedPath(MediaStore.Downloads.EXTERNAL_CONTENT_URI, String.valueOf(id));
                        in = r.openInputStream(uri);
                    }
                    c.close();
                }
            } else {
                File pub = new File(Environment.getExternalStoragePublicDirectory(
                        Environment.DIRECTORY_DOWNLOADS), PubMove.SUB);
                File[] fs = pub.listFiles();
                long newest = 0;
                File pick = null;
                if (fs != null) for (File f : fs) {
                    if (f.getName().startsWith(PREFIX) && f.lastModified() > newest) {
                        newest = f.lastModified();
                        pick = f;
                    }
                }
                if (pick != null) { picked = pick.getName(); in = new FileInputStream(pick); }
            }
            if (in == null) return "没找到备份文件（Download/" + PubMove.SUB + "/" + PREFIX + "*.json）";

            StringBuilder sb = new StringBuilder();
            BufferedReader br = new BufferedReader(new InputStreamReader(in, "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) sb.append(s);
            br.close();

            JSONObject root = new JSONObject(sb.toString());
            JSONObject pools = root.optJSONObject("pools");
            if (pools == null) return "备份格式不对";
            File dir = new File(ctx.getFilesDir(), "accounts");
            if (!dir.exists()) dir.mkdirs();
            // 黑名单
            JSONObject deny = root.optJSONObject("denylists");
            if (deny != null) {
                java.util.Iterator<String> di = deny.keys();
                while (di.hasNext()) {
                    String line = di.next();
                    JSONArray arr = deny.optJSONArray(line);
                    if (arr == null) continue;
                    File df = new File(dir, "denylist_" + line + ".jsonl");
                    List<String> have2 = rows(df);
                    java.util.Set<String> keys = new java.util.HashSet<String>();
                    for (String row : have2) {
                        try { keys.add(new JSONObject(row).optString("email", row)); } catch (Throwable ignore) { keys.add(row); }
                    }
                    for (int i = 0; i < arr.length(); i++) {
                        JSONObject o = arr.optJSONObject(i);
                        if (o == null) continue;
                        String em = o.optString("email", "");
                        if (em.length() > 0 && keys.contains(em)) continue;
                        have2.add(o.toString());
                    }
                    java.io.FileOutputStream dfo = new java.io.FileOutputStream(df, false);
                    for (String row : have2) dfo.write((row + "\n").getBytes("UTF-8"));
                    dfo.flush();
                    dfo.close();
                }
            }

            int total = 0;
            java.util.Iterator<String> it = pools.keys();
            while (it.hasNext()) {
                String line = it.next();
                JSONArray arr = pools.optJSONArray(line);
                if (arr == null) continue;
                File f = new File(dir, line + "_accounts.jsonl");
                List<String> have = new ArrayList<String>();
                java.util.Set<String> emails = new java.util.HashSet<String>();
                for (String row : rows(f)) {
                    have.add(row);
                    try { emails.add(new JSONObject(row).optString("email", "")); } catch (Throwable ignore) { }
                }
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject o = arr.optJSONObject(i);
                    if (o == null) continue;
                    String em = o.optString("email", "");
                    if (em.length() > 0 && emails.contains(em)) continue;  // 已有就跳过
                    have.add(o.toString());
                    total++;
                }
                java.io.FileOutputStream fo = new java.io.FileOutputStream(f, false);
                for (String row : have) fo.write((row + "\n").getBytes("UTF-8"));
                fo.flush();
                fo.close();
            }
            return "已从 " + picked + " 恢复 " + total + " 个新账号";
        } catch (Throwable t) {
            Log.w(TAG, "restore " + t);
            return "恢复失败：" + t;
        } finally {
            try { if (in != null) in.close(); } catch (Throwable ignore) { }
        }
    }

    private static List<String> rows(File f) {
        List<String> out = new ArrayList<String>();
        if (f == null || !f.exists()) return out;
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"));
            String s;
            while ((s = br.readLine()) != null) if (s.trim().length() > 0) out.add(s);
            br.close();
        } catch (Throwable ignore) { }
        return out;
    }
}
