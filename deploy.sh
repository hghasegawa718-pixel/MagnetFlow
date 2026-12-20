#!/bin/bash
set -e
T="$1"
cd /root/build
python3 splice.py >/dev/null 2>&1
cp app-final.apk app-x.apk
zip -q -r app-x.apk assets/ >/dev/null 2>&1 || true
cd /tmp/solib2
zip -q -d /root/build/app-x.apk lib/arm64-v8a/libvue-native.so lib/arm64-v8a/libxl_thunder_sdk.so >/dev/null 2>&1 || true
zip -q -r /root/build/app-x.apk lib/ >/dev/null 2>&1 || true
cd /root/build
rm -rf apke$T
java -jar APKEditor.jar d -i app-x.apk -o apke$T >/dev/null
cd apke$T
mkdir -p smali/classes/org/magnetflow
mv smali/classes/com/coretools/magnet smali/classes/org/magnetflow/app 2>/dev/null || true
grep -rl "com/coretools/magnet" smali 2>/dev/null | xargs -r sed -i 's|com/coretools/magnet|org/magnetflow/app|g' || true
grep -rl "com\.coretools\.magnet" smali 2>/dev/null | xargs -r sed -i 's|com\.coretools\.magnet|org\.magnetflow\.app|g' || true
sed -i 's|com\.magnetscope\.flow|org.magnetflow.app|g' AndroidManifest.xml
sed -i 's|android:versionCode="[0-9]*"|android:versionCode="266"|; s|android:versionName="[^"]*"|android:versionName="27.6"|' AndroidManifest.xml
sed -i 's|<string name="app_name">[^<]*</string>|<string name="app_name">磁流 MagnetFlow</string>|' resources/package_1/res/values/strings.xml
python3 - <<'EOF'
s = open('AndroidManifest.xml').read()
s = s.replace('<receiver android:name="org.magnetflow.app.PoolAlarm"\n              android:exported="false">', '<receiver android:name="org.magnetflow.app.PoolAlarm"\n              android:exported="true">')
old = '''        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
      </intent-filter>
    </activity>'''
new = '''        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="magnet" />
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <data android:mimeType="application/x-bittorrent" />
      </intent-filter>
    </activity>'''
assert old in s
s = s.replace(old, new, 1)
s = s.replace('android:name="org.magnetflow.app.ui.MainActivity"\n              android:exported="true"', 'android:name="org.magnetflow.app.ui.MainActivity"\n              android:exported="true"\n              android:launchMode="singleTask"')
open('AndroidManifest.xml','w').write(s)

# singleTask 后重新进来的 magnet 会走 onNewIntent：重新 install 让 NewUi 读 getIntent() 弹预填框
p = 'smali/classes/org/magnetflow/app/ui/MainActivity.smali'
_s = open(p).read()
if 'onNewIntent' not in _s:
    _anc = '.method protected onCreate(Landroid/os/Bundle;)V'
    _new = """.method protected onNewIntent(Landroid/content/Intent;)V
    .locals 1

    invoke-super {p0, p1}, Landroid/app/Activity;->onNewIntent(Landroid/content/Intent;)V

    invoke-virtual {p0, p1}, Landroid/app/Activity;->setIntent(Landroid/content/Intent;)V

    invoke-static {p0}, Lorg/magnetflow/app/NewUi;->install(Landroid/app/Activity;)V

    return-void
.end method

"""
    _s = _s.replace(_anc, _new + _anc, 1)
    open(p, 'w').write(_s)
p = 'smali/classes/org/magnetflow/app/ui/MainActivity.smali'
_s = open(p).read()
if 'onResume' not in _s:
    _anc2 = '.method protected onCreate(Landroid/os/Bundle;)V'
    _new2 = """ .method protected onResume()V
    .locals 1

    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    invoke-static {p0}, Lorg/magnetflow/app/NewUi;->onResumeRefresh(Landroid/app/Activity;)V

    return-void
.end method

"""
    _new2 = _new2.replace(' .method', '.method')
    _s = _s.replace(_anc2, _new2 + _anc2, 1)
    open(p, 'w').write(_s)
p = 'smali/classes/org/magnetflow/app/ui/DownloadService$1.smali'
s = open(p).read()
s = s.replace('''    invoke-static {}, Lorg/magnetflow/app/LiveTask;->cancelled()Z

    move-result v7

    if-eqz v7, :cond_1''', '''    invoke-static {}, Lorg/magnetflow/app/LiveTask;->cancelled()Z

    move-result v7

    if-nez v7, :cond_1''')
