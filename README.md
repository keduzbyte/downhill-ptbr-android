# Downhill Domination — Android nativo (SUMMIT)

![Downhill Domination — Android · HUD SUMMIT · 60 fps](docs/banner.png)

<p align="center">
  <img alt="Versão" src="https://img.shields.io/badge/vers%C3%A3o-0.9.0--summit-f2c14e?style=flat-square">
  <img alt="Android" src="https://img.shields.io/badge/Android-10%2B%20%C2%B7%20arm64--v8-3ddc84?style=flat-square&logo=android&logoColor=white">
  <img alt="GPU" src="https://img.shields.io/badge/Vulkan%20%C2%B7%20Mali--G57%20MC2-8fe3ff?style=flat-square">
  <img alt="APK" src="https://img.shields.io/badge/APK-35%2C8%20MB%20%C2%B7%20sem%20emulador-ff9f43?style=flat-square">
  <img alt="HUD" src="https://img.shields.io/badge/HUD-SUMMIT%20%C2%B7%20anima%20a%20cada%20clique-f2c14e?style=flat-square">
  <img alt="FPS" src="https://img.shields.io/badge/60%20fps-moto%20g47%205G-9be8a8?style=flat-square">
  <a href="../../releases/latest"><img alt="Release" src="https://img.shields.io/badge/release-v0.9.0--summit-f2c14e?style=flat-square"></a>
  <img alt="Licença" src="https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-blue?style=flat-square">
</p>

> ### ⬇️ Baixar agora
> **[`apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk`](apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk)** · 36,6 MB · arm64 · Android 10+
> ou na **[Release v0.9.0-summit](../../releases/tag/v0.9.0-summit)**
> · SHA-256 em [`apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk.sha256`](apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk.sha256)

**Downhill Domination** (PS2, 2003 — Incognito/Sony) rodando **nativo no Android, sem emulador**:
o executável `SCUS_971.77` da versão **USA** é recompilado estaticamente para C (wasm2c + HLE) e
roda num host próprio em **Vulkan + SDL3**, em cima do **Downhill Revived 0.9.0**
(`skuza-oss/downhill-revived`, GPL-3.0). Este projeto adiciona por cima:

- 🏔️ **HUD SUMMIT** — os controles de toque **100 % desenhados** (ícones de ação em SDF, faces
  de instrumento com vidro, aro, arcos e ticks girando): **zero "L1/L2/R3/SELECT/START"**;
- ✨ **Animação a cada clique** — ripple com halo e faíscas em **todo toque** (inclusive nos
  menus do jogo), pop do ícone ao pressionar/soltar, mola de pressão, arco de tração do pedal,
  acento gelo no stick/câmera/pausa; tudo procedural no shader, sem imagens;
- ⚡ **Otimização para 60 fps** no aparelho — escalonamento de threads big.LITTLE sem brigar com
  o FPSGO da MediaTek, build **PGO** e ajustes de imagem medidos (antes/depois em
  [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md));
- 🎮 **Controles completos** — layout Classic (1:1 com o PS2) com Stick, Pedal, punhos, freio,
  hop, slide, sprint, ombros com truques, câmera, pausa, códigos, editor de layout e mais;
- 🇧🇷 **Launcher e HUD em PT-BR** — os textos internos do jogo (menus/rádio) continuam em
  inglês por enquanto; a tradução PT-BR existente é da ISO europeia (ver *PT-BR* abaixo).

---

## 🎬 Demo

![Downhill Domination no Android com o HUD SUMMIT — clique no ombro, pedal pressionado e descida](docs/demo.gif)

*HUD SUMMIT em jogo: clique no ombro L1 (ripple + pop do ícone), pedal pressionado (brilho,
anel e arco de tração) e a bike descendo a Montanha Midoule. Captura do build Linux (mesma
imagem do aparelho); as capturas reais do moto g47 5G estão abaixo.*

---

## ✨ O que tem neste port

