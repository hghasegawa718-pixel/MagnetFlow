package com.coretools.magnet;

import android.app.ActivityManager;
import android.content.Context;
import android.content.pm.PackageManager;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.Map;

/** 应用内自检：号池 / 维护新鲜度 / 前台服务 / 通知权限 / 存储。 */
public final class HealthCheck {
    private HealthCheck() { }

    public static String run(Context ctx) {
        StringBuilder sb = new StringBuilder();
        try {
            Map<String, String> st = PoolMaint.statusSnapshot(ctx);
            int ok = 0, total = 0;
            for (Map.Entry<String, String> e : st.entrySet()) {
                if (e.getKey().startsWith("_")) continue;
                String[] p = e.getValue().split("\\|");
                if (p.length >= 2) {
                    ok += parseInt(p[0]);
                    total += parseInt(p[1]);
                }
            }
            sb.append("号池：可用 ").append(ok).append(" / 目标 ").append(total)
                    .append(ok >= total ? "  ✓" : "  ⚠ 有缺口").append('\n');

            long last = ctx.getSharedPreferences("poolmaint", Context.MODE_PRIVATE)
                    .getLong("last_cycle_ms", 0);
            if (last == 0) sb.append("维护：还没有运行记录  ⚠\n");
            else {
                long min = (System.currentTimeMillis() - last) / 60000;
                sb.append("维护：").append(min).append(" 分钟前跑过")
                        .append(min <= 20 ? "  ✓" : "  ⚠ 偏久（检查闹钟是否被系统压制）").append('\n');
            }

            sb.append("前台服务：").append(serviceRunning(ctx) ? "运行中  ✓" : "未运行  ⚠").append('\n');

            boolean notif;
            if (android.os.Build.VERSION.SDK_INT >= 33) {
                notif = ctx.checkSelfPermission("android.permission.POST_NOTIFICATIONS")
                        == PackageManager.PERMISSION_GRANTED;
            } else notif = true;
            sb.append("通知权限：").append(notif ? "已授予  ✓" : "未授予  ⚠（设置里打开）").append('\n');

            String skip = st.get("_skip");
            if (skip != null && skip.length() > 0) sb.append("本轮跳过：").append(skip).append('\n');

            sb.append("体检时间：")
                    .append(st.containsKey("_ts") ? st.get("_ts") : "无")
                    .append('\n');
            sb.append("生成于 ").append(new SimpleDateFormat("HH:mm:ss", Locale.US).format(new Date()));
        } catch (Throwable t) {
            return "自检失败：" + t;
        }
        return sb.toString();
    }

    private static boolean serviceRunning(Context ctx) {
        try {
            ActivityManager am = (ActivityManager) ctx.getSystemService(Context.ACTIVITY_SERVICE);
            for (ActivityManager.RunningServiceInfo r : am.getRunningServices(50)) {
                if (r.service.getClassName().endsWith("PoolService")) return true;
            }
        } catch (Throwable ignore) { }
        return false;
    }

    private static int parseInt(String s) {
        try { return Integer.parseInt(s.trim()); } catch (Throwable t) { return 0; }
    }
}
