package com.coretools.magnet;

/** 跨引擎传递「只下这些文件」的选择。云端离线提交时读取，读一次即清空。 */
public final class SeedSelect {
    private static volatile String sIdx;

    private SeedSelect() { }

    /** 1-based 逗号分隔（terabox 的 selected_idx 语义）。 */
    public static void setIndexCsv(String csv) { sIdx = csv; }

    /** 取一次；返回 null 表示不限制（整包）。 */
    public static String indexCsv() {
        String s = sIdx;
        sIdx = null;
        return s;
    }

    public static void clear() { sIdx = null; }
}
