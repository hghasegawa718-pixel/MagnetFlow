package com.coretools.magnet;

import java.util.*;

/** Convert a preview to the order used by the selected engine. Ambiguous matches fail closed. */
public final class SelectedOutputs {
    private SelectedOutputs() { }

    public static List<Integer> indices(TaskSelection input, List<String> names, List<Long> sizes) {
        if (names.size() != sizes.size() || names.isEmpty()) throw new IllegalArgumentException("空文件清单");
        List<Integer> result = new ArrayList<>();
        if (input.names.isEmpty()) {
            if (input.partial()) throw new IllegalArgumentException("旧任务缺少文件名，请重新勾选");
            for (int i = 0; i < names.size(); i++) result.add(i);
        } else {
            Map<String, List<Integer>> byName = new HashMap<>();
            for (int i = 0; i < names.size(); i++) {
                String n = names.get(i);
                if (!byName.containsKey(n)) byName.put(n, new ArrayList<Integer>());
                byName.get(n).add(i);
            }
            Set<Integer> used = new HashSet<>();
            for (String entry : input.names.split("\n")) {
                int tab = entry.lastIndexOf('\t');
                if (tab <= 0) throw new IllegalArgumentException("文件清单无效");
                long size = Long.parseLong(entry.substring(tab + 1));
                List<Integer> matches = byName.get(entry.substring(0, tab));
                int found = -1;
                if (matches != null) for (int i : matches) {
                    if (sizes.get(i) > 0 && size > 0 && sizes.get(i) != size) continue;
                    if (found != -1) throw new IllegalArgumentException("同名文件无法唯一匹配");
                    found = i;
                }
                if (found == -1 || !used.add(found)) throw new IllegalArgumentException("没有唯一匹配的选中文件");
                result.add(found);
            }
        }
        if (input.expected() > 0 && result.size() != input.expected()) throw new IllegalArgumentException("文件数与选择不符");
        return result;
    }
}
