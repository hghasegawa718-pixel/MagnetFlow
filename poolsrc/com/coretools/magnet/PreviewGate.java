package com.coretools.magnet;

import java.util.EnumSet;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/** Exactly one terminal notification, including when callbacks race or one never arrives. */
final class PreviewGate {
    enum Source { CACHE, XUNLEI, TERABOX, PIKPAK, DHT }
    private final EnumSet<Source> pending = EnumSet.allOf(Source.class);
    private final CountDownLatch finished = new CountDownLatch(1);

    PreviewGate(boolean useCache) {
        if (!useCache) pending.remove(Source.CACHE);
    }

    boolean done() { return finished.getCount() == 0; }

    synchronized boolean win(Source source) {
        return pending.contains(source) && finish();
    }

    synchronized boolean miss(Source source) {
        return pending.remove(source) && pending.isEmpty() && finish();
    }

    boolean timeout(long millis) throws InterruptedException {
        return !finished.await(millis, TimeUnit.MILLISECONDS) && finish();
    }

    private synchronized boolean finish() {
        if (done()) return false;
        pending.clear();
        finished.countDown();
        return true;
    }
}