| | Recurso | Detalhe |
|---|---|---|
| 🏔️ | **HUD SUMMIT** | Controles só com figuras de ação (pedal/coroa, punhos, freio, hop, slide, sprint, estrela, mão, bota, volta, câmera, pausa, guidão, elo). Faces de instrumento procedurais (`TS_GAUGE`): vidro, aro, 3 arcos de bússola girando, 24 ticks, halo e rubor. |
| ✨ | **Clique animado** | **Todo toque** dispara um ripple (anel + halo + 6 faíscas) — ouro nos controles, gelo no stick/câmera/pausa, **inclusive nos menus do jogo**. Pressionar: mola + pop do ícone (+17 %) + brilho; soltar: quique (−10 %). |
| ⚡ | **Pedal com arco de tração** | Segurar o pedal (✕) enche um arco dourado no aro em ~0,9 s; completo, pulsa em respiração. Segurar = acelerar; toque duplo e segure = sprint. |
| 🎯 | **HUD de solo e de ar** | No ar, △ vira ★ (superstyle), R2 vira **elo**, R1+R2 vira **bota+elo**; no chão, △ é o freio e R2 é o hop. O stick tem feixe direcional e arco de inclinação dourado. |
| 🕹️ | **Layout Classic + Thumb zones** | Classic pad (padrão, 1:1 com o PS2) ou Thumb zones (com roda de truque no ar), Stick/Tilt/D-pad/Stick+D-pad, mão direita/esquerda, tamanhos, opacidade, alcance do stick e editor de layout (arrastar, pinça, esconder, undo/redo). |
| ⚡ | **Desempenho Android** | `game`/`vu` nos 2 núcleos grandes, `gs`/`native` com o sistema, backoff após 3 migrações (fim do cabo de guerra com o FPSGO), build PGO. Medição antes/depois em [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md). |
| 🖼️ | **Nativo e bonito** | Render nativo em Vulkan (wgpu), resolução 2x, wide Hor+ 20:9, Native VU (VU1 no shader), 60 fps com pacing just-in-time. Launcher WebView em PT-BR (Jogar/Ajustes/Ajuda). |
| 💾 | **Sua ISO, uma vez** | O launcher confere e copia sua **ISO USA** (`SCUS_971.77`) para o armazenamento privado (2,5 GB). Nada de dados do jogo no APK. |
| 🎛️ | **Pausa e códigos** | Painel de pausa SUMMIT (RESUME, RESTART, QUIT, CONTROLS, BAIL OUT, CODES, MORE), teclado de códigos, menu do próprio jogo por toque. |
| 🧩 | **Projeto aberto** | Patch completo sobre o Downhill Revived 0.9.0, scripts de build (Android/Linux/PGO), documentação técnica, CI que confere o APK/hashes/links. |

### 🧭 Capturas (moto g47 5G, 2400×1080)

| | |
|---|---|
| ![HUD no chão](docs/screenshots/01_hud_corrida.jpg) **Corrida — HUD completo no chão** | ![HUD no ar](docs/screenshots/02_hud_no_ar.jpg) **No ar — △ vira estrela, R2 vira elo** |
| ![Pedal pressionado](docs/screenshots/03_pedal_pressionado.jpg) **Pedal segurado (brilho, halo, anel)** | ![Painel de pausa](docs/screenshots/04_painel_pausa.jpg) **Painel de pausa SUMMIT** |

Recortes em tamanho real das peças do HUD:
[botões no chão](docs/screenshots/06_recorte_botoes_solo.jpg) ·
[botões no ar](docs/screenshots/07_recorte_botoes_ar.jpg) ·
[ombros L1/L2](docs/screenshots/08_recorte_ombros_esquerda.jpg) ·
[ombros R1/R2 e combo](docs/screenshots/09_recorte_ombros_direita.jpg) ·
[ombros no ar](docs/screenshots/10_recorte_ombros_ar.jpg) ·
[stick + slide](docs/screenshots/11_recorte_stick.jpg) ·
[câmera e pausa](docs/screenshots/12_recorte_topo.jpg) ·
[SKIP do voo](docs/screenshots/05_skip_voando.jpg)

---

## 🏔️ HUD SUMMIT em detalhe

- **Paleta alpina**: ouro `rgb(242,193,78)` para ações, gelo `rgb(143,227,255)` para direção
  (stick/câmera/pausa), menta para travamentos, coral para saída, vidro tinta `rgb(8,14,20)`.
