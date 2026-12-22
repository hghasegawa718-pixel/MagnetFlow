package com.coretools.magnet;

import android.content.Context;
import java.lang.reflect.Method;

/** Router assembly. The old second-task entry delegates to the normal scheduler. */
public final class ParallelPick {
    private ParallelPick() { }

    public static LiveTask.Run start(final Context ctx, final String magnet) {
        return TaskRunner.start(ctx, magnet, TaskSelection.all());
    }

    /** 按同一注册表装配九条线，反射失败只影响对应线路。 */
    public static Object buildRouter() throws Exception {
        Class<?> rc = Class.forName("com.coretools.magnet.engine.MagnetRouter");
        Object router = rc.newInstance();
        Class<?> contract = Class.forName("com.coretools.magnet.engine.LineEngine");
        Method add = rc.getMethod("add", contract);
        java.util.Map<String, java.util.List<?>> pool = null;
        try {
            Class<?> cl = Class.forName("com.coretools.magnet.cred.CredentialLoader");
            Method lp = cl.getMethod("loadPool", Context.class);
            Object o = lp.invoke(null, LiveTask.appCtx);
            if (o instanceof java.util.Map) pool = (java.util.Map<String, java.util.List<?>>) o;
        } catch (Throwable ignore) { }
        for (RouteRound.Engine spec : RouteRound.Engine.values()) {
            try {
                Class<?> c = Class.forName("com.coretools.magnet.line." + spec.className);
                Object e = contract.cast(c.getDeclaredConstructor().newInstance());
                if (!spec.id.equals(c.getMethod("name").invoke(e))) throw new IllegalStateException("line id mismatch");
                if (pool != null) {
                    try {
                        String ln = String.valueOf(e.getClass().getMethod("name").invoke(e));
                        java.util.List<?> pl = pool.get(ln);
                        if (pl != null && !pl.isEmpty()) {
                            e.getClass().getMethod("setCredentialPool", java.util.List.class).invoke(e, pl);
                        }
                    } catch (Throwable ignore) { }
                }
                add.invoke(router, e);
            } catch (ReflectiveOperationException | RuntimeException | LinkageError error) {
                android.util.Log.w("ParallelPick", "register " + spec.id + " failed: " + error.getClass().getSimpleName());
            }
        }
        return router;
    }
}
