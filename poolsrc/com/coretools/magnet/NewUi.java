package com.coretools.magnet;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Handler;
import android.os.Looper;
import android.text.InputType;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;

/**
 * 自绘界面（本机没有 aapt2，不能加 res/layout）。
 * 由 MainActivity.onCreate 末尾静态调用 install(this)，接管 setContentView；
 * 新建任务由 startMagnet 交给 TaskRunner；editMagnet 仅用于回填。
 */
public final class NewUi {

    // ---- 主题（0=跟随系统 1=日间 2=夜间），切主题后 recreate() ----
    private static int BG = 0xFFFFFFFF;
    private static int SURFACE = 0xFFF4F6FA;
    private static int LINE = 0xFFE6EAF2;
    private static int INK = 0xFF16233F;
    private static int INK2 = 0xFF77808F;
    private static int WARM = 0xFFE8A33D;
    private static int OK = 0xFF16A34A;
    private static int BAD = 0xFFDC2626;
    /** 下载页当前分段：0=全部 1=下载中 2=已完成 */
    private static volatile int sSeg = 0;
    /** 长按进入多选，同一批文件可能拥有相同的 ts。 */
    private static volatile boolean sMulti = false;
    // 手指按在任务条上（按压中）：1 秒一次的列表重建要暂停，否则长按 view 被重建打断 → 有时能触发有时不能
    private static volatile boolean sHold = false;
    private static final java.util.LinkedHashSet<String> sPicked = new java.util.LinkedHashSet<>();
    private static boolean deleting;
    /** 全局唯一的刷新循环：每次重建页面必须先把上一条停掉，否则旧循环一直更新已分离的 View */
    private static final Handler UI_H = new Handler(Looper.getMainLooper());
    private static volatile Activity sAct;
    private static Runnable sPoll;
    /** 只重建「下载/已完成」列表，切 tab 时用，避免整页重建。 */
    private static Runnable sRefresh;
    private static View[] sPages;
    private static int sCurTab;
    private static long sAccStamp = -1;

    /** 供 LiveTask.finish() 等后台线程调用：把重绘 post 到主线程。 */
    public static void requestRefresh() {
        final Runnable r = sRefresh;
        if (r == null) return;
        UI_H.post(new Runnable() {
            public void run() {
                try { if (!sMulti && r == sRefresh) r.run(); } catch (Throwable ignore) { }
            }
        });
    }
    private static int CARD = 0xFFF2F6FC;
    private static int ACCENT = 0xFF2563EB;

    static int themeMode(Context c) {
        try { return c.getSharedPreferences("ui", Context.MODE_PRIVATE).getInt("theme", 0); }
        catch (Throwable t) { return 0; }
    }

    private static void applyTheme(Context c) {
        int mode = themeMode(c);
        boolean dark;
        if (mode == 2) dark = true;
        else if (mode == 1) dark = false;
        else dark = (c.getResources().getConfiguration().uiMode
                & android.content.res.Configuration.UI_MODE_NIGHT_MASK)
                == android.content.res.Configuration.UI_MODE_NIGHT_YES;
        if (dark) {
            BG = 0xFF0F1420; SURFACE = 0xFF161D2B; LINE = 0xFF263143;
            INK = 0xFFE8EDF7; INK2 = 0xFF8E9AAD; CARD = 0xFF1A2231;
            ACCENT = 0xFF5B9BFF; WARM = 0xFFE8A33D; OK = 0xFF34D399; BAD = 0xFFF87171;
        } else {
            BG = 0xFFFFFFFF; SURFACE = 0xFFF4F6FA; LINE = 0xFFE6EAF2;
            INK = 0xFF16233F; INK2 = 0xFF77808F; CARD = 0xFFF2F6FC;
            ACCENT = 0xFF2563EB; WARM = 0xFFE8A33D; OK = 0xFF16A34A; BAD = 0xFFDC2626;
        }
    }

    private static void setTheme(Activity act, int mode) {
        try {
            act.getSharedPreferences("ui", Context.MODE_PRIVATE).edit().putInt("theme", mode).apply();
        } catch (Throwable ignore) { }
        act.recreate();
    }

    private static final String FONT_MONO = "monospace";

    private NewUi() { }

    // ======================= 入口 =======================

