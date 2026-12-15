package com.coretools.magnet;

import java.util.ArrayList;
import java.util.List;
import java.net.URLDecoder;

/** BEP 19：magnet 里 ws= 参数是 web seed URL，客户端 SHOULD 当作 url-list 用。 */
public final class WsParam {
    private WsParam() { }

    public static List<String> parse(String magnet) {
        List<String> out = new ArrayList<String>();
        if (magnet == null) return out;
        int q = magnet.indexOf("ws=");
        while (q >= 0) {
            int start = q + 3;
            int end = magnet.indexOf('&', start);
            if (end < 0) end = magnet.length();
            String v = magnet.substring(start, end);
            try { v = URLDecoder.decode(v, "UTF-8"); } catch (Throwable ignore) { }
            if (v.startsWith("http")) out.add(v);
            q = magnet.indexOf("ws=", end);
        }
        try {
            android.util.Log.i("WsParam", "parse magnet ws count=" + out.size() + " " + out);
        } catch (Throwable ignore) { }
        return out;
    }
}
