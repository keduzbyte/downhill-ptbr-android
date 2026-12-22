#!/bin/bash
# Build do APK Android arm64 do Downhill Revived 0.9.0 + patch SUMMIT.
# Uso: DHD_REPO=/caminho/downhill-revived ./build-android.sh [--pgo-generate | --pgo-use dhd.profdata]
set -euo pipefail
REPO="${DHD_REPO:-$HOME/downhill-build/downhill-revived}"
DC="${DHD_DEVCACHES:-$HOME/DevCaches}"
W="$DC/wasi-sdk/wasi-sdk-34.0-x86_64-linux"
L="$DC/llvm/LLVM-23.1.8-Linux-X64/bin"
export PATH="$L:$W/bin:$DC/wabt/wabt-1.0.42/bin:$HOME/.cargo/bin:${JAVA_HOME:-$HOME/.local/opt/jdk-21}/bin:$PATH"
export WASI_SYSROOT="$W/share/wasi-sysroot"
export WABT_DIR="$DC/wabt/wabt-1.0.42"
export SIMDE_DIR="$DC/simde-src"
export DHD_VUTEXT="$REPO/assets/vutext.bin"
export CARGO_HOME="$HOME/.cargo" RUSTUP_HOME="$HOME/.rustup"
export DHD_OBJCACHE_DIR="${DHD_OBJCACHE_DIR:-$DC/dhd-objcache}" DHD_DEVCACHES="$DC"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/.local/opt/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$DC/ndk-r29/android-ndk-r29}"
export JAVA_HOME="${JAVA_HOME:-$HOME/.local/opt/jdk-21}"
export GRADLE_USER_HOME="${GRADLE_USER_HOME:-$HOME/.gradle}"
export ANDROID_USER_HOME="${ANDROID_USER_HOME:-$HOME/.android}"
cd "$REPO"
if [ ! -f build/wasm/dhd_core.wasm ] || [ "${REBUILD_CORE:-0}" = 1 ]; then
  python3 port/tools/build_wasm.py -j"${JOBS:-16}"
fi
python3 port/android/build_apk.py --offline "$@"
ls -la build/android/downhill-revived-0.9.0-debug.apk