    public static void install(final Activity act) {
        sAct = act;
        try {
            android.content.Intent _it = act.getIntent();
            android.util.Log.i("NewUi", "install intent=" + (_it == null ? "null" : _it.getAction())
                    + " data=" + (_it == null || _it.getData() == null ? "null" : _it.getData()));
        } catch (Throwable ignore) { }
        applyTheme(act);
        // 外部调用入口（磁迹 MagnetScope 的下载按钮等）：
        // ACTION_VIEW magnet: → 自动弹新建任务框预填链接；
        // ACTION_VIEW .torrent（文件管理器「用磁流打开」）→ 直接进种子查看页（SeedPicker）解析文件列表。
        try {
            final android.content.Intent ext = act.getIntent();
            if (ext != null && android.content.Intent.ACTION_VIEW.equals(ext.getAction())) {
                android.net.Uri u = ext.getData();
                String type = ext.getType();
                String link = u == null ? "" : String.valueOf(u);
                String seg = null;
                try { if (u != null) seg = u.getLastPathSegment(); } catch (Throwable ignore) { }
                boolean torrent = (type != null && (type.equals("application/x-bittorrent")
                        || type.equals("application/octet-stream")))
                        || link.endsWith(".torrent")
                        || (seg != null && seg.toLowerCase(java.util.Locale.ROOT).endsWith(".torrent"));
                android.util.Log.i("NewUi", "ext intent action=" + ext.getAction() + " link=" + link
                        + " type=" + type + " torrent=" + torrent);
                if (torrent) {
                    final android.net.Uri du = u;
                    final String dt = type;
                    act.getWindow().getDecorView().postDelayed(new Runnable() {
                        public void run() {
                            try {
                                android.content.Intent it = new android.content.Intent(act, SeedPickerActivity.class);
                                it.setAction(android.content.Intent.ACTION_VIEW);
                                if (du != null) it.setData(du);
                                if (dt != null) it.setType(dt);
                                act.startActivity(it);
                            } catch (Throwable t2) {
                                try { act.startActivity(new android.content.Intent(act, SeedPickerActivity.class)); }
                                catch (Throwable ignore) { toast(act, "打不开种子查看器: " + t2); }
                            }
                        }
                    }, 300);
                } else if (link.startsWith("magnet:") || link.startsWith("http")) {
                    final String lk = link;
                    android.util.Log.i("NewUi", "ext magnet -> prefill dialog");
                    act.getWindow().getDecorView().postDelayed(new Runnable() {
                        public void run() {
                            try { askMagnet(act, lk); } catch (Throwable t2) {
                                try { askMagnet(act); } catch (Throwable ignore) { }
                            }
                        }
                    }, 400);
                }
            }
        } catch (Throwable ignore) { }
        try {
            try { PoolAlarm.schedule(act.getApplicationContext()); } catch (Throwable ignore) { }
            try { PoolAlarm.requestExemptOnce(act); } catch (Throwable ignore) { }
            try {
                android.content.Intent svc = new android.content.Intent(act, PoolService.class);
                svc.setAction(PoolService.ACTION_START);
                if (android.os.Build.VERSION.SDK_INT >= 26) act.startForegroundService(svc);
                else act.startService(svc);
            } catch (Throwable ignore) { }
            final LinearLayout root = new LinearLayout(act);
            root.setBackgroundColor(BG);
            root.setOrientation(LinearLayout.VERTICAL);
            root.setBackgroundColor(BG);
            root.setFitsSystemWindows(true);

            final FrameLayout body = new FrameLayout(act);
            body.setBackgroundColor(BG);
            final TextView[] title = new TextView[1];

            // ---- 顶栏 ----
            LinearLayout top = new LinearLayout(act);
            top.setOrientation(LinearLayout.HORIZONTAL);
            top.setGravity(Gravity.CENTER_VERTICAL);
            top.setPadding(dp(act, 14), dp(act, 12), dp(act, 10), dp(act, 8));

            IconView menu = new IconView(act, 5, INK);
            top.addView(menu, new LinearLayout.LayoutParams(dp(act, 34), dp(act, 34)));

            title[0] = label(act, "下载管理", 20, INK, Typeface.BOLD);
            LinearLayout.LayoutParams tp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
            tp.leftMargin = dp(act, 10);
            top.addView(title[0], tp);

            IconView more = new IconView(act, 3, INK);
            top.addView(more, new LinearLayout.LayoutParams(dp(act, 34), dp(act, 34)));
            root.addView(top, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
            View hairline = new View(act);
            hairline.setBackgroundColor(0xFFEEF1F5);
            root.addView(hairline, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 1));

            // ---- 内容区 ----
            root.addView(body, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

            final View pageDownload = safe(act, "下载页", new Builder() {
                public View make() { return buildDownload(act, body); }
            });
            final View pageFiles = safe(act, "账号页", new Builder() {
                public View make() { return buildAccounts(act); }
            });
            final View pageFind = safe(act, "线路页", new Builder() {
                public View make() { return buildLines(act); }
            });
            final View pageMine = safe(act, "我的页", new Builder() {
                public View make() { return buildMine(act); }
            });

            body.addView(pageDownload);
            body.addView(pageFiles);
            body.addView(pageFind);
            body.addView(pageMine);
            pageFiles.setVisibility(View.GONE);
            pageFind.setVisibility(View.GONE);
            pageMine.setVisibility(View.GONE);

            final View[] pages = {pageDownload, pageFiles, pageFind, pageMine};
            sPages = pages;
            sCurTab = 0;
            final String[] names = {"下载管理", "账号池", "线路", "我的"};

            // ---- 底栏 ----
            LinearLayout bottom = new LinearLayout(act);
            bottom.setOrientation(LinearLayout.HORIZONTAL);
            bottom.setGravity(Gravity.CENTER_VERTICAL);
            bottom.setBackground(round(SURFACE, 0, LINE));
            bottom.setPadding(dp(act, 4), dp(act, 6), dp(act, 4), dp(act, 6));

            String[] icons = {"⇩", "▤", "⇄", "◉"};
            String[] labels = {"传输", "账号", "线路", "我的"};
            final List<LinearLayout> tabs = new ArrayList<LinearLayout>();
            for (int i = 0; i < 2; i++) {
                bottom.addView(tab(act, icons[i], labels[i], tabs, i, names, pages, title[0]));
            }
            // 中间 FAB
            FrameLayout fabBox = new FrameLayout(act);
            IconView fab = new IconView(act, 4, 0xFFFFFFFF);
            fab.setBackground(circle(ACCENT));
            int fabPad = dp(act, 15);
            fab.setPadding(fabPad, fabPad, fabPad, fabPad);
            fab.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) { askMagnet(act); }
            });
            FrameLayout.LayoutParams fp = new FrameLayout.LayoutParams(dp(act, 54), dp(act, 54));
            fp.gravity = Gravity.CENTER;
            fabBox.addView(fab, fp);
            bottom.addView(fabBox, new LinearLayout.LayoutParams(0, dp(act, 62), 1f));
            for (int i = 2; i < 4; i++) {
                bottom.addView(tab(act, icons[i], labels[i], tabs, i, names, pages, title[0]));
            }
            root.addView(bottom, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

            menu.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) { openDrawer(act); }
            });
            more.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) { openSettings(act); }
            });

            // 全屏遮罩容器：选路雷达平时隐藏，提交任务时从中央弹出
            FrameLayout overlayRoot = new FrameLayout(act);
            overlayRoot.addView(root, new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
            final RouteHudOverlay hudOverlay = new RouteHudOverlay(act);
            sHudOverlay = hudOverlay;
            overlayRoot.addView(hudOverlay, new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

            act.setContentView(overlayRoot);
            act.getWindow().getDecorView().setTag(new Runnable() {
                public void run() { tabs.get(0).callOnClick(); }
            });
            try {
                android.view.Window w = act.getWindow();
                w.setStatusBarColor(BG);
                w.setNavigationBarColor(BG);
                w.getDecorView().setBackgroundColor(BG);
                if (android.os.Build.VERSION.SDK_INT >= 23) {
                    w.getDecorView().setSystemUiVisibility(
                            View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR);
                }
            } catch (Throwable ignored) { }
            tabs.get(0).callOnClick();
            mirrorLog(act);
            watchPendingMagnet(act);
            askNotifyPermission(act);
            UI_H.postDelayed(new Runnable() {
                public void run() { try { maybeOnboard(act); } catch (Throwable ignore) { } }
            }, 700L);
            UI_H.postDelayed(new Runnable() {
                public void run() { try { checkCilizhaiToken(act); } catch (Throwable ignore) { } }
            }, 1800L);
        } catch (Throwable t) {
            try {
                StringBuilder sb = new StringBuilder(String.valueOf(t.getMessage())).append('\n');
                StackTraceElement[] st = t.getStackTrace();
                for (int i = 0; i < st.length && i < 8; i++) {
                    sb.append(st[i].toString()).append('\n');
                }
                new AlertDialog.Builder(act)
                        .setTitle("UI ERR " + t.getClass().getSimpleName())
                        .setMessage(sb.toString())
                        .setPositiveButton("OK", null)
                        .show();
            } catch (Throwable ignored) {
                Toast.makeText(act, "新界面加载失败: " + t, Toast.LENGTH_LONG).show();
            }
        }
    }

    interface Builder { View make(); }

    /** 单页兜底：某页构建炸了不影响其它页，错误直接写在页面上。 */
    private static View safe(Context c, String name, Builder b) {
        try {
            return b.make();
        } catch (Throwable t) {
            TextView tv = new TextView(c);
            tv.setText(name + " 构建失败\n" + t.getClass().getSimpleName() + ": " + t.getMessage());
            tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
            tv.setTextColor(0xFFB42318);
            tv.setPadding(dp(c, 16), dp(c, 16), dp(c, 16), dp(c, 16));
            return tv;
        }
    }

    /** 每 2 分钟检查一次账号池，pikpak 全部失效就自动拉起补号（静默，不播音）。 */
    private static void startRefillWatch(final Activity act) {
        final Handler h = new Handler(Looper.getMainLooper());
        h.postDelayed(new Runnable() {
            public void run() {
                try {
                    if (pikpakAlive(act) == 0) {
                        android.content.Intent it = new android.content.Intent();
                        it.setClassName(act, "com.coretools.magnet.PikpakRegActivity");
                        it.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
                        act.startActivity(it);
                    }
                } catch (Throwable ignored) { }
                if (!act.isFinishing()) h.postDelayed(this, 120000L);
            }
        }, 15000L);
    }

    private static int pikpakAlive(Context ctx) {
        int alive = 0;
        String[] paths = {"accounts/pikpak_accounts.jsonl"};
        for (String p : paths) {
            try {
                InputStream in = ctx.getAssets().open(p);
                ByteArrayOutputStream bo = new ByteArrayOutputStream();
                byte[] b = new byte[8192];
                int n;
                while ((n = in.read(b)) > 0) bo.write(b, 0, n);
                in.close();
                for (String ln : new String(bo.toByteArray(), "UTF-8").split("\n")) {
                    if (ln.contains("\"token_valid\":\"true\"") || ln.contains("\"token_valid\": true")) alive++;
                }
            } catch (Throwable ignored) { }
        }
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "accounts/pikpak_accounts.jsonl");
            if (f.exists()) {
                InputStream in = new java.io.FileInputStream(f);
                ByteArrayOutputStream bo = new ByteArrayOutputStream();
                byte[] b = new byte[8192];
                int n;
                while ((n = in.read(b)) > 0) bo.write(b, 0, n);
                in.close();
                for (String ln : new String(bo.toByteArray(), "UTF-8").split("\n")) {
                    if (ln.contains("\"token_valid\":\"true\"")) alive++;
                }
            }
        } catch (Throwable ignored) { }
        return alive;
    }

    // ======================= 下载页 =======================

    private static View buildDownload(final Activity act, final FrameLayout bodyHost) {
        sHold = false;
        sMulti = false;
        sPicked.clear();
        // 不用 ScrollView：竖向 LinearLayout 固定顺序，空状态单独占剩余空间
        LinearLayout col = new LinearLayout(act);
        col.setOrientation(LinearLayout.VERTICAL);
        col.setPadding(dp(act, 14), 0, dp(act, 14), 0);

        // 顶部留白
        col.setPadding(dp(act, 14), dp(act, 12), dp(act, 14), 0);

        // 搜索行
        LinearLayout searchRow = new LinearLayout(act);
        searchRow.setOrientation(LinearLayout.HORIZONTAL);
        searchRow.setGravity(Gravity.CENTER_VERTICAL);
        searchRow.setBackground(round(SURFACE, 12, LINE));
        searchRow.setPadding(dp(act, 12), dp(act, 10), dp(act, 12), dp(act, 10));
        searchRow.addView(new IconView(act, 6, INK2), new LinearLayout.LayoutParams(dp(act, 19), dp(act, 19)));
        TextView hint = label(act, "粘贴磁力链接 / 磁力哈希", 13, INK2, Typeface.NORMAL);
        LinearLayout.LayoutParams hp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        hp.leftMargin = dp(act, 8);
        searchRow.addView(hint, hp);
        searchRow.addView(new IconView(act, 8, INK2), new LinearLayout.LayoutParams(dp(act, 19), dp(act, 19)));
        searchRow.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { askMagnet(act); }
        });
        col.addView(searchRow, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        // 分段
        LinearLayout segRow = new LinearLayout(act);
        segRow.setOrientation(LinearLayout.HORIZONTAL);
        segRow.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        sp.topMargin = dp(act, 10);
        col.addView(segRow, sp);

        final TextView[] segs = new TextView[3];
        String[] segNames = {"全部", "下载中", "已完成"};
        for (int i = 0; i < 3; i++) {
            final int idx = i;
            segs[i] = label(act, segNames[i], 13, i == 0 ? 0xFFFFFFFF : INK2, Typeface.BOLD);
            segs[i].setGravity(Gravity.CENTER);
            segs[i].setPadding(dp(act, 12), dp(act, 5), dp(act, 12), dp(act, 5));
            segs[i].setBackground(round(i == 0 ? ACCENT : 0x00000000, 16, 0));
            LinearLayout.LayoutParams ip = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            ip.rightMargin = dp(act, 6);
            segRow.addView(segs[i], ip);
            segs[i].setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) {
                    for (int k = 0; k < 3; k++) {
                        boolean on = k == idx;
                        segs[k].setTextColor(on ? 0xFFFFFFFF : INK2);
                        segs[k].setBackground(round(on ? ACCENT : 0x00000000, 16, 0));
                    }
                    if (sSeg != idx) { sMulti = false; sPicked.clear(); }
                    sSeg = idx;
                    // 只重建列表，不重建整页（整页重建要几十个 View，肉眼可见的卡）
                    if (sRefresh != null) { sRefresh.run(); }
                    else if (act.getWindow().getDecorView().getTag() instanceof Runnable) {
                        ((Runnable) act.getWindow().getDecorView().getTag()).run();
                    }
                }
            });
        }
        segRow.addView(new View(act), new LinearLayout.LayoutParams(0, 1, 1f));
        LinearLayout allBox = new LinearLayout(act);
        allBox.setOrientation(LinearLayout.HORIZONTAL);
        allBox.setGravity(Gravity.CENTER_VERTICAL);
        allBox.setPadding(dp(act, 6), dp(act, 6), 0, dp(act, 6));
        allBox.addView(new IconView(act, 7, INK), new LinearLayout.LayoutParams(dp(act, 17), dp(act, 17)));
        TextView all = label(act, " 保存目录", 12, INK, Typeface.BOLD);
        allBox.addView(all);
        segRow.addView(allBox);
        allBox.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { openPubFolder(act); }
        });

        final TextView status = label(act, "就绪 · " + shortStatus(act), 11, INK2, Typeface.NORMAL);
        status.setGravity(Gravity.CENTER_VERTICAL);
        status.setMaxLines(1);
        status.setHorizontallyScrolling(false);
        status.setEllipsize(android.text.TextUtils.TruncateAt.END);
        status.setPadding(dp(act, 2), 0, 0, 0);
        LinearLayout.LayoutParams stp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(act, 30));
        stp.topMargin = dp(act, 8);
        col.addView(status, stp);

        // 剩余空间：空状态 或 日志
        FrameLayout stage = new FrameLayout(act);
        LinearLayout.LayoutParams gap = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f);
        gap.topMargin = dp(act, 4);
        gap.bottomMargin = dp(act, 12);
        col.addView(stage, gap);

        final LinearLayout empty = new LinearLayout(act);
        empty.setOrientation(LinearLayout.VERTICAL);
        empty.setGravity(Gravity.CENTER);
        IconView art = new IconView(act, 10, ACCENT);
        LinearLayout.LayoutParams alp = new LinearLayout.LayoutParams(dp(act, 58), dp(act, 58));
        alp.bottomMargin = dp(act, 12);
        empty.addView(art, alp);
        TextView et = label(act, "还没有下载任务", 15, INK, Typeface.BOLD);
        et.setGravity(Gravity.CENTER);
        empty.addView(et);
        TextView et2 = label(act, "粘贴磁力链接，或从 .torrent 文件添加", 11, INK2, Typeface.NORMAL);
        et2.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams e2p = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        e2p.topMargin = dp(act, 4);
        empty.addView(et2, e2p);

        LinearLayout quick = new LinearLayout(act);
        quick.setOrientation(LinearLayout.HORIZONTAL);
        quick.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams qp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        qp.topMargin = dp(act, 14);
        TextView qPaste = label(act, "粘贴磁力", 13, ACCENT, Typeface.BOLD);
        qPaste.setPadding(dp(act, 14), dp(act, 8), dp(act, 14), dp(act, 8));
        qPaste.setBackground(round(SURFACE, 18, LINE));
        qPaste.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { askMagnet(act); }
        });
        quick.addView(qPaste);
        TextView qSeed = label(act, "选种子文件", 13, ACCENT, Typeface.BOLD);
        qSeed.setPadding(dp(act, 14), dp(act, 8), dp(act, 14), dp(act, 8));
        qSeed.setBackground(round(SURFACE, 18, LINE));
        LinearLayout.LayoutParams qp2 = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        qp2.leftMargin = dp(act, 10);
        qSeed.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                try {
                    android.content.Intent it = new android.content.Intent();
                    it.setClassName(act, "com.coretools.magnet.SeedPickerActivity");
                    act.startActivity(it);
                } catch (Throwable t) { toast(act, "打不开种子选择器"); }
            }
        });
        quick.addView(qSeed, qp2);
        empty.addView(quick, qp);
        stage.addView(empty, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        // ---- 已完成任务列表（来自 TaskStore） ----
        final ScrollView doneScroll = new ScrollView(act);
        final LinearLayout doneCol = new LinearLayout(act);
        doneCol.setOrientation(LinearLayout.VERTICAL);
        doneScroll.addView(doneCol);
        stage.addView(doneScroll, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        final Runnable refreshDone = new Runnable() {
            public void run() {
                // 手指还按着任务条 → 先别重建列表（否则长按的 view 被移除，long click 丢失）
                if (sHold) return;
                // 进度到 100% 时可能仍在发布文件。只有下载层能发出终态。
                // 账号页停留时的自动刷新：poolstatus / 磁力宅账号文件一变就重建，
                // 否则后台体检把 token 判失效了，页面还停在“上次验证有效”的旧状态。
                if (sCurTab == 1 && sPages != null && sPages.length > 1 && sPages[1] != null) {
                    try {
                        android.content.Context ac2 = sPages[1].getContext();
                        if (ac2 instanceof android.app.Activity) {
                            java.io.File ps = new java.io.File(ac2.getFilesDir(), "poolstatus.json");
                            java.io.File acc = new java.io.File(ac2.getFilesDir(),
                                    "accounts/cilizhai_accounts.jsonl");
                            long m = (ps.exists() ? ps.lastModified() : 0)
                                    + (acc.exists() ? acc.lastModified() : 0);
                            if (m != sAccStamp) {
                                sAccStamp = m;
                                View freshAcc = buildAccounts((android.app.Activity) ac2);
                                ViewGroup fp2 = (ViewGroup) sPages[1].getParent();
                                if (fp2 != null) {
                                    int pos2 = fp2.indexOfChild(sPages[1]);
                                    fp2.removeViewAt(pos2);
                                    fp2.addView(freshAcc, pos2);
                                    sPages[1] = freshAcc;
                                }
                            }
                        }
                    } catch (Throwable ignore) { }
                }
                doneCol.removeAllViews();
                java.util.List<org.json.JSONObject> ts = TaskStore.list(act);
                boolean wantLive = sSeg == 0 || sSeg == 1;
                boolean wantDone = sSeg == 0 || sSeg == 2;
                if (!wantDone) ts = new java.util.ArrayList<org.json.JSONObject>();
                java.util.List<org.json.JSONObject> running =
                        wantLive && !LiveTask.running && LiveTask.RUNS.isEmpty()
                                ? TaskStore.listRunning(act) : new java.util.ArrayList<org.json.JSONObject>();
                for (int ri = 0; ri < running.size(); ri++) {
                    org.json.JSONObject ro = running.get(ri);
                    String rn = ro.optString("name", "下载中");
                    if (rn.length() == 0) rn = "下载中";
                    LinearLayout rc = new LinearLayout(act);
                    rc.setOrientation(LinearLayout.HORIZONTAL);
                    rc.setGravity(Gravity.CENTER_VERTICAL);
                    rc.setBackground(round(CARD, 12, LINE));
                    rc.setPadding(dp(act, 10), dp(act, 8), dp(act, 12), dp(act, 8));
                    android.widget.ImageView ric = new android.widget.ImageView(act);
                    android.graphics.Bitmap rib = assetBitmap(act, iconAsset(rn));
                    if (rib != null) ric.setImageBitmap(rib);
                    else ric.setVisibility(View.GONE);
                    ric.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
                    rc.addView(ric, new LinearLayout.LayoutParams(dp(act, 38), dp(act, 38)));
                    LinearLayout rcol = new LinearLayout(act);
                    rcol.setOrientation(LinearLayout.VERTICAL);
                    LinearLayout.LayoutParams rclp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
                    rclp.leftMargin = dp(act, 10);
                    rc.addView(rcol, rclp);
                    rcol.addView(label(act, rn, 13, INK, Typeface.BOLD));
                    String rpct = LiveTask.running && LiveTask.total > 0
                            ? (LiveTask.done * 100 / LiveTask.total) + "%  " + human(LiveTask.done) + " / " + human(LiveTask.total)
                            : "下载中…";
                    rcol.addView(label(act, rpct, 11, INK2, Typeface.NORMAL));
                    android.widget.ProgressBar rpb = new android.widget.ProgressBar(act, null,
                            android.R.attr.progressBarStyleHorizontal);
                    rpb.setMax(10000);
                    rpb.setProgress(LiveTask.running && LiveTask.total > 0
                            ? (int) (LiveTask.done * 10000 / LiveTask.total) : 0);
                    LinearLayout.LayoutParams rpl = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, dp(act, 6));
                    rpl.topMargin = dp(act, 6);
                    rcol.addView(rpb, rpl);
                    LinearLayout.LayoutParams rlp = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                    rlp.bottomMargin = dp(act, 8);
                    doneCol.addView(rc, rlp);
                }
                final LiveTask.Run primary = UiTaskControls.primary();
                boolean hasFeatured = primary != null;
                final long done = hasFeatured ? primary.done : LiveTask.done;
                final long total = hasFeatured ? primary.total : LiveTask.total;
                final long rate = hasFeatured ? primary.rate : LiveTask.rate;
                if ((LiveTask.running || hasFeatured) && wantLive) {
                    doneScroll.setVisibility(View.VISIBLE);
                    empty.setVisibility(View.GONE);
                    LinearLayout live = new LinearLayout(act);
                    live.setOrientation(LinearLayout.VERTICAL);
                    live.setBackground(round(CARD, 12, LINE));
                    live.setPadding(dp(act, 12), dp(act, 10), dp(act, 12), dp(act, 10));
                    // 标题只放文件名（两行、自动换行），线路和进度放下面灰字行，
                    // 跟已完成卡片一致——文件名长的时候不会把线路名挤没。
                    String liveLine = hasFeatured ? primary.line : LiveTask.lineOrLast();
                    if (liveLine == null || liveLine.length() == 0) liveLine = "?";
                    String liveName = hasFeatured ? primary.name : LiveTask.name;
                    if (liveName == null || liveName.length() == 0) liveName = "抓取元数据中";
                    // 29.38：多文件任务卡片标题用 "N 个文件"（下面把选中的文件全列出来）
                    int selN0 = 0;
                    try {
                        if (hasFeatured && primary.selection != null && primary.selection.names != null
                                && primary.selection.names.length() > 0) {
                            selN0 = primary.selection.names.split("\n").length;
                        }
                    } catch (Throwable ignore) { }
                    if (selN0 > 1) liveName = selN0 + " 个文件";
                    LinearLayout liveHead = new LinearLayout(act);
                    liveHead.setOrientation(LinearLayout.HORIZONTAL);
                    liveHead.setGravity(Gravity.CENTER_VERTICAL);
                    android.widget.ImageView liveIcon = new android.widget.ImageView(act);
                    android.graphics.Bitmap lib = assetBitmap(act, iconAsset(liveName));
                    if (lib != null) liveIcon.setImageBitmap(lib);
                    else liveIcon.setVisibility(View.GONE);
                    liveIcon.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
                    liveHead.addView(liveIcon, new LinearLayout.LayoutParams(dp(act, 38), dp(act, 38)));
                    TextView liveTitle = label(act, liveName, 13, INK, Typeface.BOLD);
                    liveTitle.setMaxLines(2);
                    liveTitle.setEllipsize(android.text.TextUtils.TruncateAt.END);
                    LinearLayout.LayoutParams ltlp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
                    ltlp.leftMargin = dp(act, 10);
                    liveHead.addView(liveTitle, ltlp);
                    live.addView(liveHead);
                    // 29.38：多文件时把选中的文件名/大小全部列出（原来卡片只显示单个 name）
                    try {
                        if (hasFeatured && primary.selection != null && primary.selection.names != null
                                && primary.selection.names.length() > 0) {
                            String[] fl = primary.selection.names.split("\n");
                            if (fl.length > 1) {
                                StringBuilder fb = new StringBuilder();
                                for (int fi = 0; fi < fl.length && fi < 100; fi++) {
                                    String ln = fl[fi];
                                    int sp = ln.lastIndexOf('\t');
                                    String fn = sp > 0 ? ln.substring(0, sp) : ln;
                                    String fs = "";
                                    if (sp > 0) {
                                        try { fs = human(Long.parseLong(ln.substring(sp + 1).trim())); }
                                        catch (Throwable ignore) { }
                                    }
                                    if (fi > 0) fb.append('\n');
                                    fb.append("· ").append(fn);
                                    if (fs.length() > 0) fb.append("  ").append(fs);
                                }
                                TextView flv = label(act, fb.toString(), 11, INK2, Typeface.NORMAL);
                                flv.setMaxLines(200);
                                live.addView(flv);
                            }
                        }
                    } catch (Throwable ignore) { }
                    String pct = total > 0 ? (done * 100 / total) + "%  " + human(done) + " / " + human(total)
                            : (hasFeatured ? primary.stage : LiveTask.stage);
                    LinearLayout liveRow = new LinearLayout(act);
                    liveRow.setOrientation(LinearLayout.HORIZONTAL);
                    liveRow.setGravity(Gravity.CENTER_VERTICAL);
                    liveRow.addView(label(act, pct
                                    + (rate > 0 ? "  ·  " + human(rate) + "/s" : "")
                                    + "  ·  " + liveLine,
                            11, INK2, Typeface.NORMAL), new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                    final boolean prepPri = isPreparing(primary);
                    final TextView pauseBtn = label(act, prepPri ? "转纯BT"
                                    : (UiTaskControls.paused(primary) ? "继续" : "暂停"), 11,
                            (prepPri || UiTaskControls.paused(primary)) ? ACCENT : INK2, Typeface.BOLD);
                    LinearLayout.LayoutParams plp = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                    plp.rightMargin = dp(act, 14);
                    liveRow.addView(pauseBtn, plp);
                    pauseBtn.setOnClickListener(new View.OnClickListener() {
                        public void onClick(View v) {
                            if (isPreparing(primary)) { confirmSwitchToBt(act, primary); return; }
                            toast(act, UiTaskControls.toggle(primary));
                            requestRefresh();
                        }
                    });
                    TextView cancelBtn = label(act, "取消", 11, BAD, Typeface.BOLD);
                    liveRow.addView(cancelBtn);
                    cancelBtn.setOnClickListener(new View.OnClickListener() {
                        public void onClick(View v) {
                            toast(act, UiTaskControls.cancel(act, primary));
                            requestRefresh();
                        }
                    });
                    live.addView(liveRow);
                    // 进度条
                    android.widget.ProgressBar pb = new android.widget.ProgressBar(act, null,
                            android.R.attr.progressBarStyleHorizontal);
                    pb.setMax(10000);
                    pb.setProgress(total > 0 ? (int) (done * 10000 / total) : 0);
                    LinearLayout.LayoutParams pbl = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, dp(act, 6));
                    pbl.topMargin = dp(act, 6);
                    live.addView(pb, pbl);
                    LinearLayout.LayoutParams lp2 = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                    lp2.bottomMargin = dp(act, 8);
                    doneCol.addView(live, lp2);
                    // 并行 BT 任务卡片（第二条及以后的磁力）
                    for (final com.coretools.magnet.LiveTask.Run pr : com.coretools.magnet.LiveTask.parallelRuns()) {
                        if (pr == primary || pr.finished) continue;
                        LinearLayout pl = new LinearLayout(act);
                        pl.setOrientation(LinearLayout.VERTICAL);
                        LinearLayout pr1 = new LinearLayout(act);
                        pr1.setOrientation(LinearLayout.HORIZONTAL);
                        pr1.setGravity(Gravity.CENTER_VERTICAL);
                        String pn = pr.name == null || pr.name.length() == 0 ? pr.magnet : pr.name;
                        int ppct = pr.total > 0 ? (int) (pr.done * 100 / pr.total) : 0;
                        // 29.22：并行 BT 卡片原来只加了一行标题、漏了类型图标；
                        // 视频那张走的是主卡/完成卡所以有图标，第二条起（zip 等）就没有。
                        // 这里补上跟主卡一致的 iconAsset（zip → format_compress）。
                        LinearLayout prHead = new LinearLayout(act);
                        prHead.setOrientation(LinearLayout.HORIZONTAL);
                        prHead.setGravity(Gravity.CENTER_VERTICAL);
                        android.widget.ImageView pIcon = new android.widget.ImageView(act);
                        android.graphics.Bitmap pIb = assetBitmap(act, iconAsset(pn));
                        if (pIb != null) pIcon.setImageBitmap(pIb);
                        else pIcon.setVisibility(View.GONE);
                        pIcon.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
                        prHead.addView(pIcon, new LinearLayout.LayoutParams(dp(act, 38), dp(act, 38)));
                        TextView pTitle = label(act, pn, 12, INK, Typeface.BOLD);
                        LinearLayout.LayoutParams pTlp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
                        pTlp.leftMargin = dp(act, 10);
                        prHead.addView(pTitle, pTlp);
                        pl.addView(prHead);
                        String pline = pr.line == null ? "" : pr.line;
                        String pstat = ppct + "%"
                                + (pr.rate > 0 ? "  ·  " + human(pr.rate) + "/s" : "")
                                + (pline.length() > 0 ? "  ·  " + pline : "")
                                + (pr.stage != null && pr.stage.length() > 0 ? "  ·  " + pr.stage : "");
                        pr1.addView(label(act, pstat, 11, INK2, Typeface.NORMAL),
                                new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                        final boolean prepPr = isPreparing(pr);
                        final TextView pp = label(act, prepPr ? "转纯BT" : (pr.paused ? "继续" : "暂停"), 11,
                                prepPr ? ACCENT : INK2, Typeface.BOLD);
                        LinearLayout.LayoutParams pplp2 = new LinearLayout.LayoutParams(
                                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                        pplp2.rightMargin = dp(act, 12);
                        pr1.addView(pp, pplp2);
                        pp.setOnClickListener(new View.OnClickListener() {
                            public void onClick(View v) {
                                if (isPreparing(pr)) { confirmSwitchToBt(act, pr); return; }
                                toast(act, UiTaskControls.toggle(pr));
                                requestRefresh();
                            }
                        });
                        TextView pc = label(act, "取消", 11, BAD, Typeface.BOLD);
                        pr1.addView(pc);
                        pc.setOnClickListener(new View.OnClickListener() {
                            public void onClick(View v) {
                                toast(act, UiTaskControls.cancel(act, pr));
                                requestRefresh();
                            }
                        });
                        pl.addView(pr1);
                        android.widget.ProgressBar ppb = new android.widget.ProgressBar(act, null,
                                android.R.attr.progressBarStyleHorizontal);
                        ppb.setMax(10000);
                        ppb.setProgress(pr.total > 0 ? (int) (pr.done * 10000 / pr.total) : 0);
                        LinearLayout.LayoutParams pplp = new LinearLayout.LayoutParams(
                                ViewGroup.LayoutParams.MATCH_PARENT, dp(act, 6));
                        pplp.topMargin = dp(act, 6);
                        pl.addView(ppb, pplp);
                        LinearLayout.LayoutParams pllp = new LinearLayout.LayoutParams(
                                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                        pllp.bottomMargin = dp(act, 8);
                        doneCol.addView(pl, pllp);
                    }
                }
                if (ts.isEmpty()) { sMulti = false; sPicked.clear(); }
                if (ts.isEmpty() && running.isEmpty() && !((LiveTask.running || hasFeatured) && wantLive)) {
                    doneScroll.setVisibility(View.GONE);
                    empty.setVisibility(View.VISIBLE);
                    return;
                }
                doneScroll.setVisibility(View.VISIBLE);
                empty.setVisibility(View.GONE);
                // 多选工具条：全选 / 删除选中 / 退出
                if (sMulti) {
                    LinearLayout bar = new LinearLayout(act);
                    bar.setOrientation(LinearLayout.HORIZONTAL);
                    bar.setGravity(Gravity.CENTER_VERTICAL);
                    bar.setPadding(dp(act, 4), dp(act, 6), dp(act, 4), dp(act, 6));
                    final java.util.Set<String> displayed = new java.util.LinkedHashSet<>();
                    for (JSONObject row : ts) displayed.add(TaskDeletion.key(row));
                    sPicked.retainAll(displayed);
                    TextView allBtn = label(act, "全选", 13, ACCENT, Typeface.BOLD);
                    allBtn.setOnClickListener(new View.OnClickListener() {
                        public void onClick(View v) {
                            if (sPicked.containsAll(displayed)) sPicked.clear();
                            else sPicked.addAll(displayed);
                            if (sRefresh != null) sRefresh.run();
                        }
                    });
                    bar.addView(allBtn);
                    TextView delBtn = label(act, "  删除选中(" + sPicked.size() + ")  ", 13, BAD, Typeface.BOLD);
                    delBtn.setOnClickListener(new View.OnClickListener() {
                        public void onClick(View v) {
                            confirmDeletion(act, true);
                        }
                    });
                    bar.addView(delBtn);
                    TextView recBtn = label(act, "  仅删记录(" + sPicked.size() + ")  ", 13, ACCENT, Typeface.BOLD);
                    recBtn.setOnClickListener(new View.OnClickListener() {
                        public void onClick(View v) {
                            confirmDeletion(act, false);
                        }
                    });
                    bar.addView(recBtn);
                    TextView exitBtn = label(act, "  退出多选", 13, INK2, Typeface.NORMAL);
                    exitBtn.setOnClickListener(new View.OnClickListener() {
                        public void onClick(View v) {
                            sMulti = false; sPicked.clear();
                            if (sRefresh != null) sRefresh.run();
                        }
                    });
                    bar.addView(exitBtn);
                    for (int i = 0; i < bar.getChildCount(); i++) {
                        TextView action = (TextView) bar.getChildAt(i);
                        action.setGravity(Gravity.CENTER);
                        action.setMinHeight(dp(act, 48));
                        action.setPadding(0, 0, 0, 0);
                        action.setText(action.getText().toString().trim());
                        action.setLayoutParams(new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT,
                                i == 0 ? 0.65f : i == 3 ? 1f : 1.45f));
                    }
                    LinearLayout.LayoutParams blp = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                    blp.bottomMargin = dp(act, 4);
                    doneCol.addView(bar, blp);
                }
                for (final org.json.JSONObject o : ts) {
                    final String rowNameStr = o.optString("name", "?");
                    final String rowKey = TaskDeletion.key(o);
                    final LinearLayout row = new LinearLayout(act);
                    row.setTag(rowKey);
                    // 长按 350ms 进多选（比系统 ~500ms 短）；按下暂停列表重建，抬起恢复
                    final Runnable rowHold = new Runnable() {
                        public void run() {
                            if (!sHold || sMulti || !row.isAttachedToWindow()) return;
                            row.performLongClick();
                        }
                    };
                    row.setOnTouchListener(new View.OnTouchListener() {
                        float x0, y0;
                        public boolean onTouch(View v, android.view.MotionEvent e) {
                            switch (e.getActionMasked()) {
                                case android.view.MotionEvent.ACTION_DOWN:
                                    sHold = true;
                                    x0 = e.getRawX();
                                    y0 = e.getRawY();
                                    UI_H.removeCallbacks(rowHold);
                                    if (!sMulti) UI_H.postDelayed(rowHold, 350);
                                    break;
                                case android.view.MotionEvent.ACTION_MOVE:
                                    if (Math.abs(e.getRawY() - y0) > dp(act, 16) || Math.abs(e.getRawX() - x0) > dp(act, 16)) {
                                        UI_H.removeCallbacks(rowHold);
                                        sHold = false;
                                    }
                                    break;
                                case android.view.MotionEvent.ACTION_UP:
                                case android.view.MotionEvent.ACTION_CANCEL:
                                    UI_H.removeCallbacks(rowHold);
                                    sHold = false;
                                    break;
                            }
                            return false;
                        }
                    });
                    row.setOrientation(LinearLayout.HORIZONTAL);
                    row.setGravity(Gravity.CENTER_VERTICAL);
                    row.setBackground(round(CARD, 12, LINE));
                    row.setPadding(dp(act, 10), dp(act, 8), dp(act, 10), dp(act, 8));
                    android.widget.ImageView icon = new android.widget.ImageView(act);
                    android.graphics.Bitmap ib = assetBitmap(act, iconAsset(rowNameStr));
                    if (ib != null) icon.setImageBitmap(ib);
                    else icon.setVisibility(View.GONE);
                    icon.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
                    row.addView(icon, new LinearLayout.LayoutParams(dp(act, 38), dp(act, 38)));
                    LinearLayout mid = new LinearLayout(act);
                    mid.setOrientation(LinearLayout.VERTICAL);
                    LinearLayout.LayoutParams mlp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
                    mlp.leftMargin = dp(act, 10);
                    TextView rowName = label(act, rowNameStr, 13, INK, Typeface.BOLD);
                    rowName.setMaxLines(2);
                    rowName.setEllipsize(android.text.TextUtils.TruncateAt.END);
                    mid.addView(rowName);
                    long sz = o.optLong("size", 0);
                    String when = android.text.format.DateFormat.format("MM-dd HH:mm",
                            o.optLong("ts", System.currentTimeMillis())).toString();
                    String failed = o.optString("failed", "");
                    String src = o.optString("source", "");
                    if (src.length() == 0) src = "线路未记录";
                    String metaText = failed.length() > 0
                            ? "失败 · " + failed + " · " + when
                            : human(sz) + " · " + src + " · " + when;
                    mid.addView(label(act, metaText, 11, failed.length() > 0 ? BAD : INK2, Typeface.NORMAL));
                    row.addView(mid, mlp);
                    final android.widget.CheckBox rowCb = new android.widget.CheckBox(act);
                    rowCb.setClickable(false);
                    rowCb.setFocusable(false);
                    if (sMulti) {
                        rowCb.setVisibility(View.VISIBLE);
                        rowCb.setChecked(sPicked.contains(rowKey));
                    } else {
                        rowCb.setVisibility(View.GONE);
                    }
                    row.addView(rowCb, new LinearLayout.LayoutParams(dp(act, 34), dp(act, 34)));
                    if (sMulti) {
                        row.setOnClickListener(new View.OnClickListener() {
                            public void onClick(View v) {
                                if (sPicked.contains(rowKey)) sPicked.remove(rowKey);
                                else sPicked.add(rowKey);
                                if (sRefresh != null) sRefresh.run();
                            }
                        });
                    } else {
                        row.setOnClickListener(new View.OnClickListener() {
                            public void onClick(View v) {
                                if (!sMulti && v.isAttachedToWindow()) openTask(act, o.optString("uri", ""), o.optString("name", ""));
                            }
                        });
                        final View.OnLongClickListener rowLc = new View.OnLongClickListener() {
                            public boolean onLongClick(View v) {
                                if (sMulti || !v.isAttachedToWindow()) return true;
                                sHold = false;
                                sMulti = true;
                                sPicked.clear();
                                sPicked.add(rowKey);
                                if (sRefresh != null) sRefresh.run();
                                return true;
                            }
                        };
                        // 子控件只显示内容，由整行统一处理轻触、按压保护与系统无障碍长按。
                        row.setOnLongClickListener(rowLc);
                    }
                    LinearLayout.LayoutParams rp = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                    rp.bottomMargin = dp(act, 8);
                    doneCol.addView(row, rp);
                }
                if (ts.size() >= 100) {
                    doneCol.addView(label(act, "最多保留 100 条记录，更早的会自动丢弃（文件不受影响）",
                            10, INK2, Typeface.NORMAL));
                }
            }
        };
        sRefresh = refreshDone;
        refreshDone.run();
        final Handler pageHandler = new Handler(Looper.getMainLooper());

        final ScrollView logScroll = new ScrollView(act);
        final TextView log = new TextView(act);
        log.setTypeface(Typeface.MONOSPACE);
        log.setTextSize(TypedValue.COMPLEX_UNIT_SP, 10);
        log.setTextColor(0xFF4B5563);
        log.setLineSpacing(dp(act, 2), 1f);
        log.setBackground(round(SURFACE, 10, LINE));
        log.setPadding(dp(act, 10), dp(act, 10), dp(act, 10), dp(act, 10));
        logScroll.addView(log);
        logScroll.setVisibility(View.GONE);
        // 只占底部一小条，不再铺满整个列表（铺满会把任务列表挡住、滑不动）
        FrameLayout.LayoutParams logLp = new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(act, 150));
        logLp.gravity = android.view.Gravity.BOTTOM;
        logLp.setMargins(dp(act, 8), 0, dp(act, 8), dp(act, 8));
        logScroll.setAlpha(0.97f);
        logScroll.setClickable(true);
        logScroll.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { v.setVisibility(View.GONE); }
        });
        stage.addView(logScroll, logLp);
        sProbeLogScroll = logScroll;

        final Handler h = pageHandler;
        final boolean[] autoHidden = new boolean[]{ false };
        final Runnable[] poll = new Runnable[1];
        poll[0] = new Runnable() {
            public void run() {
                if (sRefresh != refreshDone || sPoll != this || act.isFinishing() || act.isDestroyed()) return;
                try {
                    String t = (String) getField(act, "tvLog");
                    if (t != null && t.contains("=== 探测")) {
                        status.setText(t.contains("选路:") ? "已选路 · 交给后台服务" : "探测中 · 9 条线路并行");
                    } else {
                        status.setText("就绪 · " + shortStatus(act));
                        status.setTextColor(proxyAlive(act) ? INK2 : 0xFFD9534F);
                    }
                    if (sMulti) {
                        logScroll.setVisibility(View.GONE);
                    } else if (t != null && t.contains("=== 探测")) {
                        int cut = t.lastIndexOf("=== 探测");
                        if (cut > 0) t = t.substring(cut);
                        log.setText(t);
                        // 探测结束（已选路/已交给服务）→ 3 秒后自动收起，列表恢复可滑
                        boolean done = t.contains("选路:") || t.contains("已交给前台服务");
                        if (done) {
                            if (!autoHidden[0]) {
                                autoHidden[0] = true;
                                h.postDelayed(new Runnable() {
                                    public void run() { logScroll.setVisibility(View.GONE); }
                                }, 3000);
                            }
                        } else {
                            empty.setVisibility(View.GONE);
                            if (sHudOverlay == null || sHudOverlay.getVisibility() != View.VISIBLE) {
                                logScroll.setVisibility(View.VISIBLE);
                            }
                            logScroll.post(new Runnable() {
                                public void run() { logScroll.fullScroll(View.FOCUS_DOWN); }
                            });
                        }
                    }
                } catch (Throwable ignored) { }
                h.postDelayed(poll[0], 800);
            }
        };
        sPoll = poll[0];
        // 每秒重建一次任务列表。
        // 原来只在特定事件（发布/失败/取消按钮）里调 sRefresh.run()，
        // 一旦事件没走到——比如任务被别的线程 finish 掉——
        // 数据层已经清了但卡片永远挂着，用户看到的就是「取消不了」。
        h.postDelayed(new Runnable() {
            public void run() {
                try {
                    if (act.isFinishing() || act.isDestroyed() || sRefresh != refreshDone) return;
                    // 多选工具条正在用：不跑这一秒级整表重建。
                    // 否则“删除选中”按钮的 view 会在按压中途被 removeAllViews 摘掉 → click 丢失，
                    // 表现就是点几次都没反应（选中项变化/删除确认仍会直接调 sRefresh.run() 重建）。
                    boolean active = !LiveTask.RUNS.isEmpty() || LiveTask.running;
                    if (!sMulti && (active || sCurTab == 1)) refreshDone.run();
                    try {
                        if (!LiveTask.anyActive()) {
                            // 兼容旧单条 pending_magnet.txt
                            java.io.File pfOld = new java.io.File(act.getFilesDir(), "pending_magnet.txt");
                            if (pfOld.exists() && pfOld.length() > 0) {
                                java.io.FileInputStream fi = new java.io.FileInputStream(pfOld);
                                byte[] buf = new byte[(int) pfOld.length()];
                                int n = fi.read(buf); fi.close(); pfOld.delete();
                                String pm = n > 0 ? new String(buf, 0, n, "UTF-8").trim() : "";
                                if (pm.length() > 0) { SubmitLog.log("pending start " + SubmitLog.shortOf(pm)); startMagnet(act, pm); }
                            } else {
                                java.io.File qf = new java.io.File(act.getFilesDir(), "pending_queue.jsonl");
                                if (qf.exists() && qf.length() > 0) {
                                    java.util.List<String> lines = new java.util.ArrayList<String>();
                                    java.io.BufferedReader br = new java.io.BufferedReader(new java.io.InputStreamReader(
                                            new java.io.FileInputStream(qf), "UTF-8"));
                                    String ln; while ((ln = br.readLine()) != null) if (ln.trim().length() > 0) lines.add(ln);
                                    br.close();
                                    if (!lines.isEmpty()) {
                                        String first = lines.remove(0);
                                        java.io.FileOutputStream fo = new java.io.FileOutputStream(qf, false);
                                        for (String r : lines) fo.write((r + "\n").getBytes("UTF-8"));
                                        fo.close();
                                        try {
                                            org.json.JSONObject q = new org.json.JSONObject(first);
                                            String qm = q.optString("m", "");
                                            if (qm.length() > 0) startMagnet(act, qm, new TaskSelection(
                                                    q.optString("idx", ""), q.optInt("tot", 0), q.optString("names", "")));
                                        } catch (Exception badQueue) { toast(act, "旧任务选择无效，请重新选择文件"); }
                                    }
                                }
                            }
                        }
                    } catch (Throwable ignoreP) { }
                } catch (Throwable ignore) { }
                if (!act.isFinishing()) h.postDelayed(this, 1000L);
            }
        }, 1000L);
        h.postDelayed(poll[0], 500);
        col.addOnAttachStateChangeListener(new View.OnAttachStateChangeListener() {
            public void onViewAttachedToWindow(View v) { }
            public void onViewDetachedFromWindow(View v) {
                pageHandler.removeCallbacksAndMessages(null);
                if (sRefresh != refreshDone) return;
                sRefresh = null;
                sPoll = null;
                sMulti = false;
                sHold = false;
                sPicked.clear();
                sProbeLogScroll = null;
                sPages = null;
                sHudOverlay = null;
            }
        });
        bodyHost.setTag(log);
        return col;
    }

    // ======================= 账号页 =======================

    private static View buildAccounts(final Activity act) {
        ScrollView sc = new ScrollView(act);
        LinearLayout col = new LinearLayout(act);
        col.setOrientation(LinearLayout.VERTICAL);
        col.setPadding(dp(act, 14), dp(act, 6), dp(act, 14), dp(act, 14));
        sc.addView(col);

        col.addView(label(act, "各线路账号数", 15, INK, Typeface.BOLD));
        TextView sub = label(act, "注册/续期由补号器维护，失效自动换号", 12, INK2, Typeface.NORMAL);
        LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        sp.bottomMargin = dp(act, 10);
        col.addView(sub, sp);

        String[] lines = RouteRound.Engine.ids();
        int total = 0;
        java.util.Map<String, String> hs = poolStatus(act);
        for (String l : lines) {
            String v = hs.get(l);
            if (v != null) total += okOf(v); else total += countCreds(act, l);
        }
        int qOut = PikpakPick.quotaOutCount(act);
        col.addView(label(act, "共 " + total + " 个可用账号"
                + (hs.containsKey("_ts") ? " · 体检 " + hs.get("_ts") : "")
                + (qOut > 0 ? " · pikpak 暂不可用 " + qOut + " 个" : ""), 12, INK2, Typeface.NORMAL));
        if (qOut > 0) {
            TextView qTip = label(act, "这 " + qOut + " 个号今天离线额度用完了，已自动轮换到其他号；明天 0 点自动恢复", 11, INK2, Typeface.NORMAL);
            col.addView(qTip);
        }
        if (hs.containsKey("_skip")) {
            TextView skip = label(act, "本轮跳过：" + hs.get("_skip"), 11, BAD, Typeface.NORMAL);
            skip.setSingleLine(true);
            skip.setEllipsize(android.text.TextUtils.TruncateAt.END);
            col.addView(skip);
        }
        for (String l : lines) {
            String v = hs.get(l);
            int n = v != null ? okOf(v) : countCreds(act, l);
            int raw = v != null ? rawOf(v) : n;
            if (raw == 0) continue;
            LinearLayout card = new LinearLayout(act);
            card.setOrientation(LinearLayout.HORIZONTAL);
            card.setGravity(Gravity.CENTER_VERTICAL);
            card.setBackground(round(CARD, 12, LINE));
            card.setPadding(dp(act, 12), dp(act, 12), dp(act, 12), dp(act, 12));
            View dot = new View(act);
            dot.setBackground(circle(0xFF3B82F6));
            LinearLayout.LayoutParams dlp = new LinearLayout.LayoutParams(dp(act, 8), dp(act, 8));
            dlp.rightMargin = dp(act, 10);
            card.addView(dot, dlp);
            card.addView(label(act, l, 14, INK, Typeface.BOLD), new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            final String lineName = l;
            int deny = denyCount(act, l);
            card.addView(label(act, v != null ? (n + "/" + raw + " 可用") : (n + " 个账号"),
                    12, n > 0 ? OK : 0xFFD9534F, Typeface.NORMAL));
            final String ts = hs.get("_ts");
            LinearLayout sub2 = new LinearLayout(act);
            sub2.setOrientation(LinearLayout.VERTICAL);
            if (deny > 0) {
                sub2.addView(label(act, "黑名单 " + deny + (ts == null ? "" : " · 体检 " + ts),
                        10, INK2, Typeface.NORMAL));
            }
            card.addView(sub2);
            card.setOnLongClickListener(new View.OnLongClickListener() {
                public boolean onLongClick(View view) {
                    new AlertDialog.Builder(act)
                            .setTitle(lineName + " · 黑名单 " + denyCount(act, lineName) + " 个")
                            .setMessage("清空黑名单后，下一轮体检会重新尝试这些号（坏号会被再次拉黑）")
                            .setPositiveButton("清空黑名单", new android.content.DialogInterface.OnClickListener() {
                                public void onClick(android.content.DialogInterface d, int w) {
                                    clearDeny(act, lineName);
                                    toast(act, lineName + " 黑名单已清空");
                                }
                            })
                            .setNegativeButton("取消", null)
                            .show();
                    return true;
                }
            });
            LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            cp.bottomMargin = dp(act, 8);
            col.addView(card, cp);

        }
        // ---- 补号状态 + 立即补号 ----
        TextView st = label(act, "补号器：待机（后台静默，不弹页面）", 12, INK2, Typeface.NORMAL);
        st.setSingleLine(true);
        st.setEllipsize(android.text.TextUtils.TruncateAt.END);
        LinearLayout.LayoutParams stp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        stp.topMargin = dp(act, 14);
        col.addView(st, stp);
        final TextView stF = st;
        TextView go = label(act, "立即体检 + 补号（全部线路）", 13, ACCENT, Typeface.NORMAL);
        LinearLayout.LayoutParams gop = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        gop.topMargin = dp(act, 10);
        col.addView(go, gop);
        go.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                if (PoolMaint.isRunning()) { toast(act, "正在巡检，请稍候"); return; }
                stF.setText("号池维护：体检 + 清死号 + 补号…");
                toast(act, "已开始全线路体检补号");
                new Thread(new Runnable() {
                    public void run() { PoolMaint.runAll(act.getApplicationContext(), true); }
                }, "acct-maint").start();
                final Handler hh = new Handler(Looper.getMainLooper());
                hh.postDelayed(new Runnable() {
                    public void run() {
                        if (act.isFinishing()) return;
                        if (PoolMaint.isRunning()) { hh.postDelayed(this, 3000L); return; }
                        java.util.Map<String, String> st2 = poolStatus(act);
                        stF.setText("号池维护完成 · 可用 " + totalOk(st2)
                                + (st2.containsKey("_ts") ? " · " + st2.get("_ts") : ""));
                    }
                }, 3000L);
            }
        });
        String recent = HealthReport.recent(act, 3);
        if (recent.length() > 0) {
            TextView tl = label(act, "最近维护：\n" + recent, 11, INK2, Typeface.NORMAL);
            LinearLayout.LayoutParams tlp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            tlp.topMargin = dp(act, 12);
            col.addView(tl, tlp);
        }

        col.addView(spacer(act, 16));
        LinearLayout clzRow = new LinearLayout(act);
        clzRow.setOrientation(LinearLayout.VERTICAL);
        clzRow.setBackground(round(CARD, 12, LINE));
        clzRow.setPadding(dp(act, 12), dp(act, 12), dp(act, 12), dp(act, 12));
        clzRow.addView(label(act, "磁力宅", 14, INK, Typeface.BOLD));
        clzRow.addView(label(act, clzStatus(act), 11, INK2, Typeface.NORMAL));
        java.util.Map<String, String> hsClz = poolStatus(act);
        String clzNow = hsClz.get("cilizhai");
        if (clzNow != null) {
            String tss = hsClz.get("_ts");
            if (deadOf(clzNow) > 0) {
                clzRow.addView(label(act, "⚠ 当前：token 已失效（体检 "
                        + (tss == null ? "" : tss) + "）", 11, BAD, Typeface.NORMAL));
            } else {
                clzRow.addView(label(act, "当前：可用（体检 "
                        + (tss == null ? "" : tss) + "）", 11, OK, Typeface.NORMAL));
            }
        }
        long okAt = act.getSharedPreferences("poolmaint", Context.MODE_PRIVATE)
                .getLong("clz_ok_at", 0);
        if (okAt > 0) {
            String when = android.text.format.DateFormat.format("MM-dd HH:mm", okAt).toString();
            clzRow.addView(label(act, "上次验证有效：" + when, 11, INK2, Typeface.NORMAL));
        }
        String clzStat = poolStatus(act).get("cilizhai");
        if (clzStat != null && deadOf(clzStat) > 0) {
            clzRow.addView(label(act, "⚠ 池里有 " + deadOf(clzStat) + " 个 token 已失效，点下面重新登录", 11, BAD, Typeface.NORMAL));
        }
        TextView clzGo = label(act, "登录获取 token ›", 13, ACCENT, Typeface.BOLD);
        LinearLayout.LayoutParams clzgp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        clzgp.topMargin = dp(act, 8);
        clzRow.addView(clzGo, clzgp);
        clzGo.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                try {
                    android.content.Intent it = new android.content.Intent();
                    it.setClassName(act, "com.coretools.magnet.CilizhaiLoginActivity");
                    act.startActivity(it);
                } catch (Throwable t) { toast(act, "打不开登录页: " + t); }
            }
        });
        LinearLayout.LayoutParams clzRowP = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        clzRowP.topMargin = dp(act, 14);
        col.addView(clzRow, clzRowP);
        return sc;
    }

    // ======================= 线路页 =======================

    private static View buildLines(final Activity act) {
        ScrollView sc = new ScrollView(act);
        LinearLayout col = new LinearLayout(act);
        col.setOrientation(LinearLayout.VERTICAL);
        col.setPadding(dp(act, 14), dp(act, 6), dp(act, 14), dp(act, 14));
        sc.addView(col);
        col.addView(label(act, "线路说明", 15, INK, Typeface.BOLD));
        LinearLayout rules = new LinearLayout(act);
        rules.setOrientation(LinearLayout.VERTICAL);
        rules.setBackground(round(CARD, 12, LINE));
        rules.setPadding(dp(act, 12), dp(act, 10), dp(act, 12), dp(act, 10));
        rules.addView(label(act, "选路规则", 13, INK, Typeface.BOLD));
        rules.addView(label(act, "① 死种排除　② 容量校验　③ 违规过滤　④ 实测最快优先", 11, INK2, Typeface.NORMAL));
        LinearLayout.LayoutParams rlp0 = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        rlp0.topMargin = dp(act, 10);
        rlp0.bottomMargin = dp(act, 10);
        col.addView(rules, rlp0);
        String[][] data = {
                {"bt", "libtorrent 直连 DHT/PEX · 本地磁盘不限容量"},
                {"webseed", "种子内 http 源直拉 · 直连不落盘"},
                {"p2sp", "P2SP 加速通道 · 直连不落盘"},
                {"xunlei", "迅雷 P2SP · 本地磁盘不限容量"},
                {"pikpak", "云端离线 · 免费号 6GB/号（多号轮换）"},
                {"terabox", "云端离线 · 免费 1TB"},
                {"torbox", "云端离线 · 免费层配额低（每日加种限次）"},
                {"seedr", "云端离线 · free plan 2GB"},
                {"cilizhai", "磁力宅离线 · 100GB"},
        };
        java.util.Map<String, String> hs = poolStatus(act);
        for (String[] d : data) {
            LinearLayout card = new LinearLayout(act);
            card.setOrientation(LinearLayout.VERTICAL);
            card.setBackground(round(CARD, 12, LINE));
            card.setPadding(dp(act, 12), dp(act, 10), dp(act, 12), dp(act, 10));
            LinearLayout head = new LinearLayout(act);
            head.setOrientation(LinearLayout.HORIZONTAL);
            head.setGravity(Gravity.CENTER_VERTICAL);
            head.addView(label(act, d[0], 14, INK, Typeface.BOLD),
                    new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            String st = hs.get(d[0]);
            if (st != null) {
                int ok = okOf(st), raw = rawOf(st);
                head.addView(label(act, ok + "/" + raw + " 可用", 11,
                        ok > 0 ? OK : BAD, Typeface.NORMAL));
            }
            card.addView(head);
            card.addView(label(act, d[1], 12, INK2, Typeface.NORMAL));
            final String code = d[0];
            card.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) { lineDetail(act, code); }
            });
            LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            cp.bottomMargin = dp(act, 8);
            col.addView(card, cp);
        }
        return sc;
    }

    // ======================= 我的页 =======================

    private static boolean isIgnoringBattery(Activity act) {
        try {
            android.os.PowerManager pm = (android.os.PowerManager) act.getSystemService(Context.POWER_SERVICE);
            return pm != null && pm.isIgnoringBatteryOptimizations(act.getPackageName());
        } catch (Throwable t) { return false; }
    }

    private static View buildMine(final Activity act) {
        ScrollView sc = new ScrollView(act);
        LinearLayout col = new LinearLayout(act);
        col.setOrientation(LinearLayout.VERTICAL);
        col.setPadding(dp(act, 14), dp(act, 6), dp(act, 14), dp(act, 14));
        sc.addView(col);

        // ===== 后台保护（HyperOS greeze 冻结导致切后台选路/下载停住）=====
        col.addView(label(act, "后台保护", 15, INK, Typeface.BOLD));
        final TextView bgState = label(act, "", 12, INK2, Typeface.NORMAL);
        LinearLayout.LayoutParams bglp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bglp.topMargin = dp(act, 6);
        col.addView(bgState, bglp);
        final TextView bgFix = label(act, "允许后台运行（忽略电池优化）", 13, ACCENT, Typeface.BOLD);
        bglp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bglp.topMargin = dp(act, 8);
        col.addView(bgFix, bglp);
        final TextView bgMiui = label(act, "小米：自启动 / 省电无限制 / 锁后台", 13, ACCENT, Typeface.BOLD);
        bglp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bglp.topMargin = dp(act, 8);
        col.addView(bgMiui, bglp);
        final Runnable bgRefresh = new Runnable() { public void run() {
            boolean ok = isIgnoringBattery(act);
            bgState.setText(ok ? "忽略电池优化：已开启（Doze 白名单）"
                    : "忽略电池优化：未开启 —— 切后台会被 HyperOS greeze 冻结，选路/下载停住");
            bgState.setTextColor(ok ? INK2 : 0xFFD9534F);
        }};
        bgRefresh.run();
        bgFix.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                try {
                    android.content.Intent i = new android.content.Intent(
                            android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS);
                    i.setData(android.net.Uri.parse("package:" + act.getPackageName()));
                    act.startActivity(i);
                } catch (Throwable t) {
                    try {
                        act.startActivity(new android.content.Intent(
                                android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS));
                    } catch (Throwable ignore) { }
                }
                bgState.postDelayed(bgRefresh, 1200);
            }
        });
        bgMiui.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                try {
                    android.content.Intent i = new android.content.Intent();
                    i.setComponent(new android.content.ComponentName("com.miui.securitycenter",
                            "com.miui.permcenter.autostart.AutoStartManagementActivity"));
                    act.startActivity(i);
                } catch (Throwable t) {
                    try {
                        act.startActivity(new android.content.Intent(
                                android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                android.net.Uri.parse("package:" + act.getPackageName())));
                    } catch (Throwable ignore) { }
                }
            }
        });
        LinearLayout.LayoutParams bgsep = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bgsep.topMargin = dp(act, 18);
        col.addView(label(act, "代理", 15, INK, Typeface.BOLD), bgsep);
        final EditText proxy = new EditText(act);
        proxy.setHint("HTTP 代理，如 10.0.2.2:7890，留空=直连");
        proxy.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
        proxy.setTextColor(INK);
        proxy.setHintTextColor(0xFFA9B0BC);
        proxy.setBackground(round(CARD, 10, LINE));
        proxy.setPadding(dp(act, 10), dp(act, 8), dp(act, 10), dp(act, 8));
        proxy.setInputType(InputType.TYPE_CLASS_TEXT);
        try {
            proxy.setText(act.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", ""));
        } catch (Throwable ignored) { }
        LinearLayout.LayoutParams pp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        pp.topMargin = dp(act, 8);
        pp.bottomMargin = dp(act, 8);
        col.addView(proxy, pp);

        TextView save = label(act, "保存代理", 13, 0xFFFFFFFF, Typeface.BOLD);
        save.setGravity(Gravity.CENTER);
        save.setBackground(round(ACCENT, 10, 0));
        save.setPadding(0, dp(act, 10), 0, dp(act, 10));
        col.addView(save);
        save.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                try {
                    act.getSharedPreferences("cfg", Context.MODE_PRIVATE).edit()
                            .putString("proxy", proxy.getText().toString().trim()).apply();
                    toast(act, "已保存：" + (proxy.getText().toString().trim().length() == 0 ? "直连" : proxy.getText().toString().trim()));
                } catch (Throwable t) { toast(act, "保存失败"); }
            }
        });

        final TextView netChk = label(act, "网络自检（检查各线路域名是否可达）", 13, ACCENT, Typeface.NORMAL);
        LinearLayout.LayoutParams ncp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        ncp.topMargin = dp(act, 10);
        col.addView(netChk, ncp);
        netChk.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                netChk.setText("网络自检中…");
                final Context cx = v.getContext().getApplicationContext();
                new Thread(new Runnable() {
                    public void run() {
                        final String r = NetSelfCheck.run(cx);
                        act.runOnUiThread(new Runnable() { public void run() { netChk.setText(r); } });
                    }
                }).start();
            }
        });

        // 代理连通性：走一次真实出口探测（cp.cloudflare.com/generate_204），点一下重测
        final String pxSpec = act.getSharedPreferences("cfg", Context.MODE_PRIVATE)
                .getString("proxy", "").trim();
        final TextView pxState = label(act,
                pxSpec.length() == 0 ? "代理：直连（本地 BT 也直连）" : "代理：" + pxSpec + " · 检测中…",
                11, INK2, Typeface.NORMAL);
        final Runnable pxRefresh = new Runnable() {
            public void run() {
                boolean ok = proxyAlive(act);
                pxState.setText(proxyLine(act));
                pxState.setTextColor(ok ? INK2 : 0xFFD9534F);
            }
        };
        LinearLayout.LayoutParams pxp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        pxp.topMargin = dp(act, 6);
        col.addView(pxState, pxp);
        pxState.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                sPxAt = 0; sPxState = 0;
                pxState.setText(pxSpec.length() == 0 ? "代理：直连（本地 BT 也直连）" : "代理：" + pxSpec + " · 检测中…");
                pxState.setTextColor(INK2);
                pxState.postDelayed(new Runnable() { public void run() { proxyAlive(act); } }, 50);
                pxState.postDelayed(pxRefresh, 3000);
            }
        });
        pxState.postDelayed(new Runnable() { public void run() { proxyAlive(act); } }, 50);
        pxState.postDelayed(pxRefresh, 3000);

        // BT 传输通道：默认直连，DHT/UDP tracker 才通；需要穿透时再手动切代理
        final TextView btPx = label(act, btPxText(act), 11, INK2, Typeface.NORMAL);
        LinearLayout.LayoutParams btlp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        btlp.topMargin = dp(act, 6);
        col.addView(btPx, btlp);
        btPx.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                boolean now = !Settings.btProxy(act);
                Settings.setBtProxy(act, now);
                btPx.setText(btPxText(act));
                toast(v.getContext(), now ? "BT 走代理：能用代理出口，但 DHT/UDP tracker 会失效"
                                         : "BT 直连：DHT 恢复，速度取决于本机网络");
            }
        });

        LinearLayout.LayoutParams gp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        gp.topMargin = dp(act, 18);
        col.addView(label(act, "下载", 15, INK, Typeface.BOLD), gp);
        String[][] rows = {
                {"下载目录", "Download/CoreTools"},
                {"缓存目录", "Android/data/" + act.getPackageName() + "/files/downloads"},
                {"同时任务数", "3（引擎固定）"},
                {"线路数量", "9"},
        };
        for (String[] r : rows) {
            LinearLayout card = new LinearLayout(act);
            card.setOrientation(LinearLayout.HORIZONTAL);
            card.setGravity(Gravity.CENTER_VERTICAL);
            card.setBackground(round(CARD, 12, LINE));
            card.setPadding(dp(act, 12), dp(act, 12), dp(act, 12), dp(act, 12));
            card.addView(label(act, r[0], 13, INK, Typeface.NORMAL),
                    new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            card.addView(label(act, r[1], 12, INK2, Typeface.NORMAL));
            LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            cp.bottomMargin = dp(act, 8);
            col.addView(card, cp);
        }

        LinearLayout.LayoutParams gp3 = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        gp3.topMargin = dp(act, 16);
        col.addView(label(act, "下载文件", 15, INK, Typeface.BOLD), gp3);

        final TextView filesInfo = label(act, "正在统计下载…", 12, INK2, Typeface.NORMAL);
        col.addView(filesInfo);
        filesInfo.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                openPubFolder(act);
                new Thread(() -> {
                    String summary = downloadSummary(act);
                    filesInfo.post(() -> filesInfo.setText(summary));
                }, "download-summary").start();
            }
        });

        String lastClean = lastCleanText(act);
        if (lastClean.length() > 0) {
            col.addView(label(act, lastClean, 11, INK2, Typeface.NORMAL));
        }

        TextView storage = label(act, "正在统计存储…", 11, INK2, Typeface.NORMAL);
        LinearLayout.LayoutParams stp2 = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        stp2.topMargin = dp(act, 10);
        col.addView(storage, stp2);

        TextView clearCache = label(act, "清理缓存（网页/图片缓存）", 13, ACCENT, Typeface.NORMAL);
        LinearLayout.LayoutParams ccp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        ccp.topMargin = dp(act, 10);
        col.addView(clearCache, ccp);
        final TextView storageRef = storage;
        new Thread(() -> {
            String summary = Tools.storageSummary(act.getApplicationContext());
            String files = downloadSummary(act);
            UI_H.post(() -> {
                if (act.isFinishing() || act.isDestroyed()) return;
                storageRef.setText(summary);
                filesInfo.setText(files);
            });
        }, "storage-summary").start();
        clearCache.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                v.setEnabled(false);
                Context app = act.getApplicationContext();
                new Thread(() -> {
                    try {
                        long freed = Tools.clearCache(app);
                        String summary = Tools.storageSummary(app);
                        UI_H.post(() -> {
                            if (!v.isAttachedToWindow()) return;
                            toast(app, "已释放 " + human(freed));
                            storageRef.setText(summary);
                        });
                    } finally { UI_H.post(() -> v.setEnabled(true)); }
                }, "cache-clean").start();
            }
        });

        TextView cleanTmp = label(act, "清理超过一天的临时下载文件", 13, ACCENT, Typeface.NORMAL);
        LinearLayout.LayoutParams ctp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        ctp.topMargin = dp(act, 10);
        col.addView(cleanTmp, ctp);
        cleanTmp.setOnClickListener(new View.OnClickListener() {
            public void onClick(final View v) {
                v.setEnabled(false);
                final Context app = act.getApplicationContext();
                new Thread(new Runnable() {
                    public void run() {
                        String message;
                        try { message = Tools.cleanTempSummary(app); }
                        catch (Exception e) { message = "清理失败：" + e.getClass().getSimpleName(); }
                        final String result = message;
                        final String files = downloadSummary(act);
                        UI_H.post(new Runnable() { public void run() {
                            if (act.isFinishing() || act.isDestroyed() || !v.isAttachedToWindow()) return;
                            v.setEnabled(true);
                            filesInfo.setText(files);
                            toast(app, result);
                        }});
                    }
                }, "ui-clean-temp").start();
            }
        });

        LinearLayout.LayoutParams gp2 = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        gp2.topMargin = dp(act, 16);
        col.addView(label(act, "关于", 15, INK, Typeface.BOLD), gp2);

        TextView probe = label(act, "维护号池：体检 + 清死号 + 补号", 13, ACCENT, Typeface.NORMAL);
        LinearLayout.LayoutParams prp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        prp.topMargin = dp(act, 10);
        col.addView(probe, prp);
        probe.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                PoolMaint.runAll(act.getApplicationContext(), true);
                toast(act, "号池维护已启动：体检→清死号→补号");
            }
        });
        col.addView(label(act, "CoreTools 磁力 · 版本 " + verName(act), 12, INK2, Typeface.NORMAL));

        return sc;
    }

    // ======================= 交互 =======================

    private static void askMagnet(final Activity act) {
        askMagnet(act, "");
    }

    private static void askMagnet(final Activity act, final String prefill) {
        final android.app.Dialog d = new android.app.Dialog(act);
        LinearLayout box = new LinearLayout(act);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setBackground(round(BG, 18, 0));
        box.setPadding(dp(act, 20), dp(act, 18), dp(act, 20), dp(act, 14));

        box.addView(label(act, "新建磁力任务", 17, INK, Typeface.BOLD));
        TextView sub = label(act, "粘贴 magnet 链接，自动探测 9 条线路", 11, INK2, Typeface.NORMAL);
        LinearLayout.LayoutParams sp0 = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        sp0.topMargin = dp(act, 4);
        box.addView(sub, sp0);

        final EditText in = new EditText(act);
        in.setHint("magnet:?xt=urn:btih:... 或直接粘 40 位 hash");
        in.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
        in.setTextColor(INK);
        in.setHintTextColor(0xFFA9B0BC);
        in.setBackground(round(SURFACE, 10, LINE));
        in.setPadding(dp(act, 12), dp(act, 10), dp(act, 12), dp(act, 10));
        in.setMaxLines(3);
        if (prefill != null && prefill.length() > 0) in.setText(prefill);
        LinearLayout.LayoutParams ip0 = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        ip0.topMargin = dp(act, 12);
        box.addView(in, ip0);

        try {
            ClipboardManager cm = (ClipboardManager) act.getSystemService(Context.CLIPBOARD_SERVICE);
            ClipData cd = cm.getPrimaryClip();
            if (cd != null && cd.getItemCount() > 0) {
                String t = String.valueOf(cd.getItemAt(0).coerceToText(act));
                    if (in.length() == 0 && t.startsWith("magnet:")) in.setText(t.trim());
            }
        } catch (Throwable ignored) { }

        TextView seedBtn = label(act, "＋ 从 .torrent 种子文件添加", 13, ACCENT, Typeface.BOLD);
        LinearLayout.LayoutParams seedP = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        seedP.topMargin = dp(act, 12);
        box.addView(seedBtn, seedP);
        seedBtn.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                d.dismiss();
                try {
                    android.content.Intent it = new android.content.Intent();
                    it.setClassName(act, "com.coretools.magnet.SeedPickerActivity");
                    act.startActivity(it);
                } catch (Throwable t) { toast(act, "打不开种子选择器: " + t); }
            }
        });

        LinearLayout btns = new LinearLayout(act);
        btns.setOrientation(LinearLayout.HORIZONTAL);
        btns.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bp.topMargin = dp(act, 16);
        box.addView(btns, bp);
        btns.addView(new View(act), new LinearLayout.LayoutParams(0, 1, 1f));

        TextView cancel = label(act, "取消", 14, INK2, Typeface.NORMAL);
        cancel.setPadding(dp(act, 14), dp(act, 8), dp(act, 14), dp(act, 8));
        btns.addView(cancel);

        TextView ok = label(act, "开始", 14, 0xFFFFFFFF, Typeface.BOLD);
        ok.setGravity(Gravity.CENTER);
        ok.setBackground(round(ACCENT, 10, 0));
        ok.setPadding(dp(act, 22), dp(act, 9), dp(act, 22), dp(act, 9));
        LinearLayout.LayoutParams okp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        okp.leftMargin = dp(act, 8);
        btns.addView(ok, okp);

        cancel.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { d.dismiss(); }
        });
        ok.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                d.dismiss();
                // 强制先看种子内文件再选：不提供「直接整包下载」的入口
                forcePreview(act, in.getText().toString().trim());
            }
        });

        d.setContentView(box);
        d.setCanceledOnTouchOutside(true);
        android.view.Window w = d.getWindow();
        if (w != null) {
            w.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(0x00000000));
            int width = (int) (act.getResources().getDisplayMetrics().widthPixels * 0.88f);
            w.setLayout(width, ViewGroup.LayoutParams.WRAP_CONTENT);
        }
        d.show();
    }

    /** 重试预览：重新走一次 DHT/tracker。 */
    /** 强制预览：提交任务必须先抓元数据、勾选文件。抓不到时给整包下载的退路。 */
    /** SeedPicker 解析出 magnet 后调用：回到主界面（sAct）再走 forcePreview，与粘贴 magnet 同一条路。 */
    public static void previewFromTorrent(final String magnet) {
        final Activity a = sAct;
        if (a == null) return;
        try {
            a.getWindow().getDecorView().postDelayed(new Runnable() {
                public void run() { forcePreview(a, magnet); }
            }, 300);
        } catch (Throwable t) {
            forcePreview(a, magnet);
        }
    }

    /** .torrent 导入也走这里（SeedPicker 解析出 magnet 后调用），与粘贴 magnet 完全一致。 */
    public static void forcePreview(final Activity act, final String magnetRaw) {
        final String m = normalizeMagnet(magnetRaw);
        if (m == null) { toast(act, "先填 magnet 或 infohash"); return; }
        SubmitLog.log("forcePreview start " + SubmitLog.shortOf(m));
        // 预览只产生候选文件；提交时才创建选择快照，避免干扰其他 Run。
        final AlertDialog wait = new AlertDialog.Builder(act)
                .setTitle("正在抓种子元数据")
                .setMessage("通过 DHT/peer 获取文件列表，通常 10~30 秒…")
                .setCancelable(true).create();
        wait.show();
        wait.setCanceledOnTouchOutside(true);
        MagnetPreview.start(act, m, new MagnetPreview.Listener() {
            public void onStage(String st) { }
            public void onFiles(final java.util.List<MagnetPreview.Item> files) {
                SubmitLog.log("preview onFiles n=" + (files == null ? -1 : files.size()));
                act.runOnUiThread(new Runnable() { public void run() {
                    try { wait.dismiss(); } catch (Throwable ignore) { }
                    if (act.isFinishing() || act.isDestroyed()) return;
                    try { showPreviewList(act, m, files); } catch (Throwable ignore) { }
                }});
            }
            public void onError(final String err) {
                SubmitLog.log("preview onError " + err);
                act.runOnUiThread(new Runnable() { public void run() {
                    try { wait.dismiss(); } catch (Throwable ignore) { }
                    if (act.isFinishing() || act.isDestroyed()) return;
                    try {
                        new AlertDialog.Builder(act)
                                .setTitle("抓不到种子文件列表")
                                .setMessage(err + "\n\n可以重试，或跳过选择直接整包下载。")
                                .setPositiveButton("重试一次", new android.content.DialogInterface.OnClickListener() {
                                    public void onClick(android.content.DialogInterface d, int w) {
                                        previewAgain(act, m);
                                    }
                                })
                                .setNeutralButton("整包下载", new android.content.DialogInterface.OnClickListener() {
                                    public void onClick(android.content.DialogInterface d, int w) {
                                        startMagnet(act, m);
                                    }
                                })
                                .setNegativeButton("算了", null)
                                .show();
                    } catch (Throwable t) {
                        try { android.widget.Toast.makeText(act, "抓不到种子文件列表",
                                android.widget.Toast.LENGTH_SHORT).show(); } catch (Throwable ignore) { }
                    }
                }});
            }
        });
    }

    private static void previewAgain(final Activity act, final String magnet) {
        final AlertDialog wait = new AlertDialog.Builder(act)
                .setTitle("正在重试抓元数据")
                .setMessage("通常 10~30 秒…")
                .setCancelable(true).create();
        wait.show();
        wait.setCanceledOnTouchOutside(true);
        MagnetPreview.start(act, magnet, new MagnetPreview.Listener() {
            public void onStage(String st) { }
            public void onFiles(final java.util.List<MagnetPreview.Item> files) {
                act.runOnUiThread(new Runnable() { public void run() {
                    wait.dismiss();
                    showPreviewList(act, magnet, files);
                }});
            }
            public void onError(final String err) {
                act.runOnUiThread(new Runnable() { public void run() {
                    wait.dismiss();
                    toast(act, "还是失败：" + err);
                }});
            }
        });
    }

    /** 预览结果：勾选后只下选中（本地 BT）。 */
    /** 文件选择页：参考悟空下载风格（图标行 + 圆形勾选 + 底部统计栏 + 大按钮）。 */
    private static void showPreviewList(final Activity act, final String magnet,
                                        final java.util.List<MagnetPreview.Item> files) {
        final int n = files.size();
        final boolean[] sel = new boolean[n];
        for (int i = 0; i < n; i++) sel[i] = true;

        // 种子名：优先 magnet 的 dn
        String dn = "";
        try {
            java.util.regex.Matcher mm = java.util.regex.Pattern
                    .compile("[?&]dn=([^&]+)").matcher(magnet);
            if (mm.find()) dn = java.net.URLDecoder.decode(mm.group(1), "UTF-8");
        } catch (Throwable ignore) { }
        if (dn.length() == 0 && n > 0) dn = baseName(files.get(0).path);

        final android.app.Dialog dlg = new android.app.Dialog(act,
                android.R.style.Theme_DeviceDefault_Light_NoActionBar);
        LinearLayout page = new LinearLayout(act);
        page.setOrientation(LinearLayout.VERTICAL);
        page.setBackgroundColor(BG);
        page.setFitsSystemWindows(true);

        // ---- 顶栏：←  种子名   仅视频  全选 ----
        LinearLayout top = new LinearLayout(act);
        top.setOrientation(LinearLayout.HORIZONTAL);
        top.setGravity(Gravity.CENTER_VERTICAL);
        top.setPadding(dp(act, 12), dp(act, 12), dp(act, 8), dp(act, 8));
        IconView back = new IconView(act, 12, INK);
        top.addView(back, new LinearLayout.LayoutParams(dp(act, 34), dp(act, 34)));
        TextView title = label(act, dn.length() > 0 ? dn : "种子文件", 16, INK, Typeface.BOLD);
        title.setSingleLine(true);
        title.setEllipsize(android.text.TextUtils.TruncateAt.END);
        LinearLayout.LayoutParams tlp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        tlp.leftMargin = dp(act, 6);
        top.addView(title, tlp);
        page.addView(top);

        // ---- 副栏：全部 N 个文件      目录 开关 ----
        LinearLayout subRow = new LinearLayout(act);
        subRow.setOrientation(LinearLayout.HORIZONTAL);
        subRow.setGravity(Gravity.CENTER_VERTICAL);
        subRow.setPadding(dp(act, 16), dp(act, 2), dp(act, 12), dp(act, 6));
        final TextView subInfo = label(act, "全部 " + n + " 个文件", 11, INK2, Typeface.NORMAL);
        subRow.addView(subInfo, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        final TextView onlyVideo = label(act, "仅视频", 13, INK2, Typeface.BOLD);
        onlyVideo.setPadding(dp(act, 10), dp(act, 6), dp(act, 10), dp(act, 6));
        subRow.addView(onlyVideo);
        final TextView selAll = label(act, "全选", 13, ACCENT, Typeface.BOLD);
        selAll.setPadding(dp(act, 10), dp(act, 6), dp(act, 10), dp(act, 6));
        subRow.addView(selAll);
        page.addView(subRow);
        View hair1 = new View(act);
        hair1.setBackgroundColor(LINE);
        page.addView(hair1, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 1));

        // ---- 文件列表 ----
        final ScrollView sc = new ScrollView(act);
        final LinearLayout listCol = new LinearLayout(act);
        listCol.setOrientation(LinearLayout.VERTICAL);
        sc.addView(listCol);
        page.addView(sc, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        // ---- 底部固定栏 ----
        View hair2 = new View(act);
        hair2.setBackgroundColor(LINE);
        page.addView(hair2, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 1));

        LinearLayout bottom = new LinearLayout(act);
        bottom.setOrientation(LinearLayout.VERTICAL);
        bottom.setPadding(dp(act, 14), dp(act, 10), dp(act, 14), dp(act, 12));

        LinearLayout stats = new LinearLayout(act);
        stats.setOrientation(LinearLayout.HORIZONTAL);
        stats.setGravity(Gravity.CENTER_VERTICAL);
        final TextView statCount = label(act, "文件数: " + n, 11, INK2, Typeface.NORMAL);
        final TextView statSel = label(act, "已选择: " + n, 11, 0xFFF93888, Typeface.BOLD);
        final TextView statSize = label(act, "总大小: " + MagnetPreview.human(sumAll(files)), 11, 0xFFF93888, Typeface.BOLD);
        stats.addView(statCount, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        stats.addView(statSel, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        statSize.setGravity(Gravity.RIGHT);
        stats.addView(statSize, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        bottom.addView(stats);

        LinearLayout btns = new LinearLayout(act);
        btns.setOrientation(LinearLayout.HORIZONTAL);
        btns.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout.LayoutParams btp0 = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        btp0.topMargin = dp(act, 10);
        TextView dl = label(act, "立即下载", 15, 0xFFFFFFFF, Typeface.BOLD);
        dl.setGravity(Gravity.CENTER);
        dl.setBackground(round(ACCENT, 10, 0));
        dl.setPadding(dp(act, 26), dp(act, 11), dp(act, 26), dp(act, 11));
        btns.addView(dl, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        bottom.addView(btns, btp0);

        TextView hint = label(act, "按智能选路自动选择最快线路下载", 10, INK2, Typeface.NORMAL);
        hint.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams hlp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        hlp.topMargin = dp(act, 8);
        bottom.addView(hint, hlp);
        page.addView(bottom, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        // ---- 渲染逻辑 ----
        final boolean[] onlyVidFlag = {false};
        final Runnable[] updateRef = new Runnable[1];
        final Runnable render = new Runnable() {
            public void run() {
                listCol.removeAllViews();
                java.util.List<Integer> idx = new java.util.ArrayList<Integer>();
                for (int i = 0; i < n; i++) {
                    if (onlyVidFlag[0] && !isVideoFile(files.get(i).path)) continue;
                    idx.add(i);
                }
                boolean allOn = !idx.isEmpty();
                for (Integer i : idx) if (!sel[i]) { allOn = false; break; }
                selAll.setText(allOn ? "取消全选" : "全选");

                for (Integer i : idx) listCol.addView(fileRow(act, files.get(i), i, sel, updateRef[0]));
                if (idx.isEmpty()) {
                    TextView empty = label(act, "没有匹配的文件", 12, INK2, Typeface.NORMAL);
                    empty.setGravity(Gravity.CENTER);
                    empty.setPadding(dp(act, 16), dp(act, 30), dp(act, 16), dp(act, 30));
                    listCol.addView(empty);
                }
                updateRef[0].run();
            }
        };
        final Runnable updateStats = new Runnable() {
            public void run() {
                int cnt = 0; long szSum = 0;
                for (int i = 0; i < n; i++) if (sel[i]) { cnt++; szSum += files.get(i).size; }
                statSel.setText("已选择: " + cnt);
                statSize.setText("总大小: " + MagnetPreview.human(szSum));
                boolean allOn = true;
                for (int i = 0; i < n; i++) {
                    if (onlyVidFlag[0] && !isVideoFile(files.get(i).path)) continue;
                    if (!sel[i]) { allOn = false; break; }
                }
                selAll.setText(allOn ? "取消全选" : "全选");
            }
        };
        updateRef[0] = updateStats;

        onlyVideo.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                onlyVidFlag[0] = !onlyVidFlag[0];
                onlyVideo.setTextColor(onlyVidFlag[0] ? ACCENT : INK2);
                render.run();
            }
        });
        selAll.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                boolean allOn = true;
                for (int i = 0; i < n; i++) {
                    if (onlyVidFlag[0] && !isVideoFile(files.get(i).path)) continue;
                    if (!sel[i]) { allOn = false; break; }
                }
                for (int i = 0; i < n; i++) {
                    if (onlyVidFlag[0] && !isVideoFile(files.get(i).path)) continue;
                    sel[i] = !allOn;
                }
                render.run();
            }
        });
        back.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { dlg.dismiss(); }
        });

        // ---- 底部按钮 ----
        dl.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                StringBuilder sb = new StringBuilder();
                int on = 0;
                for (int i = 0; i < n; i++) {
                    if (!sel[i]) continue;
                    if (sb.length() > 0) sb.append(',');
                    sb.append(i + 1);
                    on++;
                }
                if (on == 0) { toast(act, "至少要勾一个文件"); return; }
                StringBuilder sn = new StringBuilder();
                for (int i = 0; i < n; i++) {
                    if (!sel[i]) continue;
                    String path = files.get(i).path;
                    if (path == null || path.isEmpty() || path.indexOf('\n') >= 0) {
                        toast(act, "文件名无效，请重新解析");
                        return;
                    }
                    if (sn.length() > 0) sn.append('\n');
                    sn.append(path.substring(path.lastIndexOf('/') + 1)).append('\t').append(files.get(i).size);
                }
                final TaskSelection selection = new TaskSelection(sb.toString(), n, sn.toString());
                final Context app = act.getApplicationContext();
                final Runnable owner = sRefresh;
                dlg.dismiss();
                new Thread(new Runnable() { public void run() {
                    boolean complete = false;
                    try {
                        complete = UiCompletedFiles.containsAll(selection.names,
                                new java.io.File(app.getFilesDir(), "downloads"), app.getExternalFilesDir("downloads"),
                                new java.io.File(android.os.Environment.getExternalStoragePublicDirectory(
                                        android.os.Environment.DIRECTORY_DOWNLOADS), PubMove.SUB));
                    } catch (SecurityException ignored) { }
                    final boolean found = complete;
                    UI_H.post(new Runnable() { public void run() {
                        if (act.isFinishing() || act.isDestroyed() || owner != sRefresh) return;
                        if (found) toast(act, "这些文件已经在本地下载完成，无需重复下载");
                        else startMagnet(act, magnet, selection);
                    }});
                }}, "ui-check-download").start();
            }
        });
        render.run();

        dlg.setContentView(page);
        dlg.setCanceledOnTouchOutside(false);
        android.view.Window w = dlg.getWindow();
        if (w != null) {
            w.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(0x00000000));
            w.setLayout(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
        }
        dlg.show();
    }

    /** 文件行：悟空图标 + 文件名/大小 + 悟空圆形选择图。 */
    private static View fileRow(final Activity act, final MagnetPreview.Item it, final int idx,
            final boolean[] sel, final Runnable onChange) {
        LinearLayout row = new LinearLayout(act);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(dp(act, 12), dp(act, 8), dp(act, 6), dp(act, 8));

        android.widget.ImageView icon = new android.widget.ImageView(act);
        android.graphics.Bitmap ib = assetBitmap(act, iconAsset(it.path));
        if (ib != null) icon.setImageBitmap(ib);
        else icon.setVisibility(View.GONE);
        icon.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
        row.addView(icon, new LinearLayout.LayoutParams(dp(act, 40), dp(act, 40)));

        LinearLayout mid = new LinearLayout(act);
        mid.setOrientation(LinearLayout.VERTICAL);
        TextView name = label(act, baseName(it.path), 13, INK, Typeface.NORMAL);
        name.setMaxLines(2);
        name.setEllipsize(android.text.TextUtils.TruncateAt.END);
        mid.addView(name);
        mid.addView(label(act, MagnetPreview.human(it.size), 11, INK2, Typeface.NORMAL));
        LinearLayout.LayoutParams mlp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        mlp.leftMargin = dp(act, 12);
        row.addView(mid, mlp);

        final android.widget.ImageView choose = new android.widget.ImageView(act);
        choose.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
        choose.setPadding(dp(act, 8), dp(act, 8), dp(act, 8), dp(act, 8));
        final android.graphics.Bitmap onBmp = assetBitmap(act, "log_choose_checkbox_on");
        final android.graphics.Bitmap offBmp = assetBitmap(act, "log_choose_checkbox_off");
        choose.setImageBitmap(sel[idx] ? onBmp : offBmp);
        choose.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                sel[idx] = !sel[idx];
                choose.setImageBitmap(sel[idx] ? onBmp : offBmp);
                if (onChange != null) onChange.run();
            }
        });
        row.addView(choose, new LinearLayout.LayoutParams(dp(act, 44), dp(act, 44)));
        row.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { choose.performClick(); }
        });

        View hair = new View(act);
        hair.setBackgroundColor(LINE);
        LinearLayout wrap = new LinearLayout(act);
        wrap.setOrientation(LinearLayout.VERTICAL);
        wrap.addView(row);
        wrap.addView(hair, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 1));
        return wrap;
    }

    private static final java.util.HashMap<String, android.graphics.Bitmap> ICONS =
            new java.util.HashMap<String, android.graphics.Bitmap>();

    /** 从 assets/wk/ 读悟空图标（缓存）。 */
    private static android.graphics.Bitmap assetBitmap(Context c, String name) {
        android.graphics.Bitmap b = ICONS.get(name);
        if (b != null) return b;
        try {
            java.io.InputStream in = c.getAssets().open("wk/" + name + ".png");
            b = android.graphics.BitmapFactory.decodeStream(in);
            in.close();
            if (b != null) ICONS.put(name, b);
        } catch (Throwable ignore) { }
        return b;
    }

    private static String iconAsset(String path) {
        String e = extOf(path);
        if (isVideoFile(path)) return "format_video";
        if (e.equals("mp3") || e.equals("flac") || e.equals("wav") || e.equals("aac")
                || e.equals("m4a") || e.equals("ogg")) return "format_music";
        if (e.equals("apk")) return "format_app";
        if (e.equals("zip") || e.equals("rar") || e.equals("7z") || e.equals("tar")
                || e.equals("gz") || e.equals("iso")) return "format_compress";
        if (e.equals("jpg") || e.equals("jpeg") || e.equals("png") || e.equals("gif")
                || e.equals("webp") || e.equals("bmp")) return "format_picture";
        return "format_other";
    }

    private static String baseName(String path) {
        if (path == null) return "";
        int sl = path.lastIndexOf('/');
        return sl >= 0 ? path.substring(sl + 1) : path;
    }

    private static String dirOf(String path) {
        if (path == null) return "";
        int sl = path.lastIndexOf('/');
        return sl > 0 ? path.substring(0, sl) : "";
    }

    private static String extOf(String path) {
        String nm = baseName(path);
        int d = nm.lastIndexOf('.');
        return d >= 0 ? nm.substring(d + 1).toLowerCase() : "";
    }

    private static boolean isVideoFile(String path) {
        String e = extOf(path);
        return e.equals("mp4") || e.equals("mkv") || e.equals("avi") || e.equals("mov")
                || e.equals("ts") || e.equals("webm") || e.equals("wmv") || e.equals("flv")
                || e.equals("rmvb") || e.equals("m4v") || e.equals("mpg") || e.equals("mpeg");
    }

    private static int iconColor(String path) {
        String e = extOf(path);
        if (isVideoFile(path)) return 0xFF6C63E0;
        if (e.equals("txt") || e.equals("nfo") || e.equals("md") || e.equals("log")) return 0xFF3FA1F2;
        if (e.equals("url") || e.equals("html") || e.equals("htm")) return 0xFFE5484D;
        if (e.equals("jpg") || e.equals("jpeg") || e.equals("png") || e.equals("gif")
                || e.equals("webp") || e.equals("bmp")) return 0xFF34A853;
        if (e.equals("srt") || e.equals("ass") || e.equals("ssa") || e.equals("sub") || e.equals("vtt")) return 0xFFE8A33D;
        if (e.equals("zip") || e.equals("rar") || e.equals("7z") || e.equals("tar") || e.equals("gz")) return 0xFF8A6E4B;
        if (e.equals("torrent")) return 0xFF4B7BC4;
        return 0xFF5C6C86;
    }

    private static String iconText(String path) {
        String e = extOf(path);
        if (isVideoFile(path)) return "▶";
        if (e.equals("txt") || e.equals("nfo") || e.equals("md") || e.equals("log")) return "TXT";
        if (e.equals("url") || e.equals("html") || e.equals("htm")) return "URL";
        if (e.equals("jpg") || e.equals("jpeg") || e.equals("png") || e.equals("gif")
                || e.equals("webp") || e.equals("bmp")) return "IMG";
        if (e.equals("srt") || e.equals("ass") || e.equals("ssa") || e.equals("sub") || e.equals("vtt")) return "SRT";
        if (e.equals("zip") || e.equals("rar") || e.equals("7z") || e.equals("tar") || e.equals("gz")) return "ZIP";
        if (e.length() >= 2) return e.substring(0, Math.min(3, e.length())).toUpperCase();
        return "FILE";
    }

    private static long sumAll(java.util.List<MagnetPreview.Item> files) {
        long t = 0;
        for (MagnetPreview.Item it : files) t += it.size;
        return t;
    }

    private static void startMagnet(final Activity act, String magnet) {
        startMagnet(act, magnet, TaskSelection.all());
    }

    private static void startMagnet(final Activity act, String magnet, TaskSelection selection) {
        magnet = normalizeMagnet(magnet);
        if (magnet == null) {
            toast(act, "需要 magnet 链接或 40 位 infohash");
            return;
        }
        // 每个任务同一套流程（解析→选路→下载），各自独立的 LiveTask.Run；不再有全局单槽/排队/并行旁路。
        try {
            LiveTask.Run started = TaskRunner.start(act.getApplicationContext(), magnet, selection);
            if (started == null) {
                toast(act, "任务已存在或参数有误，请核对磁力和文件选择");
                return;
            }
            if (sHudOverlay != null) sHudOverlay.target = started;
            SubmitLog.log("startMagnet " + SubmitLog.shortOf(magnet));
            try {
                Field f = act.getClass().getDeclaredField("editMagnet");
                f.setAccessible(true);
                EditText et = (EditText) f.get(act);
                et.setText(magnet);
            } catch (Throwable ignore) { }
            toast(act, "开始探测线路…");
        } catch (Throwable t) {
            SubmitLog.log("startMagnet ex " + t);
            toast(act, "启动失败: " + t.getClass().getSimpleName());
        }
    }

    private static void askProxy(final Activity act) {
        new AlertDialog.Builder(act)
                .setTitle("关于")
                .setMessage("CoreTools 磁力 " + verName(act) + "\n磁力聚合下载 · 九线路探测")
                .setPositiveButton("好", null)
                .show();
    }


    // ======================= 侧栏 =======================

    private static void openDrawer(final Activity act) {
        final android.view.ViewGroup decor = (android.view.ViewGroup) act.getWindow().getDecorView();
        final FrameLayout overlay = new FrameLayout(act);
        overlay.setLayoutParams(new android.view.ViewGroup.LayoutParams(
                android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT));
        View mask = new View(act);
        mask.setBackgroundColor(0x99000000);
        mask.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { decor.removeView(overlay); }
        });
        overlay.addView(mask, new FrameLayout.LayoutParams(
                android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT));

        LinearLayout panel = new LinearLayout(act);
        panel.setOrientation(LinearLayout.VERTICAL);
        panel.setBackgroundColor(SURFACE);
        panel.setPadding(dp(act, 16), dp(act, 26), dp(act, 16), dp(act, 16));
        FrameLayout.LayoutParams plp = new FrameLayout.LayoutParams(dp(act, 286),
                android.view.ViewGroup.LayoutParams.MATCH_PARENT);
        plp.gravity = Gravity.START;
        overlay.addView(panel, plp);

        panel.addView(label(act, "CoreTools", 18, INK, Typeface.BOLD));
        panel.addView(label(act, "磁力聚合下载 · 九线路", 11, INK2, Typeface.NORMAL));
        panel.addView(spacer(act, 18));

        LinearLayout setRow = drawerRow(act, "设置（通知 / 清理 / 间隔）", "");
        setRow.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                decor.removeView(overlay);
                openSettings(act);
            }
        });
        panel.addView(setRow);
        panel.addView(spacer(act, 12));

        // 主题
        panel.addView(label(act, "外观", 12, INK2, Typeface.BOLD));
        final int cur = themeMode(act);
        String[] tNames = {"跟随系统", "日间模式", "夜间模式"};
        for (int i = 0; i < tNames.length; i++) {
            final int mode = i;
            LinearLayout row = drawerRow(act, tNames[i], cur == mode ? "✓" : "");
            row.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) {
                    decor.removeView(overlay);
                    if (mode != themeMode(act)) setTheme(act, mode);
                    else toast(act, "已经是这个模式了");
                }
            });
            panel.addView(row);
        }

        panel.addView(spacer(act, 14));
        panel.addView(label(act, "关于", 12, INK2, Typeface.BOLD));
        panel.addView(label(act, "版本 " + verName(act), 11, INK2, Typeface.NORMAL));

        overlay.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { decor.removeView(overlay); }
        });
        decor.addView(overlay);
    }

    private static View spacer(Context c, int h) {
        View v = new View(c);
        v.setLayoutParams(new LinearLayout.LayoutParams(
                android.view.ViewGroup.LayoutParams.MATCH_PARENT, dp(c, h)));
        return v;
    }

    private static LinearLayout drawerRow(final Activity act, String text, String badge) {
        LinearLayout row = new LinearLayout(act);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(0, dp(act, 12), 0, dp(act, 12));
        row.addView(label(act, text, 14, INK, Typeface.NORMAL),
                new LinearLayout.LayoutParams(0, android.view.ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        if (badge != null && badge.length() > 0) {
            row.addView(label(act, badge, 13, ACCENT, Typeface.BOLD));
        }
        return row;
    }



    /** 种子选择器解析完会把 magnet 写进 prefs，这里回到前台就自动提交。 */
    /** Android 13+ 要运行时授权，否则前台服务和下载完成通知都看不见。 */
    private static void askNotifyPermission(Activity act) {
        try {
            if (android.os.Build.VERSION.SDK_INT < 33) return;
            if (act.checkSelfPermission("android.permission.POST_NOTIFICATIONS")
                    == android.content.pm.PackageManager.PERMISSION_GRANTED) return;
            android.content.SharedPreferences sp = act.getSharedPreferences("ui", Context.MODE_PRIVATE);
            if (sp.getBoolean("asked_notify", false)) return;
            sp.edit().putBoolean("asked_notify", true).apply();
            act.requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"}, 0x4e01);
        } catch (Throwable ignore) { }
    }

    private static void watchPendingMagnet(final Activity act) {
        final android.os.Handler h = new android.os.Handler(android.os.Looper.getMainLooper());
        final Runnable owner = sRefresh;
        h.postDelayed(new Runnable() {
            public void run() {
                if (owner == null || owner != sRefresh || act.isFinishing() || act.isDestroyed()) return;
                try {
                    android.content.SharedPreferences cfg = act.getSharedPreferences("cfg", Context.MODE_PRIVATE);
                    String m = cfg.getString("pending_magnet", "");
                    if (m != null && m.startsWith("magnet:")) {
                        String idx = cfg.getString("pending_idx", "");
                        int total = cfg.getInt("pending_total", 0);
                        String names = cfg.getString("pending_names", "");
                        cfg.edit().remove("pending_magnet").remove("pending_idx")
                                .remove("pending_total").remove("pending_names").apply();
                        try { startMagnet(act, m, new TaskSelection(idx, total, names)); }
                        catch (IllegalArgumentException bad) { toast(act, "种子文件选择已失效，请重新选择"); }
                    }
                } catch (Throwable ignore) { }
                h.postDelayed(this, 1500L);
            }
        }, 1200L);
    }

    /** 已下载文件概况（私有 downloads + 公共 CoreTools 两处都数一遍）。 */
    /** 最近一次云端清理的结果。 */
    private static String lastCleanText(Context c) {
        try {
            java.io.File f = new java.io.File(c.getFilesDir(), "cleanup.json");
            if (!f.exists()) return "";
            byte[] b = new byte[(int) f.length()];
            java.io.FileInputStream in = new java.io.FileInputStream(f);
            int n = in.read(b);
            in.close();
            if (n <= 0) return "";
            org.json.JSONObject o = new org.json.JSONObject(new String(b, 0, n, "UTF-8"));
            long ts = o.optLong("ts", 0);
            if (ts == 0) return "";
            String when = android.text.format.DateFormat.format("MM-dd HH:mm", ts).toString();
            return "上次云端清理：" + when
                    + " · pikpak " + o.optInt("pikpak", 0)
                    + " · terabox " + o.optInt("terabox", 0)
                    + " · torbox " + o.optInt("torbox", 0)
                    + (o.optInt("purged", 0) > 0 ? " · 清回收站 " + o.optInt("purged") : "");
        } catch (Throwable t) { return ""; }
    }

    private static String downloadSummary(Activity act) {
        try {
            int n = 0;
            long sz = 0;
            for (JSONObject row : TaskStore.list(act)) {
                if (row.optString("uri", "").isEmpty() || row.has("failed")) continue;
                n++;
                sz += row.optLong("size", 0);
            }
            return "历史中的已保存文件：" + n + " 个 · " + human(sz) + "\n打开 Download/" + PubMove.SUB;
        } catch (Throwable t) { return "读取下载目录失败"; }
    }

    private static void confirmDeletion(final Activity act, final boolean withFiles) {
        if (deleting) { toast(act, "正在处理上一次删除"); return; }
        if (sPicked.isEmpty()) { toast(act, "先勾选要删的条目"); return; }
        final java.util.Set<String> targets = new java.util.LinkedHashSet<>(sPicked);
        final Context app = act.getApplicationContext();
        new AlertDialog.Builder(act)
                .setTitle((withFiles ? "删除 " : "仅移除 ") + targets.size() + " 条记录？")
                .setMessage(withFiles ? "同时删除对应的本地文件（不可恢复）。文件删除失败将保留记录。"
                        : "只删列表记录，保留已下载文件。记录不可恢复。")
                .setPositiveButton(withFiles ? "删除" : "仅删记录", new android.content.DialogInterface.OnClickListener() {
                    public void onClick(android.content.DialogInterface d, int w) {
                        if (deleting) return;
                        deleting = true;
                        sPicked.clear();
                        sMulti = false;
                        toast(app, "正在处理 " + targets.size() + " 条记录…");
                        requestRefresh();
                        new Thread(new Runnable() {
                            public void run() {
                                String message;
                                try { message = TaskStore.deleteSelected(app, targets, withFiles).summary(withFiles); }
                                catch (Exception e) { message = "删除中断，请核对文件和记录：" + e.getClass().getSimpleName(); }
                                final String result = message;
                                UI_H.post(new Runnable() { public void run() {
                                    deleting = false;
                                    requestRefresh();
                                    Toast.makeText(app, result, Toast.LENGTH_LONG).show();
                                }});
                            }
                        }, "ui-del").start();
                    }
                }).setNegativeButton("取消", null).show();
    }

    private static void openPubFolder(Activity act) {
        try {
            android.content.Intent it = new android.content.Intent(android.content.Intent.ACTION_VIEW);
            it.setDataAndType(android.net.Uri.parse(
                    "content://com.android.externalstorage.documents/document/primary%3ADownload%2FCoreTools"),
                    "vnd.android.document/directory");
            it.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
            act.startActivity(it);
        } catch (Throwable t) { toast(act, "没有文件管理器能打开该目录"); }
    }

    /** 按显示名在 MediaStore Downloads 里重查 uri（旧 uri 失效时用）。 */
    private static String findDownloadUri(Activity act, String name) {
        if (name == null || name.length() == 0) return null;
        android.database.Cursor c = null;
        try {
            android.net.Uri col = android.provider.MediaStore.Downloads.EXTERNAL_CONTENT_URI;
            c = act.getContentResolver().query(col,
                    new String[]{android.provider.MediaStore.Downloads._ID},
                    android.provider.MediaStore.Downloads.DISPLAY_NAME + "=?",
                    new String[]{name}, null);
            if (c != null && c.moveToFirst()) {
                return android.content.ContentUris.withAppendedId(col, c.getLong(0)).toString();
            }
        } catch (Throwable ignore) { } finally {
            if (c != null) try { c.close(); } catch (Throwable ignore) { }
        }
        return null;
    }

    /** 失效的 MediaStore 行：对磁盘上的文件重新 scan 拿到新 uri，再 ACTION_VIEW。 */
    private static void scanAndOpen(final Activity act, final java.io.File f, final String name) {
        try {
            android.media.MediaScannerConnection.scanFile(act,
                    new String[]{f.getAbsolutePath()}, new String[]{mimeOf(name)},
                    new android.media.MediaScannerConnection.OnScanCompletedListener() {
                        public void onScanCompleted(String path, final android.net.Uri uri) {
                            if (uri == null) { toast(act, "扫描失败，打不开该文件"); return; }
                            act.runOnUiThread(new Runnable() {
                                public void run() {
                                    try {
                                        android.content.Intent it = new android.content.Intent(android.content.Intent.ACTION_VIEW);
                                        it.setDataAndType(uri, mimeOf(name));
                                        it.addFlags(android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION
                                                | android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
                                        act.startActivity(it);
                                    } catch (Throwable t) { toast(act, "没有能打开该文件的应用"); }
                                }
                            });
                        }
                    });
        } catch (Throwable t) { toast(act, "扫描失败"); }
    }

    private static void openTask(Activity act, String uri, String name) {
        try {
            if (uri == null || uri.length() == 0) { toast(act, "没有可打开的文件地址"); return; }
            // 旧记录里的 content://media/external/downloads/<id> 可能已失效（MediaStore 行被删/变），
            // 直接 ACTION_VIEW 播放器拿不到就秒退 → 表现为“点了打不开”。先验活，失效就按文件名回查新 uri。
            SubmitLog.log("openTask uri=" + (uri == null ? "null" : uri.substring(0, Math.min(70, uri.length()))) + " name=" + name);
            if (uri.startsWith("content://")) {
                boolean alive = false;
                android.database.Cursor cur = null;
                try {
                    cur = act.getContentResolver().query(android.net.Uri.parse(uri), new String[]{"_id"}, null, null, null);
                    alive = cur != null && cur.moveToFirst();
                } catch (Throwable ignore) { } finally {
                    if (cur != null) try { cur.close(); } catch (Throwable ignore) { }
                }
                if (!alive) {
                    // 旧 MediaStore 行没了：先看文件还在不在 Download/CoreTools/<name>，在就重新扫描登记再打开
                    java.io.File f = new java.io.File(new java.io.File(
                            android.os.Environment.getExternalStoragePublicDirectory(
                                    android.os.Environment.DIRECTORY_DOWNLOADS), "CoreTools"), name);
                    if (f.exists() && f.length() > 0) { scanAndOpen(act, f, name); return; }
                    String nu = findDownloadUri(act, name);
                    if (nu != null) uri = nu;
                    else { toast(act, "文件记录已失效，MediaStore 里也没找到"); return; }
                }
            }
            android.content.Intent it = new android.content.Intent(android.content.Intent.ACTION_VIEW);
            it.setDataAndType(android.net.Uri.parse(uri), mimeOf(name));
            it.addFlags(android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION
                    | android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
            act.startActivity(it);
        } catch (Throwable t) { toast(act, "没有能打开该文件的应用"); }
    }

    private static String mimeOf(String name) {
        String n = name == null ? "" : name.toLowerCase();
        if (n.endsWith(".mp4")) return "video/mp4";
        if (n.endsWith(".mkv")) return "video/x-matroska";
        if (n.endsWith(".mp3")) return "audio/mpeg";
        if (n.endsWith(".wmv")) return "video/x-ms-wmv";
        if (n.endsWith(".mpeg") || n.endsWith(".mpg")) return "video/mpeg";
        if (n.endsWith(".avi")) return "video/x-msvideo";
        if (n.endsWith(".flv")) return "video/x-flv";
        if (n.endsWith(".ts")) return "video/mp2t";
        if (n.endsWith(".m4v")) return "video/mp4";
        if (n.endsWith(".mov")) return "video/quicktime";
        if (n.endsWith(".webm")) return "video/webm";
        if (n.endsWith(".jpg") || n.endsWith(".jpeg")) return "image/jpeg";
        if (n.endsWith(".png")) return "image/png";
        if (n.endsWith(".pdf")) return "application/pdf";
        return "*/*";
    }

    private static String human(long b) {
        if (b >= 1L << 30) return String.format("%.2f GB", b / 1073741824.0);
        if (b >= 1L << 20) return String.format("%.1f MB", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + " KB";
        return b + " B";
    }

    /** 接受 magnet 链接、纯 40 位 hex infohash、32 位 base32 infohash。 */
    private static String normalizeMagnet(String s) {
        if (s == null) return null;
        String t = s.trim();
        if (t.startsWith("magnet:")) return t;
        if (t.matches("[0-9a-fA-F]{40}")) return "magnet:?xt=urn:btih:" + t.toLowerCase();
        if (t.matches("[A-Za-z2-7]{32}")) return "magnet:?xt=urn:btih:" + t;
        return null;
    }

    /** 线路卡片点一下：说人话解释这条线路当前状态。 */
    private static void lineDetail(Activity act, String line) {
        java.util.Map<String, String> hs = poolStatus(act);
        String st = hs.get(line);
        StringBuilder sb = new StringBuilder();
        if (st == null) {
            sb.append("这条线路没有账号池，靠直连/第三方，能不能下取决于种子热度。");
        } else {
            sb.append("体检结果：").append(st).append('\n');
            int n = okOf(st), raw = rawOf(st), dead = deadOf(st);
            sb.append("可用 ").append(n).append(" / 共 ").append(raw).append("，失效 ").append(dead).append('\n');
        }
        if ("cilizhai".equals(line)) {
            long okAt = act.getSharedPreferences("poolmaint", Context.MODE_PRIVATE).getLong("clz_ok_at", 0);
            if (okAt == 0) sb.append("\n还没有验证记录，建议去账号页登录获取 token。");
            else sb.append("\n上次验证有效：").append(android.text.format.DateFormat.format("MM-dd HH:mm", okAt));
            sb.append("\nToken 只能手动登录网页获取，无法自动续期。");
        }
        if ("pikpak".equals(line)) sb.append("\n提示：补号走了网页验证；失败会自动重试，达标（可用≥目标）就不再补。");
        if ("bt".equals(line)) sb.append("\n提示：本地 BT 需要支持 UDP 的 SOCKS5 代理，否则连不上 peer。");
        if ("terabox".equals(line)) sb.append("\n提示：云端按勾选只离线选中文件（selected_idx），清理时会真删。");
        new AlertDialog.Builder(act).setTitle(line).setMessage(sb.toString())
                .setPositiveButton("好", null)
                .setNeutralButton("管理账号", new android.content.DialogInterface.OnClickListener() {
                    public void onClick(android.content.DialogInterface d, int w) { showLineAccounts(act, line); }
                })
                .show();
    }

    /** 真实网络状态：Wi-Fi/移动 + VPN + 代理。 */
    /** 代理端口探测缓存：spec, 上次探测时间, 结果（0 未知 / 1 通 / -1 不通）。 */
    private static volatile String sPxSpec = "";
    private static volatile long sPxAt;
    private static volatile int sPxState;

    /** 本地代理是否真的能连上（TCP 握手，900ms 超时），结果缓存 60 秒。 */
    static boolean proxyAlive(final Context c) {
        String spec = c.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "").trim();
        if (spec.length() == 0) return true;
        long now = System.currentTimeMillis();
        if (!spec.equals(sPxSpec) || now - sPxAt > 20000) {
            sPxSpec = spec; sPxAt = now; sPxState = 0;
            new Thread(new Runnable() {
                public void run() {
                    int st = -1;
                    try {
                        String[] p = spec.split(":");
                        java.net.Proxy px = new java.net.Proxy(java.net.Proxy.Type.HTTP,
                                new java.net.InetSocketAddress(p[0], Integer.parseInt(p[1].trim())));
                        java.net.HttpURLConnection conn = (java.net.HttpURLConnection)
                                new java.net.URL("http://cp.cloudflare.com/generate_204").openConnection(px);
                        conn.setConnectTimeout(3500);
                        conn.setReadTimeout(3500);
                        conn.setRequestProperty("Connection", "close");
                        int code = conn.getResponseCode();
                        st = (code == 204 || code == 200) ? 1 : -1;
                        try { conn.disconnect(); } catch (Throwable ignore) { }
                    } catch (Throwable ignore) { }
                    sPxState = st;
                }
            }, "px-probe").start();
        }
        return sPxState >= 0;
    }

    /** 「我的」页本地 BT 通道那行文案。 */
    private static String btPxText(Context c) {
        return Settings.btProxy(c) ? "本地 BT：走代理（DHT/UDP tracker 不可用）"
                                   : "本地 BT：直连（DHT 可用，点此改走代理）";
    }

    /** 「我的」页那行代理状态文案。 */
    private static String proxyLine(Context c) {
        String p = c.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "").trim();
        if (p.length() == 0) return "代理：直连（本地 BT 也直连）";
        return "代理：" + p + (proxyAlive(c) ? " · 连通" : " · 不通，检查节点后点此重测");
    }

    /** 精简状态：网络类型 + 代理是否可用（长串技术细节不往界面上堆）。 */
    private static String shortStatus(Context c) {
        String s = "";
        try { s = netSummary(c); } catch (Throwable ignore) { }
        String net = "离线";
        if (s.contains("WiFi")) net = "WiFi";
        else if (s.contains("移动数据")) net = "移动数据";
        boolean hasProxy = s.contains("代理");
        if (!hasProxy) return net + " · 直连";
        return net + (s.contains("不通") ? " · 代理未连" : " · 代理就绪");
    }

    private static String netSummary(Context c) {
        StringBuilder sb = new StringBuilder();
        // 用 NetBind 的实际出口：系统默认网络可能是移动数据，
        // 即使 WiFi 图标亮着。这里显示的是 socket 真正会用的那条。
        sb.append(NetBind.describe(c));
        boolean vpn = false;
        try {
            android.net.ConnectivityManager cm = (android.net.ConnectivityManager)
                    c.getSystemService(Context.CONNECTIVITY_SERVICE);
            android.net.Network n = cm.getActiveNetwork();
            android.net.NetworkCapabilities cap = cm.getNetworkCapabilities(n);
            if (cap != null && cap.hasTransport(android.net.NetworkCapabilities.TRANSPORT_VPN)) {
                sb.append(" + VPN");
                vpn = true;
            }
        } catch (Throwable ignore) { }
        // 实测：VPN 开着时 BT 只能 0.7~2MB/s，关掉立刻 10~20MB/s。
        // libtorrent 上游规定配了代理 DHT 的 UDP 必定走代理，settings_pack 绕不过去，
        // 所以只能靠提示让用户自己关。
        if (vpn && LiveTask.running && "bt".equalsIgnoreCase(LiveTask.lineOrLast())) {
            sb.append(" · ⚠ BT 走 VPN 会限速，关掉可提速 5~10 倍");
        }
        String proxy = c.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "").trim();
        if (proxy.length() == 0) {
            sb.append(" · 直连");
        } else {
            sb.append(" · 代理 ").append(proxy);
            if (!proxyAlive(c)) sb.append(" 不通");
        }
        if (Settings.onlyWifi(c)) sb.append(" · 仅WiFi");
        return sb.toString();
    }

    /** 列出这条线路在 files 里的账号，可以单个拉黑。 */
    private static void showLineAccounts(final Activity act, final String line) {
        final java.util.List<String[]> rows = new java.util.ArrayList<String[]>();
        try {
            java.io.File f = new java.io.File(new java.io.File(act.getFilesDir(), "accounts"),
                    line + "_accounts.jsonl");
            if (f.exists()) {
                java.io.BufferedReader br = new java.io.BufferedReader(
                        new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                String s2;
                while ((s2 = br.readLine()) != null) {
                    if (s2.trim().length() == 0) continue;
                    String key = "";
                    try {
                        org.json.JSONObject o = new org.json.JSONObject(s2);
                        key = o.optString("email", o.optString("token", ""));
                    } catch (Throwable ignore) { }
                    if (key.length() == 0) continue;
                    String show = key;
                    int at = key.indexOf('@');
                    if (at > 3) show = key.substring(0, 3) + "…" + key.substring(at);
                    else if (key.length() > 10) show = key.substring(0, 6) + "…";
                    rows.add(new String[]{show, key});
                }
                br.close();
            }
        } catch (Throwable ignore) { }
        if (rows.isEmpty()) {
            new AlertDialog.Builder(act).setTitle(line)
                    .setMessage("本地没有可管理的账号记录（内置账号无法单独操作，可用「清空全部黑名单」）")
                    .setPositiveButton("好", null).show();
            return;
        }
        final String[] labels = new String[rows.size()];
        for (int i = 0; i < rows.size(); i++) labels[i] = rows.get(i)[0] + "   （点一下拉黑）";
        new AlertDialog.Builder(act).setTitle(line + " · " + rows.size() + " 个账号")
                .setItems(labels, new android.content.DialogInterface.OnClickListener() {
                    public void onClick(android.content.DialogInterface d, int idx) {
                        final String key = rows.get(idx)[1];
                        new AlertDialog.Builder(act).setTitle("拉黑这个账号？")
                                .setMessage(rows.get(idx)[0] + "\n下一轮体检起不再请求它（可随时清空黑名单恢复）")
                                .setPositiveButton("拉黑", new android.content.DialogInterface.OnClickListener() {
                                    public void onClick(android.content.DialogInterface dd, int ww) {
                                        try {
                                            java.io.File df = new java.io.File(
                                                    new java.io.File(act.getFilesDir(), "accounts"),
                                                    "denylist_" + line + ".jsonl");
                                            java.io.FileOutputStream fo = new java.io.FileOutputStream(df, true);
                                            org.json.JSONObject o = new org.json.JSONObject();
                                            o.put("email", key);
                                            o.put("ts", System.currentTimeMillis());
                                            fo.write((o.toString() + "\n").getBytes("UTF-8"));
                                            fo.flush(); fo.close();
                                            toast(act, "已拉黑，下一轮生效");
                                        } catch (Throwable t) { toast(act, "拉黑失败"); }
                                    }
                                })
                                .setNegativeButton("算了", null).show();
                    }
                })
                .setNegativeButton("关闭", null).show();
    }

    private static String featureList() {
        return "【下载】\n"
                + "· 磁力 / infohash / .torrent 添加：可用\n"
                + "· 九线路并行探测自动选路：可用\n"
                + "· 种子文件按勾选交给云端（terabox selected_idx）：可用\n"
                + "· 本地 BT 只下选中文件：需要 tracker 可达或支持 UDP 的代理（时好时坏）\n"
                + "· 磁力先预览再选：同上，预览失败可以点重试\n"
                + "· 云端 pikpak 选文件：受平台风控限制，多数时候提交被拒\n"
                + "· 下载进度通知 / 完成通知：可用\n"
                + "· 已完成列表：打开文件 / 删除文件 / 移除记录：可用\n\n"
                + "【账号池】\n"
                + "· 五线路自动体检 + 补号（后台闹钟）：可用\n"
                + "· 黑名单查看 / 单条清空 / 全部清空：可用\n"
                + "· 账号池备份 / 恢复（含黑名单、下载记录）：可用\n"
                + "· 磁力宅 token：需手动登录获取（无法自动续期）\n"
                + "· pikpak：自动补号（失败同轮重试一次）\n\n"
                + "【其它】\n"
                + "· 夜间 / 日间 / 跟随系统主题：可用\n"
                + "· 代理测试 / 一键诊断 / 体检报告 / 体检历史：可用\n"
                + "· 云端清理（真删除 + 清回收站）：可用\n"
                + "· 仅 Wi-Fi 下载：可用\n\n";
    }

    private static int totalOk(java.util.Map<String, String> hs) {
        int n = 0;
        for (java.util.Map.Entry<String, String> e : hs.entrySet()) {
            if (e.getKey().startsWith("_")) continue;
            n += okOf(e.getValue());
        }
        return n;
    }

    private static int denyCount(Context c, String line) {
        try {
            java.io.File f = new java.io.File(new java.io.File(c.getFilesDir(), "accounts"),
                    "denylist_" + line + ".jsonl");
            if (!f.exists()) return 0;
            int n = 0;
            java.io.BufferedReader br = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
            while (br.readLine() != null) n++;
            br.close();
            return n;
        } catch (Throwable t) { return 0; }
    }

    private static void clearDeny(Context c, String line) {
        try {
            new java.io.File(new java.io.File(c.getFilesDir(), "accounts"),
                    "denylist_" + line + ".jsonl").delete();
        } catch (Throwable ignore) { }
    }

    /** poolstatus 的 "ok|target|total|dead" 里取 dead。 */
    private static int deadOf(String v) {
        try {
            String[] p = v.split("\\|");
            return p.length >= 4 ? Integer.parseInt(p[3].trim()) : 0;
        } catch (Throwable t) { return 0; }
    }

    private static String verName(Context c) {
        try {
            return c.getPackageManager().getPackageInfo(c.getPackageName(), 0).versionName;
        } catch (Throwable t) { return ""; }
    }

    private static void toast(Context c, String s) {
        Toast.makeText(c, s, Toast.LENGTH_SHORT).show();
    }


    // ======================= 设置 =======================

    /** 首次进入引导：提示用自己手机号注册磁力宅免费号并去登录（只弹一次，登录过自动跳过）。 */
    private static void maybeOnboard(final Activity act) {
        try {
            android.content.SharedPreferences sp = act.getSharedPreferences("ui", Context.MODE_PRIVATE);
            if (sp.getBoolean("onboard_done", false)) return;
            try {
                java.io.File f = new java.io.File(act.getFilesDir(), "accounts/cilizhai_accounts.jsonl");
                if (f.exists() && f.length() > 20) {
                    sp.edit().putBoolean("onboard_done", true).apply();
                    return;
                }
            } catch (Throwable ignore) { }
            sp.edit().putBoolean("onboard_done", true)
                    .putLong("onboard_shown_at", System.currentTimeMillis()).apply();

            LinearLayout col = new LinearLayout(act);
            col.setOrientation(LinearLayout.VERTICAL);
            col.setPadding(dp(act, 22), dp(act, 20), dp(act, 22), dp(act, 8));
            col.addView(label(act, "先登录磁力宅", 20, INK, Typeface.BOLD));
            col.addView(spacer(act, 10));
            TextView m1 = label(act, "用你自己的手机号注册一个免费账号登录即可（免费号就够用，不用充值）。",
                    14, INK, Typeface.NORMAL);
            m1.setLineSpacing(dp(act, 3), 1f);
            col.addView(m1);
            col.addView(spacer(act, 8));
            TextView m2 = label(act, "磁力宅是磁流的云端转存线路，登录之后这条线路才能用；不登录也能用其它线路。",
                    12, INK2, Typeface.NORMAL);
            m2.setLineSpacing(dp(act, 2), 1f);
            col.addView(m2);

            final AlertDialog dlg = new AlertDialog.Builder(act)
                    .setView(col)
                    .setPositiveButton("去磁力宅登录", new android.content.DialogInterface.OnClickListener() {
                        public void onClick(android.content.DialogInterface d, int w) {
                            try {
                                android.content.Intent it = new android.content.Intent();
                                it.setClassName(act, "com.coretools.magnet.CilizhaiLoginActivity");
                                act.startActivity(it);
                            } catch (Throwable t) { toast(act, "打不开登录页: " + t); }
                        }
                    })
                    .setNegativeButton("以后再说", null)
                    .create();
            dlg.show();
            try {
                android.view.Window w = dlg.getWindow();
                if (w != null) w.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(BG));
            } catch (Throwable ignore) { }
        } catch (Throwable ignore) { }
    }

    /** 磁力宅 token 失效检测：失效就在软件里直接弹窗，点一下去重新登录（半小时最多弹一次）。 */
    private static void checkCilizhaiToken(final Activity act) {
        try {
            final android.content.SharedPreferences sp = act.getSharedPreferences("ui", Context.MODE_PRIVATE);
            if (System.currentTimeMillis() - sp.getLong("clz_prompt_at", 0L) < 30 * 60 * 1000L) return;
            // 刚弹过“首次引导”就别马上再弹“token 失效”：新号还没登录过，不是失效
            if (System.currentTimeMillis() - sp.getLong("onboard_shown_at", 0L) < 30 * 60 * 1000L) return;
            sp.edit().putLong("clz_prompt_at", System.currentTimeMillis()).apply();
            new Thread(new Runnable() {
                public void run() {
                    boolean bad = false;
                    try {
                        java.io.File f = new java.io.File(act.getFilesDir(), "accounts/cilizhai_accounts.jsonl");
                        String tok = "";
                        if (f.exists()) {
                            java.io.BufferedReader br = new java.io.BufferedReader(
                                    new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
                            String ln;
                            while ((ln = br.readLine()) != null) {
                                if (ln.trim().length() == 0) continue;
                                String t = new org.json.JSONObject(ln).optString("token", "");
                                if (t.length() > 8) { tok = t; break; }
                            }
                            br.close();
                        }
                        if (tok.length() < 8) {
                            // 从没登录过 → 属于“未登录”，不是“token 失效”，交给首次引导，不再弹失效框
                            bad = false;
                        } else {
                            Class<?> c = Class.forName("com.coretools.magnet.line.CilizhaiEngine");
                            Object eng = c.getConstructor(java.net.Proxy.class).newInstance(new Object[]{null});
                            java.util.Map<String, String> cred = new java.util.LinkedHashMap<String, String>();
                            cred.put("token", tok);
                            c.getMethod("setCredential", java.util.Map.class).invoke(eng, cred);
                            Object p = c.getMethod("probe", String.class).invoke(eng, new Object[]{null});
                            String d = String.valueOf(p.getClass().getField("detail").get(p));
                            bad = !(d.contains("有效") || d.contains("空间"));
                        }
                    } catch (Throwable ignore) { }
                    if (!bad) return;
                    act.runOnUiThread(new Runnable() {
                        public void run() {
                            try {
                                new AlertDialog.Builder(act)
                                        .setTitle("磁力宅登录已失效")
                                        .setMessage("磁力宅 token 失效了，需要重新登录。\n用自己手机号注册/登录一个免费号即可，登录后磁力宅线路会自动恢复。")
                                        .setPositiveButton("重新登录", new android.content.DialogInterface.OnClickListener() {
                                            public void onClick(android.content.DialogInterface d, int w) {
                                                try {
                                                    android.content.Intent it = new android.content.Intent();
                                                    it.setClassName(act, "com.coretools.magnet.CilizhaiLoginActivity");
                                                    act.startActivity(it);
                                                } catch (Throwable t) { toast(act, "打不开登录页: " + t); }
                                            }
                                        })
                                        .setNegativeButton("稍后", null)
                                        .show();
                            } catch (Throwable ignore) { }
                        }
                    });
                }
            }, "clz-token-check").start();
        } catch (Throwable ignore) { }
    }

    private static void openSettings(final Activity act) {
        final Context c = act.getApplicationContext();
        ScrollView sc = new ScrollView(act);
        LinearLayout col = new LinearLayout(act);
        col.setOrientation(LinearLayout.VERTICAL);
        col.setPadding(dp(act, 18), dp(act, 16), dp(act, 18), dp(act, 12));
        sc.addView(col);

        col.addView(label(act, "通知与清理", 12, INK2, Typeface.BOLD));
        col.addView(spacer(act, 6));

        final android.widget.CheckBox notify = settingSwitch(act, "下载完成通知", Settings.notifyDone(c));
        notify.setOnCheckedChangeListener(new android.widget.CompoundButton.OnCheckedChangeListener() {
            public void onCheckedChanged(android.widget.CompoundButton b, boolean v) { Settings.setNotifyDone(c, v); }
        });
        col.addView(settingCard(act, notify));
        col.addView(spacer(act, 8));

        final android.widget.CheckBox clean = settingSwitch(act,
                "每轮维护后自动清理云端（真删 + 清回收站）", Settings.autoClean(c));
        clean.setOnCheckedChangeListener(new android.widget.CompoundButton.OnCheckedChangeListener() {
            public void onCheckedChanged(android.widget.CompoundButton b, boolean v) { Settings.setAutoClean(c, v); }
        });
        col.addView(settingCard(act, clean));
        col.addView(spacer(act, 14));

        col.addView(label(act, "下载", 12, INK2, Typeface.BOLD));
        col.addView(spacer(act, 6));

        final android.widget.CheckBox wifiOnly = settingSwitch(act,
                "仅 Wi-Fi 下载（移动网络不开始下载）", Settings.onlyWifi(c));
        wifiOnly.setOnCheckedChangeListener(new android.widget.CompoundButton.OnCheckedChangeListener() {
            public void onCheckedChanged(android.widget.CompoundButton b, boolean v) { Settings.setOnlyWifi(c, v); }
        });
        col.addView(settingCard(act, wifiOnly));
        col.addView(spacer(act, 14));

        col.addView(label(act, "账号", 12, INK2, Typeface.BOLD));
        col.addView(spacer(act, 6));

        final android.widget.CheckBox refill = settingSwitch(act,
                "自动补号（关掉只体检，不注册新号）", Settings.autoRefill(c));
        refill.setOnCheckedChangeListener(new android.widget.CompoundButton.OnCheckedChangeListener() {
            public void onCheckedChanged(android.widget.CompoundButton b, boolean v) { Settings.setAutoRefill(c, v); }
        });
        col.addView(settingCard(act, refill));
        col.addView(spacer(act, 8));

        final TextView interval = settingLine(act, "后台巡检间隔：" + Settings.intervalMin(c) + " 分钟");
        interval.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                int cur = Settings.intervalMin(c);
                int next = cur == 10 ? 15 : cur == 15 ? 30 : 10;
                Settings.setIntervalMin(c, next);
                interval.setText("后台巡检间隔：" + next + " 分钟");
                try { PoolAlarm.schedule(act); } catch (Throwable ignore) { }
                toast(act, "已改为 " + next + " 分钟，重新排闹钟");
            }
        });
        col.addView(settingCard(act, interval));
        col.addView(spacer(act, 8));

        final TextView pkTarget = settingLine(act, "pikpak 目标账号数：" + Settings.pikpakTarget(c) + " 个");
        pkTarget.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                int cur = Settings.pikpakTarget(c);
                int next = cur >= 8 ? 2 : cur + 1;
                Settings.setPikpakTarget(c, next);
                pkTarget.setText("pikpak 目标账号数：" + next + " 个");
                toast(act, "已改为 " + next + " 个（风控严时调小些更稳）");
            }
        });
        col.addView(settingCard(act, pkTarget));
        col.addView(spacer(act, 16));

        col.addView(label(act, "工具", 12, INK2, Typeface.BOLD));
        col.addView(spacer(act, 6));

        TextView testBtn = settingLine(act, "代理连通性测试");
        testBtn.setTextColor(ACCENT);
        testBtn.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                toast(act, "正在测试…");
                new Thread(new Runnable() {
                    public void run() {
                        final String r = Tools.testProxy(c);
                        act.runOnUiThread(new Runnable() {
                            public void run() {
                                new AlertDialog.Builder(act).setTitle("代理测试").setMessage(r)
                                        .setPositiveButton("好", null).show();
                            }
                        });
                    }
                }, "proxy-test").start();
            }
        });
        col.addView(settingCard(act, testBtn));
        col.addView(spacer(act, 8));

        TextView logBtn = settingLine(act, "导出诊断日志");
        logBtn.setTextColor(ACCENT);
        logBtn.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                toast(act, "正在导出…");
                new Thread(new Runnable() {
                    public void run() {
                        final String path = Tools.exportLogs(c);
                        act.runOnUiThread(new Runnable() {
                            public void run() {
                                new AlertDialog.Builder(act).setTitle("已导出").setMessage(path)
                                        .setPositiveButton("好", null).show();
                            }
                        });
                    }
                }, "export-log").start();
            }
        });
        col.addView(settingCard(act, logBtn));

        col.addView(spacer(act, 16));
        String proxyNow = act.getSharedPreferences("cfg", Context.MODE_PRIVATE).getString("proxy", "");
        col.addView(label(act, "BT 代理：" + (proxyNow.length() == 0 ? "未配置（本地 BT 与磁力预览需要 SOCKS5）"
                        : proxyNow + "（按 SOCKS5 使用）"),
                11, INK2, Typeface.NORMAL));
        col.addView(label(act, "说明：同时任务数、保存目录由下载引擎固定（3 / App 私有 download 目录），界面上不可改。",
                11, INK2, Typeface.NORMAL));

        final AlertDialog dlg = new AlertDialog.Builder(act).setTitle("设置").setView(sc)
                .setPositiveButton("关闭", null).create();
        dlg.show();
        try {
            android.view.Window w = dlg.getWindow();
            if (w != null) {
                w.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(BG));
                // 标题/按钮文字随主题（否则切夜景后标题黑字压在深色底上看不清）
                int tid = act.getResources().getIdentifier("alertTitle", "id", "android");
                android.view.View tv = tid > 0 ? dlg.findViewById(tid) : null;
                if (tv instanceof TextView) ((TextView) tv).setTextColor(INK);
            }
        } catch (Throwable ignore) { }
    }

    private static android.widget.CheckBox settingSwitch(Activity act, String text, boolean on) {
        android.widget.CheckBox b = new android.widget.CheckBox(act);
        b.setText(text);
        b.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, 14);
        b.setTextColor(INK);
        b.setChecked(on);
        b.setPadding(dp(act, 4), dp(act, 10), dp(act, 4), dp(act, 10));
        return b;
    }

    private static View settingCard(Activity act, View child) {
        LinearLayout box = new LinearLayout(act);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setBackground(round(CARD, 14, LINE));
        box.setPadding(dp(act, 10), dp(act, 2), dp(act, 10), dp(act, 2));
        box.addView(child);
        return box;
    }

    private static TextView settingLine(Activity act, String text) {
        TextView tv = label(act, text, 14, INK, Typeface.NORMAL);
        tv.setPadding(dp(act, 4), dp(act, 12), dp(act, 4), dp(act, 12));
        return tv;
    }

    // ======================= 底部 tab =======================

    /** 回到前台（例如从磁力宅登录页回来）时刷新账号页，避免还显示「无 Token」。 */
    public static void onResumeRefresh(final Activity act) {
        try {
            final View[] pg = sPages;
            if (pg == null || pg.length < 2 || pg[1] == null) return;
            View fresh = buildAccounts(act);
            ViewGroup fp = (ViewGroup) pg[1].getParent();
            if (fp == null) return;
            int pos = fp.indexOfChild(pg[1]);
            fp.removeViewAt(pos);
            fp.addView(fresh, pos);
            pg[1] = fresh;
            fresh.setVisibility(sCurTab == 1 ? View.VISIBLE : View.GONE);
        } catch (Throwable ignore) { }
    }

    private static View tab(final Activity act, String icon, String text,
                            final List<LinearLayout> all, final int idx,
                            final String[] names, final View[] pages, final TextView title) {
        LinearLayout v = new LinearLayout(act);
        v.setOrientation(LinearLayout.VERTICAL);
        v.setGravity(Gravity.CENTER);
        v.setPadding(0, dp(act, 5), 0, dp(act, 3));
        int icKind = idx == 3 ? 1 : (idx == 1 ? 13 : idx);
        IconView ic = new IconView(act, icKind, idx == 0 ? ACCENT : INK2);
        v.addView(ic, new LinearLayout.LayoutParams(dp(act, 23), dp(act, 23)));
        TextView tx = label(act, text, 10, idx == 0 ? ACCENT : INK2, idx == 0 ? Typeface.BOLD : Typeface.NORMAL);
        tx.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams txlp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        txlp.topMargin = dp(act, 2);
        v.addView(tx, txlp);
        v.setTag(new Object[]{ic, tx});
        v.setOnClickListener(new View.OnClickListener() {
            public void onClick(View clicked) {
                sCurTab = idx;
                if (idx == 1) {
                    try {
                        View fresh = buildAccounts(act);
                        ViewGroup fp = (ViewGroup) pages[1].getParent();
                        int pos = fp.indexOfChild(pages[1]);
                        fp.removeViewAt(pos);
                        fp.addView(fresh, pos);
                        pages[1] = fresh;
                    } catch (Throwable ignore) { }
                }
                for (int i = 0; i < pages.length; i++) {
                    pages[i].setVisibility(i == idx ? View.VISIBLE : View.GONE);
                }
                for (LinearLayout t : all) {
                    Object[] pair = (Object[]) t.getTag();
                    ((IconView) pair[0]).setColor(t == clicked ? ACCENT : INK2);
                    TextView tt = (TextView) pair[1];
                    boolean on = t == clicked;
                    tt.setTextColor(on ? ACCENT : INK2);
                    tt.setTypeface(Typeface.DEFAULT, on ? Typeface.BOLD : Typeface.NORMAL);
                }
                title.setText(names[idx]);
            }
        });
        all.add(v);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        v.setLayoutParams(lp);
        return v;
    }

    // ======================= 反射镜像原状态 =======================

    private static String getField(Object target, String name) {
        try {
            Field f = target.getClass().getDeclaredField(name);
            f.setAccessible(true);
            Object v = f.get(target);
            if (v instanceof android.widget.TextView) {
                return ((android.widget.TextView) v).getText().toString();
            }
        } catch (Throwable ignored) { }
        return null;
    }

    private static void mirrorLog(final Activity act) {
        // 由 buildDownload 内部的轮询负责，这里只占位，避免无引用告警
    }

    /** 读 PoolMaint 写的体检状态：line -> "ok|total|denied|dead"。 */
    /** 磁力宅 token 是否存在（运行时池优先）。 */
    private static String clzStatus(Context ctx) {
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "accounts/cilizhai_accounts.jsonl");
            if (f.exists() && f.length() > 0) {
                return "磁力宅 token：已保存（" + (f.length() / 1024 + 1) + "KB，"
                        + new java.text.SimpleDateFormat("MM-dd HH:mm", java.util.Locale.US)
                        .format(new java.util.Date(f.lastModified())) + "）";
            }
        } catch (Throwable ignore) { }
        return "磁力宅 token：未设置（需手动登录抓取）";
    }

    private static java.util.Map<String, String> poolStatus(Context ctx) {
        java.util.Map<String, String> out = new java.util.HashMap<String, String>();
        try {
            java.io.File f = new java.io.File(ctx.getFilesDir(), "poolstatus.json");
            if (!f.exists()) return out;
            java.io.FileInputStream in = new java.io.FileInputStream(f);
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = in.read(b)) > 0) bo.write(b, 0, n);
            in.close();
            org.json.JSONObject j = new org.json.JSONObject(new String(bo.toByteArray(), "UTF-8"));
            java.util.Iterator<String> it = j.keys();
            while (it.hasNext()) { String k = it.next(); out.put(k, j.optString(k)); }
        } catch (Throwable ignore) { }
        return out;
    }

    private static int okOf(String v) {
        try { return Integer.parseInt(v.split("\\|")[0]); } catch (Throwable t) { return 0; }
    }

    private static int rawOf(String v) {
        try { return Integer.parseInt(v.split("\\|")[1]); } catch (Throwable t) { return 0; }
    }

    private static int countCreds(Context ctx, String line) {
        try {
            InputStream in = ctx.getAssets().open("accounts/" + line + "_accounts.jsonl");
            ByteArrayOutputStream bo = new ByteArrayOutputStream();
            byte[] b = new byte[4096];
            int n;
            while ((n = in.read(b)) > 0) bo.write(b, 0, n);
            in.close();
            String s = new String(bo.toByteArray(), "UTF-8");
            int c = 0;
            for (String ln : s.split("\n")) if (ln.trim().startsWith("{")) c++;
            return c;
        } catch (Throwable t) {
            return 0;
        }
    }

    // ======================= 绘制小工具 =======================

    private static int dp(Context c, int v) {
        return (int) (v * c.getResources().getDisplayMetrics().density + 0.5f);
    }

    private static GradientDrawable circle(int fill) {
        GradientDrawable g = new GradientDrawable();
        g.setShape(GradientDrawable.OVAL);
        g.setColor(fill);
        return g;
    }

    private static GradientDrawable round(int fill, int radiusDp, int stroke) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(fill);
        if (radiusDp > 0) g.setCornerRadius(radiusDp * 2.2f);
        if (stroke != 0) g.setStroke(1, stroke);
        return g;
    }

    private static TextView label(Context c, String text, int sp, int color, int style) {
        TextView t = new TextView(c);
        t.setText(text);
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        t.setTextColor(color);
        t.setTypeface(Typeface.DEFAULT, style);
        return t;
    }

    private static TextView glyph(Context c, String s, int sp, int color) {
        TextView t = label(c, s, sp, color, Typeface.NORMAL);
        t.setGravity(Gravity.CENTER);
        return t;
    }

    // ======================= 自绘矢量图标（Canvas 画，主题色自适应） =======================

    /** 24 网格线性图标；不自带文字字符，不依赖图片资源。 */
    private static final class IconView extends View {
        private final int kind;
        private int color;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);

        IconView(Context c, int kind, int color) {
            super(c);
            this.kind = kind;
            this.color = color;
        }

        void setColor(int c) { color = c; invalidate(); }

        private void path(android.graphics.Canvas c, float... pts) {
            android.graphics.Path q = new android.graphics.Path();
            q.moveTo(pts[0], pts[1]);
            for (int i = 2; i + 1 < pts.length; i += 2) q.lineTo(pts[i], pts[i + 1]);
            c.drawPath(q, p);
        }

        @Override
        protected void onDraw(android.graphics.Canvas c) {
            super.onDraw(c);
            float W = getWidth(), H = getHeight();
            if (W < 4 || H < 4) return;
            float S = Math.min(W, H) / 24f;
            c.save();
            c.translate((W - 24f * S) / 2f, (H - 24f * S) / 2f);
            c.scale(S, S);
            p.setColor(color);
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(2.0f);
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setStrokeJoin(Paint.Join.ROUND);
            switch (kind) {
                case 0: // 传输：下载箭头
                    c.drawLine(12, 3, 12, 15, p);
                    path(c, 7, 10, 12, 15, 17, 10);
                    c.drawLine(5, 20, 19, 20, p);
                    break;
                case 1: // 账号：人形
                    c.drawCircle(12, 8, 4, p);
                    c.drawArc(new android.graphics.RectF(4, 15, 20, 27), 180, 180, false, p);
                    break;
                case 2: // 线路：双向箭头
                    c.drawLine(4, 9, 20, 9, p);
                    path(c, 16, 5, 20, 9, 16, 13);
                    c.drawLine(20, 16, 4, 16, p);
                    path(c, 8, 12, 4, 16, 8, 20);
                    break;
                case 3: // 我的：齿轮
                    c.drawCircle(12, 12, 7.5f, p);
                    c.drawCircle(12, 12, 3, p);
                    for (int i = 0; i < 8; i++) {
                        double a = Math.PI / 4 * i;
                        c.drawLine((float) (12 + Math.cos(a) * 8.6),
                                (float) (12 + Math.sin(a) * 8.6),
                                (float) (12 + Math.cos(a) * 10.6),
                                (float) (12 + Math.sin(a) * 10.6), p);
                    }
                    break;
                case 4: // 加号
                    c.drawLine(12, 5, 12, 19, p);
                    c.drawLine(5, 12, 19, 12, p);
                    break;
                case 5: // 菜单三横
                    c.drawLine(4, 7, 20, 7, p);
                    c.drawLine(4, 12, 20, 12, p);
                    c.drawLine(4, 17, 20, 17, p);
                    break;
                case 6: // 搜索
                    c.drawCircle(10, 10, 6, p);
                    c.drawLine(14.5f, 14.5f, 20, 20, p);
                    break;
                case 7: // 文件夹
                    path(c, 3, 8, 3, 19, 21, 19, 21, 5, 11, 5, 9, 8, 3, 8);
                    break;
                case 8: // 剪贴板（粘贴）
                    c.drawRoundRect(new android.graphics.RectF(6, 4, 18, 21), 2, 2, p);
                    c.drawRoundRect(new android.graphics.RectF(9, 1.5f, 15, 5.5f), 1, 1, p);
                    break;
                case 13: // 账号池：数据库圆柱
                    c.drawOval(new android.graphics.RectF(5, 4, 19, 10), p);
                    c.drawLine(5, 7, 5, 17, p);
                    c.drawLine(19, 7, 19, 17, p);
                    c.drawArc(new android.graphics.RectF(5, 9.5f, 19, 16), 0, 180, false, p);
                    c.drawArc(new android.graphics.RectF(5, 13.5f, 19, 21), 0, 180, false, p);
                    break;
                case 9: // 右箭头
                    path(c, 9, 5, 15, 12, 9, 19);
                    break;
                case 10: // 大下载圆（空态）
                    c.drawCircle(12, 12, 9.5f, p);
                    c.drawLine(12, 6.5f, 12, 16, p);
                    path(c, 8, 12, 12, 16, 16, 12);
                    break;
                case 11: // 折线趋势（线路页）
                    path(c, 4, 17, 9, 11, 13, 14, 20, 6);
                    break;
                case 12: // 左箭头（返回）
                    path(c, 15, 5, 9, 12, 15, 19);
                    break;
                default:
                    c.drawCircle(12, 12, 8, p);
            }
            c.restore();
        }
    }

    // ======================= 选路炫酷 HUD（雷达动画遮罩） =======================

    private static volatile RouteHudOverlay sHudOverlay;

    /** 并行任务选路时也弹出雷达（和主线同一套 overlay，读 routehud.json 快照）。 */
    public static void showParallelRadar() {
        showParallelRadar(LiveTask.cur());
    }

    public static void showParallelRadar(final LiveTask.Run run) {
        final RouteHudOverlay overlay = sHudOverlay;
        if (overlay == null) return;
        UI_H.post(new Runnable() { public void run() {
            if (overlay != sHudOverlay || !overlay.isAttachedToWindow()) return;
            if (run != null && (run.finished || LiveTask.RUNS.get(run.key) != run)) return;
            overlay.target = run;
            overlay.showAndReset();
        }});
    }

    /** 「准备中」阶段的任务，暂停没意义：把暂停按钮换成「转纯BT」，点了先弹确认框。 */
    private static boolean isPreparing(LiveTask.Run r) {
        if (r == null) return false;
        String st = r.stage == null ? "" : r.stage;
        // 选路中/等待换线也属于“没在下载”的阶段，暂停无意义 → 同样给「转纯BT」
        return "准备中".equals(st) || st.contains("云端转存") || st.contains("转存中")
                || st.contains("选路") || st.contains("尝试下一条线路");
    }

    /** 确认框：确定要转纯 BT 吗？ */
    private static void confirmSwitchToBt(final Activity act, final LiveTask.Run run) {
        try {
            new AlertDialog.Builder(act)
                    .setTitle("确定要转纯 BT 吗？")
                    .setMessage("任务在「准备中」停留过久可以直接转纯 BT 下载；转后不再等待当前云线。")
                    .setPositiveButton("确定", new android.content.DialogInterface.OnClickListener() {
                        public void onClick(android.content.DialogInterface d, int w) {
                            run.preferBt = true;
                            HttpAbort.abort(run);
                            toast(act, "已转纯 BT");
                            requestRefresh();
                        }
                    })
                    .setNegativeButton("取消", null)
                    .show();
        } catch (Throwable ignore) { }
    }
    private static volatile android.view.View sProbeLogScroll;   // 页面里那个“=== 探测”文本块

    /**
     * 全屏遮罩：提交磁力时从中央弹出雷达动画，选路完成/换线播完自动淡出。
     * 平时完全隐藏（GONE），不占界面。
     */
    private static final class RouteHudOverlay extends FrameLayout {
        private LiveTask.Run target;
        final RouteHudView radar;
        TextView probeBox;
        TextView probeLog;
        ScrollView probeScroll;
        final Activity act;
        private final android.os.Handler tick = new android.os.Handler(android.os.Looper.getMainLooper());
        private final Runnable sync = new Runnable() {
            public void run() {
                try {
                    if (getVisibility() == View.VISIBLE) {
                        if (act != null) {
                            Object tObj = getField(act, "tvLog");
                            if (tObj instanceof String) {
                                String t = (String) tObj;
                                int cut = t.lastIndexOf("=== 探测");
                                if (cut > 0) t = t.substring(cut);
                                String lg = radar.logText();
                                if (probeLog != null) probeLog.setText(lg.length() > 0 ? lg : t);
                                if (probeScroll != null) probeScroll.fullScroll(View.FOCUS_DOWN);
                            }
                            if (probeBox != null) {
                                String ph = radar.curPhase();
                                String sbb = radar.curSub();
                                probeBox.setText(sbb.length() > 0 ? ph + "\n" + sbb : ph);
                            }
                        }
                        tick.postDelayed(this, 300);
                    }
                } catch (Throwable ignore) { }
            }
        };

        RouteHudOverlay(Context c) {
            super(c);
            act = c instanceof Activity ? (Activity) c : null;
            setVisibility(View.GONE);
            setAlpha(0f);
            setBackgroundColor(0xF20B101C);
            setClickable(true);   // 挡住下层点击，防误触
            radar = new RouteHudView(c);
            radar.setAutoHide(new Runnable() {
                public void run() { hide(); }
            });
            radar.setAutoShow(new Runnable() {
                public void run() { show(); }
            });
            FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                    dp(c, 290), dp(c, 290));
            lp.gravity = Gravity.CENTER;
            addView(radar, lp);
            // ★ 独立状态框：和雷达黑框分开（不再是雷达画布上的文字），有实底圆角背景，位于雷达下方
            probeBox = new TextView(c);
            probeBox.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11.5f);
            probeBox.setTextColor(0xFFC9D8F2);
            probeBox.setGravity(Gravity.CENTER);
            probeBox.setBackground(round(0xF20B1220, 12, 0));
            probeBox.setPadding(dp(c, 14), dp(c, 8), dp(c, 14), dp(c, 8));
            probeBox.setText("探测中…");
            FrameLayout.LayoutParams blp = new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            blp.gravity = Gravity.CENTER_HORIZONTAL | Gravity.CENTER_VERTICAL;
            blp.topMargin = dp(c, 190);
            addView(probeBox, blp);
            // (mg171) 用户要求：删掉 probeBox 这个黑底状态框，不再显示。

            // ★ “整体探测”日志框：与雷达同级（同一个 overlay 的兄弟 view），
            // 固定在顶部 150dp，不挡中间的雷达。原来它在页面 stage 里，透过半透明遮罩
            // 会和雷达重叠。
            probeLog = new TextView(c);
            probeLog.setTypeface(Typeface.MONOSPACE);
            probeLog.setTextSize(TypedValue.COMPLEX_UNIT_SP, 9);
            probeLog.setTextColor(0xFFB6C2D6);
            probeLog.setBackground(round(0xEE111827, 10, 0));
            probeLog.setPadding(dp(c, 10), dp(c, 6), dp(c, 10), dp(c, 6));
            // 内容上下滚动（像网页滚动条那样）：外面套一个 ScrollView
            probeLog.setBackground(null);
            probeLog.setPadding(dp(c, 6), dp(c, 4), dp(c, 6), dp(c, 4));
            probeScroll = new ScrollView(c);
            probeScroll.setBackground(round(0xEE111827, 10, 0));
            probeScroll.setPadding(dp(c, 4), dp(c, 2), dp(c, 4), dp(c, 2));
            probeScroll.setVerticalScrollBarEnabled(true);
            probeScroll.addView(probeLog);
            FrameLayout.LayoutParams llp = new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, dp(c, 150));
            llp.gravity = Gravity.TOP;
            llp.setMargins(dp(c, 8), dp(c, 10), dp(c, 8), 0);
            addView(probeScroll, llp);
            // ★ 不再“点遮罩/雷达就收起”：雷达阶段误触后面的遮罩会把界面关掉但任务没取消，
            // 用户以为退出了。现在只有下面那个「退出」按钮才会收起/取消；点空白什么都不做。
            setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) { /* 探测阶段误触遮罩不退出 */ }
            });
            radar.setClickable(true);
            radar.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) { /* 点雷达不收 */ }
            });
        
            // 退出按钮：不想下了就点它，直接停掉当前任务并收起雷达
            TextView quit = label(c, "退出", 13, 0xFFFFFFFF, Typeface.BOLD);
            quit.setGravity(Gravity.CENTER);
            quit.setPadding(dp(c, 26), dp(c, 10), dp(c, 26), dp(c, 10));
            quit.setBackground(round(0xFFB3261E, 22, 0));
            quit.setOnClickListener(new View.OnClickListener() {
                public void onClick(View v) {
                    toast(c, UiTaskControls.cancel(c, target));
                    requestRefresh();
                    hide();
                }
            });
            FrameLayout.LayoutParams qlp = new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            qlp.gravity = Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL;
            qlp.bottomMargin = dp(c, 80);
            addView(quit, qlp);
        }

        void show() {
            try { bringToFront(); setElevation(999f); } catch (Throwable ignore) { }
            try { if (sProbeLogScroll != null) sProbeLogScroll.setVisibility(View.GONE); } catch (Throwable ignore) { }
            tick.removeCallbacks(sync); tick.post(sync);
            if (getVisibility() != View.VISIBLE) {
                setVisibility(View.VISIBLE);
                setAlpha(0f);
            }
            animate().cancel();
            animate().alpha(1f).setDuration(200).start();
        }

        @Override protected void onDetachedFromWindow() {
            tick.removeCallbacks(sync);
            animate().cancel();
            target = null;
            super.onDetachedFromWindow();
        }

        void showAndReset() {
            radar.resetForProbe();
            show();
        }

        void hide() {
            tick.removeCallbacks(sync);
            if (getVisibility() != View.VISIBLE) return;
            animate().cancel();
            animate().alpha(0f).setDuration(320).withEndAction(new Runnable() {
                public void run() { setVisibility(View.GONE); }
            }).start();
        }
    }

    /**
     * 选路雷达面板：把「测线路 → 换线路 → 最终选中线路」画成科技感动画。
     * 自驱：postOnAnimation 每帧重绘 + 每秒读一次 LiveTask 与 routeselect2.jsonl。
     * 纯自绘，无资源依赖，和 NewUi 其它部分一样不需要 aapt2。
     */
    private static final class RouteHudView extends View {
        private static final String[] LINES = RouteRound.Engine.ids();
        private JSONObject lastHud;
        private static final int ST_IDLE = 0, ST_PROBING = 1, ST_OK = 2, ST_DROP = 3, ST_PICKED = 4;

        String curPhase() { return phase; }
        String curSub() { return sub; }
        private final int[] st = new int[LINES.length];
        private final String[] dropWhy = new String[LINES.length];
        private String phase = "待命 · 提交磁力后自动选路";
        private String sub = "";
        private String pickedName = "";
        private long decisionFresh = 0;    // decision 新鲜窗口（毫秒时间戳）
        private int pickedIdx = -1;

        // 动画状态
        private float sweep = 0f;
        private float pulse = 0f;
        private float switchP = 1f;
        private int switchFrom = -1, switchTo = -1;
        private String lastLine = "";
        private long fileMtime = 0, lastTick = 0;
        private boolean attached = false;
        private Runnable autoHide;          // 外层遮罩的收起回调
        private Runnable autoShow;          // 换线时重新弹出遮罩
        private long switchShownAt = 0;     // 换线动画开始展示时间
        private long pickShownAt = 0;       // 选中结果开始展示时间
        private long showSince = 0;         // 遮罩本次弹出时间
        private String hudStage = "";       // 选路阶段：probe/drop/speed/trial/pick（routehud.json 真实数据）
        private long hudMtime = 0;
        private final String[] extra = new String[LINES.length];   // 节点下方的小字：bps / 试提交 ms / 判死原因
        private String lastLog = "";    // routehud.json 的 probe_log：探测过程文本（顶部日志框显示）

        String logText() { return lastLog; }

        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint glow = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final android.graphics.RectF ring = new android.graphics.RectF();
        private final float[] nx = new float[LINES.length];
        private final float[] ny = new float[LINES.length];
        private final Handler h = new Handler(Looper.getMainLooper());

        private final Runnable frame = new Runnable() {
            public void run() {
                if (!attached) return;
                if (!isShown()) {
                    // 隐藏时只观察换线，不绘制、不读文件。
                    tick();
                    postDelayed(this, 1000L);
                    return;
                }
                sweep += 2.4f;
                pulse += 0.05f;
                if (switchP < 1f) { switchP += 0.045f; if (switchP >= 1f) switchP = 1f; }
                long now = System.currentTimeMillis();
                if (now - lastTick > 1000L) { lastTick = now; tick(); }
                invalidate();
                postOnAnimation(this);
            }
        };

        RouteHudView(Context c) {
            super(c);
            glow.setMaskFilter(new android.graphics.BlurMaskFilter(14f,
                    android.graphics.BlurMaskFilter.Blur.NORMAL));
            glow.setStyle(Paint.Style.FILL);
        }

        void setAutoHide(Runnable r) { autoHide = r; }

        void setAutoShow(Runnable r) { autoShow = r; }

        private void requestHide() {
            if (autoHide != null) autoHide.run();
        }

        @Override
        protected void onAttachedToWindow() {
            super.onAttachedToWindow();
            if (attached) return;
            attached = true;
            lastLine = LiveTask.lineOrLast();
            postOnAnimation(frame);
        }

        @Override
        protected void onDetachedFromWindow() {
            attached = false;
            removeCallbacks(frame);
            h.removeCallbacksAndMessages(null);
            super.onDetachedFromWindow();
        }

        // ---------- 数据：LiveTask 实时 + 决策文件 ----------

        private void tick() {
            final RouteHudOverlay parent = getParent() instanceof RouteHudOverlay ? (RouteHudOverlay) getParent() : null;
            final LiveTask.Run owner = parent == null ? null : parent.target;
            if (owner != null && (owner.finished || owner.cancel || LiveTask.RUNS.get(owner.key) != owner)) {
                if (isShown()) requestHide();
                return;
            }
            final long round = showSince;
            final String line = owner == null ? LiveTask.lineOrLast() : (owner.line == null ? "" : owner.line);
            final boolean running = owner == null ? LiveTask.running : owner.running;
            final long done = owner == null ? LiveTask.done : owner.done;
            final long total = owner == null ? LiveTask.total : owner.total;
            final long rate = owner == null ? LiveTask.rate : owner.rate;
            final long now = System.currentTimeMillis();

            // 换线检测 → 流光动画。遮罩可能已经收起（选路完成→等落盘→到点隐藏），
            // 换线时必须重新弹出来，否则用户只看到任务卡变了、看不到换线动画。
            if (line.length() > 0 && lastLine.length() > 0 && !line.equals(lastLine)
                    && switchP >= 1f) {
                switchFrom = idxOf(lastLine);
                switchTo = idxOf(line);
                if (switchFrom >= 0 && switchTo >= 0) {
                    switchP = 0f;
                    switchShownAt = now;
                    pickShownAt = 0;
                    if (autoShow != null) { try { autoShow.run(); } catch (Throwable ignore) { } }
                }
            }
            if (line.length() > 0) lastLine = line;
            if (!isShown()) return;
            if (owner != null && owner.hud != null && owner.hud != lastHud) {
                lastHud = owner.hud;
                applyHud(lastHud);
            }
            if (owner != null && idxOf(line) >= 0) {
                pickedName = line;
                pickedIdx = idxOf(line);
                st[pickedIdx] = ST_PICKED;
                hudStage = "pick";
            }

            boolean pickStage = "pick".equals(hudStage) && pickedName.length() > 0;
            // 下载完成后 running=false、done/rate 被清 → 原来 landed 永远为 false，
            // 雷达就卡在“等首次落盘…”不收起（11:40 cilizhai 11.9MB 那条已落盘入库仍卡住）。
            boolean landed = (running && (done > 0 || rate > 0))
                    || (owner == null && LiveTask.finished && !LiveTask.cancel);
            // 只要有实际字节/速度就别等 hudStage 走到 "pick" 了：21:27 那轮 hudStage 停在 drop
            // （低清拒收）→ 掉进 else 分支要挂满 5 分钟才隐藏，用户看着“落盘了雷达还不关”。
            if (landed) {
                if (pickShownAt == 0) pickShownAt = now;
                if (now - pickShownAt > 3500L) requestHide();
            }
            boolean switchedFromPick = pickStage && line.length() > 0 && !line.equals(pickedName);
            if (pickStage && !landed) {
                // 选路完成就收起：转去 BT 后没速度让用户自己从任务卡看出来，不再卡在雷达等落盘
                if (pickShownAt == 0) pickShownAt = now;
                if (switchedFromPick) {
                    phase = "换线 → " + line + "（" + pickedName + " 没速度/判死）";
                    sub = "已自动换线";
                } else {
                    phase = "选路完成 · 选中 " + pickedName;
                    sub = "已交给下载，雷达收起";
                }
                if (now - pickShownAt > 3500L) requestHide();
            } else if (pickStage) {
                if (pickShownAt == 0) pickShownAt = now;
                phase = (switchedFromPick ? "换线 → " + line : "选路完成 · 选中 " + pickedName)
                        + (running ? " · 下载中" : " · 完成");
                StringBuilder sb = new StringBuilder();
                if (running && total > 0) {
                    sb.append(done * 100 / total).append("% · ")
                      .append(human(done)).append("/").append(human(total));
                } else if (running) {
                    sb.append(owner == null ? LiveTask.stage : owner.stage);
                } else {
                    sb.append("判死 ").append(countState(ST_DROP)).append(" 线 · 实测 ")
                      .append(countState(ST_OK)).append(" 线");
                }
                if (running && rate > 0) sb.append(" · ").append(human(rate)).append("/s");
                sub = sb.toString();
                if (now - pickShownAt > 3500L) requestHide();
            } else {
                pickShownAt = 0;
                phase = "探测中 · 判死 " + countState(ST_DROP) + " 线 · 实测 "
                        + countState(ST_OK) + " 线";
                sub = "判死 → 测速 → 选优";
                // 探测可能跑到 80~120 秒（8 条线路 + pick 决策）；45 秒就自动隐藏会让用户
                // 只看到任务卡“选路中”而雷达不见了。保持到 5 分钟或选路真正完成。
                if (showSince > 0 && now - showSince > 300000L
                        && !running && !LiveTask.taskSlotBusy()) requestHide();
            }

            // 后台读真实探测快照（RouteSelector2 逐阶段写 routehud.json）
            // 快照文件由多个下载共享，不能拿另一任务的决策当作本次选择。
            if (owner != null) return;
            final android.content.Context ctx = getContext().getApplicationContext();
            new Thread(new Runnable() {
                public void run() {
                    try {
                        final java.io.File f = new java.io.File(ctx.getFilesDir(), "routehud.json");
                        if (!f.exists()) return;
                        final long mt = f.lastModified();
                        if (mt == hudMtime) return;
                        hudMtime = mt;
                        byte[] b = new byte[(int) Math.min(f.length(), 512 * 1024)];
                        java.io.FileInputStream in = new java.io.FileInputStream(f);
                        int off = 0, n;
                        while (off < b.length && (n = in.read(b, off, b.length - off)) > 0) off += n;
                        in.close();
                        final org.json.JSONObject r = new org.json.JSONObject(new String(b, 0, off, "UTF-8"));
                        if (r.optLong("ts", 0) + 3000L < showSince) return;   // 上一轮任务的旧快照
                        h.post(new Runnable() {
                            public void run() {
                                if (attached && isShown() && round == showSince && (parent == null || owner == parent.target)) applyHud(r);
                            }
                        });
                    } catch (Throwable ignore) { }
                }
            }, "hud-json").start();

            // 绑定任务已有实际线路，不读全局旧决策覆盖它。
            if (owner != null) return;
            // 后台读选路决策文件（mtime 变了才解析）
            new Thread(new Runnable() {
                public void run() {
                    try {
                        final java.io.File f = new java.io.File(ctx.getFilesDir(), "routeselect2.jsonl");
                        if (!f.exists()) return;
                        final long mt = f.lastModified();
                        if (mt == fileMtime) return;
                        fileMtime = mt;
                        byte[] b = new byte[(int) Math.min(f.length(), 2 * 1024 * 1024)];
                        java.io.FileInputStream in = new java.io.FileInputStream(f);
                        int off = 0, n;
                        while (off < b.length && (n = in.read(b, off, b.length - off)) > 0) off += n;
                        in.close();
                        String s = new String(b, 0, off, "UTF-8");
                        String last = null;
                        for (String ln : s.split("\n")) {
                            ln = ln.trim();
                            if (ln.startsWith("{")) last = ln;
                        }
                        if (last == null) return;
                        final org.json.JSONObject r = new org.json.JSONObject(last);
                        h.post(new Runnable() {
                            public void run() {
                                if (attached && isShown() && round == showSince && (parent == null || owner == parent.target)) applyDecision(r);
                            }
                        });
                    } catch (Throwable ignore) { }
                }
            }, "hud-dec").start();
        }

        private int countState(int want) {
            int n = 0;
            for (int x : st) if (x == want) n++;
            return n;
        }

        /** 判死原因压缩成 ≤8 字的短标签，避免相邻节点文字互相重叠。 */
        private static String shortWhy(String why) {
            if (why == null) return "判死";
            String s = why;
            s = s.replaceFirst("^本次不可用[（(]", "");
            s = s.replaceFirst("^试提交失败\\[[^\\]]*\\]\\s*", "");
            int cut = s.indexOf('（');
            if (cut < 0) cut = s.indexOf('(');
            if (cut > 0) s = s.substring(0, cut);
            s = s.trim();
            if (s.length() > 8) s = s.substring(0, 8) + "…";
            return s.length() == 0 ? "判死" : s;
        }

        /** 按 routehud.json 真实快照渲染：dead=判死+原因，speed=实测 bps，trial=试提交 ms，picked=选中。 */
        private void applyHud(org.json.JSONObject r) {
            String stage = r.optString("stage", "");
            hudStage = stage;
            String plog = r.optString("probe_log", "");
            if (plog.length() > 0) lastLog = plog;
            for (int i = 0; i < LINES.length; i++) {
                if (st[i] != ST_PICKED) st[i] = ST_PROBING;
                extra[i] = "";
            }
            org.json.JSONArray ls = r.optJSONArray("lines");
            for (int i = 0; ls != null && i < ls.length(); i++) {
                org.json.JSONObject o = ls.optJSONObject(i);
                if (o == null) continue;
                int ix = idxOf(o.optString("line"));
                if (ix < 0) continue;
                String stt = o.optString("state", "");
                long bps = o.optLong("bps", 0);
                long tms = o.optLong("trial_ms", 0);
                if ("dead".equals(stt)) {
                    st[ix] = ST_DROP;
                    String why = o.optString("why", "");
                    dropWhy[ix] = why;
                    // 雷达上只显示简短结论：取第一个 " | " 之前的部分（去掉 [hash] infohash=… 这类长串）
                    String sw = why;
                    int bar = sw.indexOf(" | ");
                    if (bar > 0) sw = sw.substring(0, bar);
                    sw = sw.replaceAll("infohash=[0-9a-fA-F]+", "").replaceAll("\\[hash\\]", "").trim();
                    // 雷达节点上只放短原因（长原因互相叠）；完整原因在顶部日志框
                    extra[ix] = shortWhy(sw);
                } else if ("picked".equals(stt)) {
                    st[ix] = ST_PICKED;
                    extra[ix] = bps > 0 ? human(bps) + "/s" : (tms > 0 ? "无实测·试提交" + tms + "ms" : "选中");
                } else if (bps > 0) {
                    st[ix] = ST_OK;
                    extra[ix] = human(bps) + "/s";
                } else if ("trial".equals(stt)) {
                    st[ix] = ST_OK;
                    // 29.25：还在测速阶段时别急着写“无实测”，先显示动态“测速中…”
                    extra[ix] = "speed".equals(stage) ? "测速中"
                            : (tms > 0 ? "无实测·试提交" + tms + "ms" : "试OK");
                } else if ("alive".equals(stt) || "speed".equals(stt)) {
                    st[ix] = ST_OK;
                    // 29.25：各阶段动态状态（onDraw 里会加轮转的点）
                    if ("speed".equals(stage)) extra[ix] = "测速中";
                    else if ("trial".equals(stage)) extra[ix] = "试提交中";
                    else if ("probe".equals(stage) || "drop".equals(stage)) extra[ix] = "探测中";
                }
            }
            String picked = r.optString("picked", "");
            if (picked.length() > 0 && !"none".equals(picked)) {
                int ix = idxOf(picked);
                if (ix >= 0) { st[ix] = ST_PICKED; pickedIdx = ix; pickedName = picked; }
            }
            long el = r.optLong("elapsed_ms", 0);
            if ("pick".equals(stage) && pickedName.length() > 0) {
                decisionFresh = System.currentTimeMillis();
                phase = "选路完成 · 选中 " + pickedName;
                sub = "9 线并行 · 判死 " + countState(ST_DROP) + " · 实测 " + countState(ST_OK)
                        + (el > 0 ? " · " + el + "ms" : "");
            } else if ("trial".equals(stage)) {
                // 探测过程实时文案：顶部框要能看出“现在在哪一步”
                phase = "云盘试提交中 · 验证种子";
                sub = "探测 " + countState(ST_PROBING) + " · 试提交OK " + countState(ST_OK)
                        + " · 判死 " + countState(ST_DROP);
            } else if ("speed".equals(stage)) {
                phase = "实测测速中 · 拉直链 2MB";
                sub = "已实测 " + countState(ST_OK) + " 线 · 候选 " + (LINES.length - countState(ST_DROP));
            } else if ("drop".equals(stage)) {
                phase = "过滤候选 · 淘汰无效线路";
                sub = "剩余候选 " + (LINES.length - countState(ST_DROP));
            } else if (hudStage.length() == 0 || "probe".equals(stage)) {
                if (countState(ST_PROBING) == LINES.length) {
                    phase = "测线路 · 9 线并行探测中…";
                    sub = "";
                }
            }
            invalidate();
        }

        /** 把一条选路决策（routeselect2.jsonl 最后一行）渲染成节点状态。 */
        private void applyDecision(org.json.JSONObject r) {
            java.util.Map<String, Integer> kept = new java.util.HashMap<String, Integer>();
            try {
                org.json.JSONArray ka = r.optJSONArray("kept");
                for (int i = 0; ka != null && i < ka.length(); i++) {
                    String ln = ka.optJSONObject(i) == null ? "" : ka.optJSONObject(i).optString("line", "");
                    if (ln.length() > 0) kept.put(ln, 1);
                }
            } catch (Throwable ignore) { }
            try {
                org.json.JSONArray da = r.optJSONArray("dropped");
                for (int i = 0; da != null && i < da.length(); i++) {
                    org.json.JSONObject o = da.optJSONObject(i);
                    if (o == null) continue;
                    String ln = o.optString("line", "");
                    int ix = idxOf(ln);
                    if (ix >= 0) {
                        st[ix] = ST_DROP;
                        dropWhy[ix] = o.optString("drop", "");
                    }
                }
            } catch (Throwable ignore) { }
            String picked = r.optString("picked", "none");
            pickedIdx = idxOf(picked);
            if (pickedIdx >= 0) {
                st[pickedIdx] = ST_PICKED;
                dropWhy[pickedIdx] = "";
                pickedName = picked;
            } else {
                pickedName = "";
            }
            long elapsed = r.optLong("elapsed_ms", 0);
            for (int i = 0; i < LINES.length; i++) {
                if (st[i] == ST_PICKED) continue;
                if (kept.containsKey(LINES[i])) st[i] = ST_OK;
                else if (st[i] != ST_DROP) st[i] = ST_IDLE;
            }
            decisionFresh = System.currentTimeMillis();
            hudStage = "pick";
            phase = "测线路完成 · " + (elapsed > 0 ? elapsed + "ms" : "");
            sub = "9 线并行探测 · 实测排序 · 规则过滤";
        }

        private int idxOf(String line) {
            if (line == null) return -1;
            for (int i = 0; i < LINES.length; i++) if (LINES[i].equals(line)) return i;
            return -1;
        }

        // ---------- 绘制 ----------

        @Override
        protected void onDraw(android.graphics.Canvas c) {
            super.onDraw(c);
            float W = getWidth(), Hh = getHeight();
            if (W < 10 || Hh < 10) return;
            float d = getResources().getDisplayMetrics().density;

            // 背景渐变
            android.graphics.LinearGradient bg = new android.graphics.LinearGradient(
                    0, 0, W, Hh,
                    new int[]{0xFF0A0F1C, 0xFF101828, 0xFF0A0F1C}, null,
                    android.graphics.Shader.TileMode.CLAMP);
            p.setShader(bg);
            p.setStyle(Paint.Style.FILL);
            c.drawRect(0, 0, W, Hh, p);
            p.setShader(null);

            // 网格
            p.setColor(0x14263143);
            p.setStrokeWidth(1f);
            for (float x = 0; x < W; x += 22 * d) c.drawLine(x, 0, x, Hh, p);
            for (float y = 0; y < Hh; y += 22 * d) c.drawLine(0, y, W, y, p);

            float cx = W * 0.50f, cy = Hh * 0.46f;
            float R = Math.min(W * 0.34f, Hh * 0.34f);

            // 雷达环
            p.setStyle(Paint.Style.STROKE);
            for (int i = 0; i < 3; i++) {
                float rr = R * (0.42f + 0.29f * i);
                p.setColor(0x2E5B9BFF);
                p.setStrokeWidth(1f * d);
                c.drawCircle(cx, cy, rr, p);
            }
            // 十字基准线
            p.setColor(0x145B9BFF);
            c.drawLine(cx - R, cy, cx + R, cy, p);
            c.drawLine(cx, cy - R, cx, cy + R, p);

            // 扫描扇形（旋转）
            c.save();
            c.rotate(sweep, cx, cy);
            android.graphics.SweepGradient sg = new android.graphics.SweepGradient(cx, cy,
                    new int[]{0x005B9BFF, 0x305B9BFF, 0x005B9BFF}, new float[]{0f, 0.12f, 1f});
            p.setShader(sg);
            p.setStyle(Paint.Style.FILL);
            android.graphics.Path fan = new android.graphics.Path();
            fan.moveTo(cx, cy);
            fan.arcTo(new android.graphics.RectF(cx - R, cy - R, cx + R, cy + R), -38f, 76f);
            fan.close();
            c.drawPath(fan, p);
            p.setShader(null);
            p.setStyle(Paint.Style.STROKE);
            p.setColor(0x995B9BFF);
            p.setStrokeWidth(1.6f * d);
            c.drawLine(cx, cy, cx + R, cy, p);
            c.restore();

            // 节点
            for (int i = 0; i < LINES.length; i++) {
                double ang = -Math.PI / 2 + i * 2 * Math.PI / LINES.length;
                nx[i] = cx + (float) (Math.cos(ang) * R);
                ny[i] = cy + (float) (Math.sin(ang) * R);
                int color = stColor(i);
                float rad = 5f * d;

                // 探测脉冲 / 选中扩散环
                if (st[i] == ST_PROBING) {
                    rad += (float) Math.sin(pulse * 5 + i) * 1.8f * d;
                }
                if (st[i] == ST_PICKED) {
                    float wave = (pulse * 3f + 0f) % 1f;
                    p.setStyle(Paint.Style.STROKE);
                    p.setColor(0x55E8A33D);
                    p.setStrokeWidth(1.5f * d);
                    c.drawCircle(nx[i], ny[i], (10 + wave * 16) * d, p);
                }
                // 光晕 + 实心
                glow.setColor(color & 0x66FFFFFF);
                c.drawCircle(nx[i], ny[i], rad * 2.2f, glow);
                p.setStyle(Paint.Style.FILL);
                p.setColor(color);
                c.drawCircle(nx[i], ny[i], rad, p);
                if (st[i] == ST_DROP) {
                    p.setColor(0xFF0A0F1C);
                    p.setStrokeWidth(1.6f * d);
                    p.setStyle(Paint.Style.STROKE);
                    c.drawLine(nx[i] - rad * 0.45f, ny[i] - rad * 0.45f,
                            nx[i] + rad * 0.45f, ny[i] + rad * 0.45f, p);
                    c.drawLine(nx[i] + rad * 0.45f, ny[i] - rad * 0.45f,
                            nx[i] - rad * 0.45f, ny[i] + rad * 0.45f, p);
                }
                // 名字
                p.setStyle(Paint.Style.FILL);
                p.setTextSize(9f * d * (getResources().getDisplayMetrics().scaledDensity / d) * 0.92f);
                p.setTypeface(Typeface.DEFAULT_BOLD);
                int tc = st[i] == ST_PICKED ? 0xFFE8A33D
                        : (st[i] == ST_DROP ? 0xFF8E4154 : (st[i] == ST_OK ? 0xFF9ADFC0 : 0xFF5C6C86));
                p.setColor(tc);
                String nm = LINES[i].length() > 8 ? LINES[i].substring(0, 8) : LINES[i];
                float tw = p.measureText(nm);
                // 标签放外侧：按节点所在半区偏移
                float lx = nx[i], ly = ny[i];
                double la = ang;
                float pad = 12f * d;
                if (Math.cos(la) > 0.2f) lx = nx[i] + pad;
                else if (Math.cos(la) < -0.2f) { lx = nx[i] - pad - tw; }
                else lx = nx[i] - tw / 2;
                if (Math.sin(la) > 0.2f) ly = ny[i] + pad + 9 * d;
                else if (Math.sin(la) < -0.2f) ly = ny[i] - pad;
                else ly = ny[i] + pad + 9 * d;
                lx = Math.max(4 * d, Math.min(W - 4 * d - tw, lx));
                c.drawText(nm, lx, ly, p);
                // 真实探测数据：bps / 试提交 ms / 判死原因
                if (extra[i] != null && extra[i].length() > 0) {
                    p.setTextSize(7.5f * d * (getResources().getDisplayMetrics().scaledDensity / d));
                    p.setTypeface(Typeface.DEFAULT);
                    p.setColor(st[i] == ST_DROP ? 0xFFB06070 : 0xFF7E8CA0);
                    float ew = p.measureText(extra[i]);
                    float ex = Math.max(4 * d, Math.min(W - 4 * d - ew, nx[i] - ew / 2));
                    String exs = extra[i];
                    // 29.25：进行中的状态加轮转点（雷达每帧重绘，动画自然）
                    if (exs.equals("测速中") || exs.equals("试提交中") || exs.equals("探测中")) {
                        int nd = (int) ((System.currentTimeMillis() / 400L) % 4L);
                        StringBuilder sp = new StringBuilder(exs);
                        for (int q = 0; q < nd; q++) sp.append('.');
                        exs = sp.toString();
                    }
                    // 29.60：雷达标签再收窄，避免长原因横跨圆环/邻居节点
                    float maxEx = Math.min(110f * d, W * 0.34f);
                    if (p.measureText(exs) > maxEx) {
                        exs = android.text.TextUtils.ellipsize(exs,
                                new android.text.TextPaint(p), (int) maxEx,
                                android.text.TextUtils.TruncateAt.END).toString();
                        ew = p.measureText(exs);
                        ex = Math.max(4 * d, Math.min(W - 4 * d - ew, nx[i] - ew / 2));
                    }
                    c.drawText(exs, ex, ly + 9 * d, p);
                }
            }

            // 换线流光：旧节点 → 新节点
            if (switchP < 1f) {
                float f = switchP;
                float fx = nx[switchFrom] + (nx[switchTo] - nx[switchFrom]) * f;
                float fy = ny[switchFrom] + (ny[switchTo] - ny[switchFrom]) * f;
                for (int k = 0; k < 3; k++) {
                    float kk = f - k * 0.10f;
                    if (kk < 0) continue;
                    float px = nx[switchFrom] + (nx[switchTo] - nx[switchFrom]) * kk;
                    float py = ny[switchFrom] + (ny[switchTo] - ny[switchFrom]) * kk;
                    glow.setColor(0x88E8A33D);
                    c.drawCircle(px, py, (6 - k * 1.5f) * d, glow);
                    p.setStyle(Paint.Style.FILL);
                    p.setColor(0xFFE8A33D);
                    c.drawCircle(px, py, (2.6f - k * 0.7f) * d, p);
                }
            }

            // 中央文字已移到独立状态框（RouteHudOverlay.probeBox），这里不再画
            // 圆心呼吸点
            glow.setColor(0x335B9BFF);
            c.drawCircle(cx, cy, (10 + (float) Math.sin(pulse * 2) * 2) * d, glow);
            p.setStyle(Paint.Style.FILL);
            p.setColor(0x995B9BFF);
            c.drawCircle(cx, cy, 2.6f * d, p);
        }

        private int stColor(int i) {
            switch (st[i]) {
                case ST_PROBING: return 0xFF5B9BFF;
                case ST_OK: return 0xFF34D399;
                case ST_DROP: return 0xFFF87171;
                case ST_PICKED: return 0xFFE8A33D;
                default: return 0xFF3A4A63;
            }
        }

        /** 外部（选路开始时）把所有待测线切到探测态。 */
        void beginProbe() {
            for (int i = 0; i < st.length; i++) if (st[i] != ST_PICKED && st[i] != ST_DROP) st[i] = ST_PROBING;
            phase = "测线路 · 9 线并行探测中…";
            sub = "";
            invalidate();
        }

        /** 提交新任务时复位（探测前调用）。 */
        void resetForProbe() {
            lastLine = "";
            lastTick = 0;
            switchP = 1f;
            for (int i = 0; i < st.length; i++) { st[i] = ST_PROBING; dropWhy[i] = ""; extra[i] = ""; }
            pickedIdx = -1;
            pickedName = "";
            hudStage = "";
            hudMtime = 0;
            decisionFresh = 0;
            pickShownAt = 0;
            switchShownAt = 0;
            showSince = System.currentTimeMillis();
            phase = "测线路 · 9 线并行探测中…";
            sub = "";
            invalidate();
        }
    }
}
