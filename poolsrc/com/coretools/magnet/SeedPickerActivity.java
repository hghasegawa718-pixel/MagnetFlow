package com.coretools.magnet;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.view.Gravity;
import android.widget.TextView;
import android.widget.Toast;

import java.io.InputStream;

/**
 * 本地导入 .torrent 的「读文件 → 转 magnet → 走 magnet 预览」中转。
 * 不再有自己的文件列表 / 云端解析 / 本地 BT UI：解析出 magnet 后直接交给 NewUi.forcePreview，
 * 与粘贴 magnet 完全同一条路（预览文件列表 → 勾选 → 选路下载）。
 */
public final class SeedPickerActivity extends Activity {
    private static final int REQ_PICK = 0x7101;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        TextView status = new TextView(this);
        status.setText("正在读取种子文件…");
        status.setTextSize(16);
        status.setTextColor(0xFF16233F);
        status.setGravity(Gravity.CENTER);
        setContentView(status);

        // 系统「用磁流打开」.torrent：直接读 intent 里的 data
        Intent it = getIntent();
        if (it != null && Intent.ACTION_VIEW.equals(it.getAction()) && it.getData() != null) {
            parseUri(it.getData());
            return;
        }
        openPicker();
    }

    private void openPicker() {
        try {
            Intent it = new Intent(Intent.ACTION_OPEN_DOCUMENT);
            it.addCategory(Intent.CATEGORY_OPENABLE);
            it.setType("*/*");
            it.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"application/x-bittorrent", "application/octet-stream"});
            startActivityForResult(it, REQ_PICK);
        } catch (Throwable t) {
            toast("打不开文件选择器：" + t);
            finish();
        }
    }

    @Override protected void onActivityResult(int req, int res, Intent data) {
        super.onActivityResult(req, res, data);
        if (req != REQ_PICK) return;
        if (res != RESULT_OK || data == null || data.getData() == null) { finish(); return; }
        parseUri(data.getData());
    }

    private void parseUri(final Uri uri) {
        new Thread(new Runnable() {
            public void run() {
                try {
                    InputStream in = getContentResolver().openInputStream(uri);
                    byte[] raw = TorrentFile.readAll(in);
                    final TorrentFile.Info inf = TorrentFile.parse(raw);
                    runOnUiThread(new Runnable() {
                        public void run() {
                            // 与 magnet 同一条路：把 magnet 交回主界面走预览，本中转页退出
                            NewUi.previewFromTorrent(inf.magnet());
                            finish();
                        }
                    });
                } catch (final Throwable t) {
                    runOnUiThread(new Runnable() {
                        public void run() {
                            toast("解析失败：" + t.getMessage());
                            finish();
                        }
                    });
                }
            }
        }, "torrent-parse").start();
    }

    private void toast(String s) { Toast.makeText(this, s, Toast.LENGTH_SHORT).show(); }
}
