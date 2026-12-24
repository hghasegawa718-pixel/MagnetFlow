#!/usr/bin/env bash
# Compile the checkout into a fresh temp directory. No packaging, signing or installation.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
ROOT=$(pwd -P)
JDK=${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-arm64}
LIBS=${MF_LIBS:-/root/workspace/pp/pikpak-handover/libs}
BUILD=${MF_BUILD:-/root/build}
JSON=${JSON_JAR:-$LIBS/json.jar}
P=poolsrc/com/coretools/magnet

require_file() {
  [[ -f $1 && -s $1 ]] || { printf 'Missing input: %s\n' "$1" >&2; exit 1; }
}

# Shared with deploy.sh. Always generate a private output; never import a cached business DEX.
check_checkout() {
  if (( $# > 1 )) || [[ $# == 1 && ${1:-} != --test-only ]]; then
    echo 'Usage: bash scripts/check-local.sh [--test-only]' >&2
    exit 2
  fi
  local file class d8="$BUILD/bt/android-14/lib/d8.jar"
  local -a tests=(tests/*Test.java)
  [[ -f ${tests[0]:-} ]] || { echo 'No tests/*Test.java found' >&2; exit 1; }
  OUT=$(mktemp -d "${TMPDIR:-/tmp}/mf-build.XXXXXX")
  OUT=$(realpath "$OUT")
  echo "Checkout: $ROOT"
  echo "Output: $OUT"
  require_file "$JSON"
  "$JDK/bin/javac" -version
  mkdir "$OUT/test" "$OUT/fixtures"
  "$JDK/bin/javac" --release 8 -encoding UTF-8 -proc:none -cp "$JSON" \
    -sourcepath poolsrc:tests -d "$OUT/test" "${tests[@]}"
  for file in "${tests[@]}"; do
    class=${file##*/}
    echo "Test: ${class%.java}"
    "$JDK/bin/java" -ea -Djava.io.tmpdir="$OUT/fixtures" -cp "$OUT/test:$JSON" "com.coretools.magnet.${class%.java}"
  done
  printf 'Passed %d JVM test programs\n' "${#tests[@]}"
  if [[ ${1:-} == --test-only ]]; then return 0; fi
  for file in "$BUILD/android-all.jar" "$LIBS/onnxruntime-classes.jar" "$LIBS/webkit-classes.jar" "$d8"; do
    require_file "$file"
  done
  mkdir "$OUT/main" "$OUT/dex"
  "$JDK/bin/javac" --release 8 -encoding UTF-8 -proc:none \
    -cp "$BUILD/android-all.jar:refcls:$LIBS/onnxruntime-classes.jar:$LIBS/webkit-classes.jar:$JSON" \
    -d "$OUT/main" "$P"/*.java "$P"/line/*.java "$ROOT/poolsrc/com/android/providers/downloads/DownloadHttpHelper.java"
  # Run against the real compiled task classes. Keep harness classes out of the DEX.
  local runtime="$OUT/main:$JSON:$BUILD/android-all.jar:refcls"
  "$JDK/bin/javac" --release 8 -encoding UTF-8 -proc:none -cp "$runtime" \
    -d "$OUT/test" tests/integration/TaskIsolationTest.java
  "$JDK/bin/java" -ea -Djava.io.tmpdir="$OUT/fixtures" -cp "$runtime:$OUT/test" com.coretools.magnet.TaskIsolationTest
  "$JDK/bin/java" -Xmx850m -cp "$d8" com.android.tools.r8.D8 \
    --min-api 21 --lib "$JDK" --lib "$BUILD/android-all.jar" --lib refcls --output "$OUT/dex" \
    "$OUT/main/com/coretools/magnet/"*.class "$OUT/main/com/coretools/magnet/line/"*.class "$OUT/main/com/android/providers/downloads/"*.class
  require_file "$OUT/dex/classes.dex"
  [[ ! -e $OUT/dex/classes2.dex ]] || { echo 'Unexpected multidex business output' >&2; exit 1; }
  python3 "$ROOT/scripts/splice.py" business "$OUT"
  echo 'Java + D8 OK (not an APK)'
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then check_checkout "$@"; fi
