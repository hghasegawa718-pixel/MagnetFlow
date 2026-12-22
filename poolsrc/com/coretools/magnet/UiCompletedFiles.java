package com.coretools.magnet;

import java.io.File;
import java.util.HashSet;
import java.util.Set;
import java.util.regex.Pattern;

/** Only compare published/top-level files; task subdirectories may contain preallocated data. */
final class UiCompletedFiles {
    private UiCompletedFiles() { }

    static boolean containsAll(String names, File... dirs) {
        if (names == null || names.isEmpty()) return false;
        Set<File> available = new HashSet<>();
        for (File dir : dirs) {
            File[] children = dir == null ? null : dir.listFiles();
            if (children != null) for (File f : children) if (f.isFile()) available.add(f);
        }
        for (String entry : names.split("\n")) {
            int tab = entry.lastIndexOf('\t');
            if (tab <= 0) return false;
            String name = entry.substring(0, tab);
            long size;
            try { size = Long.parseLong(entry.substring(tab + 1)); }
            catch (NumberFormatException e) { return false; }
            if (size <= 0) return false;
            File hit = null;
            for (File file : available) {
                if (file.getName().equals(name) && file.length() == size) { hit = file; break; }
            }
            if (hit == null) {
                int dot = name.lastIndexOf('.');
                String base = dot > 0 ? name.substring(0, dot) : name;
                String extension = name.substring(base.length());
                String suffix = " \\([1-9][0-9]*\\)";
                Pattern numbered = Pattern.compile(Pattern.quote(base) + suffix + Pattern.quote(extension)
                        + "|" + Pattern.quote(name) + suffix);
                for (File file : available) {
                    if (numbered.matcher(file.getName()).matches() && file.length() == size) { hit = file; break; }
                }
            }
            if (hit == null) return false;
            available.remove(hit);
        }
        return true;
    }
}
