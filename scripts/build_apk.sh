#!/usr/bin/env bash
# Local APK build (rsyncs out of paths with spaces — Flutter 3.50 quirk).
# Default is a trial applicationId so it installs beside the GitHub release.
# Production / OTA: GitHub Actions, or TRIAL=0 (used by publish_apk.sh).
set -euo pipefail
TRIAL="${TRIAL:-1}"
export JAVA_HOME="${JAVA_HOME:-$HOME/development/jdk-17}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
# Always this path. A pre-set GRADLE_USER_HOME under /tmp hits the 4G tmpfs quota.
export GRADLE_USER_HOME="$HOME/development/gradle-home"
export TMPDIR="$HOME/development/tmp"
mkdir -p "$GRADLE_USER_HOME" "$TMPDIR"
export PATH="$JAVA_HOME/bin:$HOME/development/flutter/bin:$ANDROID_HOME/platform-tools:$PATH"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$HOME/development/vintagestream-client"

if [[ ! -f "$ROOT/android/key.properties" ]]; then
  echo "WARNING: android/key.properties missing — APK will be debug-signed (not for OTA)." >&2
fi

mkdir -p "$HOME/development"
rsync -a --delete \
  --exclude '.dart_tool' --exclude 'build' --exclude 'dist' --exclude 'flutter_*.log' \
  --exclude '.git' --exclude '.github' \
  "$ROOT/" "$BUILD/"
cd "$BUILD"
if [[ "$TRIAL" == "1" ]]; then
  printf '\ntrialBuild=true\n' >> android/gradle.properties
  OUT_NAME="VintageStream-trial.apk"
else
  OUT_NAME="VintageStream.apk"
fi
flutter pub get
flutter build apk --release --target-platform=android-arm64
mkdir -p "$ROOT/dist"
cp -f build/app/outputs/flutter-apk/app-release.apk "$ROOT/dist/$OUT_NAME"
echo "APK: $ROOT/dist/$OUT_NAME"
sha256sum "$ROOT/dist/$OUT_NAME"
AAPT="$(find "$ANDROID_HOME/build-tools" -name aapt -type f 2>/dev/null | sort | tail -1 || true)"
if [[ -n "${AAPT}" ]]; then
  "$AAPT" dump badging "$ROOT/dist/$OUT_NAME" | awk 'NR==1 || /^application-label:/'
fi
