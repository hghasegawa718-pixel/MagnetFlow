package com.coretools.magnet;

import org.json.JSONException;
import org.json.JSONObject;
import java.io.*;
import java.nio.channels.FileLock;
import java.util.*;

/** Pure Java storage policy; Android supplies only directory paths and MediaStore streams. */
final class TaskStorage {
    private static final int MAX = 100;
    private TaskStorage() { }

    static JSONObject row(String source, String name, long size, String uri) throws JSONException {
        return new JSONObject().put("recordId", UUID.randomUUID().toString())
                .put("name", name).put("size", size).put("uri", uri)
                .put("source", source == null ? "" : source).put("ts", System.currentTimeMillis());
    }

    private static JSONObject parse(String line) {
        try { return new JSONObject(line); } catch (JSONException bad) { return null; }
    }

    // Readers open one immutable generation. Never rewrite a partially read file on IO errors.
    private static List<String> read(File db) throws IOException {
        List<String> rows = new ArrayList<>();
        if (!db.exists()) return rows;
        try (BufferedReader in = new BufferedReader(new InputStreamReader(new FileInputStream(db), "UTF-8"))) {
            String line;
            while ((line = in.readLine()) != null) rows.add(line);
        }
        return rows;
    }

    static List<JSONObject> list(File db, boolean running) throws IOException {
        return snapshot(db, Boolean.valueOf(running));
    }

    static List<JSONObject> deletionSnapshot(File db) throws IOException {
        // Read both kinds together; a running row can still protect a shared URI.
        return snapshot(db, null);
    }

    private static List<JSONObject> snapshot(File db, Boolean running) throws IOException {
        List<JSONObject> result = new ArrayList<>();
        for (String line : read(db)) {
            JSONObject o = parse(line);
            if (o != null && (running == null || o.optBoolean("running", false) == running.booleanValue())) result.add(o);
        }
        return result;
    }

    private interface Change { int apply(List<String> rows) throws JSONException; }

    // JVM monitor prevents overlapping FileLocks; a stable sidecar also serializes other processes.
    private static synchronized int update(File db, Change change) throws IOException {
        File dir = db.getAbsoluteFile().getParentFile();
        try (RandomAccessFile lock = new RandomAccessFile(new File(dir, db.getName() + ".lock"), "rw");
             FileLock held = lock.getChannel().lock()) {
            List<String> rows = read(db);
            int count;
            try { count = change.apply(rows); }
            catch (JSONException e) { throw new IOException(e); }
            if (count == 0) return 0;
            File temp = File.createTempFile("tasks-", ".tmp", dir);
            try {
                try (FileOutputStream out = new FileOutputStream(temp)) {
                    for (String line : rows) out.write((line + "\n").getBytes("UTF-8"));
                    out.getFD().sync();
                }
                if (!temp.renameTo(db)) throw new IOException("replace history");
            } finally { if (temp.exists()) temp.delete(); }
            return count;
        }
    }

    static int add(File db, final List<JSONObject> additions) throws IOException {
        return update(db, rows -> {
            Set<String> uris = new HashSet<>();
            Set<String> ids = new HashSet<>();
            for (String line : rows) {
                JSONObject o = parse(line);
                if (o == null) continue;
                uris.add(o.optString("uri", ""));
                ids.add(o.optString("recordId", ""));
            }
            int count = 0;
            for (JSONObject o : additions) {
                String uri = o.optString("uri", "");
                if (!uri.isEmpty() && !uris.add(uri)) continue;
                if (o.optString("recordId", "").isEmpty()) o.put("recordId", UUID.randomUUID().toString());
                if (!ids.add(o.getString("recordId"))) continue;
                rows.add(0, o.toString());
                count++;
            }
            // Limit history, not running placeholders. Preserve unknown/malformed lines verbatim.
            int n = 0;
            for (Iterator<String> it = rows.iterator(); it.hasNext();) {
                JSONObject o = parse(it.next());
                if (o != null && !o.optBoolean("running", false) && ++n > MAX) it.remove();
            }
            return count;
        });
    }

