# Downhill Domination — port nativo Android (PT-BR) — documento do projeto

Port do **Downhill Domination (PS2, USA — SCUS-97177)** para **Android arm64** em cima do
projeto livre **Downhill Revived 0.9.0** (`skuza-oss/downhill-revived`, recompilação estática
PS2 → wasm → C nativo + renderizador Rust/wgpu). **Sem emulador**: é um APK nativo
(`app.downhillrevived`) que exige a ISO USA do jogo no primeiro uso (importada pelo launcher).

> Marca do projeto: **SUMMIT** — HUD de toque inteiramente desenhado no shader do overlay
> (ícones de ação + instrumentos alpinos animados a cada toque), sem nenhum nome de botão de
> controle. Visão geral em [`README.md`](README.md); detalhes em
> [`docs/HUD-SUMMIT.md`](docs/HUD-SUMMIT.md) e [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md).

## Estado atual (2026-12-22)

- **HUD SUMMIT: concluído e validado no g47.**
  - Controles só com figuras de ação (pedal/coroa, punhos, freio, hop, slide, sprint, estrela,
    mão, bota, volta, câmera, pausa, guidão, elo) — zero textos L1/L2/L3/R1/R2/R3/SELECT/START.
  - Faces de instrumento procedurais (vidro + aro + arcos girando + ticks), mola de pressão,
    halo/anel de choque, arco de tração do pedal, HUD de solo e de ar (△ vira estrela; R2 vira elo).
  - **Animação a cada clique**: ripple de clique (anel + halo + 6 faíscas) em **qualquer toque**
    — controles, stick, painéis, editor e **até nos menus do jogo**; pop do ícone ao pressionar
    e ao soltar; acento gelo no stick/câmera/pausa; ouro nos demais.
- **Otimização Android**: posicionamento de threads `game`/`vu` nos dois núcleos grandes (A76)
  com `gs`/`native` deixados para o sistema e *backoff* após 3 migrações (o FPSGO da MediaTek
  movia os threads fixados nos núcleos pequenos a cada poucos campos); build **PGO** com perfil
  gravado no próprio g47. Bench padrão: **51,8 → 56,9 (placement) → 59,4 campos/s (PGO,
  +14,7 %)**; CPU `game` 16,8 → **10,4 ms/campo**; frames > 20 ms na janela pesada 14,5 % →
  **0,1 %** — números em [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md).
- **APK pronto**: `apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk` (arm64-v8a, debug-assinado como
  o upstream → instala por cima mantendo ISO/dados). Hash no `.sha256` ao lado.
- **Repositório** com documentação, banner, GIF, capturas, patch do código e scripts de build.
- **Tradução PT-BR do jogo**: ainda **não** aplicada (ver abaixo).

## Base e dados

- **Jogo**: Downhill Domination (USA) — `SCUS_971.77`,
  SHA-1 `4e25a222ad8a475b5d26c2e928e90b5f2b7075eb` (2.530.869.248 B).
  ISO original: `origem/Downhill Domination (USA).iso` (pasta ignorada pelo git).
- **Downhill Revived 0.9.0** (commit `f1d9a07`, GPL-3.0-or-later): recompilação estática do ELF
  PS2 (wasm2c + HLE + render nativo Vulkan/D3D12), host SDL3 e launcher WebView.
- **Tradução PT-BR**: existe a tradução do Ronaldo Venâncio (xdelta) para a ISO **europeia**
  `SLES_522.02` (`origem/Downhill Domination (BR) (T1.0) …iso`, ELF em `origem/elf_br/`).
  O Downhill Revived exige a ELF **USA**; portar os textos PT-BR para a USA é a próxima fase
  (strings in-place + allowlist de SHA, ou tabela em runtime). O launcher e o HUD do port já
  estão em PT-BR.

## Estrutura do repositório

```
README.md               vitrine (PT-BR): banner, badges, GIF, destaques, instalação
README-PROJETO.md       este documento (visão técnica/estado)
CHANGELOG.md            histórico (Keep a Changelog)
LICENSE                 GPL-3.0 (herdada do upstream)
LEIA-ME.txt             atalho curto
apk/                    APK final + .sha256
docs/
  HUD-SUMMIT.md         desenho do HUD, mapa de controles, animações, build, evidências
  PERFORMANCE.md        medições no g47, método, mudanças e ganhos
  CONTROLES.md          controles de toque, gestos, menus, painel de pausa, editor
  INSTALAR.md           instalação passo a passo, requisitos, problemas comuns
  ARQUITETURA.md        como o port funciona por dentro
  banner.png, demo.gif  arte e demonstração
  screenshots/          capturas 2400×1080 do g47 e recortes do HUD
source/
  README.md             como aplicar o patch ao upstream e compilar (Android/Linux/PGO)
  patches/              patch combinado sobre o v0.9.0
  scripts/              build-android.sh, build-linux.sh
.github/                templates de issue + CI (confere APK/sha256, links e imagens)
origem/                 ISOs/ELFs (NÃO versionado — ignorado no .gitignore)
.tmp/, build/           scratch local (NÃO versionado)
```

## Como o port foi feito (decisões)

1. **Base**: fork do Downhill Revived v0.9.0 (recompilação estática em vez de emulador), porque
   é o único caminho que dá APK nativo arm64 com Vulkan e 60 fps no aparelho.
2. **Build no Linux**: o upstream é centrado em Windows; `port/tools/build_host64.py`,
   `rustgs.py` e `port/android/build_apk.py` foram ajustados (clang/lld do LLVM 23, `-j16`,
   chmod do gradlew, NDK `linux-x86_64`).
3. **HUD**: estender o overlay de formas do próprio projeto (`TouchShape` + shader WGSL do
   `touch.rs`) em vez de ImGui/bitmaps — sem textura, nítido em qualquer DPI, em mm. Novos
   shapes `TS_GAUGE`/`TS_GLOW`; ícones SDF já existentes (`TI_*`, finding 229) usados em todos
   os controles; `actions()` fixado em 1.
4. **Animação por clique**: estado de mola por controle + relógios (`down_at`/`up_at`) +
   fila de ripples `TapFx` alimentada em `touch_down` (todos os toques, mesmo em menus, onde
   `touch_shapes` passou a devolver as ondas mesmo com o overlay "escondido").
5. **Desempenho**: perfilado com as linhas `perf:` do próprio jogo no g47 (fps, low1%, over,
   GPU ms/frame, CPU por thread, present wait); a limitação era GPU (~14,6 ms/16,7) + thread
   `game` (~13,3 ms) + conflito de afinidade com o FPSGO; aplicadas as mudanças descritas em
   `docs/PERFORMANCE.md` e validadas com o mesmo método.
6. **Verificação sem o celular**: build `linux-x64` rodando em **Xvfb + lavapipe** com
   `DHD_TOUCH_MOUSE=1` (o mouse vira dedo) e captura por `x11grab`; o APK foi validado depois
   no g47 (corrida, estados de solo/ar/pressão, pausa, 55–59 fps).

## Pendências

1. Textos PT-BR do jogo na build USA (tradução `SLES_522.02` como referência).
2. Release assinado com keystore próprio (hoje debug-assinado).
3. Limpar a linha "Button Style" (inócua: o HUD é sempre SUMMIT).
4. Teste em segundo aparelho (16:9 / densidade menor) e no preset Thumb zones (roda de truque).
