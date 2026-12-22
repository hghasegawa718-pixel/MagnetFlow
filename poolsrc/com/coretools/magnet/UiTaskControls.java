package com.coretools.magnet;

import android.content.Context;
import java.io.File;

/** 点击绑定渲染时的 Run；旧卡片不能控制之后新建的同名任务。 */
final class UiTaskControls {
    private UiTaskControls() { }

    static LiveTask.Run primary() {
        LiveTask.Run run = LiveTask.featured();
        if (current(run)) return run;
        run = null;
        for (LiveTask.Run item : LiveTask.parallelRuns()) {
            if (current(item) && (run == null || item.startAt < run.startAt)) run = item;
        }
        return run;
    }

    private static boolean current(LiveTask.Run run) {
        return run != null && !run.finished && LiveTask.RUNS.get(run.key) == run;
    }

    private static boolean legacy() {
        return LiveTask.RUNS.isEmpty() && LiveTask.running && !LiveTask.finished;
    }

    static boolean paused(LiveTask.Run run) {
        return run == null ? LiveTask.paused() : run.paused;
    }

    static String toggle(LiveTask.Run run) {
        if (current(run) && !run.cancel) {
            if (run.paused) LiveTask.resumeRun(run.key);
            else LiveTask.pauseRun(run.key);
        } else if (run == null && legacy()) {
            if (LiveTask.paused()) LiveTask.requestResume();
            else LiveTask.requestPause();
        } else return "任务已结束或发生变化";
        return paused(run) ? "已请求暂停" : "已请求继续";
    }

    static String cancel(Context context, LiveTask.Run run) {
        if (current(run)) {
            LiveTask.cancelRun(run.key);
        } else if (run == null && legacy()) {
            LiveTask.requestCancel();
            try {
                new File(context.getFilesDir(), "ctl_cancel").createNewFile();
                new File(context.getFilesDir(), "nextline.txt").delete();
                RetryPlan.clearPending();
            } catch (Exception ignored) { }
        } else return "任务已结束或发生变化";
        return "正在取消…";
    }
}
