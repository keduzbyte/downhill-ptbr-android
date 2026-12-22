#!/bin/bash
# Build do executável Linux (iterar o HUD sem celular; roda em Vulkan real ou Xvfb+lavapipe).
set -euo pipefail
REPO="${DHD_REPO:-$HOME/downhill-build/downhill-revived}"
DC="${DHD_DEVCACHES:-$HOME/DevCaches}"
W="$DC/wasi-sdk/wasi-sdk-34.0-x86_64-linux"
L="$DC/llvm/LLVM-23.1.8-Linux-X64/bin"
export PATH="$L:$W/bin:$DC/wabt/wabt-1.0.42/bin:$HOME/.cargo/bin:$PATH"
export WASI_SYSROOT="$W/share/wasi-sysroot" WABT_DIR="$DC/wabt/wabt-1.0.42" SIMDE_DIR="$DC/simde-src"
export DHD_VUTEXT="$REPO/assets/vutext.bin"
export CARGO_HOME="$HOME/.cargo" RUSTUP_HOME="$HOME/.rustup"
export DHD_OBJCACHE_DIR="${DHD_OBJCACHE_DIR:-$DC/dhd-objcache}" DHD_DEVCACHES="$DC"
cd "$REPO"
python3 port/tools/build_host64.py --target linux-x64 build/wasm/dhd_core.wasm
ls -la build/host64-linux/dhd64