s = s.replace('''    invoke-static {v6}, Lorg/magnetflow/app/RetryPlan;->isEmpty(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_0''', '''    invoke-static {v6}, Lorg/magnetflow/app/RetryPlan;->isEmpty(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_0''', 1)
s = s.replace('''    invoke-static {}, Lorg/magnetflow/app/LiveTask;->resetForNewTask()V

    invoke-static {}, Lorg/magnetflow/app/RetryPlan;->attemptId()I''', '''    invoke-static {}, Lorg/magnetflow/app/LiveTask;->resetForNewTask()V

    iget-object v0, p0, Lorg/magnetflow/app/ui/DownloadService$1;->this$0:Lorg/magnetflow/app/ui/DownloadService;

    iget-object v1, p0, Lorg/magnetflow/app/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    iget-object v2, p0, Lorg/magnetflow/app/ui/DownloadService$1;->val$name:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lorg/magnetflow/app/RetryWatch;->start(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V

    invoke-static {}, Lorg/magnetflow/app/RetryPlan;->attemptId()I''')
open(p, 'w').write(s)
p = 'smali/classes/org/magnetflow/app/ui/MainActivity$5.smali'
s = open(p).read()
old = '''    invoke-static {v0}, Lorg/magnetflow/app/LiveTask;->start(Ljava/lang/String;)V'''
assert old in s
s = s.replace(old, old + '''

    invoke-static {v0}, Lorg/magnetflow/app/SubmitLog;->onRouteThread(Ljava/lang/String;)V''', 1)
old2 = '''    :catchall_0
    move-exception v0'''
s = s.replace(old2, old2 + '''

    invoke-static {v0}, Lorg/magnetflow/app/SubmitLog;->onThrowable(Ljava/lang/Throwable;)V''', 1)
old3 = '''    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 222'''
assert old3 in s
s = s.replace(old3, '''    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "force"

    const/4 v3, 0x1

    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    .line 222''', 1)
open(p, 'w').write(s)
p = 'smali/classes/org/magnetflow/app/ui/DownloadService$2.smali'
s = open(p).read()
old4='''.method public onProgress(JJD)V
    .locals 9

    invoke-static {}, Lorg/magnetflow/app/LiveTask;->gate()V'''
new4='''.method public onProgress(JJD)V
    .locals 9

    iget-object v0, p0, Lorg/magnetflow/app/ui/DownloadService$2;->val$line:Ljava/lang/String;

    sget-object v1, Lorg/magnetflow/app/RetryPlan;->current:Ljava/lang/String;

    if-eqz v0, :guard_ok

    if-nez v1, :guard_ok

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :guard_ok

    return-void

    :guard_ok
    invoke-static {}, Lorg/magnetflow/app/LiveTask;->gate()V'''
assert old4 in s
s=s.replace(old4,new4,1)
open(p,'w').write(s)
p = 'smali/classes/org/magnetflow/app/ui/DownloadService.smali'
s = open(p).read()
oldA = '''    if-eqz p2, :cond_0

    sget-object p2, Lorg/magnetflow/app/RetryPlan;->current:Ljava/lang/String;'''
newA = '''    goto :cond_0

    sget-object p2, Lorg/magnetflow/app/RetryPlan;->current:Ljava/lang/String;'''
assert oldA in s
s = s.replace(oldA, newA, 1)
oldB = '''    :cond_9
    if-nez p1, :cond_a

    const-string p1, "\\u4e0b\\u8f7d\\u5931\\u8d25"'''
newB = '''    :cond_9
    if-nez p1, :cond_a

    const-string v0, "DlSvc"
    invoke-static {v0, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const-string p1, "\\u4e0b\\u8f7d\\u5931\\u8d25"'''
assert oldB in s, 'B anchor not found'
s = s.replace(oldB, newB, 1)
open(p,'w').write(s)
p = 'smali/classes/org/magnetflow/app/ui/DownloadService$1.smali'
ss = open(p).read()
_a = '    invoke-static {v4}, Lorg/magnetflow/app/RetryPlan;->logInitialLine(Ljava/lang/String;)V'
if ss.count(_a) == 1 and 'RetryPlan;->setCurrent(Ljava/lang/String;)V' not in ss.split(_a)[0][-200:]:
    ss = ss.replace(_a, '    invoke-static {v4}, Lorg/magnetflow/app/RetryPlan;->setCurrent(Ljava/lang/String;)V\n\n' + _a, 1)
