package com.coretools.magnet;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Maintenance policies kept independent of Android to exercise them with temporary fixtures. */
final class Maintenance {
    private Maintenance() { }
    static final int LOG_LIMIT = 512 * 1024;

    static void writeNew(File dir, String name, byte[] bytes) throws IOException {
        File dst = new File(dir, name);
        File tmp = File.createTempFile(".mf-", ".tmp", dir);
        try {
            try (FileOutputStream out = new FileOutputStream(tmp)) {
                out.write(bytes);
                out.getFD().sync();
            }
            if (tmp.length() != bytes.length || dst.exists() || !tmp.renameTo(dst)) {
                throw new IOException("publish");
            }
        } finally {
            if (tmp.exists()) tmp.delete();
        }
    }

    static boolean probeOk(int code, boolean generate204) {
        return code == (generate204 ? 204 : 200);
    }

    // Export only known event labels and bounded counters. Never copy user-supplied free text.
    private static final Pattern EVENT = Pattern.compile("(?i)\\b(forcePreview|MagnetPreview|preview|PARPROG|startMagnet|pick|probeAll|onFiles|onError|onDone|onStart|progress|sweep|cycle|cleanup|dedupe|timeout|skip|failed|failure|error|success|done|fatal|picked|download|cancelled|denied|blocked|start|finish|stop|paused|Exception|[a-z]+Exception|bt|webseed|p2sp|terabox|seedr|torbox|cilizhai|xunlei|pikpak)\\b");
    private static final Pattern COUNT = Pattern.compile("\\b(n|probes|size|total|done|rate|bps|elapsed_ms|failed|files|rows|count)=([0-9]{1,12})\\b");
    private static final Pattern TIME = Pattern.compile("^\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2}(?:\\.\\d{3})?");

    static String safeEvent(String raw) {
        if (raw == null) return "[已脱敏]";
        if (raw.length() > 4096) raw = raw.substring(0, 4096);
        Matcher time = TIME.matcher(raw);
        StringBuilder out = new StringBuilder();
        if (time.find()) out.append(time.group()).append(' ');
        Matcher m = EVENT.matcher(raw);
        while (out.length() < 200 && m.find()) {
            String word = m.group();
            out.append(word.toLowerCase(Locale.ROOT).endsWith("exception") ? "Exception" : word).append(' ');
        }
        m = COUNT.matcher(raw);
        while (out.length() < 240 && m.find()) out.append(m.group()).append(' ');
        return out.length() == 0 ? "[已脱敏]" : out.toString().trim();
    }

    static synchronized void append(File file, String line) throws IOException {
        byte[] bytes = (safeEvent(line) + "\n").getBytes("UTF-8");
        if (file.length() + bytes.length > LOG_LIMIT) {
            File prev = new File(file.getParentFile(), file.getName() + ".1");
            if (!file.renameTo(prev)) throw new IOException("log rotation");
        }
        try (FileOutputStream out = new FileOutputStream(file, true)) { out.write(bytes); }
    }

    interface Busy { boolean active(); }
    static final class Cleanup { long bytes; int count, errors; boolean busy; }

    static void clean(File dir, Busy state, Cleanup result, long cutoff) {
        if (dir == null || result.busy) return;
        if (state.active()) { result.busy = true; return; }
        File[] entries = dir.listFiles();
        if (entries == null) return;
        for (File file : entries) {
            if (state.active()) { result.busy = true; return; }
            try {
                if (!file.getCanonicalFile().equals(new File(dir.getCanonicalFile(), file.getName()))) continue;
                if (file.isDirectory()) { clean(file, state, result, cutoff); continue; }
                if (!file.isFile() || file.lastModified() <= 0 || file.lastModified() > cutoff) continue;
                String name = file.getName().toLowerCase(Locale.ROOT);
                if (!name.endsWith(".part") && !name.endsWith(".tmp") && !name.endsWith(".download")) continue;
                if (new File(file.getPath() + ".wsstate").exists()) continue;
                long len = file.length();
                if (state.active()) { result.busy = true; return; }
                if (file.delete()) { result.bytes += len; result.count++; }
                else result.errors++;
            } catch (IOException | SecurityException error) { result.errors++; }
        }
    }
}