- **Formas procedurais** no shader do overlay (`TS_GAUGE` e `TS_GLOW` novos): uma face de
  instrumento é **um** shape com vidro, brilho, aro, filete, arcos, ticks e halo — sem textura,
  nítida em qualquer DPI, desenhada direto no passe de present (custo desprezível).
- **Ícones** = os 14 desenhos vetoriais (SDF) do projeto (`touch_icons.txt` → WGSL).
- **Movimento** (relógio do frame, igual em 60/120 Hz): mola por controle, pop do ícone,
  arco de tração do pedal, arco de inclinação do stick, anéis de choque, arcos/ticks girando e
  os **ripples de clique** em todo toque.
- **Mapa completo**: [`docs/HUD-SUMMIT.md`](docs/HUD-SUMMIT.md) · **Controles**: [`docs/CONTROLES.md`](docs/CONTROLES.md).

---

## ⚡ Desempenho

Aparelho: **moto g47 5G** (MediaTek Dimensity 6100+, 2× Cortex-A76 + 6× Cortex-A55,
Mali-G57 MC2, Android 16, 2400×1080). Medição pelo **bench padrão do projeto** (mesmo roteiro
de menus/pista/quadros em todas as builds; método e tabelas completas em
[`docs/PERFORMANCE.md`](docs/PERFORMANCE.md)).

| Bench (1000 campos, pedido 60) | Antes | Placement novo | **+ PGO** |
|---|---:|---:|---:|
| **campos/s** | 51,83 | 56,87 (+9,7 %) | **59,45 (+14,7 %)** |
| p99 ms | 29,02 | 26,27 | **20,76** |
| pior frame ms | 91,61 | 69,02 | **63,55** |
| CPU `game` ms/campo | 16,78 | 15,07 | **10,37** |
| CPU `vu` / `gs` ms/campo | 12,02 / 7,98 | 10,79 / 6,47 | **5,07 / 3,65** |
| janela final 30 s: fps / low1% | 54,4 / 34,7 | 57,9 / 38,2 | **59,9 / 53,5** |
| janela final: frames > 20 ms | 14,5 % | 3,8 % | **0,1 %** |

*Rodadas em sequência com o aparelho frio (térmica 0); com o celular quente o PGO repetiu 53,6
campos/s (throttle térmico) — detalhes e tentativas extras em `docs/PERFORMANCE.md`.*

O que mudou:

- **Fim do cabo de guerra com o FPSGO** (`port/host/android_perf.c`): nos 2 núcleos grandes o
  port fixa `game`/`vu` e deixa `gs`/`native` com o sistema; se o sistema mover um thread
  fixado 3 vezes, o port para de re-fixá-lo (antes reaplicava a cada 10 campos, causando
  migrações no meio do frame).
- **Build PGO**: perfil coletado no próprio g47 com o bench (`--pgo-generate` →
  `llvm-profdata` → `--pgo-use`), derrubando a CPU por campo em ~30–50 %.

Quer mexer você mesmo? **OPTIONS → REVIVED SETTINGS → Graphics**: Performance Mode (desliga
sombras/brilho do sol, lens flare e partículas), Resolution 1.25x–8x, Native VU, FPS e V-Sync.

## 🎮 Controles (resumo)

| Toque | Ação |
|---|---|
| Stick (esquerda) | direção e inclinação; toque duplo lateral = powerslide |
| ✕ pedal | segure para pedalar; duplo e segure = sprint |
| ◻ / ○ | socos (esquerda/direita) |
| △ | freio no chão; **estrela** (superstyle) no ar |
| L1 / L2 / L1+L2 | One Hander / Saran Wrap / Table Top |
| R1 / R2 / R1+R2 | One Legger / hop (segure e solte) / combos; no ar R2 = elo |
| L3 / R3 | powerslide / sprint |
| Câmera (topo) | troca a câmera (ou SELECT junto com outro botão) |
| Pausa (topo) | painel de pausa SUMMIT |
| Menus | toque nas linhas e nas palavras da legenda (PREV/NEXT/INFO/SELECT/BACK) |