_b = '    invoke-static {v6}, Lorg/magnetflow/app/RetryPlan;->logInitialLine(Ljava/lang/String;)V'
_j = ss.rfind(_b)
if _j > 0:
    ss = ss[:_j] + '    invoke-static {v6}, Lorg/magnetflow/app/RetryPlan;->setCurrent(Ljava/lang/String;)V\n\n' + ss[_j:]
open(p, 'w').write(ss)
p = 'smali/classes/org/magnetflow/app/engine/MagnetRouter.smali'
s0 = open(p).read()
if '"xunlei"' not in s0:
    o = '''.method static constructor <clinit>()V
    .locals 8

    const-string v0, "terabox"

    const-string v1, "p2sp"

    const-string v2, "bt"

    const-string v3, "cilizhai"

    const-string v4, "pikpak"

    const-string v5, "torbox"

    const-string v6, "seedr"

    const-string v7, "webseed"

    .line 21
    filled-new-array/range {v0 .. v7}, [Ljava/lang/String;'''
    n = '''.method static constructor <clinit>()V
    .locals 9

    const-string v0, "terabox"

    const-string v1, "p2sp"

    const-string v2, "bt"

    const-string v3, "cilizhai"

    const-string v4, "pikpak"

    const-string v5, "torbox"

    const-string v6, "seedr"

    const-string v7, "xunlei"

    const-string v8, "webseed"

    .line 21
    filled-new-array/range {v0 .. v8}, [Ljava/lang/String;'''
    assert o in s0, 'MagnetRouter clinit anchor not found'
    s0 = s0.replace(o, n, 1)
    open(p, 'w').write(s0)
    print('MagnetRouter +xunlei')
p = 'smali/classes/org/magnetflow/app/ui/MainActivity.smali'
s0 = open(p).read()
if 'XunleiEngine' not in s0:
    a0 = '    const/16 v2, 0x8\n\n    new-array v3, v2, [Lorg/magnetflow/app/engine/LineEngine;'
    if a0 in s0:
        s0 = s0.replace(a0, '    const/16 v2, 0x9\n\n    new-array v3, v2, [Lorg/magnetflow/app/engine/LineEngine;', 1)
    a1 = '    const/4 v6, 0x7\n\n    aput-object v4, v3, v6\n\n    .line 167'
    n1 = '    const/4 v6, 0x7\n\n    aput-object v4, v3, v6\n\n    new-instance v4, Lorg/magnetflow/app/line/XunleiEngine;\n\n    invoke-direct {v4}, Lorg/magnetflow/app/line/XunleiEngine;-><init>()V\n\n    const/16 v6, 0x8\n\n    aput-object v4, v3, v6\n\n    .line 167'
    if a1 in s0:
        s0 = s0.replace(a1, n1, 1)
        open(p, 'w').write(s0)
        print('MainActivity +XunleiEngine')

p = 'smali/classes3/com/coretools/magnet/line/XunleiEngine.smali'
s0 = open(p).read()
if 'implements Lorg/magnetflow/app/engine/LineEngine;' not in s0:
    a0 = '.class public final Lorg/magnetflow/app/line/XunleiEngine;'
    if a0 in s0:
        s0 = s0.replace(a0, a0 + '\n.implements Lorg/magnetflow/app/engine/LineEngine;', 1)
        open(p, 'w').write(s0)
        print('XunleiEngine implements LineEngine')

p = 'smali/classes/org/magnetflow/app/engine/MagnetRouter.smali'
s0 = open(p).read()
a0 = '    const/16 v2, 0x8\n\n    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I'
if a0 in s0:
    s0 = s0.replace(a0, '    const/16 v2, 0x9\n\n    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I', 1)
    open(p, 'w').write(s0)
    print('probeAll cap 9')
p = 'smali/classes/org/magnetflow/app/ui/DownloadService$2.smali'
s0 = open(p).read()
o = """    invoke-static/range {v0 .. v6}, Lorg/magnetflow/app/LiveTask;->progress(Ljava/lang/String;JJJ)V

    iget-object v0, p0, Lorg/magnetflow/app/ui/DownloadService$2;->this$0:Lorg/magnetflow/app/ui/DownloadService;

    const-wide/16 v7, 0x0
"""
n = """    invoke-static/range {v0 .. v6}, Lorg/magnetflow/app/LiveTask;->progress(Ljava/lang/String;JJJ)V

    iget-object v0, p0, Lorg/magnetflow/app/ui/DownloadService$2;->this$0:Lorg/magnetflow/app/ui/DownloadService;

    goto :cond_0

    const-wide/16 v7, 0x0
"""
if o in s0 and 'goto :cond_0' not in s0:
    s0 = s0.replace(o, n, 1)
    open(p, 'w').write(s0)
    print('DownloadService$2 premature-finish disabled')
