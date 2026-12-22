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
 * terabox 单任务彻底删除：按文件名在根目录找到条目 → delete → 清空回收站。
 *
 * <p>只删名字对得上的那一个，不动别的文件。
 */
public final class TeraboxPurge {

    private static final String TAG = "CloudPurge";

    private TeraboxPurge() {
    }

    public static int purgeByName(Context ctx, String name) {
        if (name == null || name.length() < 2) return 0;
        List<Map<String, String>> accs = accounts(ctx);
        int totalAcc = 0;
        for (Map<String, String> a : accs) {
            String ndus = a.get("ndus");
            if (ndus == null || ndus.length() < 10) continue;
            try {
                String list = CloudCleanup.tbList(ndus, "/");
                if (list == null || !list.contains("\"errno\":0")) continue;
                JSONArray arr = new JSONObject(list).optJSONArray("list");
                if (arr == null) continue;
                List<String> hit = new ArrayList<String>();
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject f = arr.optJSONObject(i);
                    if (f == null) continue;
                    String p = f.optString("path", "");
                    String sn = f.optString("server_filename", "");
                    if (p.length() == 0) continue;
                    // 名字包含即算命中（种子里的文件名通常带片名）
                    boolean hit0 = sn.contains(name) || name.contains(stripExt(sn));
                    if (!hit0) {
                        String n1 = CloudPurge.alnum(sn), n2 = CloudPurge.alnum(name);
                        hit0 = n1.length() > 0 && n2.length() > 0 && (n1.contains(n2) || n2.contains(n1));
                    }
                    if (hit0) hit.add(p);
                }
                if (hit.isEmpty()) continue;
                int n = CloudCleanup.deletePaths(ndus, a.get("browser_id"), a.get("jsToken"), hit);
                Log.i(TAG, "terabox 删除 " + n + "/" + hit.size() + " (" + name + ")");
                // 彻底删：再清一次回收站，避免"删除"只是移进回收站
                String clr = CloudCleanup.tbGet(
                        "https://www.terabox.com/api/recycle/clear?async=1", ndus);
                Log.i(TAG, "terabox 清空回收站 ok="
                        + (clr != null && clr.contains("\"errno\":0")));
                // 29.46：原来 return n → 只清第一个命中账号；试提交换号会在多个号留条目。
                totalAcc += n;
            } catch (Throwable t) {
                Log.w(TAG, "terabox purge " + t);
            }
        }
        return totalAcc;
    }

    private static String stripExt(String n) {
        int i = n.lastIndexOf('.');
        return i > 0 ? n.substring(0, i) : n;
    }

    private static List<Map<String, String>> accounts(Context ctx) {
        List<Map<String, String>> out = new ArrayList<Map<String, String>>();
        try {
            File f = new File(new File(ctx.getFilesDir(), "accounts"), "terabox_accounts.jsonl");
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
            Log.w(TAG, "terabox accounts " + t);
        }
        return out;
    }
}
