package com.coretools.magnet;

import org.json.JSONObject;
import java.io.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/** Crash recovery metadata only. Actual byte ranges belong to the transport. */
final class TaskJournal {
    static final class Entry {
        final String id, magnet, preferred;
        final TaskSelection selection;
        final boolean paused;
        Entry(String id, String magnet, TaskSelection selection, String preferred, boolean paused) {
            if (!UUID.fromString(id).toString().equals(id) || !magnet.startsWith("magnet:"))
                throw new IllegalArgumentException("任务快照无效");
            this.id = id;
            this.magnet = magnet;
            this.selection = selection;
            this.preferred = preferred;
            this.paused = paused;
        }
    }

    private final File dir;
    private final File history;
    TaskJournal(File files) {
        dir = new File(files, "active-downloads");
        history = new File(files, "tasks.jsonl");
    }

    synchronized void save(Entry entry, long now) throws Exception {
        if (!dir.isDirectory() && !dir.mkdirs() && !dir.isDirectory()) throw new IOException("journal directory");
        JSONObject row = new JSONObject().put("version", 1).put("id", entry.id).put("t", now)
                .put("magnet", entry.magnet).put("line", entry.preferred).put("paused", entry.paused)
                .put("idx", entry.selection.csv).put("total", entry.selection.total).put("names", entry.selection.names);
        File dest = new File(dir, entry.id + ".json");
        File tmp = File.createTempFile("run-", ".tmp", dir);
        try {
            try (FileOutputStream stream = new FileOutputStream(tmp)) {
                stream.write(row.toString().getBytes("UTF-8"));
                stream.getFD().sync();
            }
            if (!tmp.renameTo(dest)) throw new IOException("journal replace");
        } finally { if (tmp.exists()) tmp.delete(); }
    }

    synchronized boolean finish(String id) {
        if (!UUID.fromString(id).toString().equals(id)) return false;
        File file = new File(dir, id + ".json");
        return !file.exists() || file.delete();
    }

    synchronized List<Entry> load(long now) {
        List<Entry> result = new ArrayList<>();
        File[] files = dir.listFiles();
        if (files == null) return result;
        for (File f : files) {
            if (!f.getName().endsWith(".json") || !f.isFile() || f.length() > 4 * 1024 * 1024) continue;
            try (BufferedReader in = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"))) {
                JSONObject row = new JSONObject(in.readLine());
                long stamp = row.getLong("t");
                if (row.getInt("version") != 1 || stamp > now || stamp <= now - 86400000L) continue;
                if (!f.getName().equals(row.getString("id") + ".json")) continue;
                TaskSelection selection = new TaskSelection(row.getString("idx"), row.getInt("total"), row.getString("names"));
                result.add(new Entry(row.getString("id"), row.getString("magnet"), selection,
                        row.optString("line", ""), row.optBoolean("paused", false)));
            } catch (Exception invalid) { /* A damaged row must not block recovery of the others. */ }
        }
        return result;
    }

    /** The process can die after a history commit but before the async journal cleanup.
     * Never replay such a task, even if it only published a subset: replay would duplicate files.
     * The UI can show the missing count and let the user select only the remaining items. */
    synchronized List<Entry> recover(long now, List<Entry> partial) throws IOException {
        List<Entry> candidates = load(now);
        if (candidates.isEmpty()) return candidates;
        java.util.Map<String, Integer> counts = new java.util.HashMap<>();
        for (JSONObject row : TaskStorage.list(history, false)) {
            String task = row.optString("taskId", "");
            if (task.isEmpty() || row.has("failed") || row.optString("uri", "").isEmpty()) continue;
            Integer count = counts.get(task);
            counts.put(task, count == null ? 1 : count + 1);
        }
        List<Entry> pending = new ArrayList<>();
        for (Entry entry : candidates) {
            Integer saved = counts.get(entry.id);
            if (saved == null) pending.add(entry);
            else {
                if (entry.selection.incomplete(saved)) partial.add(entry);
                finish(entry.id);
            }
        }
        return pending;
    }
}
