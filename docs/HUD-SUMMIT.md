# HUD SUMMIT — controles de toque 100% desenhados e animados

Estado: **implementado, compilado no APK Android e validado no moto g47 5G** (Android 16,
2400×1080, 55–59 fps). O HUD **não mostra nenhum nome de botão de controle** (L1, L2, L1+L2,
R1, R2, R1+R2, L3, R3, SELECT, START, PEDAL, HOP, BRAKE, SLIDE…): cada controle desenha **a
figura do que ele faz** e **reage a cada toque** num acabamento de instrumento alpino ("SUMMIT").

![HUD no chão](../docs/screenshots/01_hud_corrida.jpg)

## 1. Linguagem visual

| Elemento | Valor |
|---|---|
| Ouro (ações) | `rgb(242,193,78)` — aro, arcos, ticks, brilho |
| Ouro claro (texto/ripple) | `rgb(255,231,168)` |
| Gelo (direção) | `rgb(143,227,255)` — stick, câmera, pausa, ripples do stick/topo |
| Menta (trava/estado) | `rgb(155,232,168)` |
| Coral (saída) | `rgb(255,107,107)` |
| Vidro tinta | `rgb(8,14,20)` com alfa (72 % no preenchimento das cápsulas; opacidade global do jogador por cima) |
| Ícones | SDF brancos com contorno escuro (legíveis sobre neve, sol e céu) |

Formas procedurais no shader do overlay (`port/render/src/present/touch.rs`, WGSL):

- **TS_GAUGE (12)** — face de instrumento num shape só: vidro escuro com brilho no canto,
  borda externa escura, aro de acento, filete interno, **3 arcos de bússola girando**, **24 ticks**
  de borda (cada sexto maior), halo suave, rubor interno e "glint" quando pressionado.
- **TS_GLOW (13)** — halo radial suave (pulso de pressão/brilho/ripple).

Os ícones são os 14 desenhos vetoriais originais do projeto (`touch_icons.txt` →
`touch_icons.wgsl`, SDF): pedal, punho, freio, hop, slide, sprint, estrela, mão, bota,
volta (wrap), câmera, pausa, guidão, elo (link).

## 2. Animação — **a cada clique**

Cada toque na tela (controle, stick, painel de pausa, editor ou **até os menus do jogo**, onde o
overlay normalmente não aparece) dispara animações no HUD, desenhadas no mesmo shader:

| Evento | Animação |
|---|---|
| **Qualquer toque** (dedo encosta) | **Ripple de clique**: um anel de 2,2 → 15,7 mm correndo para fora em 430 ms com halo suave e **6 faíscas** em leque; ouro nos controles, **gelo** sobre o stick/câmera/pausa; aparece inclusive sobre os menus do jogo (título, seleção, legendas) e sobre os popups |
| **Pressionar um controle** | Mola de pressão (a face "afunda" 6,5 % com mola k=340), halo + anel de choque, rubor dourado no vidro, arcos e ticks girando mais rápido, **pop do ícone** (o desenho salta ~+17 % em 60 ms e assenta) |
| **Soltar** | Mola com pequeno overshoot, anel de saída mais fraco, **pop negativo** do ícone (~−10 %) que volta ao normal |
| **Segurar o pedal (✕)** | Além de tudo: **arco de tração** percorre o aro em ~0,9 s; completo, pulsa em respiração (segurar = acelerar) |
| **Cápsulas** (ombros, câmera, pausa) | Mola própria, anel de choque na batida, pop do(s) ícone(s); câmera/pausa com filete de gelo |
| **Stick** | Face de instrumento em gelo; ao empurrar, feixe na direção do polegar, arco dourado de inclinação e halo; o guidão central dá um pop ao toque |
| **Roda de truque** (preset Thumb zones, no ar) | Anéis/setores dourados com os 4 ícones dos ombros nas diagonais (R1 bota, L1 mão, L2 volta, R2 elo) |
| **Painéis / editor / pausa** | Botões-cápsula com a mesma mola + o ripple de clique no dedo |

O relógio é o do frame (`t->now`, ms); a animação fica igual em qualquer taxa de quadros.
As molduras são calculadas no `touch.c` e desenhadas pelo shader (`TS_RING`, `TS_GLOW`,
`TS_DISC`) sem nenhuma textura.

## 3. Mapa dos controles (layout Classic, padrão do aparelho)

| Controle (pad antigo) | Desenho | Pressionado / no ar |
|---|---|---|
| Stick esquerdo | guidão no instrumento de gelo | feixe + arco dourado + halo |
| ✕ (PEDAL) | coroa + pedal (crank) | arco de tração + anel pulsante |
| ◻ | punho (espelhado, soco esquerdo) | rubor + halo |
| ○ | punho (soco direito) | rubor + halo |
| △ (solo) | alavanca de freio | rubor + halo |
| △ (no ar) | estrela (superstyle) | — |
| L1 | mão aberta (One Hander) | cápsula acesa |
| L2 | volta/laço (Saran Wrap) | cápsula acesa |
| L1+L2 | mão + volta | cápsula acesa |
| R1 | bota (One Legger) | cápsula acesa |
| R2 (solo) | bicicleta + seta (hop) | cápsula acesa |
| R2 (no ar) | elo (link) | cápsula acesa |
| R1+R2 (solo) | bota + hop | cápsula acesa |
| R1+R2 (no ar) | bota + elo | cápsula acesa |
| L3 | roda derrapando com spray (slide) | rubor + halo |
| R3 | duas setas `»` (sprint) | rubor + halo |
| Câmera (topo) | câmera fotográfica | cápsula gelo acesa |
| Pausa (topo) | duas barras `❚❚` | cápsula gelo acesa |
| "＋" | discos dourados com `+` | — |