p = 'smali/classes/org/magnetflow/app/engine/MagnetRouter.smali'
s0 = open(p).read()
o = """    sget-object v3, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v4, 0x8

    invoke-interface {v2, v4, v5, v3}, Ljava/util/concurrent/Future;->get(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;"""
n = """    sget-object v3, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v4, 0x2d

    invoke-interface {v2, v4, v5, v3}, Ljava/util/concurrent/Future;->get(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;"""
if o in s0:
    s0 = s0.replace(o, n, 1)
    open(p, 'w').write(s0)
    print('probeAll timeout 8s -> 25s (torbox probe was timing out)')
p = 'smali/classes/org/magnetflow/app/line/TorboxEngine.smali'
s0 = open(p).read()
o = """    .line 128
    new-instance p1, Lorg/magnetflow/app/model/LineProbe;

    const-string v0, "torbox"

    invoke-direct {p1, v0}, Lorg/magnetflow/app/model/LineProbe;-><init>(Ljava/lang/String;)V
"""
n = """    .line 128
    new-instance p1, Lorg/magnetflow/app/model/LineProbe;

    const-string v0, "torbox"

    invoke-direct {p1, v0}, Lorg/magnetflow/app/model/LineProbe;-><init>(Ljava/lang/String;)V

    # probe 逐号 checkActiveCred(52 个号) 耗时 >25s → probeAll 超时被 timeout-probe 顶掉，
    # 选路里永远没有 torbox。这里直接 hit=true，让真正的试提交(LineTrial.torbox)去判。
    const/4 v0, 0x1

    iput-boolean v0, p1, Lorg/magnetflow/app/model/LineProbe;->hit:Z

    return-object p1
"""
if o in s0 and 'probe 逐号 checkActiveCred' not in s0:
    s0 = s0.replace(o, n, 1)
    open(p, 'w').write(s0)
    print('TorboxEngine.probe -> instant hit')
p = 'smali/classes/org/magnetflow/app/ui/DownloadService.smali'
s0 = open(p).read()
o1 = """    const/4 v0, 0x2

    return v0

    :cond_0"""
n1 = """    invoke-direct {p0}, Lorg/magnetflow/app/ui/DownloadService;->buildNotification()Landroid/app/Notification;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {p0, v1, v0}, Lorg/magnetflow/app/ui/DownloadService;->startForeground(ILandroid/app/Notification;)V

    const/4 v0, 0x2

    return v0

    :cond_0"""
if o1 in s0 and 'ctl_cancel' in s0:
    s0 = s0.replace(o1, n1, 1)
    print('DownloadService ctl_cancel early-return startForeground')
o2 = """    :cond_9
    :goto_7
    invoke-virtual {p0}, Lorg/magnetflow/app/ui/DownloadService;->stopSelf()V"""
n2 = """    :cond_9
    :goto_7
    invoke-direct {p0}, Lorg/magnetflow/app/ui/DownloadService;->buildNotification()Landroid/app/Notification;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {p0, v1, v0}, Lorg/magnetflow/app/ui/DownloadService;->startForeground(ILandroid/app/Notification;)V

    invoke-virtual {p0}, Lorg/magnetflow/app/ui/DownloadService;->stopSelf()V"""
if o2 in s0:
    s0 = s0.replace(o2, n2, 1)
    print('DownloadService empty-magnet early-return startForeground')
open(p, 'w').write(s0)
print('patches ok')
EOF
python3 /root/build/sockdl_patch.py
python3 /root/build/tbreg_patch.py
python3 /root/build/probeall_patch.py
python3 /root/build/lt_access_patch.py
cd /root/build
java -jar APKEditor.jar b -i apke$T -o mg$T.apk 2>&1 | tail -1
/usr/lib/android-sdk/build-tools/debian/zipalign -f 4 mg$T.apk mg$T-aligned.apk
java -jar bt/android-14/lib/apksigner.jar sign --ks ks.jks --ks-pass pass:android --key-pass pass:android --ks-key-alias android --out mg$T-final.apk mg$T-aligned.apk 2>&1 | tail -1
cp mg$T-final.apk /sdcard/Download/MagnetFlow.apk
ash "cp /sdcard/Download/MagnetFlow.apk /data/local/tmp/mg$T.apk && pm install -r -d /data/local/tmp/mg$T.apk 2>&1 | tail -1"
