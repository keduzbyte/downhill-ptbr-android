# Arquitetura do port

## Visão geral

```
┌──────────────────────────── APK (app.downhillrevived) ────────────────────────────┐
│ Java/Android (DhdActivity, LauncherActivity + WebView, Native JNI)                │
│   │ SDL3 (libSDL3.so)                                                             │
│   └─ libmain.so  ── SDL_main (port/host/android_main.c)                           │
│        ├─ jogo (thread "game"):  EE recompilado (SCUS_971.77 → wasm2c C) + HLE    │
│        ├─ thread "vu":  VIF/VU1 — programas VU1 nativos no renderer ou C          │
│        ├─ thread "gs":  gravação/estado do PS2 GS                                  │
│        ├─ thread "native": renderizador Rust/wgpu (Vulkan)                         │
│        └─ camada de toque (port/hle/touch.c + port/host/touch_host.c)             │
│                                                                                   │
│  dados (privado): files/SCUS-97177.iso, files/dhd.ini, saves, dhd.log             │
└───────────────────────────────────────────────────────────────────────────────────┘
```

- **Base**: [Downhill Revived](https://github.com/skuza-oss/downhill-revived) **0.9.0**
  (commit `f1d9a07`), GPL-3.0-or-later. Recompilação estática do executável PS2
  `SCUS_971.77` (USA): cada unidade do EE vira C (`src/` → `asm/` + transformações de
  `port/patches*.py` → `build/wasm/dhd_core.wasm`), executado pelo **wasm2c** dentro de um
  host nativo. Não há interpretador de MIPS nem emulador de console.
- **HLE** (`port/hle/`): substitui as bibliotecas do PS2 (VIF/VU, GS, SPU2, IOP, CD, MCMAN,
  pad, etc.) e injeta hooks de porta (janela, resolução, toque, online, salvamentos).
- **Renderer** (`port/render/`): wgpu (Vulkan no Android) com dois caminhos: o **nativo**
  (`RENDER=native`, padrão) que reproduz o GS por pipelines de mesh/desenho e o **exact**
  (referência lenta). Emite a imagem interna (escala 1x–8x, wide Hor+) e o **present** com o
  overlay de toque no mesmo render pass.
- **VU1 nativo** (padrão ligado): os programas VU1 que montam o mundo, os objetos iluminados e
  as sombras rodam como shaders no renderer; o resto do VU continua no thread `vu`.
- **SDL3**: janela/SurfaceView, eventos de toque e gamepads, áudio (aaudio/opensl).
- **Launcher** (`LauncherActivity`, WebView): página HTML/JS (`port/launcher/ui`) servida pelo
  app; fala com o nativo por JNI (`port/host/android_launcher.c`: ajustes em `dhd.ini`, escolha
  e cópia da ISO, checagem de atualização, log). O jogo em si é a `DhdActivity`.

## Pipeline de um frame

1. `game` roda os campos do EE (60 Hz), alimenta o VIF e espera o `vu`.
2. `vu` executa o VU1 (nativo no renderer quando possível) e entrega os pacotes ao `gs`.
3. `gs` grava os registros/pacotes do GS numa fila.
4. `native` consome a fila, monta os draws e apresenta — com **pacing just-in-time**: o
   relógio do jogo é uma grade fixa de VBlanks (60 fps por padrão, ou 120/144/240/monitor).
5. `port/gs/perf_log.c` mede tudo (fps, low1%, tempo por thread, GPU, present) e escreve as
   linhas `perf:` em `dhd.log`/logcat; `perf_limit` diz o que segurou o frame rate.

## O overlay de toque (SUMMIT)

```
touch_host.c  (SDL: dedos em mm, eventos, configuração)
   │  touch_update/touch_event
   ▼
touch.c  (regras de toque, layout em mm, estado, animações)
   │  touch_shapes() → TouchShape[512] (kind, x, y, a, b, c, d, cores)
   ▼ publish() (16 floats por shape)
gpu_rust.c → dhdr_surface_touch → touch.rs (Rust, wgpu)
   │  um quad instanciado por shape, SDF no fragment shader (WGSL)
   ▼
present pass do renderizador (junto do blit da imagem do jogo)
```

- **Unidades**: tudo é posicionado em **milímetros** da tela física (o Android informa
  `width/height mm`, recortes e faixas de gesto); o shader converte para pixels.
- **Formas**: `TS_DISC`, `TS_RING`, `TS_RECT`, `TS_SECTOR`, `TS_CROSS/CIRCLE/TRIANGLE/SQUARE`,
  `TS_CHEVRON`, `TS_CHAR` (fonte 8×8 embutida), `TS_ICON` (SDF dos ícones de ação),
  `TS_GAUGE` (instrumento) e `TS_GLOW` (halo).
- **Ícones**: `port/render/src/present/touch_icons.txt` (formas primitivas escritas à mão) →
  `touch_icons.wgsl` gerado por `port/tools/touch_icons.py` (também desenha folhas de preview).
- **Animação**: `motion_step()` (mola por controle), `pop_of()` (pop do ícone), `gauge()`
  (halo/anel/rubor do instrumento), `draw_tapfx()` (ripple de clique por toda a tela).

## O que este port muda em cima do 0.9.0

| Arquivo | Mudança |
|---|---|
| `port/hle/touch.c` / `touch.h` | HUD SUMMIT: paleta, instrumentos, ícones sempre, animações de clique, editor/pausa no tema |
| `port/render/src/present/touch.rs` | `TS_GAUGE` e `TS_GLOW` no shader; capacidade 640 shapes |
| `port/host/android_perf.c` | threads `game`/`vu` nos dois núcleos grandes; `gs`/`native` com o sistema; backoff após 3 migrações |
| `port/host/android_main.c` | `files/dhd-env.txt` (dev: `DHD_*` do desktop no aparelho); perfil PGO |
| `port/tools/build_host64.py`, `rustgs.py`, `port/android/build_apk.py` | build no Linux (clang/lld 23, `-j16`, gradlew +x, NDK linux-x86_64) |

O patch combinado está em [`source/patches/`](../source/) com instruções em
[`source/README.md`](../source/README.md).

## Dados e privacidade

- Tudo o que o jogo grava fica em `app.downhillrevived/files/` (ISO copiada, `dhd.ini`,
  memcard, `dhd.log`, `dhd-previous.log`, `launcher.log`). O projeto não coleta dados nem tem
  telemetria própria.
- O único tráfego de rede do jogo é opcional: checagem de atualização (desligável em
  *Ajustes → Atualizações*) e o modo ONLINE do upstream.
- O repositório **não** distribui ISO, ELFs nem dados extraídos do jogo: só código, patches,
  documentação e capturas.
