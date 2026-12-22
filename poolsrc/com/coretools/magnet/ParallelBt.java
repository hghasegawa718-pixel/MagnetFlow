package com.coretools.magnet;

import android.content.Context;
import java.io.File;

/** Run BT synchronously on the owning TaskRunner thread. No second task table or worker. */
public final class ParallelBt {
    private ParallelBt() { }

    static int[] priorities(TaskSelection selection) {
        if (!selection.partial()) return null;
        int[] result = new int[selection.total];
        for (int index : selection.files()) result[index - 1] = 1;
        return result;
    }

    static void runBt(Context ctx, final LiveTask.Run run) {
        if (LiveTask.cur() != run) throw new IllegalStateException("BT 任务上下文不一致");
        File dir = TaskRunner.directory(ctx, run, "bt");
        BtDownload.doRun(ctx, run.magnet, priorities(run.selection), dir, new BtDownload.Listener() {
            public void onState(String s) { run.stage = s; }
            public void onProgress(long done, long total, long bps) { /* LiveTask.progress owns updates. */ }
            public void onDone(File dir) { /* BtDownload published the selected output set. */ }
            public void onError(String msg) { run.attemptError = msg == null ? "BT 失败" : msg; }
        });
    }
}