Textos: o editor de layout passa a chamar os controles de **CAMERA** e **PAUSE** (sem
SELECT/START) e a dica de ataque vira **"TAP A FIST BUTTON TO ATTACK"** (sem SQUARE/CIRCLE).
O painel de pausa, a página CONTROLS e o card de dica usam a mesma paleta (tinta/ouro/coral).

`actions()` está fixado em 1 (`static int actions(const Touch *t) { return 1; }`): qualquer que
seja o "Button Style" salvo, o HUD é sempre o de figuras de ação.

## 4. Arquivos alterados (fork `skuza-oss/downhill-revived` v0.9.0, commit local)

- `port/hle/touch.c` — HUD inteiro: paleta, `motion_step`/`Motion`, `pop_of`, `draw_tapfx`,
  `tap_ice`, `gauge()`, `action_button`, `styled_button` (sempre figura; arco de tração do pedal),
  `box_button`, `draw_top_buttons`, `draw_shoulder`, `draw_stick`, `draw_classic`, `draw_trick`,
  `draw_hint`, painel de pausa, editor, `touch_down` (ripple), `touch_shapes`.
- `port/hle/touch.h` — `TS_GAUGE`, `TS_GLOW`, `TOUCH_SHAPES=512`.
- `port/render/src/present/touch.rs` — shader WGSL: `k==12` instrumento, `k==13` halo; capacidade 640.
- `port/host/android_perf.c` — posicionamento de threads (equilíbrio big/LITTLE; ver PERFORMANCE.md).
- `port/host/android_main.c` — gancho de desenvolvimento `files/dhd-env.txt` (linhas `DHD_*`,
  permite os mesmos switches do desktop no aparelho).
- `port/tools/build_host64.py`, `port/tools/rustgs.py`, `port/android/build_apk.py` — build Linux.
- `port/render/src/present/touch_icons.txt` / `.wgsl` e `port/tools/touch_icons.py` — já existiam no
  upstream (finding 229); nenhum ícone novo foi necessário.

## 5. Evidências (`docs/screenshots/`, capturas 2400×1080 do g47)

| Arquivo | O quê |
|---|---|
| `01_hud_corrida.jpg` | corrida (Mt. Midoule FR) — HUD completo no chão |
| `02_hud_no_ar.jpg` | no ar — △ vira estrela, R2 vira elo, R1+R2 bota+elo |
| `03_pedal_pressionado.jpg` | pedal segurado no ar: face dourada, halo, anel pulsante |
| `04_painel_pausa.jpg` | painel de pausa do overlay (tinta/ouro, filetes dourados) |
| `05_skip_voando.jpg` | botão SKIP no estilo SUMMIT durante o voo de abertura |
| `06_recorte_botoes_solo.jpg` | recorte: △ freio, ◻/○ punhos, ✕ pedal, R3 sprint, "＋" |
| `07_recorte_botoes_ar.jpg` | recorte no ar: estrela no △ |
| `08_recorte_ombros_esquerda.jpg` | ombros L1 (mão), L2 (volta) e combo L1+L2 |
| `09_recorte_ombros_direita.jpg` | ombros R1 (bota), R2 (hop) e combo R1+R2 |
| `10_recorte_ombros_ar.jpg` | ombros no ar: R1 vira bota e R2 vira elo |
| `11_recorte_stick.jpg` | stick de gelo + L3 slide |
| `12_recorte_topo.jpg` | câmera e pausa (cápsulas de gelo) |

O GIF `docs/demo.gif` mostra o HUD em jogo (gravado no build Linux em Xvfb, mesma imagem do
aparelho): clique no ombro (ripple + pop), pedal segurado (brilho + arco de tração) e a bike
descendo a pista.

## 6. Build

Ambiente (host Linux, sem sudo) em `source/scripts/build-android.sh`; resumo:

```sh
cd /home/nullbyte/downhill-build/downhill-revived
python port/tools/build_host64.py --target android-arm64 build/wasm/dhd_core.wasm
python port/android/build_apk.py --offline
adb -s ZF525PBKDV install -r build/android/downhill-revived-0.9.0-debug.apk
```

Para iterar o HUD sem o celular: build Linux (`--target linux-x64`) roda em Xvfb + lavapipe com
`DHD_TOUCH_MOUSE=1 DHD_TOUCH_SCREEN_MM=154.5x69.5 DHD_WIDESCREEN=1 DHD_WINDOW_WIDTH=1600
DHD_WINDOW_HEIGHT=720 DHD_SCALE=1` (o mouse vira dedo; o build de Linux precisa de `libxss-dev`
e `libxtst-dev` para o SDL3).

## 7. Pendências

- Tradução PT-BR dos textos do jogo na ISO USA (a tradução PT-BR existente é para a ISO europeia
  SLES-522.02 — ver `origem/`; portar via strings in-place no ELF + allowlist de SHA, ou tabela
  em runtime).
- O "Button Style" na página TOUCH CONTROLS continua listado mas não altera mais o HUD (sempre
  SUMMIT/figuras); remover a linha na próxima passada.
- Release assinado com keystore próprio.
