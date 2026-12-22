package com.coretools.magnet;

import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/** Host JVM tests for routing ownership and terminal callback arbitration. */
public final class RouteRoundTest {
    private static void check(boolean ok, String what) {
        if (!ok) throw new AssertionError(what);
        System.out.println("PASS " + what);
    }

    public static void main(String[] args) throws Exception {
        check(!RouteRound.diskTooLow(50, 100) && RouteRound.diskTooLow(51,100)
                && RouteRound.diskTooLow(Long.MAX_VALUE, Long.MAX_VALUE), "local staging and published copy fit without overflow");
        Set<String> ids = new HashSet<>();
        for (RouteRound.Engine engine : RouteRound.Engine.values()) ids.add(engine.id);
        check(ids.size() == 9 && ids.contains("xunlei") && RouteRound.Engine.XUNLEI.className.equals("XunleiEngine"),
                "nine unique IDs including XunleiEngine");
        Object a = new Object(), b = new Object();
        RouteRound first = RouteRound.begin(a, "same");
        RouteRound second = RouteRound.begin(b, "same");
        first.publish(Arrays.asList("webseed", "bt", "webseed", "timeout-probe", "none"));
        second.publish(Arrays.asList("bt", "xunlei"));
        List<String> forA = RouteRound.attempts(a, "same", "webseed");
        check(forA.equals(Arrays.asList("webseed", "bt")) &&
                RouteRound.attempts(b, "same", "bt").equals(Arrays.asList("bt", "xunlei")),
                "same magnet, distinct run identity; ordered deduplication");
        forA.clear();
        check(RouteRound.attempts(a, "same", "webseed").size() == 2, "caller gets a copy");
        check(RouteRound.attempts(a, "same", "bt").isEmpty() && RouteRound.attempts(a, "other", "webseed").isEmpty()
                && RouteRound.attempts(null, "same", "webseed").isEmpty(), "wrong round or absent run fails closed");
        RouteRound.begin(a, "same");
        first.publish(Arrays.asList("bt"));
        check(RouteRound.attempts(a, "same", "bt").isEmpty(), "late result from previous decision ignored");

        RouteRound.ScopedMap<Long> rates = new RouteRound.ScopedMap<>();
        RouteRound.Running running = new RouteRound.Running();
        rates.put("bt", 9L);
        rates.begin(); running.begin();
        running.add("bt");
        Thread current = new Thread(() -> rates.put("bt", 1L));
        current.start(); current.join();
        check(rates.get("bt") == 1L, "child speed visible to its own round");
        Thread old = new Thread(() -> { rates.put("bt", 100L); running.remove("bt"); });
        rates.end(); running.end();
        rates.begin(); running.begin();
        check(rates.isEmpty() && running.isEmpty(), "new decision starts empty");
        rates.put("bt", 2L); running.add("bt");
        old.start(); old.join();
        check(rates.get("bt") == 2L && running.contains("bt"), "late worker cannot overwrite or clear new decision");
        rates.end(); running.end();
        check(rates.get("bt") == 9L && running.isEmpty(), "legacy callers keep separate state");

        PreviewGate gate = new PreviewGate(true);
        check(!gate.miss(PreviewGate.Source.DHT) && !gate.miss(PreviewGate.Source.DHT)
                && gate.win(PreviewGate.Source.PIKPAK), "DHT failure and duplicate failure allow delayed success");
        check(!gate.win(PreviewGate.Source.CACHE) && !gate.timeout(0), "one terminal callback after success");
        gate = new PreviewGate(false);
        check(!gate.miss(PreviewGate.Source.CACHE) && !gate.miss(PreviewGate.Source.XUNLEI)
                && !gate.miss(PreviewGate.Source.DHT) && !gate.miss(PreviewGate.Source.PIKPAK)
                && gate.miss(PreviewGate.Source.TERABOX) && !gate.miss(PreviewGate.Source.TERABOX),
                "error exactly once after all active sources fail");
        gate = new PreviewGate(true);
        check(gate.timeout(0) && !gate.win(PreviewGate.Source.CACHE) && !gate.timeout(0), "timeout and late callbacks");
    }
}
