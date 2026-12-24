package com.coretools.magnet.line;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.security.MessageDigest;

/** 迅雷 gcid / cid 算法（对本地完整文件）。
 *  gcid = SHA1(concat(SHA1(block)))，block 大小按文件大小：<=128MB 256KB，<=256MB 512KB，<=512MB 1MB，否则 2MB。
 *  cid  = SHA1(前 0x5000 + size/3 处 0x5000 + 末 0x5000)；<0xF000 直接 SHA1(全文件)。 */
public final class Gcid {
    private Gcid() {}

    private static String hex(byte[] b) {
        StringBuilder s = new StringBuilder(b.length * 2);
        for (byte x : b) { int v = x & 255; if (v < 16) s.append('0'); s.append(Integer.toHexString(v)); }
        return s.toString().toUpperCase();
    }

    public static int blockSize(long size) {
        if (size <= 0x8000000L) return 0x40000;
        if (size <= 0x10000000L) return 0x80000;
        if (size <= 0x20000000L) return 0x100000;
        return 0x200000;
    }

    public static String gcid(File f) throws Exception {
        int bs = blockSize(f.length());
        MessageDigest total = MessageDigest.getInstance("SHA-1");
        byte[] buf = new byte[bs];
        try (InputStream in = new FileInputStream(f)) {
            int n;
            while ((n = in.read(buf)) > 0) {
                MessageDigest d = MessageDigest.getInstance("SHA-1");
                d.update(buf, 0, n);
                total.update(d.digest());
            }
        }
        return hex(total.digest());
    }

    public static String cid(File f) throws Exception {
        long size = f.length();
        MessageDigest d = MessageDigest.getInstance("SHA-1");
        try (FileInputStream in = new FileInputStream(f)) {
            if (size < 0xF000L) {
                byte[] buf = new byte[8192]; int n;
                while ((n = in.read(buf)) > 0) d.update(buf, 0, n);
            } else {
                byte[] buf = new byte[0x5000];
                readAt(in, 0, buf, d);
                readAt(in, size / 3, buf, d);
                readAt(in, size - 0x5000, buf, d);
            }
        }
        return hex(d.digest());
    }

    private static void readAt(FileInputStream in, long off, byte[] buf, MessageDigest d) throws Exception {
        in.getChannel().position(off);
        int n = 0;
        while (n < buf.length) {
            int r = in.read(buf, n, buf.length - n);
            if (r < 0) break;
            n += r;
        }
        d.update(buf, 0, n);
    }
}
