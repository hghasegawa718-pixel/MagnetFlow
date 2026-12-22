package com.coretools.magnet;

import org.json.JSONObject;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;
import static java.nio.charset.StandardCharsets.UTF_8;

/** Host JVM. No Android, no network, only this test's temporary directory. */
public final class TaskDeletionTest {
    static final String MEDIA = "content://media/external/downloads/";
    static JSONObject row(String uri) throws Exception {
        return new JSONObject().put("ts", 123).put("name", "same").put("size", 3).put("uri", uri);
    }
    static Set<String> keys(JSONObject... rows) {
        Set<String> out = new LinkedHashSet<>();
        for (JSONObject row : rows) out.add(TaskDeletion.key(row));
        return out;
    }
    static void check(boolean ok, String label) {
        if (!ok) throw new AssertionError(label);
        System.out.println("PASS " + label);
    }
    public static void main(String[] args) throws Exception {
        Path dir = Files.createTempDirectory("mf-history-");
        Path root = Files.createDirectory(dir.resolve("downloads"));
        Path file = Files.write(root.resolve("文件 #1?%20.mp4"), new byte[3]);
        Path other = Files.write(dir.resolve("unrelated"), new byte[3]);
        Path db = dir.resolve("tasks.jsonl");
        List<String> calls = new ArrayList<>();
        TaskDeletion.Storage storage = new TaskDeletion.Storage() {
            public File[] roots() { return new File[]{null, root.toFile()}; }
            public boolean deleteMedia(String uri, long size) {
                calls.add(uri);
                if (uri.endsWith("3")) throw new SecurityException();
                return uri.equals(MEDIA + "1") && size == 3;
            }
        };
        JSONObject a = row(MEDIA + "1"), b = row(MEDIA + "2"), c = row(MEDIA + "3");
        JSONObject local = row("file://" + file), outside = row("file://" + other);
        JSONObject failed = row("").put("size", 0).put("failed", "cancelled");
        JSONObject running = row("").put("running", true);
        JSONObject unknown = row("content://media/external/downloads");
        JSONObject later = row(MEDIA + "4");
        List<JSONObject> rows = Arrays.asList(a, b, c, local, outside, failed, running, unknown);
        check(keys(a, b, c).size() == 3, "same timestamp and name, distinct item URIs");
        TaskDeletion.Result result = TaskDeletion.prepare(rows, keys(local, a, b, c, outside, failed, running, unknown), true, storage);
        check(!Files.exists(file) && Files.exists(other), "literal special characters; outside file untouched");
        check(calls.equals(Arrays.asList(MEDIA + "1", MEDIA + "2", MEDIA + "3")), "only selected item URIs; no collection delete");
        check(result.files == 2 && result.failed == 5 && result.ready.equals(keys(local, a, failed)), "partial success, zero rows, denied, running, failed placeholder");
        List<String> content = new ArrayList<>(Arrays.asList("bad-line", later.toString()));
        for (JSONObject o : rows) content.add(o.toString());
        Files.write(db, content, UTF_8);
        result.commit(db.toFile());
        content.removeAll(Arrays.asList(local.toString(), a.toString(), failed.toString()));
        check(result.removed == 3 && Files.readAllLines(db, UTF_8).equals(content), "preserve new, malformed, running and failed rows");
        TaskDeletion.Result only = TaskDeletion.prepare(rows, keys(b, outside), false, storage);
        only.commit(db.toFile());
        check(only.removed == 2 && only.files == 0 && calls.size() == 3 && Files.exists(other), "record-only does not call storage");
        TaskDeletion.Result stale = TaskDeletion.prepare(Arrays.asList(a, a), keys(a, b), true, storage);
        check(stale.failed == 2 && calls.size() == 3, "duplicate and missing rows fail closed");
        TaskDeletion.Result error = TaskDeletion.prepare(rows, keys(c), false, storage);
        error.commit(dir.resolve("missing.jsonl").toFile());
        check(error.failed == 1 && error.removed == 0, "history IO failure is not success");
        Files.write(file, new byte[4]);
        check(TaskDeletion.prepare(rows, keys(local), true, storage).failed == 1 && Files.size(file) == 4, "changed file kept");
        JSONObject alias = row(MEDIA + "1").put("recordId", "alias");
        List<JSONObject> shared = Arrays.asList(a, alias);
        calls.clear();
        TaskDeletion.Result held = TaskDeletion.prepare(shared, keys(a), true, storage);
        check(held.failed == 1 && held.ready.isEmpty() && calls.isEmpty(), "keep unselected reference alive");
        TaskDeletion.Result both = TaskDeletion.prepare(shared, keys(a, alias), true, storage);
        check(both.files == 1 && both.ready.size() == 2 && calls.size() == 1, "shared URI deleted once for two selected records");
        calls.clear();
        alias.put("size", 4);
        TaskDeletion.Result conflict = TaskDeletion.prepare(shared, keys(alias, a), true, storage);
        check(conflict.failed == 2 && calls.isEmpty(), "conflicting references never delete a file");
        TaskDeletion.Result recordOnly = TaskDeletion.prepare(shared, keys(alias), false, storage);
        check(recordOnly.ready.equals(keys(alias)) && calls.isEmpty(), "shared record-only operation is independent");
        JSONObject denied = row(MEDIA + "3").put("recordId", "denied");
        TaskDeletion.Result blocked = TaskDeletion.prepare(Arrays.asList(c, denied), keys(c, denied), true, storage);
        check(blocked.failed == 2 && blocked.ready.isEmpty() && calls.size() == 1, "do not repeat denied provider requests");
        calls.clear();
        JSONObject active = row(MEDIA + "1").put("running", true).put("recordId", "live");
        Files.write(db, Arrays.asList(a.toString(), active.toString()), UTF_8);
        TaskDeletion.Result protectedItem = TaskDeletion.prepare(TaskStorage.deletionSnapshot(db.toFile()), keys(a), true, storage);
        check(protectedItem.failed == 1 && calls.isEmpty(), "active URI protected by the same snapshot as history");
        System.out.println("Fixtures: " + dir);
    }
}
