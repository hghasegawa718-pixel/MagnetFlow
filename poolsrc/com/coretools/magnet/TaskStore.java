package com.coretools.magnet;

import android.content.Context;
import android.util.Log;
import java.io.*;
import java.util.*;
import org.json.JSONObject;

/** Android adapter for TaskStorage. Readers see either the old or the new history. */
public final class TaskStore {
    private static final String TAG = "TaskStore";
    private TaskStore() { }
    private static File history(Context ctx) { return new File(ctx.getFilesDir(), "tasks.jsonl"); }
    private static void warn(String op, Exception e) { Log.w(TAG, op + ": " + e.getClass().getSimpleName()); }

    public static void addFailed(Context ctx, String source, String name, String reason) {
        try {
            JSONObject row = TaskStorage.row(source, name == null ? "未知任务" : name, 0, "");
            row.put("failed", reason == null ? "失败" : reason);
            TaskStorage.add(history(ctx), Collections.singletonList(row));
            NewUi.requestRefresh();
        } catch (Exception e) { warn("failure record", e); }
    }

    public static void add(Context ctx, String source, List<PubMove.Moved> moved) {
        if (moved == null || moved.isEmpty()) return;
        try {
            List<JSONObject> rows = new ArrayList<>();
            for (PubMove.Moved m : moved) {
                if (m == null || m.size <= 0 || m.uri == null) continue;
                if (m.uri.startsWith("file:///")) {
                    File target = new File(m.uri.substring(7));
                    if (!target.isFile() || target.length() != m.size) continue;
                } else if (!m.uri.matches("content://media/(external|external_primary)/downloads/[0-9]+")) continue;
                rows.add(TaskStorage.row(source, m.name, m.size, m.uri));
            }
            if (!rows.isEmpty()) persistCompleted(ctx, rows);
        } catch (Exception e) { warn("add", e); }
    }

    private static boolean persistCompleted(Context ctx, List<JSONObject> rows) throws Exception {
        LiveTask.Run run = LiveTask.cur();
        if (run != null) for (JSONObject row : rows) row.put("taskId", run.key);
        int count = TaskStorage.add(history(ctx), rows);
        if (count > 0 && run != null) {
            run.publishedCount.addAndGet(count);
            run.published = true;
            TaskRunner.checkpoint(run);
        }
        if (count > 0) {
            DownloadWatcher.published(ctx, rows.get(0));
            NewUi.requestRefresh();
        }
        return count > 0;
    }

    /** Avoid a second publication when both the engine and listener report the same file. */
    public static void addFile(Context ctx, String source, File f) {
        if (ctx == null || f == null) return;
        synchronized (PubMove.lockFor(f)) {
            try {
                LiveTask.Run run = LiveTask.cur();
                if (run != null && (run.cancel || run.finished)) return;
                if (!TaskStorage.isOutput(f) || !f.getCanonicalFile().equals(new File(f.getParentFile().getCanonicalFile(), f.getName()))) return;
                long size = f.length(), modified = f.lastModified();
                if (size <= 8192 && looksLikeWsState(f)) return;
                String path = f.getAbsolutePath();
                for (JSONObject o : TaskStorage.list(history(ctx), false)) {
                    if (o.optLong("size", -1) != size) continue;
                    if (("file://" + path).equals(o.optString("uri"))) return;
                    if (path.equals(o.optString("origin")) && modified == o.optLong("modified", -1)
                            && run != null && run.key.equals(o.optString("taskId"))) return;
                }
                String name = f.getName();
                if (name.startsWith("dl-") || name.matches("[0-9a-fA-F-]{12,}")) {
                    String real = realNameOf(name);
                    if (real == null && run != null) real = run.name;
                    if (real != null && !real.startsWith("magnet:")) name = TaskStorage.displayName(f, real);
                }
                PubMove.Moved dest = PubMove.copyOnly(ctx, f, name, size);
                if (dest == null) {
                    if (run != null) run.publishFailed = true;
                    Log.w(TAG, "发布失败，源文件已保留");
                    return;
                }
                JSONObject row = TaskStorage.row(source, dest.name, size, dest.uri)
                        .put("origin", path).put("modified", modified);
                if (persistCompleted(ctx, Collections.singletonList(row))) PubMove.cleanSource(f, size, modified);
            } catch (Exception e) {
                if (LiveTask.cur() != null) LiveTask.cur().publishFailed = true;
                warn("addFile", e);
            }
        }
    }

    public static void addFiles(Context ctx, String source, File dir, long minMtime) {
        try {
            LiveTask.Run run = LiveTask.cur();
            if (run != null && run.managed && !run.selection.names.isEmpty()) {
                addFilesByName(ctx, source, dir, null);
                return;
            }
            for (File f : TaskStorage.outputs(dir)) if (f.lastModified() >= minMtime) addFile(ctx, source, f);
        } catch (IOException e) { warn("outputs", e); }
    }

