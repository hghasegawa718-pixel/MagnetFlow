#!/bin/bash
set -e
cd /root/build
L=/root/workspace/pp/pikpak-handover/libs
CP="android-all.jar:refcls:$L/onnxruntime-classes.jar:$L/webkit-classes.jar:$L/json.jar"
rm -rf cls && mkdir -p cls
javac --release 8 -nowarn -cp "$CP" -d cls poolsrc/com/coretools/magnet/*.java poolsrc/com/coretools/magnet/line/*.java
ls cls/com/coretools/magnet/*.class >/dev/null
rm -rf dexout && mkdir -p dexout
java -cp bt/android-14/lib/d8.jar com.android.tools.r8.D8 --min-api 21 --lib android-all.jar --lib refcls --output dexout cls/com/coretools/magnet/*.class cls/com/coretools/magnet/line/*.class 2>&1 | grep -E 'error|Error' | head -5 || true
ls dexout/classes.dex >/dev/null
python3 pack.py
rm -f app-signed.apk
java -jar bt/android-14/lib/apksigner.jar sign --ks ks.jks --ks-pass pass:android --key-pass pass:android --ks-key-alias android --out app-signed.apk app-debug-patched.apk
echo BUILD_OK $(stat -c%s app-signed.apk) dex=$(stat -c%s dexout/classes.dex)
