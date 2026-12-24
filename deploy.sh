#!/usr/bin/env bash
set -euo pipefail
usage() {
  echo 'Usage: bash deploy.sh check [--test-only] | check-package | package | install <signed-apk>'
  echo 'check-package verifies an unsigned temporary build without loading signing inputs.'
  echo 'package runs tests and builds from this checkout. It never installs.'
}
case ${1:-} in
  ''|-h|--help) usage; exit 0 ;;
  check) shift; exec bash "$(dirname "${BASH_SOURCE[0]}")/scripts/check-local.sh" "$@" ;;
  install)
    [[ $# == 2 && -s ${2:-} && $2 == *.apk ]] || { usage >&2; exit 2; }
    apk=$(realpath -- "$2")
    [[ -f $apk && -s $apk.sha256 ]] || { echo 'Missing APK or package checksum' >&2; exit 1; }
    digest=$(sha256sum -- "$apk" | cut -d' ' -f1)
    [[ $digest == "$(<"$apk.sha256")" ]] || { echo 'APK checksum mismatch' >&2; exit 1; }
    exec adb install -r "$apk" ;;
  package|check-package) [[ $# == 1 ]] || { usage >&2; exit 2; }; mode=$1 ;;
  *) usage >&2; exit 2 ;;
esac
cd "$(dirname "${BASH_SOURCE[0]}")"
source scripts/check-local.sh
JAVA=$(realpath "$JDK/bin/java")
BUILD=$(realpath "$BUILD")
EDITOR="$BUILD/APKEditor.jar"
ALIGN=${MF_ZIPALIGN:-/usr/lib/android-sdk/build-tools/debian/zipalign}
for file in "$EDITOR" "$BUILD/app-merged.apk" "$BUILD/linked3.apk"; do require_file "$file"; done
if [[ $mode == package ]]; then
  SIGNER="$BUILD/bt/android-14/lib/apksigner.jar"
  KS=$(realpath "${MF_KEYSTORE:-$BUILD/ks.jks}")
  require_file "$KS"
  require_file "$SIGNER"
fi
command -v "$ALIGN"
if [[ -n ${MF_SMALI_JAR:-} ]]; then
  require_file "$MF_SMALI_JAR"
  assembler=("$JAVA" -jar "$MF_SMALI_JAR")
else
  assembler=("${MF_SMALI_BIN:-smali}")
  command -v "${assembler[0]}"
fi
check_checkout
# Reassemble the primary DEX before APKEditor normalizes labels for legacy patches.
"${assembler[@]}" assemble smali/smali -o "$OUT/primary.dex"
require_file "$OUT/primary.dex"
python3 scripts/splice.py stage "$OUT" "$BUILD"
"$JAVA" -jar "$EDITOR" d -i "$OUT/staged.apk" -o "$OUT/decoded"
cd "$OUT/decoded"
python3 - <<'EOF'
import re
from pathlib import Path

def unique(text, old, new, label):
    if text.count(old) != 1:
        raise SystemExit(f'{label}: expected one patch anchor, found {text.count(old)}')
    return text.replace(old, new, 1)

primary = Path('smali/classes/com/coretools/magnet')
dest = Path('smali/classes/org/magnetflow/app')
if not primary.is_dir() or dest.exists():
    raise SystemExit('Unexpected primary DEX namespace')
dest.parent.mkdir(parents=True, exist_ok=True)
primary.rename(dest)
for path in Path('smali').rglob('*.smali'):
    original = path.read_text()
    text = re.sub(r'com/coretools/magnet(?=/|;|"|$)', 'org/magnetflow/app', original)
    text = re.sub(r'(?<![\w.])com\.coretools\.magnet(?=\.|/|"|$)', 'org.magnetflow.app', text)
    if text != original:
        path.write_text(text)
strings = Path('resources/package_1/res/values/strings.xml')
text, count = re.subn(r'<string name="app_name">[^<]*</string>', '<string name="app_name">磁流 MagnetFlow</string>', strings.read_text())
if count != 1:
    raise SystemExit('Unexpected app_name resource count')
strings.write_text(text)
s = open('AndroidManifest.xml').read()
s = s.replace('com.magnetscope.flow', 'org.magnetflow.app')
s = s.replace('com.coretools.magnet.', 'org.magnetflow.app.')
if 'package="org.magnetflow.app"' not in s:
    raise SystemExit('Unexpected manifest package')
for attr, value in [('versionCode', '383'), ('versionName', '30.03')]:
    s, count = re.subn(r'android:' + attr + r'="[^"]*"', 'android:' + attr + '="' + value + '"', s)
    if count != 1:
        raise SystemExit(f'Unexpected manifest {attr} count: {count}')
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
s = unique(s, old, new, 'Launcher')
s = s.replace('android:name="org.magnetflow.app.ui.MainActivity"\n              android:exported="true"', 'android:name="org.magnetflow.app.ui.MainActivity"\n              android:exported="true"\n              android:launchMode="singleTask"')
# 荣耀/HarmonyOS 桌面：只有 adaptive icon（无 legacy PNG、manifest 无 roundIcon）时，
# 会把图标当 legacy 满幅画出来 —— 显示成正方形、比别的图标大一圈。
# 1) 加 android:roundIcon（同一 adaptive icon）；
# 2) 背景矢量从满幅 108 方块改成内缩圆角矩形：被 launcher 裁切时看不出差别，不裁时也是圆角+留边。
if 'android:roundIcon' not in s:
    s = s.replace('android:icon="@mipmap/ic_launcher"',
                  'android:icon="@mipmap/ic_launcher"\n               android:roundIcon="@mipmap/ic_launcher"', 1)
try:
    _bgp = 'resources/package_1/res/drawable-v21/ic_launcher_background.xml'
    _bgx = open(_bgp).read()
    if 'M0,0h108v108h-108z' in _bgx:
        _bgx = _bgx.replace('M0,0h108v108h-108z',
                            'M26,4H82A22,22 0 0 1 104,26V82A22,22 0 0 1 82,104H26A22,22 0 0 1 4,82V26A22,22 0 0 1 26,4Z')
        open(_bgp, 'w').write(_bgx)
        print('icon bg rounded')
except Exception as _e:
    print('icon bg patch skip', _e)
# 29.71：悟空下载的迅雷 SDK(init) 会读 ApplicationInfo.metaData 的
# com.xunlei.download.APP_KEY（XLLoaderHelper::GetAppKey），没有这个 meta-data 时
# FindClass/GetObjectClass(null) → JNI abort。补上（值取自悟空下载 manifest）。
if 'com.xunlei.download.APP_KEY' not in s:
    _mk = '        <meta-data android:name="com.xunlei.download.APP_KEY" android:value="Zc5DNjAxNTsxNTA0MDk0ODg4LjQyODAwMA&amp;&amp;YSXx==^a2cec7^10e7f1756b15519e20ffb6cf0fbf671f==81BB274CE2798EAC5248D^A4^CBFB4D5" />\n'
    if '</application>' in s:
        s = s.replace('</application>', _mk + '    </application>', 1)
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
# DownloadService logic now lives in the checked-in primary sources, not generated label rewrites.
p = 'smali/classes/org/magnetflow/app/ui/MainActivity$5.smali'
s = open(p).read()
old = '''    invoke-static {v0}, Lorg/magnetflow/app/LiveTask;->start(Ljava/lang/String;)V'''
s = unique(s, old, old + '''

    invoke-static {v0}, Lorg/magnetflow/app/SubmitLog;->onRouteThread(Ljava/lang/String;)V''', 'route entry')
old2 = '''    :catchall_0
    move-exception v0'''
s = s.replace(old2, old2 + '''

    invoke-static {v0}, Lorg/magnetflow/app/SubmitLog;->onThrowable(Ljava/lang/Throwable;)V''', 1)
old3 = '''    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 222'''
s = unique(s, old3, '''    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "force"

    const/4 v3, 0x1

    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    .line 222''', 'route intent')
open(p, 'w').write(s)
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
    s0 = unique(s0, o, n, 'router clinit')
    open(p, 'w').write(s0)
    print('MagnetRouter +xunlei')
p = 'smali/classes/org/magnetflow/app/ui/MainActivity.smali'
s0 = open(p).read()
if 'XunleiEngine' not in s0:
    a0 = '    const/16 v2, 0x8\n\n    new-array v3, v2, [Lorg/magnetflow/app/engine/LineEngine;'
    s0 = unique(s0, a0, '    const/16 v2, 0x9\n\n    new-array v3, v2, [Lorg/magnetflow/app/engine/LineEngine;', 'engine count')
    a1 = '    const/4 v6, 0x7\n\n    aput-object v4, v3, v6\n\n    .line 167'
    n1 = '    const/4 v6, 0x7\n\n    aput-object v4, v3, v6\n\n    new-instance v4, Lorg/magnetflow/app/line/XunleiEngine;\n\n    invoke-direct {v4}, Lorg/magnetflow/app/line/XunleiEngine;-><init>()V\n\n    const/16 v6, 0x8\n\n    aput-object v4, v3, v6\n\n    .line 167'
    s0 = unique(s0, a1, n1, 'engine registration')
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
p = 'smali/classes/org/magnetflow/app/engine/MagnetRouter.smali'
s0 = open(p).read()
o = """    sget-object v3, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v4, 0x8

    invoke-interface {v2, v4, v5, v3}, Ljava/util/concurrent/Future;->get(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;"""
n = """    sget-object v3, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v4, 0x2d

    invoke-interface {v2, v4, v5, v3}, Ljava/util/concurrent/Future;->get(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;"""
if o in s0:
    s0 = unique(s0, o, n, 'probe timeout')
    open(p, 'w').write(s0)
    print('Normalize probe timeout before applying the checkout cancellation patch')
# deploy_patch_probeall.py also installs cancellation hooks; its legacy timeout
# substitution is global. Refuse to run if another instruction could match it.
if s0.count(n) != 1 or s0.count('const-wide/16 v4, 0x2d') != 1:
    raise SystemExit('Ambiguous probe timeout; review the router patch')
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
print('patches ok')
EOF
# The long probe patch includes both timeout and cancellation. Do not run the shorter copy first.
for patch in sockdl_patch.py tbreg_patch.py deploy_patch_probeall.py lt_access_patch.py; do
  python3 "$ROOT/$patch"
done
python3 "$ROOT/scripts/splice.py" patches "$OUT"
cd "$ROOT"
"$JAVA" -jar "$EDITOR" b -i "$OUT/decoded" -o "$OUT/unsigned.apk"
"$ALIGN" -p -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
"$ALIGN" -c -p 4 "$OUT/aligned.apk"
python3 scripts/splice.py verify "$OUT" "$OUT/aligned.apk"
if [[ $mode == check-package ]]; then
  echo "Unsigned package verified (not installed): $OUT/aligned.apk"
  exit 0
fi
apk="$OUT/MagnetFlow-30.03.apk"
# No passwords in argv. Without environment variables apksigner prompts interactively.
sign=(--ks "$KS" --ks-key-alias "${MF_KEY_ALIAS:-android}")
if [[ -n ${MF_STORE_PASS:-} ]]; then sign+=(--ks-pass env:MF_STORE_PASS); fi
if [[ -n ${MF_KEY_PASS:-} ]]; then sign+=(--key-pass env:MF_KEY_PASS); fi
"$JAVA" -jar "$SIGNER" sign "${sign[@]}" --out "$apk" "$OUT/aligned.apk"
"$JAVA" -jar "$SIGNER" verify --verbose "$apk"
"$ALIGN" -c -p 4 "$apk"
python3 scripts/splice.py verify "$OUT" "$apk"
sha256sum -- "$apk" | cut -d' ' -f1 > "$apk.sha256"
echo "Verified APK (not installed): $apk"
