# Changelog

All notable changes to this project are documented here. Format based on
[Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/); versioning follows the upstream
base (`0.9.0`) with the `summit` suffix.

## [0.9.0-summit] — 2026-12-22

Base: **Downhill Revived 0.9.0** (`skuza-oss/downhill-revived`, commit `f1d9a07`, GPL-3.0-or-later).

### Adicionado

- **HUD SUMMIT 100 % pictórico**: todos os controles de toque desenham a figura da ação (ícones
  SDF originais: pedal, punhos, freio, hop, slide, sprint, estrela, mão, bota, volta, câmera,
  pausa, guidão, elo). Nenhum nome de botão do controle no HUD (L1/L2/R3/SELECT/START…).
- **Faces de instrumento procedurais** (`TS_GAUGE` + `TS_GLOW` no shader WGSL do overlay):
  vidro escuro, brilho, aro de acento, filete, 3 arcos de bússola girando, 24 ticks, halo e
  rubor; stick em gelo com feixe direcional e arco de inclinação.
- **Animação a cada clique**: ripple de clique (anel + halo + 6 faíscas, ouro/gelo) em **todo
  toque** — controles, stick, painéis, editor e também nos **menus do jogo**; pop do ícone ao
  pressionar (+17 %) e ao soltar (−10 %); mola de pressão; anéis de choque; **arco de tração do
  pedal** (~0,9 s até encher, depois pulsa).
- **HUD de solo e de ar**: no ar △ vira ★, R2 vira elo, R1+R2 vira bota+elo; roda de truque no
  preset Thumb zones.
- **Painel de pausa, dica, SKIP e editor** no tema SUMMIT (tinta/ouro/coral); editor chama os
  controles de CAMERA/PAUSE; dica de ataque "TAP A FIST BUTTON TO ATTACK".
- **Desempenho Android**: escalonamento de threads (`game`/`vu` nos dois núcleos grandes,
  `gs`/`native` livres para o sistema, backoff após 3 migrações contra o FPSGO da MediaTek);
  build **PGO**; medições antes/depois em [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md).
- **Build Linux** do host (clang/lld 23, SDL3 com X11, `-j16`, gradlew executável, NDK
  `linux-x86_64`) e execução em Xvfb + lavapipe com o mouse como dedo para iterar o HUD.
- **Documentação completa**: `README.md`, `README-PROJETO.md`, `docs/HUD-SUMMIT.md`,
  `docs/PERFORMANCE.md`, `docs/CONTROLES.md`, `docs/INSTALAR.md`, `docs/ARQUITETURA.md`,
  `source/README.md`, banner, GIF e capturas 2400×1080 do moto g47 5G.
- **Medições no g47** com o bench padrão (`DHD_NAV`/`DHD_RACE_PAD`/`DHD_BENCH=6000-7000`):
  51,8 → 56,9 (placement + backoff) → **59,4 campos/s (PGO, +14,7 %)**; CPU `game` 16,8 → 15,1 →
  **10,4 ms/campo**; frames > 20 ms na janela pesada 14,5 % → 3,8 % → **0,1 %**.

### Corrigido

- **HUD que "não pegava"** durante as medições: o gancho de desenvolvimento `files/dhd-env.txt`
  ativava os scripts de pad do bench (`DHD_NAV`/`DHD_RACE_PAD`), que assumem o player 1 e ignoram
  os toques do HUD. O gancho foi **removido do build final**; o toque foi revalidado no g47
  (pedal e câmera respondendo, 42 mph).

- O botão ✕ do pedal desenhava o símbolo de Cross em vez do ícone de pedal: `TI_PEDAL` é o id 0
  e era tratado como "sem ícone". Agora todo controle desenha sempre a sua figura.
- Re-fixação de afinidade a cada 10 campos quando o sistema movia `gs`/`native` (migrações no
  meio do frame) — agora os threads não fixados ficam com o sistema e há backoff após 3
  movimentos.

### Base / créditos

- Downhill Revived 0.9.0 — `skuza-oss/downhill-revived` (GPL-3.0-or-later).
- Downhill Domination © 2003 Sony Computer Entertainment / Incognito Entertainment.
  Nenhum dado do jogo é distribuído neste repositório.
