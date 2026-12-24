package com.coretools.magnet.line;

import android.content.Context;
import android.util.Base64;
import android.util.Log;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * 悟空下载 PaidMagnetApi 的指纹查询（还原自 1.6.4 classes3）：
 *   POST https://magnet-api-v2.8yy.app/api/v3/app/MagnetV2/fingerprint
 *   body: {"q": AES-256-CBC(JSON{hash,index,package_name,version_name,version_code,app_name})}
 *   headers: uid / token / access-token（悟空登录态，放 filesDir/wk_api.txt 三行）
 *   resp.data: AES-256-CBC 密文 → JSON{hash,index,size,cid,gcid}
 * index 为种子内的 0 基文件序号。
 */
public final class WkFingerprint {
    private static final String TAG = "WkFingerprint";
    private static final String BASE = "https://magnet-api-v2.8yy.app/api/v3/app/MagnetV2/";
    private static final String ENC_KEY = "xS544RXNm0P4JVLHIEsTqJNzDbZhiLjr";
    private static final String ENC_IV  = "KXTUDEdBs9zGlvy7";
    private static final String DEC_KEY = "xSdddRXNm0P5689HI34TqJNzDb666666";
    private static final String DEC_IV  = "dgjsJhf58aFlOk15";

    private static final Map<String, String[]> CACHE = new HashMap<String, String[]>();

    private static byte[] aes(int mode, String key, String iv, byte[] data) throws Exception {
        Cipher c = Cipher.getInstance("AES/CBC/PKCS5Padding");
        c.init(mode, new SecretKeySpec(key.getBytes("UTF-8"), "AES"),
                new IvParameterSpec(iv.getBytes("UTF-8")));
        return c.doFinal(data);
    }

    private static String[] creds(Context ctx) {
        try {
            File f = new File(ctx.getFilesDir(), "wk_api.txt");
            if (!f.exists()) return null;
            BufferedReader r = new BufferedReader(new FileReader(f));
            String uid = r.readLine(), token = r.readLine(), access = r.readLine();
            r.close();
            if (uid == null || token == null || access == null) return null;
            return new String[]{uid.trim(), token.trim(), access.trim()};
        } catch (Throwable t) { return null; }
    }

    /** @param index 种子内 0 基文件序号；返回 {gcid, cid, size} 或 null */
    public static String[] fetch(Context ctx, String hash, int index) {
        String h = hash == null ? "" : hash.toUpperCase();
        String ck = h + "#" + index;
        synchronized (CACHE) { String[] v = CACHE.get(ck); if (v != null) return v; }
        try {
            String[] cr = creds(ctx);
            if (cr == null) { Log.w(TAG, "no wk_api.txt creds"); return null; }
            JSONObject body = new JSONObject();
            body.put("hash", h);
            body.put("index", index);
            body.put("package_name", "com.yfoo.wkDownloader");
            body.put("version_name", "1.6.4");
            body.put("version_code", "164");
            body.put("app_name", "悟空下载");
            byte[] enc = aes(Cipher.ENCRYPT_MODE, ENC_KEY, ENC_IV, body.toString().getBytes("UTF-8"));
            JSONObject req = new JSONObject();
            req.put("q", Base64.encodeToString(enc, Base64.NO_WRAP));

            HttpURLConnection conn = (HttpURLConnection) new URL(BASE + "fingerprint").openConnection();
            conn.setRequestMethod("POST");
            conn.setConnectTimeout(8000);
            conn.setReadTimeout(20000);
            conn.setDoOutput(true);
            conn.setRequestProperty("Content-Type", "application/json; charset=utf-8");
            conn.setRequestProperty("Accept", "application/json");
            conn.setRequestProperty("User-Agent", "okhttp/3.12.8");
            conn.setRequestProperty("uid", cr[0]);
            conn.setRequestProperty("token", cr[1]);
            conn.setRequestProperty("access-token", cr[2]);
            OutputStream os = conn.getOutputStream();
            os.write(req.toString().getBytes("UTF-8"));
            os.close();
            int code = conn.getResponseCode();
            InputStream is = code >= 400 ? conn.getErrorStream() : conn.getInputStream();
            String text = readAll(is);
            conn.disconnect();
            if (code != 200) { Log.w(TAG, "http " + code + " " + text); return null; }
            JSONObject resp = new JSONObject(text);
            if (resp.optInt("code") != 200) { Log.w(TAG, "api " + text); return null; }
            Object data = resp.opt("data");
            if (!(data instanceof String)) return null;
            byte[] dec = aes(Cipher.DECRYPT_MODE, DEC_KEY, DEC_IV,
                    Base64.decode((String) data, Base64.DEFAULT));
            JSONObject j = new JSONObject(new String(dec, "UTF-8"));
            String gcid = j.optString("gcid");
            String cid = j.optString("cid");
            long size = j.optLong("size");
            if (gcid.length() != 40 || cid.length() != 40 || size <= 0) return null;
            String[] v = new String[]{gcid, cid, String.valueOf(size)};
            synchronized (CACHE) { CACHE.put(ck, v); }
            Log.i(TAG, "fingerprint " + h + "#" + index + " -> " + gcid + " / " + cid + " size=" + size);
            return v;
        } catch (Throwable t) { Log.w(TAG, "fetch err " + t); return null; }
    }

    private static String readAll(InputStream in) throws Exception {
        if (in == null) return "";
        BufferedReader r = new BufferedReader(new InputStreamReader(in, "UTF-8"));
        StringBuilder b = new StringBuilder();
        String line;
        while ((line = r.readLine()) != null) b.append(line);
        r.close();
        return b.toString();
    }
}
