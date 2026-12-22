# Código-fonte — como aplicar o patch ao Downhill Revived 0.9.0

O projeto não versiona o checkout do upstream (63 MB+) nem dados do jogo. O que este repositório
traz é o **patch** com todas as mudanças do port (HUD SUMMIT, animações de clique, ajustes de
desempenho no Android e correções de build no Linux) sobre o upstream:

- Upstream: <https://github.com/skuza-oss/downhill-revived>, tag/commit **`f1d9a07` — Version 0.9.0**
  (GPL-3.0-or-later).
- Patch: [`patches/0001-downhill-summit-android.patch`](patches/0001-downhill-summit-android.patch)
  — `git am` ou `git apply` em cima de `f1d9a07`.
- Script de build reproduzível (Linux): [`scripts/build-android.sh`](scripts/build-android.sh).

## 1. Obter o upstream e aplicar o patch

```sh
git clone https://github.com/skuza-oss/downhill-revived downhill-revived
cd downhill-revived
git checkout f1d9a07
git am ../source/patches/0001-downhill-summit-android.patch
```

(O caminho de build **não pode ter espaços** — `wasm-ld` quebra nos response files; use por
exemplo `/home/<user>/downhill-build/downhill-revived`.)

## 2. Ferramentas

Tudo pode ficar em `~/DevCaches` (sem sudo):

- **LLVM 23.1.8** (clang, lld, llvm-profdata): `clang`, `ld.lld` no `PATH`.
- **wasi-sdk 34**: `WASI_SYSROOT=$W/wasi-sdk-34.0-x86_64-linux/share/wasi-sysroot`.
- **WABT 1.0.42** (`wasm2c`): `WABT_DIR=.../wabt-1.0.42` (o build precisa de `bin/`, `include/`,
  `share/`; o pacote oficial traz `bin/` — copie os headers de `wabt/include` se faltarem).
- **SIMDe** (headers): `SIMDE_DIR=.../simde-src`.
- **Rust** (rustup) 1.97.1 com os targets `aarch64-linux-android` e `x86_64-unknown-linux-gnu`;
  para o renderizador: `cd port/render && CARGO_NET_OFFLINE=false cargo fetch --locked`.
- **Android**: NDK **r29** (`ANDROID_NDK_HOME`), SDK com `platforms;android-35` (`ANDROID_HOME`),
  JDK 21 (`JAVA_HOME`).
- **Linux**: `clang`, `lld`, `cmake`, `ninja`, pacotes de desenvolvimento X11/Wayland/ALSA/Pulse
  do SDL3 — em Ubuntu: `libx11-dev libxext-dev libxrandr-dev libxfixes-dev libxcursor-dev
  libxinerama-dev libxi-dev libxss-dev libxtst-dev libwayland-dev libxkbcommon-dev
  libasound2-dev libpulse-dev libudev-dev` (para o build Linux do SDL3; `libxss-dev` e
  `libxtst-dev` foram necessários no host usado aqui).
- Python 3.12 com `requirements.txt` (o venv do projeto tem numpy + Pillow para
  `touch_icons.py`).

## 3. Dados do jogo (locais, nunca versionados)

1. `7z e "Downhill Domination (USA).iso" SCUS_971.77 -oiso` (SHA-1
   `4e25a222ad8a475b5d26c2e928e90b5f2b7075eb`).
2. `python port/tools/split.py` (gera `asm/` e `assets/vutext.bin`).
3. O APK só precisa da ISO no aparelho (o launcher importa).

## 4. Compilar

```sh
export PATH=/caminho/llvm/bin:/caminho/wasi-sdk/bin:/caminho/wabt/bin:$HOME/.cargo/bin:$JAVA_HOME/bin:$PATH
export WASI_SYSROOT=... WABT_DIR=... SIMDE_DIR=... DHD_VUTEXT=$PWD/assets/vutext.bin
export CARGO_HOME=$HOME/.cargo RUSTUP_HOME=$HOME/.rustup
export ANDROID_HOME=... ANDROID_SDK_ROOT=$ANDROID_HOME ANDROID_NDK_HOME=...
export JAVA_HOME=... GRADLE_USER_HOME=$HOME/.gradle ANDROID_USER_HOME=$HOME/.android

# 1) núcleo wasm32 (se ainda não existir build/wasm/dhd_core.wasm)
python port/tools/build_wasm.py -j16

# 2) onslaught nativo Android (libmain.so + libSDL3.so) e APK
python port/android/build_apk.py --offline
# saída: build/android/downhill-revived-0.9.0-debug.apk
adb install -r build/android/downhill-revived-0.9.0-debug.apk
```

O `scripts/build-android.sh` faz o mesmo com os caminhos relativos ao ambiente `DHD_DEVCACHES`.

### Build Linux (iterar o HUD sem celular)

```sh
python port/tools/build_host64.py --target linux-x64 build/wasm/dhd_core.wasm
# build/host64-linux/dhd64 -- com DHD_TOUCH_MOUSE=1 (mouse = dedo) + Xvfb/lavapipe ou Vulkan real
```

Variáveis: `DHD_ISO=<iso>`, `DHD_TOUCH_MOUSE=1`, `DHD_TOUCH_SCREEN_MM=154.5x69.5`,
`DHD_WIDESCREEN=1`, `DHD_WINDOW_WIDTH=1600 DHD_WINDOW_HEIGHT=720 DHD_SCALE=1`,
`DHD_SETTINGS=none DHD_SKIP_MOVIES=1 DHD_SND_OFF=1 DHD_MEMCARD=1 DHD_MEMCARD_DIR=...`.

### PGO (perfil de otimização, opcional)

```sh
python port/android/build_apk.py --pgo-generate --offline    # build instrumentado (debug)
adb install -r build/android/downhill-revived-0.9.0-debug.apk
# corra corridas no aparelho e saia pelo menu do jogo (EXIT GAME) — grava files/dhd-<pid>.profraw
adb shell "run-as app.downhillrevived cat files/dhd-<pid>.profraw" > dhd.profdata.raw
llvm-profdata merge -o dhd.profdata dhd.profdata.raw
python port/android/build_apk.py --pgo-use dhd.profdata --offline
```

## 5. Depois de mexer no HUD

- `touch.c`/`touch.h`/`touch.rs`/`android_*.c` são host: rebuild só do `build_host64.py`.
- Mudou um ícone em `touch_icons.txt`? Rode `python port/tools/touch_icons.py` (regenera o
  `.wgsl`) e recompile o renderizador.
- O patch em `patches/` deve ser regerado (`git diff f1d9a07..HEAD > ...`) quando o código mudar.

## Estrutura local de trabalho (não versionada)

```
origem/            ISOs USA e BRA (EU) + ELFs + .7z          (ignorado pelo git)
.tmp/, build/      scratch de build                            (ignorado)
apk/               APK final + .sha256                         (versionado)
docs/              documentação, banner, GIF e capturas        (versionado)
source/            patch + scripts                             (versionado)
```
