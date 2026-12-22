package com.coretools.magnet;

import java.util.Arrays;
import java.util.concurrent.*;

/** Host-side integration: no Android methods, network, storage or real downloads. */
public final class TaskIsolationTest {
    private static void check(boolean condition, String label) {
        if (!condition) throw new AssertionError(label);
        System.out.println("PASS " + label);
    }

    public static void main(String[] args) throws Exception {
        LiveTask.Run a = new LiveTask.Run("a", "magnet:same", new TaskSelection("1", 3, "a\t11"), "dl-a");
        LiveTask.Run b = new LiveTask.Run("b", "magnet:same", new TaskSelection("2", 3, "b\t22"), "dl-b");
        a.running = b.running = true;
        a.startAt = 1; b.startAt = 2;
        LiveTask.RUNS.put(a.key, a);
        LiveTask.RUNS.put(b.key, b);
        check(LiveTask.anyActive() && LiveTask.featured() == a, "managed downloads protected without static mirror");
        LiveTask.requestPause();
        LiveTask.requestCancel();
        check(LiveTask.paused && LiveTask.cancel && !a.paused && !a.cancel && !b.cancel,
                "legacy service control cannot target the featured card");
        LiveTask.requestResume();
        LiveTask.cancel = false;
        ExecutorService workers = Executors.newFixedThreadPool(2);
        CyclicBarrier barrier = new CyclicBarrier(2);
        try {
            Future<Boolean> one = workers.submit(() -> {
                LiveTask.attachRun(a);
                try {
                    LiveTask.requestPause();
                    barrier.await(5, TimeUnit.SECONDS);
                    FutureTask<Boolean> child = new FutureTask<>(() -> LiveTask.cur() == a && Settings.selectedBytes() == 11);
                    new Thread(child).start();
                    return child.get(5, TimeUnit.SECONDS) && LiveTask.pausedNow() && Settings.partialPick()
                            && Arrays.equals(ParallelBt.priorities(a.selection), new int[]{1,0,0});
                } finally { LiveTask.detachRun(); }
            });
            Future<Boolean> two = workers.submit(() -> {
                LiveTask.attachRun(b);
                try {
                    barrier.await(5, TimeUnit.SECONDS);
                    return !LiveTask.pausedNow() && !LiveTask.cancelled() && Settings.selectedBytes() == 22
                            && Settings.selectedTotal() == 3 && "2".equals(Settings.selectedIdx(null))
                            && Arrays.equals(ParallelBt.priorities(b.selection), new int[]{0,1,0});
                } finally { LiveTask.detachRun(); }
            });
            check(one.get(10, TimeUnit.SECONDS) && two.get(10, TimeUnit.SECONDS), "concurrent selection, pause and child context isolation");
            check(workers.submit(() -> LiveTask.cur() == null).get(5, TimeUnit.SECONDS), "no task left on reused worker");
            LiveTask.attachRun(a);
            LiveTask.markCancelled();
            check(a.cancel && !a.paused && !b.cancel && !LiveTask.cancel, "engine cancellation stays local");
            LiveTask.finish();
            check(LiveTask.RUNS.get("a") == a, "transport finish cannot remove a managed task");
            a.finished = true;
            LiveTask.RUNS.remove(a.key, a);
            check(LiveTask.featured() == b && UiTaskControls.toggle(a).contains("结束") && !b.paused,
                    "promote next task and ignore stale UI callbacks");
        } finally {
            workers.shutdownNow();
            LiveTask.detachRun();
            LiveTask.RUNS.clear();
        }
        check(!LiveTask.anyActive() && LiveTask.featured() == null, "empty task table has no ghost card");
    }
}
