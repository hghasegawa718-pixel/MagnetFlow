package com.coretools.magnet;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

/**
 * 选 .torrent → 解析 → 显示种子内容列表 → 确认后交给主界面开始下载。
 * 只负责「种子转磁力」，不动下载链路。
 */
public final class SeedPickerActivity extends Activity {
    private static final int REQ_PICK = 0x7101;

    private LinearLayout list;
    private TextView summary;
    private TorrentFile.Info info;
    private final List<CheckBox> boxes = new ArrayList<CheckBox>();
    private CheckBox localBox;
    private java.util.List<PikpakPick.Item> cloudItems;
    private boolean cloudReused;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(0xFFF7F8FB);
        root.setPadding(dp(16), dp(18), dp(16), dp(16));

        TextView title = new TextView(this);
        title.setText("添加种子文件");
        title.setTextSize(TypedValue.COMPLEX_UNIT_SP, 18);
        title.setTextColor(0xFF16233F);
        title.setTypeface(title.getTypeface(), android.graphics.Typeface.BOLD);
        root.addView(title);

        summary = new TextView(this);
        summary.setText("选择一个 .torrent 文件，先看内容再决定下载");
        summary.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
        summary.setTextColor(0xFF6B7280);
        LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        sp.topMargin = dp(6);
        root.addView(summary, sp);

