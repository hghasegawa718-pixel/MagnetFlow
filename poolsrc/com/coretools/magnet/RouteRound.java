package com.coretools.magnet;

import java.util.AbstractMap;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.WeakHashMap;
import java.util.concurrent.ConcurrentHashMap;

/** One routing decision, not one hash. No Android dependency. */
final class RouteRound {
    static boolean diskTooLow(long bytes, long usable) {
        return usable > 0 && bytes > usable / 2;
    }

    enum Engine {
        BT("bt", "BtEngine"), WEBSEED("webseed", "WebseedEngine"),
        P2SP("p2sp", "P2spEngine"), XUNLEI("xunlei", "XunleiEngine"),
        PIKPAK("pikpak", "PikpakEngineV2"), TERABOX("terabox", "TeraboxEngine"),
        TORBOX("torbox", "TorboxEngine"), SEEDR("seedr", "SeedrEngine"),
        CILIZHAI("cilizhai", "CilizhaiEngine");

        final String id, className;
        Engine(String id, String className) { this.id = id; this.className = className; }
        static String[] ids() {
            Engine[] all = values();
            String[] names = new String[all.length];
            for (int i = 0; i < all.length; i++) names[i] = all[i].id;
            return names;
        }
        static boolean known(String id) {
            for (Engine engine : values()) if (engine.id.equals(id)) return true;
            return false;
        }
    }

    // Run uses identity equality. Values must not keep a strong reference to the key.
    private static final Map<Object, RouteRound> BY_RUN = new WeakHashMap<>();
    private final String magnet;
    private volatile List<String> order = Collections.emptyList();

    private RouteRound(String magnet) { this.magnet = magnet; }

    static synchronized RouteRound begin(Object run, String magnet) {
        RouteRound round = new RouteRound(magnet);
        if (run != null) BY_RUN.put(run, round);
        return round;
    }

    void publish(List<String> ranked) {
        LinkedHashSet<String> valid = new LinkedHashSet<>();
        for (String id : ranked) if (Engine.known(id)) valid.add(id);
        order = Collections.unmodifiableList(new ArrayList<>(valid));
    }

    static synchronized List<String> attempts(Object run, String magnet, String picked) {
        RouteRound round = BY_RUN.get(run);
        if (round == null || magnet == null || !magnet.equals(round.magnet)) return Collections.emptyList();
        List<String> snapshot = round.order;
        if (snapshot.isEmpty() || !snapshot.get(0).equals(picked)) return Collections.emptyList();
        return new ArrayList<>(snapshot);
    }

    /** Each new measurement thread inherits its own decision's table, even if it finishes late.
     * Outside decide(), historical standalone callers still use the shared fallback table. */
    static final class ScopedMap<V> extends AbstractMap<String, V> {
        private final Map<String, V> legacy = new ConcurrentHashMap<>();
        private final InheritableThreadLocal<Map<String, V>> scope = new InheritableThreadLocal<>();
        void begin() { scope.set(new ConcurrentHashMap<String, V>()); }
        void end() { scope.remove(); }
        private Map<String, V> active() {
            Map<String, V> local = scope.get();
            return local == null ? legacy : local;
        }
        @Override public Set<Entry<String, V>> entrySet() { return active().entrySet(); }
        @Override public V get(Object key) { return active().get(key); }
        @Override public V put(String key, V value) { return active().put(key, value); }
        @Override public V remove(Object key) { return active().remove(key); }
        @Override public boolean containsKey(Object key) { return active().containsKey(key); }
        @Override public void clear() { active().clear(); }
        @Override public int size() { return active().size(); }
    }

    static final class Running extends java.util.AbstractSet<String> {
        private final ScopedMap<Boolean> entries = new ScopedMap<>();
        void begin() { entries.begin(); }
        void end() { entries.end(); }
        @Override public boolean add(String id) { return entries.put(id, true) == null; }
        @Override public boolean remove(Object id) { return entries.remove(id) != null; }
        @Override public boolean contains(Object id) { return entries.containsKey(id); }
        @Override public int size() { return entries.size(); }
        @Override public java.util.Iterator<String> iterator() { return entries.keySet().iterator(); }
    }
}
