# Desempenho — medição e otimização no Android

Aparelho de teste: **moto g47 5G** (`ZF525PBKDV`) — MediaTek **MT6835** (Dimensity 6100+):
2× Cortex-A76 @ 2,4 GHz + 6× Cortex-A55 @ 2,0 GHz, GPU **Mali-G57 MC2**, Android 16,
2400×1080 (155,7×70,1 mm), sem root.

![HUD no g47](screenshots/01_hud_corrida.jpg)

## 1. Como o jogo reporta o desempenho

O Downhill Revived grava em `dhd.log` (e no logcat, tag `DownhillRevived`) uma linha
`perf: race 30 s …` a cada 30 s de corrida com a janela na frente, além de `perf: render …`
quando configuração/resolução/pacing mudam (formato de `port/gs/perf_log.c`):

```
perf: race 30 s frames=1792 fps=59.0/60 low1%=46.6 over=1.6%(>20.0ms) max=22.9ms |
  ms/field cpu/busy game=13.45/10.03 vu=6.61/7.39 gs=3.23/3.35 render=9.67/7.59
  present_wait=3.43 | gpu_ms/frame=14.65 | limit=no
perf: render native scale=2 picture=1280x896 window=2400x1080 shown=2400x1080 |
  fps=60 pacing=just-in-time vsync=on present_mode=mailbox display=60.00 Hz |
  gpu=integrated gpu_timer=on
```

- `fps` contra o pedido (60), `low1%` = média dos 1 % piores frames (em fps), `over` = frames
  acima de 1,2× o orçamento (>20 ms), `max` = maior frame.
- `cpu/busy` por thread, em ms por campo (16,67 ms é o orçamento a 60 fps): `game` (EE + HLE),
  `vu` (VIF/VU1), `gs` (gravação GS), `render` (thread nativo; `busy` sem esperas).
- `gpu_ms/frame` = tempo de GPU por frame (GPU timer).
- `limit` = o que segurou (regra de `perf_limit`); `none` = bateu a taxa pedida.

O método: reiniciar o app, entrar em **SINGLE PLAYER → RACE → SINGLE EVENT → MT. MIDOULE FR**,
deixar correr ~75 s (2 janelas de 30 s) e ler as linhas. As medições abaixo foram feitas com o
mesmo roteiro de toques e o mesmo trecho da pista.

## 2. Linha de base (antes das otimizações)

Build SUMMIT (visual/ícones), defaults do aparelho: resolução **2x** (1280×896), **wide**
20:9, **Native VU** ligado, efeitos ligados (sombras/brilho do sol, lens flare, partículas),
60 fps, VSync ligado (`present_mode=mailbox`), `pacing=just-in-time`.

| Métrica (13 janelas de 30 s, 07:12–07:21) | Faixa | Média |
|---|---|---|
| fps (pedido 60) | 58,9 – 59,2 | **59,1** |
| low1% (fps) | 43,7 – 46,8 | **45,8** |
| frames > 20 ms (`over`) | 1,0 – 1,9 % | **1,45 %** |
| pior frame (`max`) | 22,3 – 37,5 ms | ~25 ms |
| GPU ms/frame | 14,49 – 14,68 | **14,60** |
| CPU `game` ms/campo | 13,03 – 13,58 | **13,3** (busy ~9,8) |
| CPU `vu` ms/campo | 6,24 – 8,58 | **6,5** |
| CPU `gs` ms/campo | 3,12 – 4,14 | **3,2** |
| CPU `render` ms/campo | 9,40 – 9,82 | **9,55** (busy ~7,5) |
| `present_wait` ms/campo | 2,65 – 4,46 | **3,7** |

Log do aparelho (trecho):

```
android: field 0: thread placement gs:0+1+2+3+4+5,native:0+1+2+3+4+5
android: performance hint session: 4 threads, target 13.0 ms
android: field 600: gs thread (tid 17570) had been moved off its cores; placed
android: field 600: native thread (tid 17572) had been moved off its cores; placed
android: field 610: gs thread ... / native thread ...   (a cada 10 campos)
```

Leitura da linha de base:

