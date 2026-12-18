#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  exit 1
}

command -v java >/dev/null 2>&1 || fail "Java is not on PATH. Configure JDK 17 in AndroidIDE."
JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ { print $2; exit }')
case "$JAVA_VERSION" in
  17|17.*) ;;
  *) fail "Expected JDK 17, found: ${JAVA_VERSION:-unknown}" ;;
esac
printf 'OK: Java %s\n' "$JAVA_VERSION"

SDK_DIR=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
[ -n "$SDK_DIR" ] || fail "Set ANDROID_HOME (or ANDROID_SDK_ROOT) to AndroidIDE's SDK directory."
[ -d "$SDK_DIR/platforms/android-34" ] || fail "Missing SDK platform: platforms;android-34"
[ -d "$SDK_DIR/build-tools/34.0.0" ] || fail "Missing SDK Build Tools: 34.0.0"
printf 'OK: Android SDK at %s\n' "$SDK_DIR"

WRAPPER="$ROOT/gradle/wrapper/gradle-wrapper.properties"
[ -f "$WRAPPER" ] || fail "Gradle wrapper properties not found."
grep -Fq 'gradle-8.8-' "$WRAPPER" || fail "Expected Gradle Wrapper 8.8 for this repository baseline."
printf 'OK: Gradle Wrapper 8.8 configured\n'

[ -x "$ROOT/gradlew" ] || fail "gradlew is not executable. Run: chmod +x gradlew"
printf '\nToolchain checks passed. Next run: ./gradlew help\n'
