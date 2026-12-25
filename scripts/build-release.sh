#!/usr/bin/env bash
# Builds the foss release APK (minified, R8) locally and prints its path, size and SHA-256.
# Uses keystore.properties when present (same key as the GitHub Actions workflow); otherwise
# app/build.gradle.kts signs with the debug key, as Gradle already falls back to.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export ANDROID_HOME="${ANDROID_HOME:-/home/jre/Android/Sdk}"
export JAVA_HOME="${JAVA_HOME:-/home/jre/jdk17}"
SDK="$ANDROID_HOME"

ndk_version() { sed -n 's/^NDK_VERSION=//p' "$ROOT/scripts/fetch-proot.sh"; }
install_sdk() {
  local pkg=$1
  yes | "$SDK/cmdline-tools/latest/bin/sdkmanager" --sdk_root="$SDK" --install "$pkg" >/dev/null
}

ndk="$(ndk_version)"
if [ ! -d "$SDK/ndk/$ndk" ]; then
  echo "installing ndk;$ndk"
  install_sdk "ndk;$ndk"
fi

if [ ! -f "$ROOT/app/src/main/jniLibs/arm64-v8a/libproot.so" ]; then
  if ! command -v bsdtar >/dev/null 2>&1; then
    echo "scripts/build-release.sh needs bsdtar (libarchive-tools) for scripts/fetch-proot.sh" >&2
    exit 1
  fi
  "$ROOT/scripts/fetch-proot.sh"
fi

if [ ! -f "$ROOT/app/src/main/cpp/ghostty-vt/arm64-v8a/libghostty-vt.a" ]; then
  "$ROOT/scripts/fetch-ghostty-vt.sh"
fi

if [ ! -f "$ROOT/app/libs/sherpa-onnx.aar" ]; then
  cmake_version="$(sed -n 's/^CMAKE_VERSION=//p' "$ROOT/scripts/fetch-sherpa.sh")"
  if [ ! -x "$SDK/cmake/$cmake_version/bin/cmake" ]; then
    echo "installing cmake;$cmake_version"
    install_sdk "cmake;$cmake_version"
  fi
  "$ROOT/scripts/fetch-sherpa.sh"
fi

cd "$ROOT"
./gradlew :app:assembleFossRelease

APK="app/build/outputs/apk/foss/release/app-foss-release.apk"
echo "APK: $APK"
du -h "$APK"
sha256sum "$APK"
