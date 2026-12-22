package com.coretools.magnet;

import java.util.TreeSet;

/** Immutable input, copied before starting any asynchronous work. */
public final class TaskSelection {
    public final int total;
    public final String names, csv;
    private final int[] indices;

    public static TaskSelection all() { return new TaskSelection("", 0, ""); }

    public TaskSelection(String selected, int total, String names) {
        if (total < 0 || total > 1000000) throw new IllegalArgumentException("文件数无效");
        this.total = total;
        this.names = names == null ? "" : names;
        TreeSet<Integer> sorted = new TreeSet<>();
        if (selected != null && !selected.trim().isEmpty()) {
            for (String token : selected.split(",", -1)) {
                int n = Integer.parseInt(token.trim());
                if (n <= 0 || n > total) throw new IllegalArgumentException("文件序号越界");
                sorted.add(n);
            }
        }
        indices = new int[sorted.size()];
        int i = 0;
        StringBuilder text = new StringBuilder();
        for (int n : sorted) {
            if (i > 0) text.append(',');
            text.append(n);
            indices[i++] = n;
        }
        csv = text.toString();
    }

    public boolean partial() { return indices.length > 0 && indices.length < total; }
    public int expected() { return indices.length > 0 ? indices.length : total; }
    public boolean incomplete(int count) { return expected() > 0 && count < expected(); }
    public int[] files() { return indices.length == 0 ? null : indices.clone(); }
    public long bytes() {
        long sum = 0;
        if (names.isEmpty()) return 0;
        String[] lines = names.split("\n");
        if (partial() && lines.length != indices.length) return 0;
        for (String line : lines) {
            int sep = line.lastIndexOf('\t');
            if (sep < 0) return 0;
            try {
                long n = Long.parseLong(line.substring(sep + 1).trim());
                if (n <= 0 || n > Long.MAX_VALUE - sum) return 0;
                sum += n;
            } catch (NumberFormatException e) { return 0; }
        }
        return sum;
    }
}
