package com.xunlei.downloadlib;

import android.content.Context;
import com.xunlei.downloadlib.parameter.GetTaskId;
import com.xunlei.downloadlib.parameter.XLTaskInfo;

/** 编译期存根：真实实现是 dec3/smali 里的同名类（native 在 libxl_thunder_sdk.so）。 */
public class XLLoader {
    public XLLoader() { }
    public XLLoader(android.content.Context c) { }
    public int init(Context c, String a, String b, String d, String e,
                    String f, String g, String h, int i, int j) { return -1; }
    public int setUserId(String id) { return -1; }
    public int setVipType(String t) { return -1; }
    public int setTaskUid(long taskId, int uid) { return -1; }
    public int setSpeedLimit(long down, long up) { return -1; }
    public int createBtTask(String torrent, String path, int maxCon, int mode, int seq, GetTaskId id) { return -1; }
    public int createBtMagnetTask(String magnet, String path, String extra, GetTaskId id) { return -1; }
    public int startTask(long taskId, boolean b) { return -1; }
    public int stopTask(long taskId) { return -1; }
    public int releaseTask(long taskId) { return -1; }
    public int getTaskInfo(long taskId, int idx, XLTaskInfo info) { return -1; }
}
