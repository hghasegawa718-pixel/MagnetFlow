package com.coretools.magnet;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 极简 bencode 解析，只服务于「.torrent 文件 → 磁力链接」：
 * 取 info 段的原始字节算 SHA1 做 infohash，再取 name / files 列表给界面展示。
 */
public final class TorrentFile {
    public static final class Entry {
        public final String path;
        public final long size;
        Entry(String p, long s) { path = p; size = s; }
    }

    public static final class Info {
        public String name = "";
        public String infohash = "";
        public long total = 0;
        public final List<Entry> files = new ArrayList<Entry>();
        /** 种子里的 tracker（DHT 不通时靠它们找 peer）。 */
        public final List<String> trackers = new ArrayList<String>();

        public String magnet() {
            StringBuilder sb = new StringBuilder("magnet:?xt=urn:btih:").append(infohash);
            if (name.length() > 0) sb.append("&dn=").append(enc(name));
            for (String t : trackers) sb.append("&tr=").append(enc(t));
            return sb.toString();
        }
    }

    private TorrentFile() { }

    public static Info parse(byte[] data) throws Exception {
        if (data == null || data.length == 0) throw new Exception("空文件");
        Parser p = new Parser(data);
        Object root = p.value();
        if (!(root instanceof Map)) throw new Exception("不是 bencode 字典");
        byte[] infoRaw = p.infoRaw;
        if (infoRaw == null) throw new Exception("缺少 info 段");
        Map<?, ?> info = asMap(asMap(root).get("info"));
        Info out = new Info();
        // tracker：顶层 announce + announce-list（二维数组）
        Object ann = asMap(root).get("announce");
        if (ann instanceof byte[]) out.trackers.add(new String((byte[]) ann, "UTF-8"));
        Object annList = asMap(root).get("announce-list");
        if (annList instanceof List) {
            for (Object tier : (List<?>) annList) {
                if (tier instanceof List) {
                    for (Object one : (List<?>) tier) {
                        if (one instanceof byte[]) {
                            String t = new String((byte[]) one, "UTF-8");
                            if (!out.trackers.contains(t)) out.trackers.add(t);
                        }
                    }
                } else if (tier instanceof byte[]) {
                    String t = new String((byte[]) tier, "UTF-8");
                    if (!out.trackers.contains(t)) out.trackers.add(t);
                }
            }
        }
        Object nm = info.get("name");
        if (nm instanceof byte[]) out.name = new String((byte[]) nm, "UTF-8");
        Object len = info.get("length");
        if (len instanceof Long) {
            out.total = (Long) len;
            out.files.add(new Entry(out.name, out.total));
        } else {
            Object fl = info.get("files");
            if (fl instanceof List) {
                for (Object o : (List<?>) fl) {
                    if (!(o instanceof Map)) continue;
                    Map<?, ?> fm = asMap(o);
                    Object l = fm.get("length");
                    long sz = l instanceof Long ? (Long) l : 0;
                    StringBuilder path = new StringBuilder();
                    Object pl = fm.get("path");
                    if (pl instanceof List) {
                        for (Object s : (List<?>) pl) {
                            if (s instanceof byte[]) {
                                if (path.length() > 0) path.append('/');
                                path.append(new String((byte[]) s, "UTF-8"));
                            }
                        }
                    }
                    out.files.add(new Entry(path.toString(), sz));
                    out.total += sz;
                }
            }
        }
        out.infohash = sha1Hex(infoRaw);
        return out;
    }

    public static byte[] readAll(InputStream in) throws Exception {
        ByteArrayOutputStream b = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
        in.close();
        return b.toByteArray();
    }

    private static Map<?, ?> asMap(Object o) {
        return o instanceof Map ? (Map<?, ?>) o : new LinkedHashMap<Object, Object>();
    }

    private static String sha1Hex(byte[] d) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-1");
        byte[] r = md.digest(d);
        StringBuilder sb = new StringBuilder();
        for (byte b : r) sb.append(String.format("%02x", b & 0xff));
        return sb.toString();
    }

    private static String enc(String s) {
        try { return java.net.URLEncoder.encode(s, "UTF-8"); } catch (Throwable t) { return s; }
    }

    /** 只做能识别的结构：int / bytes / list / dict，同时记住 info 段的字节区间。 */
    private static final class Parser {
        private final byte[] b;
        private int i = 0;
        byte[] infoRaw;

        Parser(byte[] data) { b = data; }

        Object value() throws Exception {
            if (i >= b.length) throw new Exception("越界");
            byte c = b[i];
            if (c == 'i') {
                int e = indexOf((byte) 'e', i);
                long v = Long.parseLong(new String(b, i + 1, e - i - 1, "UTF-8"));
                i = e + 1;
                return v;
            }
            if (c == 'l') {
                i++;
                List<Object> out = new ArrayList<Object>();
                while (i < b.length && b[i] != 'e') out.add(value());
                i++;
                return out;
            }
            if (c == 'd') {
                i++;
                Map<String, Object> out = new LinkedHashMap<String, Object>();
                while (i < b.length && b[i] != 'e') {
                    String k = new String((byte[]) value(), "UTF-8");
                    int start = i;
                    Object v = value();
                    if ("info".equals(k)) {
                        int end = i;
                        infoRaw = new byte[end - start];
                        System.arraycopy(b, start, infoRaw, 0, end - start);
                    }
                    out.put(k, v);
                }
                i++;
                return out;
            }
            int colon = indexOf((byte) ':', i);
            if (colon <= i || colon - i > 10) throw new IllegalStateException("坏 bencode：长度字段异常");
            int len = Integer.parseInt(new String(b, i, colon - i, "UTF-8"));
            // 伪造/截断的 .torrent 会用超大长度骗 new byte[]，先按剩余字节卡死
            if (len < 0 || len > b.length - colon - 1) throw new IllegalStateException("坏 bencode：长度越界");
            byte[] s = new byte[len];
            System.arraycopy(b, colon + 1, s, 0, len);
            i = colon + 1 + len;
            return s;
        }

        private int indexOf(byte c, int from) {
            for (int k = from; k < b.length; k++) if (b[k] == c) return k;
            return -1;   // 找不到就返回 -1，别再返回 b.length-1 让 arraycopy 越界
        }
    }
}
