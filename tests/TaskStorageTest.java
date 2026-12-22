package com.coretools.magnet;

import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import org.json.JSONObject;

public final class TaskStorageTest {
    private static void check(boolean value, String label) {
        if (!value) throw new AssertionError(label);
        System.out.println("PASS " + label);
    }

    public static void main(String[] args) throws Exception {
        Path root = Files.createTempDirectory("mf-store-");
        File db = root.resolve("tasks.jsonl").toFile();
        JSONObject a = TaskStorage.row("bt", "demo", 3, "file:///a").put("ts", 10);
        JSONObject b = TaskStorage.row("bt", "demo", 3, "file:///b").put("ts", 10);
        JSONObject live = TaskStorage.row("bt", "live", 0, "").put("running", true);
        check(TaskStorage.add(db, Arrays.asList(a,b,live)) == 3 && !TaskDeletion.key(a).equals(TaskDeletion.key(b)), "independent record ids for equal-sized files");
        check(TaskStorage.add(db, Collections.singletonList(TaskStorage.row("bt", "other", 3, "file:///a"))) == 0, "same URI added once");
        check(TaskStorage.list(db, true).size() == 1 && TaskStorage.list(db, false).size() == 2, "running and history split");
        ExecutorService pool = Executors.newFixedThreadPool(3);
        try {
            List<Future<Integer>> ops = new ArrayList<>();
            for (int i = 0; i < 15; i++) {
                final int n = i;
                ops.add(pool.submit(() -> TaskStorage.add(db, Collections.singletonList(TaskStorage.row("bt", "f", 3, "file:///f" + n)))));
            }
            ops.add(pool.submit(() -> TaskStorage.remove(db, Collections.singleton(TaskDeletion.key(a)))));
            for (Future<Integer> op : ops) if (op.get() != 1) throw new AssertionError("lost update");
        } finally { pool.shutdownNow(); }
        check(TaskStorage.list(db,false).size() == 16, "concurrent append/delete keeps unrelated rows");
        List<JSONObject> batch = new ArrayList<>();
        for (int i = 0; i < 105; i++) batch.add(TaskStorage.row("bt", "r", 3, "file:///batch" + i));
        TaskStorage.add(db, batch);
        check(TaskStorage.list(db,false).size() == 100 && TaskStorage.list(db,true).size() == 1, "history cap preserves running rows");
        check(TaskStorage.endRunning(db,false) == 1 && TaskStorage.list(db,true).isEmpty(), "terminal removal");
        File src = Files.write(root.resolve("data.bin"), new byte[]{1,2,3}).toFile();
        File pub = Files.createDirectory(root.resolve("public")).toFile();
        File old = Files.write(pub.toPath().resolve("data.bin"), new byte[]{0}).toFile();
        File copy = TaskStorage.publishLocal(src,pub,"data.bin",3);
        check(old.length() == 1 && copy.getName().equals("data (1).bin") && copy.length() == 3, "no clobber on same name");
        try { TaskStorage.publishLocal(src,pub,"bad.bin",5); throw new AssertionError("expected short write"); }
        catch (IOException expected) { check(src.length() == 3 && !new File(pub,"bad.bin").exists(), "source retained after failed publication"); }
        Files.write(root.resolve("data.wsstate"), new byte[]{1});
        check(!TaskStorage.isOutput(root.resolve("data.wsstate").toFile()) && !TaskStorage.isOutput(pub), "exclude transport state and directories");
    }
}
