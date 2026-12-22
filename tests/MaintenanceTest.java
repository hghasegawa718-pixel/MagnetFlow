package com.coretools.magnet;

import java.io.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;

public final class MaintenanceTest {
    private static void check(boolean condition, String label) {
        if (!condition) throw new AssertionError(label);
        System.out.println("PASS " + label);
    }
    public static void main(String[] args) throws Exception {
        Path root = Files.createTempDirectory("mf-maint-");
        File dir = root.toFile();
        Maintenance.writeNew(dir,"backup",new byte[]{7});
        try { Maintenance.writeNew(dir,"backup",new byte[]{8}); throw new AssertionError("overwrite"); }
        catch (IOException expected) { check(Files.readAllBytes(root.resolve("backup"))[0] == 7, "keep previous backup"); }
        check(Maintenance.probeOk(204,true) && !Maintenance.probeOk(500,false) && !Maintenance.probeOk(403,true), "HTTP error is not success");
        File log = root.resolve("submit.log").toFile();
        Maintenance.append(log, "pick n=2 magnet:private-example");
        String text = new String(Files.readAllBytes(log.toPath()), StandardCharsets.UTF_8);
        check(text.contains("n=2") && !text.contains("private-example"), "omit free text");
        Path a = Files.createFile(root.resolve("a.part"));
        Path b = Files.createFile(root.resolve("b.tmp"));
        Files.createFile(root.resolve("b.tmp.wsstate"));
        Maintenance.Cleanup busy = new Maintenance.Cleanup();
        Maintenance.clean(dir, () -> true, busy, Long.MAX_VALUE);
        check(busy.busy && Files.exists(a), "active task protected");
        Maintenance.Cleanup done = new Maintenance.Cleanup();
        Maintenance.clean(dir, () -> false, done, Long.MAX_VALUE);
        check(done.count == 1 && done.bytes == 0 && Files.exists(b) && !Files.exists(a), "empty file counted; resumable file kept");
    }
}
