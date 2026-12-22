package com.coretools.magnet;

import java.nio.file.Files;
import java.nio.file.Path;

/** JVM-only; uses newly created test files, never the device download directory. */
public final class UiCompletedFilesTest {
    private static void check(boolean ok, String message) {
        if (!ok) throw new AssertionError(message);
        System.out.println("PASS " + message);
    }

    public static void main(String[] args) throws Exception {
        Path dir = Files.createTempDirectory("mf-ui-");
        Path pub = Files.createDirectory(dir.resolve("public"));
        Files.write(dir.resolve("a.mp4"), new byte[4]);
        Files.write(pub.resolve("b (1).mp4"), new byte[4]);
        Files.write(pub.resolve("c.mp4 (2)"), new byte[3]);
        Files.write(pub.resolve("d.mp4 (sample)"), new byte[4]);
        check(UiCompletedFiles.containsAll("a.mp4\t4\nb.mp4\t4\nc.mp4\t3", dir.toFile(), null, pub.toFile()), "private and published numbered names");
        check(!UiCompletedFiles.containsAll("different.mp4\t4", dir.toFile()), "same size alone is insufficient");
        check(!UiCompletedFiles.containsAll("a.mp4\t5", dir.toFile()), "same name with different size");
        check(!UiCompletedFiles.containsAll("a.mp4\t4\na.mp4\t4", dir.toFile()), "a single file counts once");
        check(!UiCompletedFiles.containsAll("d.mp4\t4", pub.toFile()), "non-numeric suffix is not an automatic rename");
        check(!UiCompletedFiles.containsAll("a.mp4\t4\nunknown\t0", dir.toFile()), "unknown size cannot complete a selection");
    }
}