        Button pick = new Button(this);
        pick.setText("选择 .torrent 文件");
        LinearLayout.LayoutParams pp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        pp.topMargin = dp(14);
        root.addView(pick, pp);
        pick.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { openPicker(); }
        });

        final android.widget.TextView cloudInfo = new android.widget.TextView(this);
        cloudInfo.setTextSize(11);
        cloudInfo.setText("云端剩余空间：查询中…");
        LinearLayout.LayoutParams cip = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        cip.topMargin = dp(6);
        root.addView(cloudInfo, cip);
        new Thread(new Runnable() {
            public void run() {
                final String free = PikpakPick.freeText(SeedPickerActivity.this);
                runOnUiThread(new Runnable() {
                    public void run() {
                        cloudInfo.setText(free.length() == 0 ? "云端剩余空间：查不到（账号不可用）"
                                : "云端剩余空间：pikpak " + free + "（免费号 6 GB，超了换号或先清云端）");
                    }
                });
            }
        }, "pk-free").start();

        Button cloudBtn = new Button(this);
        cloudBtn.setText("云端解析（pikpak）→ 选文件");
        LinearLayout.LayoutParams cbp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        cbp.topMargin = dp(6);
        root.addView(cloudBtn, cbp);
        cloudBtn.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                if (info == null) { toast("先选一个种子文件"); return; }
                startCloudResolve();
            }
        });

        ScrollView sc = new ScrollView(this);
        list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        sc.addView(list);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f);
        lp.topMargin = dp(12);
        root.addView(sc, lp);

        LinearLayout bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.HORIZONTAL);
        bar.setGravity(Gravity.END);
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bp.topMargin = dp(8);
        root.addView(bar, bp);
        bar.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 1f));

        Button cancel = new Button(this);
        cancel.setText("取消");
        bar.addView(cancel);
        cancel.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { finish(); }
        });

        final CheckBox localOnly = new CheckBox(this);
        localBox = localOnly;
        localOnly.setText("只下选中（本地 BT，需要能走 UDP 的代理）");
        localOnly.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11);
        localOnly.setTextColor(0xFF16233F);
        localOnly.setChecked(false);   // 默认走云端，本地 BT 依赖 DHT 环境
        LinearLayout.LayoutParams lop = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lop.rightMargin = dp(8);
        bar.addView(localOnly, lop);

        Button go = new Button(this);
        go.setText("开始下载");
        bar.addView(go);
        go.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) { submit(); }
        });

        setContentView(root);
        openPicker();
    }

    /** 提交 pikpak 离线并等文件列表；失败给重试。 */
    private void startCloudResolve() {
        cloudReused = false;
        summary.setText("提交 pikpak 离线，等云端解析…");
        PikpakPick.resolve(this, info.magnet(), new PikpakPick.Listener() {
            public void onStage(final String st) {
                if (st != null && st.contains("已有这个任务")) cloudReused = true;
                runOnUiThread(new Runnable() { public void run() { summary.setText(st); } });
            }
            public void onFiles(final java.util.List<PikpakPick.Item> files) {
                runOnUiThread(new Runnable() { public void run() {
                    if (isFinishing() || isDestroyed()) return;
                    showCloud(files);
                }});
            }
            public void onError(final String m) {
                runOnUiThread(new Runnable() { public void run() {
                    if (isFinishing() || isDestroyed()) return;   // 云端解析要等 4 分钟，期间用户可能已经退出
                    summary.setText("云端解析失败：" + m
                            + "\n（pikpak 离线接口要过行为验证，提交常被拒；建议改用「只下选中（本地 BT）」）");
                    new android.app.AlertDialog.Builder(SeedPickerActivity.this)
                            .setTitle("云端解析失败")
                            .setMessage(m + "\n\n要再试一次吗？")
                            .setPositiveButton("重试", new android.content.DialogInterface.OnClickListener() {
                                public void onClick(android.content.DialogInterface d, int w) {
                                    startCloudResolve();
                                }
                            })
                            .setNegativeButton("算了", null)
                            .show();
                }});
            }
        });
    }

    private void openPicker() {
        Intent it = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        it.addCategory(Intent.CATEGORY_OPENABLE);
        it.setType("*/*");
        it.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"application/x-bittorrent", "application/octet-stream"});
        try {
            startActivityForResult(it, REQ_PICK);
        } catch (Throwable t) {
            toast("打不开文件选择器：" + t);
        }
    }

    @Override protected void onActivityResult(int req, int res, Intent data) {
        super.onActivityResult(req, res, data);
        if (req != REQ_PICK) return;
        if (res != RESULT_OK || data == null || data.getData() == null) { finish(); return; }
        final Uri uri = data.getData();
        new Thread(new Runnable() {
            public void run() {
                try {
                    InputStream in = getContentResolver().openInputStream(uri);
                    byte[] raw = TorrentFile.readAll(in);
                    final TorrentFile.Info inf = TorrentFile.parse(raw);
                    runOnUiThread(new Runnable() {
                        public void run() { showInfo(inf); }
                    });
                } catch (final Throwable t) {
                    runOnUiThread(new Runnable() {
                        public void run() { toast("解析失败：" + t.getMessage()); }
                    });
                }
            }
        }, "torrent-parse").start();
    }

    private void showInfo(TorrentFile.Info inf) {
        info = inf;
        cloudItems = null;   // 换种子后清掉上一次的云端解析结果，避免下载错文件
        list.removeAllViews();
        boxes.clear();
        summary.setText(inf.name + "\n" + inf.files.size() + " 个文件 · " + human(inf.total)
                + (inf.trackers.isEmpty() ? " · 无 tracker（只能靠 DHT）"
                        : " · " + inf.trackers.size() + " 个 tracker")
                + "\ninfohash: " + inf.infohash);
        summary.setTextColor(0xFF16233F);
        for (TorrentFile.Entry e : inf.files) {
            CheckBox cb = new CheckBox(this);
            cb.setText(e.path + "    " + human(e.size));
            cb.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
            cb.setTextColor(0xFF16233F);
            cb.setChecked(true);
            boxes.add(cb);
            list.addView(cb);
        }
        TextView note = new TextView(this);
        note.setText("勾选 + 「只下选中」= 本地 BT，只下打勾的文件（走 DHT/peer，速度看种子热度）。"
                + "\n不勾 = 交给云端线路：terabox 会按勾选只离线选中项（推荐），pikpak 离线最近常被风控拦。");
        note.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11);
        note.setTextColor(0xFF6B7280);
        LinearLayout.LayoutParams np = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        np.topMargin = dp(10);
        list.addView(note, np);
    }

    private void showCloud(java.util.List<PikpakPick.Item> files) {
        cloudItems = files;
        list.removeAllViews();
        boxes.clear();
        long total = 0;
        for (PikpakPick.Item it : files) {
            CheckBox cb = new CheckBox(this);
            cb.setText(it.name + "    " + PikpakPick.human(it.size));
            cb.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
            cb.setTextColor(0xFF16233F);
            cb.setChecked(true);
            boxes.add(cb);
            list.addView(cb);
            total += it.size;
        }
        if (cloudReused) {
            summary.setText("云端已有这个任务，直接列文件（没重复提交，云端不多占空间）"
                    + "\n" + files.size() + " 个文件 · " + PikpakPick.human(total) + "，勾选后点「开始下载」");
        } else {
            summary.setText("云端解析完成：" + files.size() + " 个文件 · " + PikpakPick.human(total)
                    + "\n勾选后点「开始下载」，只下选中的文件");
        }
        summary.setTextColor(0xFF16233F);
    }

    private void startCloud() {
        if (cloudItems == null) { toast("先做一次云端解析"); return; }
        java.util.List<PikpakPick.Item> chosen = new java.util.ArrayList<PikpakPick.Item>();
        for (int i = 0; i < cloudItems.size(); i++) {
            if (i < boxes.size() && boxes.get(i).isChecked()) chosen.add(cloudItems.get(i));
        }
        if (chosen.isEmpty()) { toast("至少要勾一个文件"); return; }
        final java.io.File dir = getExternalFilesDir("downloads");
        PikpakPick.download(SeedPickerActivity.this, chosen, dir, new PikpakPick.Dl() {
            public void onProgress(final String name, final long d, final long t) {
                runOnUiThread(new Runnable() { public void run() {
                    summary.setText(name + "\n" + PikpakPick.human(d) + " / " + PikpakPick.human(t));
                }});
            }
            public void onDone(final java.io.File f) {
                runOnUiThread(new Runnable() { public void run() {
                    summary.setText("完成，已保存到 " + f.getAbsolutePath());
                    toast("下载完成");
                }});
            }
            public void onError(final String m) {
                runOnUiThread(new Runnable() { public void run() {
                    summary.setText("下载失败：" + m); toast("下载失败：" + m);
                }});
            }
        });
    }

    private void submit() {
        if (cloudItems != null && cloudItems.size() > 0) { startCloud(); return; }
        if (info == null) { toast("先选一个种子文件"); return; }
        boolean local = localBox != null && localBox.isChecked();
        if (local) { startLocal(); return; }
        try {
            // 写入同一份提交快照，避免轮询线程先读到磁力、后读到勾选。
            StringBuilder csv = new StringBuilder();
            StringBuilder names = new StringBuilder();
            int on = 0;
            for (int i = 0; i < boxes.size(); i++) {
                if (boxes.get(i).isChecked()) {
                    if (csv.length() > 0) csv.append(',');
                    csv.append(i + 1);
                    TorrentFile.Entry entry = info.files.get(i);
                    if (names.length() > 0) names.append('\n');
                    names.append(new java.io.File(entry.path).getName()).append('\t').append(entry.size);
                    on++;
                }
            }
            if (on == 0) { toast("至少要勾一个文件"); return; }
            getSharedPreferences("cfg", MODE_PRIVATE).edit()
                    .putString("pending_idx", on < boxes.size() ? csv.toString() : "")
                    .putInt("pending_total", boxes.size()).putString("pending_names", names.toString())
                    .putString("pending_magnet", info.magnet()).apply();
        } catch (Throwable t) { toast("保存失败"); return; }
        toast("已交给云端线路：" + info.name);
        finish();
    }

    /** 只下勾选的文件，走本地 BT（libtorrent 文件优先级）。 */
    private void startLocal() {
        int[] pick = new int[info.files.size()];
        int chosen = 0;
        for (int i = 0; i < pick.length; i++) {
            boolean on = boxes.size() > i && boxes.get(i).isChecked();
            pick[i] = on ? 1 : 0;
            if (on) chosen++;
        }
        if (chosen == 0) { toast("至少要勾一个文件"); return; }
        final java.io.File dir = getExternalFilesDir("downloads");
        final int[] p = pick;
        final int n = chosen;
        BtDownload.start(this, info.magnet(), p, dir, new BtDownload.Listener() {
            public void onState(final String s) { runOnUiThread(new Runnable() { public void run() { summary.setText(s); } }); }
            public void onProgress(final long d, final long t, final long bps) {
                runOnUiThread(new Runnable() { public void run() {
                    summary.setText(human(d) + " / " + human(t) + "  ·  " + human(bps) + "/s  ·  选中 " + n + " 个文件");
                }});
            }
            public void onDone(final java.io.File f) {
                runOnUiThread(new Runnable() { public void run() {
                    summary.setText("完成，已保存到 " + f.getAbsolutePath());
                    toast("下载完成");
                }});
            }
            public void onError(final String m) {
                runOnUiThread(new Runnable() { public void run() { summary.setText("失败：" + m); toast("失败：" + m); }});
            }
        });
    }

    private void toast(String s) { Toast.makeText(this, s, Toast.LENGTH_SHORT).show(); }

    private int dp(int v) {
        return (int) (v * getResources().getDisplayMetrics().density + 0.5f);
    }

    private static String human(long b) {
        if (b >= 1L << 30) return String.format("%.2f GB", b / 1073741824.0);
        if (b >= 1L << 20) return String.format("%.1f MB", b / 1048576.0);
        if (b >= 1024) return (b / 1024) + " KB";
        return b + " B";
    }
}