    static int endRunning(File db, final boolean keep) throws IOException {
        return update(db, rows -> {
            int count = 0;
            for (ListIterator<String> it = rows.listIterator(); it.hasNext();) {
                JSONObject o = parse(it.next());
                if (o == null || !o.optBoolean("running", false)) continue;
                if (keep) it.set(o.put("running", false).toString());
                else it.remove();
                count++;
            }
            return count;
        });
    }

    static int remove(File db, final Set<String> keys) throws IOException {
        return update(db, rows -> {
            Set<String> remaining = new HashSet<>(keys);
            for (Iterator<String> it = rows.iterator(); it.hasNext();) {
                JSONObject o = parse(it.next());
                if (o != null && !o.optBoolean("running", false) && remaining.remove(TaskDeletion.key(o))) it.remove();
            }
            return keys.size() - remaining.size();
        });
    }

    static void clear(File db) throws IOException {
        update(db, rows -> { int n = rows.size(); rows.clear(); return n; });
    }

    static boolean isOutput(File file) {
        if (file == null || !file.isFile() || file.length() <= 0) return false;
        String n = file.getName().toLowerCase(Locale.ROOT);
        return !n.startsWith(".") && !n.endsWith(".js") && !n.endsWith(".wsstate")
                && !n.endsWith(".picked") && !n.endsWith(".tmp") && !n.endsWith(".part")
                && !n.endsWith(".download") && !n.endsWith(".resume") && !n.endsWith(".fastresume");
    }

    /** Reject symlinks and hidden directories; never walk into another output tree. */
    static List<File> outputs(File root) throws IOException {
        List<File> out = new ArrayList<>();
        if (root == null) return out;
        ArrayDeque<File> queue = new ArrayDeque<>();
        queue.add(root.getCanonicalFile());
        while (!queue.isEmpty()) {
            File f = queue.removeFirst();
            if (isOutput(f)) out.add(f);
            if (!f.isDirectory()) continue;
            File[] children = f.listFiles();
            if (children == null) continue;
            for (File child : children) {
                if (!child.getName().startsWith(".") && child.equals(child.getCanonicalFile())) queue.add(child);
            }
        }
        return out;
    }

    static String displayName(File src, String name) {
        String n = name == null ? "" : name.trim();
        if (n.isEmpty() || n.equals(".") || n.equals("..") || n.indexOf('/') >= 0 || n.indexOf('\\') >= 0
                || n.indexOf('\0') >= 0) return src.getName();
        return n;
    }

    static void copy(File src, OutputStream out, long expected) throws IOException {
        if (out == null) throw new IOException("missing output stream");
        try (InputStream in = new FileInputStream(src)) {
            long total = 0;
            byte[] buf = new byte[65536];
            int n;
            while ((n = in.read(buf)) != -1) { out.write(buf, 0, n); total += n; }
            out.flush();
            if (expected <= 0 || total != expected || src.length() != expected) throw new IOException("size changed");
        }
    }

    // Pre-29: reserve exclusively. Never delete or truncate a pre-existing download.
    static File publishLocal(File src, File dir, String name, long expected) throws IOException {
        if (!dir.isDirectory() && !dir.mkdirs() && !dir.isDirectory()) throw new IOException("download directory");
        String base = displayName(src, name);
        int dot = base.lastIndexOf('.');
        if (dot <= 0) dot = base.length();
        for (int i = 0; i < 10000; i++) {
            String n = i == 0 ? base : base.substring(0, dot) + " (" + i + ")" + base.substring(dot);
            File dst = new File(dir, n);
            if (!dst.createNewFile()) continue;
            boolean ok = false;
            try {
                try (FileOutputStream out = new FileOutputStream(dst)) {
                    copy(src, out, expected);
                    out.getFD().sync();
                }
                if (dst.length() != expected) throw new IOException("short copy");
                ok = true;
                return dst;
            } finally { if (!ok) dst.delete(); }
        }
        throw new IOException("name conflict");
    }
}