Guia completo (gestos, painel de pausa, códigos, editor de layout, ajustes):
[`docs/CONTROLES.md`](docs/CONTROLES.md).

---

## 🚀 Instalação

1. Baixe o **APK** (link no topo) e instale no celular (Android 10+, arm64, Vulkan).
2. Abra o **Downhill Revived** → **Jogar**.
3. Escolha a sua **ISO `Downhill Domination (USA)`** (`SCUS_971.77`,
   SHA-1 `4e25a222ad8a475b5d26c2e928e90b5f2b7075eb`) — o launcher confere e copia (~2,5 GB).
4. Toque na tela (= ✕) em **PRESS X TO START** e escolha **SINGLE PLAYER → RACE**.

Passo a passo com telas, permissões e problemas comuns: [`docs/INSTALAR.md`](docs/INSTALAR.md).

> **PT-BR**: o launcher e todo o HUD do port estão em português. Os textos internos do jogo
> (menus, nomes de pista, rádio) seguem em inglês porque o Downhill Revived exige o ELF
> **USA**; a tradução PT-BR do Ronaldo Venâncio existente é para a ISO europeia
> (`SLES_522.02`) e será portada para a USA numa próxima etapa.

---

## 🔧 Compilar do fonte

```sh
git clone https://github.com/skuza-oss/downhill-revived downhill-revived
cd downhill-revived && git checkout f1d9a07
git am ../source/patches/0001-downhill-summit-android.patch
DHD_REPO=$PWD ../source/scripts/build-android.sh          # APK debug-assinado
DHD_REPO=$PWD ../source/scripts/build-linux.sh           # executável Linux (iterar o HUD)
```

Ferramentas (LLVM 23, wasi-sdk 34, WABT, SIMDe, Rust, NDK r29, SDK 35, JDK 21), PGO e detalhes:
[`source/README.md`](source/README.md). O build precisa de um caminho **sem espaços**.

---

## 🗂️ Estrutura do repositório

```
apk/          APK pronto + .sha256
docs/         HUD-SUMMIT, PERFORMANCE, CONTROLES, INSTALAR, ARQUITETURA, banner, GIF, capturas
source/       patch sobre o Downhill Revived 0.9.0 + scripts de build
.github/      templates de issue + CI (confere APK/sha256, links, imagens)
README.md · README-PROJETO.md · CHANGELOG.md · LICENSE · LEIA-ME.txt
```

`origem/` (ISOs/ELFs), `build/` e `.tmp/` são **locais e ignorados** pelo git — o repositório não
distribui dados do jogo.

---

## 📋 Changelog resumido

- **v0.9.0-summit** — HUD SUMMIT 100 % pictórico + animações de clique em todo toque +
  otimizações de desempenho no Android (threads/PGO/ajustes) + build Linux + documentação.
  Base: Downhill Revived 0.9.0 (`f1d9a07`). Detalhes: [`CHANGELOG.md`](CHANGELOG.md).

## ❓ FAQ

- **É um emulador?** Não. É recompilação estática do jogo para C e um host nativo (Vulkan/SDL3).
- **De onde vem a ISO?** Do seu próprio disco de PS2 (dump USA). O APK não inclui o jogo.
- **Funciona online?** O upstream tem ONLINE (servidor público); não foi testado neste port.
- **O HUD some?** Um controle/teclado físico esconde o HUD de toque; toque na tela para voltar
  (ou *With A Controller: Show*).
- **Tela 16:9?** Use `widescreen` no jogo/launcher; o layout é em mm e se adapta.

## 🧩 Créditos e licença

- **Downhill Revived** — recompilação estática, HLE, render nativo e launcher:
  `skuza-oss/downhill-revived` (e contribuidores), **GPL-3.0-or-later**. Este projeto é um fork
  derivado; o código modificado está em [`source/patches/`](source/patches/).
- **Downhill Domination** © 2003 Sony Computer Entertainment / Incognito Entertainment.
  Nenhum dado do jogo é distribuído aqui.
- **Licença**: GPL-3.0 — ver [`LICENSE`](LICENSE).
