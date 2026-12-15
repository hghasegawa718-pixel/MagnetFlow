package androidx.webkit;
import java.util.concurrent.Executor;
public abstract class ProxyController {
    public static ProxyController getInstance() { return null; }
    public abstract void setProxyOverride(ProxyConfig c, Executor e, Runnable r);
}