- **GPU** a 14,6 ms (87 % do orçamento de 16,67 ms) e **thread `game`** a 13,3 ms (~80 %);
  nenhum dos dois cabe com folga, então qualquer variação vira frame > 20 ms (1,45 %) e o
  low1% cai para ~46 fps.
- O `fps` médio (59,1) fica no teto de 0,97×60 = 58,2, por isso `limit=none`; o problema não é
  a média e sim a **cauda** (hitches) e a falta de headroom.
- O posicionamento automático (`default_placement`) prendia `gs` e `native` nos **6 núcleos
  pequenos (A55 0–5)** e deixava `game`/`vu` livres. No MT6835, o **FPSGO da MediaTek** move
  esses threads de volta a cada poucos campos; o port reaplicava a afinidade a cada 10 campos
  (`field 600, 610, 620, 630…`), cada reaplicação é uma migração no meio de um frame.

## 3. O que foi mudado

### 3.1 Escalonamento de threads (`port/host/android_perf.c`)

- Em aparelho com **dois núcleos grandes** (capacidade > cluster lento), `game` e `vu` — o
  caminho crítico serial da pipeline — são fixados no **cluster grande** (`game:6+7,vu:6+7`).
  Eles nunca mais caem nos A55, e os dois A76 (2,4 GHz) tocam os dois threads mais pesados.
- `gs` e `native` ficam **livres para o sistema** (sem fixação): acaba o cabo de guerra com o
  FPSGO que movia esses threads a cada ~10 campos.
- **Backoff**: se o sistema mover um thread fixado 3 vezes, o port para de re-fixá-lo e o deixa
  com o sistema (loga uma vez). Nunca mais re-fixa em loop.
- Aparelhos com **um** núcleo grande mantêm a regra antiga (gs/native nos pequenos).
- `DHD_AFFINITY` continua mandando (spec manual, `0` desliga) — usado nos testes abaixo.

### 3.2 Build com PGO (profile-guided optimization)

O build do APK passa por `llvm-profdata` (script `source/scripts/build-android.sh --pgo-*`):

1. `--pgo-generate`: lib instrumentada (`-fprofile-generate`), grava `files/dhd-<pid>.profraw`
   ao sair pelo menu do jogo.
2. Perfil coletado em corridas no g47 (menus + corrida), mesclado com `llvm-profdata merge`.
3. `--pgo-use dhd.profdata`: o clang aplica os contadores nas funções quentes do EE/VU/GS
   (o upstream usa PGO nos releases; achado 195: +5,6–17 % em telefones).

### 3.3 Ajustes de imagem (dhd.ini)

O aparelho não cai em nenhuma regra de chip lento do upstream (Mali-G57 MC2 não está na lista),
então herda os padrões: 2x, efeitos ligados. As opções para aliviar a GPU, em ordem de custo
visual, são (todas em **REVIVED SETTINGS → Graphics** ou no `dhd.ini`):

| Ajuste | Efeito | Custo visual |
|---|---|---|
| `lens_flare = 0` | desliga os fantasmas do lens flare (o disco/halo do sol ficam) | baixo |
| `shadows = 0` | desliga sombras dos pilotos e brilho do sol | médio |
| `particles = 0` | desliga poeira/terra/spray/heat haze | médio |
| `scale = 1.75` / `1.5` | reduz a resolução interna (1120×784 / 960×672) | baixo a médio |
| `vsync = 0` | `present_mode=immediate` (pode rasgar) | — |

Cada um foi medido no g47 (tabela abaixo) para escolher o melhor custo-benefício; a regra
`phone.rs` do upstream liga o **Performance Mode** (os três efeitos) em chips mais lentos.

## 4. Resultados

<!-- preencher após a medição no g47 com o build final (PGO + placement) -->
_(medição em atualização)_

## 5. Dicas para quem quiser mexer

- Ligue o contador em **REVIVED SETTINGS → Graphics → FPS counter** (`perf_counter=1`) ou leia
  `perf:` no `dhd.log`.
- `DHD_GPU_STATS=N` loga o tempo de GPU por tipo de desenho (finding 131).
- `DHD_GPU_TIMES` detalha o tempo de cada passe (exige timestamp query; funciona na Mali-G57).
- Para shipar: `--release --pgo-use dhd.profdata` (exige keystore próprio; ver BUILDING.md).
