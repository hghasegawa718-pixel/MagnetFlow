package com.coretools.magnet;

import org.json.JSONObject;
import java.io.File;
import java.io.IOException;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** Only commit history rows whose requested operation succeeded. No Android UI dependencies. */
final class TaskDeletion {
    interface Storage {
        boolean deleteMedia(String uri, long size) throws Exception;
        File[] roots();
    }

    // Multiple files from one TaskStore.add share a timestamp, including in old histories.
    static String key(JSONObject row) {
        String id = row.optString("recordId", "");
        if (!id.isEmpty()) return "id:" + id;
        String uri = row.optString("uri", "");
        return row.optLong("ts", -1) + ":" + row.optLong("size", -1) + ":"
                + uri.length() + ":" + uri + row.optString("name", "");
    }

    static final class Result {
        final Set<String> ready = new HashSet<>();
        int files, removed, failed;
        String reason = "";

        void fail(String message) {
            failed++;
            if (reason.isEmpty()) reason = message;
        }

        // Re-read under the writer lock: a download may have completed during media IO.
        void commit(File history) {
            if (ready.isEmpty()) return;
            try {
                removed = TaskStorage.remove(history, ready);
            } catch (IOException | SecurityException e) {
                reason = "记录保存失败，请核对后仅删记录";
            }
            failed += ready.size() - removed;
            if (removed != ready.size() && reason.isEmpty()) reason = "记录已变化，请刷新";
        }

        String summary(boolean withFiles) {
            String counts = withFiles ? "已删文件 " + files + " 个，移除记录 " + removed + " 条"
                    : "移除记录 " + removed + " 条，文件保留";
            return failed == 0 ? counts : counts + "；未完成 " + failed + " 条：" + reason;
        }
    }

    static Result prepare(List<JSONObject> rows, Set<String> selected, boolean withFiles, Storage storage) {
        Result out = new Result();
        Map<String, JSONObject> byKey = new HashMap<>();
        Set<String> ambiguous = new HashSet<>();
        // Older histories can contain multiple independent records for one item. Do not
        // invalidate an unselected record, and issue at most one delete for each item.
        Map<String, Long> sizes = new HashMap<>();
        Set<String> protectedUris = new HashSet<>();
        Set<String> deleted = new HashSet<>();
        Set<String> attempted = new HashSet<>();
        for (JSONObject row : rows) {
            String id = key(row);
            boolean running = row.optBoolean("running", false);
            String uri = row.optString("uri", "");
            if (withFiles && !uri.isEmpty()) {
                long size = row.optLong("size", -1);
                Long previous = sizes.put(uri, size);
                if (running || !selected.contains(id) || size <= 0 || (previous != null && previous.longValue() != size))
                    protectedUris.add(uri);
            }
            if (running) continue;
            JSONObject previous = byKey.put(id, row);
            if (previous != null) {
                ambiguous.add(id);
                protectedUris.add(uri);
                protectedUris.add(previous.optString("uri", ""));
            }
        }
        for (String id : selected) {
            JSONObject row = byKey.get(id);
            if (row == null || ambiguous.contains(id)) {
                out.fail("记录已变化或重复，请刷新");
                continue;
            }
            String uri = row.optString("uri", "");
            long size = row.optLong("size", -1);
            // A failure or cancelled placeholder never had an associated output file.
            if (withFiles && !(uri.isEmpty() && size == 0)) {
                if (protectedUris.contains(uri)) {
                    out.fail("文件仍被其他记录引用或大小不一致，请核对后再操作");
                    continue;
                }
                if (deleted.contains(uri)) { out.ready.add(id); continue; }
                if (!attempted.add(uri)) { out.fail("同一文件删除失败"); continue; }
                try {
                    boolean ok;
                    if (uri.matches("content://media/(external|external_primary)/downloads/[0-9]+")) {
                        ok = storage.deleteMedia(uri, size);
                    } else if (uri.startsWith("file:///")) {
                        // PubMove stored raw absolute paths, not encoded URIs. Preserve #, ? and %.
                        ok = deleteLocal(new File(uri.substring(7)), size, storage.roots());
                    } else {
                        out.fail("文件地址无效，请核对保存目录");
                        continue;
                    }
                    if (!ok) {
                        out.fail("文件未找到或已变化，请核对保存目录");
                        continue;
                    }
                    deleted.add(uri);
                    out.files++;
                } catch (SecurityException denied) {
                    out.fail("缺少删除权限，请在系统文件管理器中处理");
                    continue;
                } catch (Exception e) {
                    out.fail("文件操作失败：" + e.getClass().getSimpleName());
                    continue;
                }
            }
            out.ready.add(id);
        }
        return out;
    }

    private static boolean deleteLocal(File file, long size, File[] roots) throws IOException {
        File target = file.getCanonicalFile();
        if (!target.isFile() || target.length() != size || file.getParentFile() == null
                || !target.equals(new File(file.getParentFile().getCanonicalFile(), file.getName()))) return false;
        for (File root : roots) {
            if (root != null && target.getPath().startsWith(root.getCanonicalPath() + File.separator)) {
                return target.delete();
            }
        }
        return false;
    }
}