    public static void addFilesByName(Context ctx, String source, File dir, Set<String> names) {
        if (names != null && names.isEmpty()) return;
        try {
            List<File> outputs = TaskStorage.outputs(dir);
            LiveTask.Run run = LiveTask.cur();
            if (run != null && run.selection != null && !run.selection.names.isEmpty()) {
                List<String> actual = new ArrayList<>();
                List<Long> sizes = new ArrayList<>();
                for (File f : outputs) { actual.add(f.getName()); sizes.add(f.length()); }
                for (int index : SelectedOutputs.indices(run.selection, actual, sizes)) {
                    File f = outputs.get(index);
                    if (names == null || names.contains(f.getName())) addFile(ctx, source, f);
                }
            } else {
                if (names != null) for (File f : outputs) if (names.contains(f.getName())) addFile(ctx, source, f);
            }
        } catch (IllegalArgumentException e) {
            if (LiveTask.cur() != null) LiveTask.cur().attemptError = "文件清单与实际产物不一致";
        } catch (IOException e) { warn("selected outputs", e); }
    }

    private static final Map<String,String> NAMES = new LinkedHashMap<>();
    private static String nameKey(String name) {
        String key = name.startsWith("dl-") ? name.substring(3) : name;
        LiveTask.Run run = LiveTask.cur();
        return (run == null ? "" : run.key + ":") + key.substring(0, Math.min(12, key.length())).toLowerCase(Locale.ROOT);
    }
    public static synchronized void noteName(String key, String realName) {
        if (key == null || realName == null) return;
        NAMES.put(nameKey(key), realName);
        if (NAMES.size() > 200) NAMES.remove(NAMES.keySet().iterator().next());
    }
    private static synchronized String realNameOf(String key) { return NAMES.get(nameKey(key)); }

    /** Legacy callback: only accept explicitly completed outputs, never infer completion from idle time. */
    public static void sweep(Context ctx) {
        if (ctx == null || LiveTask.anyActive()) return;
        DirCleanup.sweepAsync(ctx);
    }
    public static void sweepDelayed(Context ctx) { sweep(ctx); }

    public static void startTask(Context ctx, String name) {
        if (ctx == null) return;
        try {
            JSONObject row = TaskStorage.row("", name == null ? "" : name, 0, "").put("running", true);
            TaskStorage.add(history(ctx), Collections.singletonList(row));
        } catch (Exception e) { warn("start", e); }
    }
    public static void endTask(Context ctx) {
        if (ctx == null) return;
        try { TaskStorage.endRunning(history(ctx), false); } catch (IOException e) { warn("end", e); }
    }
    public static void clearRunning(Context ctx) { endTask(ctx); }
    public static List<JSONObject> listRunning(Context ctx) { return rows(ctx, true); }
    public static List<JSONObject> list(Context ctx) { return rows(ctx, false); }
    private static List<JSONObject> rows(Context ctx, boolean running) {
        try { return TaskStorage.list(history(ctx), running); }
        catch (Exception e) { warn("list", e); return new ArrayList<>(); }
    }
    public static void clear(Context ctx) {
        try { TaskStorage.clear(history(ctx)); } catch (IOException e) { warn("clear", e); }
    }
    /** Compatibility for older callers. Ambiguous rows must be selected in the UI. */
    public static void remove(Context ctx, long ts, String name) {
        String key = null;
        for (JSONObject o : list(ctx)) {
            if (ts != o.optLong("ts", -1) || !o.optString("name", "").equals(name)) continue;
            if (key != null) return;
            key = TaskDeletion.key(o);
        }
        if (key != null) deleteSelected(ctx, Collections.singleton(key), false);
    }

    static TaskDeletion.Result deleteSelected(final Context ctx, Set<String> keys, boolean withFiles) {
        List<JSONObject> snapshot;
        try { snapshot = TaskStorage.deletionSnapshot(history(ctx)); }
        catch (IOException | SecurityException e) {
            TaskDeletion.Result failure = new TaskDeletion.Result();
            failure.failed = keys.size();
            failure.reason = "读取历史失败，未执行删除";
            return failure;
        }
        TaskDeletion.Result result = TaskDeletion.prepare(snapshot, keys, withFiles, new TaskDeletion.Storage() {
            public File[] roots() {
                return new File[]{new File(ctx.getFilesDir(), "downloads"), ctx.getExternalFilesDir("downloads"),
                        new File(android.os.Environment.getExternalStoragePublicDirectory(
                                android.os.Environment.DIRECTORY_DOWNLOADS), PubMove.SUB)};
            }
            public boolean deleteMedia(String address, long size) {
                android.net.Uri uri = android.net.Uri.parse(address);
                android.content.ContentResolver resolver = ctx.getContentResolver();
                String folder = android.os.Environment.DIRECTORY_DOWNLOADS + "/" + PubMove.SUB + "/";
                try (android.database.Cursor c = resolver.query(uri, new String[]{"_size", "relative_path"}, null, null, null)) {
                    if (c == null || !c.moveToFirst() || c.isNull(0) || c.getLong(0) != size) return false;
                    String path = c.getString(1);
                    if (!folder.equals(path) && !folder.equals(path + "/")) return false;
                }
                return resolver.delete(uri, null, null) == 1;
            }
        });
        result.commit(history(ctx));
        Log.i(TAG, "deleteSelected files=" + result.files + " rows=" + result.removed + " failed=" + result.failed);
        return result;
    }
    private static boolean looksLikeWsState(File f) {
        try (BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"))) {
            String line = br.readLine();
            if (line == null || !line.trim().matches("\\d+")) return false;
            int count = 0;
            while ((line = br.readLine()) != null && count < 5) {
                if (line.trim().isEmpty()) continue;
                if (!line.trim().matches("\\d+,\\d+,\\d+")) return false;
                count++;
            }
            return count > 0;
        } catch (IOException e) { return false; }
    }
}
