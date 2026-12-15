package com.coretools.magnet;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.lang.reflect.Field;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * 注册成功后把账号吐出来：写 files/pikpak_new_accounts.jsonl、复制到剪贴板、打 log。
 * 由 PikpakRegActivity 的 SIGNUP_OK / SIGNIN_OK 分支静态调用（dex 里只有两行 invoke-static）。
 */
public final class PoolDump {

    private static final String TAG = "PikpakRegAct";

    private static String f(String name) {
        try {
            Field fd = Class.forName("com.coretools.magnet.PikpakRegActivity").getField(name);
            Object v = fd.get(null);
            return v == null ? "" : String.valueOf(v);
        } catch (Throwable t) {
            return "";
        }
    }

    public static void dump(Context ctx) {
        final Context c = ctx == null ? null : ctx.getApplicationContext() != null
                ? ctx.getApplicationContext() : ctx;
        try {
            final JSONObject o = new JSONObject();
            String now = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date());
            o.put("email", f("sEmail"));
            o.put("password", f("sPassword"));
            o.put("access_token", f("sAccessToken"));
            o.put("refresh_token", f("sRefreshToken"));
            o.put("user_id", f("sUserId"));
            o.put("state", "active");
            o.put("token_valid", "true");
            o.put("rt_status", "ok");
            o.put("verified", "true");
            o.put("quota_gb", "6.0");
            o.put("registered_at", now);
            o.put("refreshed_at", now);
            o.put("stage", f("sStage"));
            o.put("source", "PikpakRegActivity/PoolDump");
            final String line = o.toString();

            if (c != null) {
                try {
                    File out = new File(c.getFilesDir(), "pikpak_new_accounts.jsonl");
                    FileOutputStream fo = new FileOutputStream(out, true);
                    fo.write((line + "\n").getBytes("UTF-8"));
                    fo.flush();
                    fo.close();
                } catch (Throwable t) {
                    Log.w(TAG, "PoolDump file " + t);
                }
            }
            Log.i(TAG, "POOL_APPEND " + line);

            new Handler(Looper.getMainLooper()).post(new Runnable() {
                @Override
                public void run() {
                    if (c != null) {
                        try {
                            ClipboardManager cm =
                                    (ClipboardManager) c.getSystemService(Context.CLIPBOARD_SERVICE);
                            cm.setPrimaryClip(ClipData.newPlainText("pikpak_account", line));
                        } catch (Throwable t) {
                            Log.w(TAG, "PoolDump clip " + t);
                        }
                        try {
                            Toast.makeText(c, "POOL " + line.length() + " chars copied",
                                    Toast.LENGTH_LONG).show();
                        } catch (Throwable ignored) { }
                        // 双保险：把整行 JSON 直接显示在对话框里，屏幕读屏也能取
                        try {
                            if (ctx instanceof Activity && !((Activity) ctx).isFinishing()) {
                                new AlertDialog.Builder((Activity) ctx)
                                        .setTitle("Pikpak 账号（已复制到剪贴板）")
                                        .setMessage(line)
                                        .setPositiveButton("OK", null)
                                        .show();
                            }
                        } catch (Throwable t) {
                            Log.w(TAG, "PoolDump dialog " + t);
                        }
                    }
                }
            });
        } catch (Throwable t) {
            Log.w(TAG, "PoolDump err " + t);
        }
    }
}
