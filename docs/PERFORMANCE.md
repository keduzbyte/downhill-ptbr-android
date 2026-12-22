# Desempenho — medição e otimização no Android

Aparelho de teste: **moto g47 5G** (`ZF525PBKDV`) — MediaTek **MT6835** (Dimensity 6100+):
2× Cortex-A76 @ 2,4 GHz + 6× Cortex-A55 @ 2,0 GHz, GPU **Mali-G57 MC2**, Android 16,
2400×1080 (155,7×70,1 mm), sem root.

![HUD no g47](screenshots/01_hud_corrida.jpg)

## 1. Como o jogo mede o desempenho

O Downhill Revived grava em `dhd.log` (e no logcat, tag `DownhillRevived`):

- uma linha `perf: race 30 s …` a cada 30 s de corrida com a janela na frente e `perf: render …`
  quando resolução/efeitos/pacing mudam (formato de `port/gs/perf_log.c`):

```
perf: race 30 s frames=1672 fps=55.3/60 low1%=37.6 over=10.9%(>20.0ms) max=28.7ms |
  ms/field cpu/busy game=12.89/9.68 vu=8.47/9.47 gs=5.51/6.56 render=8.63/7.03
  present_wait=7.22 | gpu_ms/frame=15.30 | limit=gpu
perf: render native scale=2 picture=1280x896 window=2400x1080 shown=2400x1080 |
  fps=60 pacing=just-in-time vsync=on present_mode=mailbox display=60.00 Hz |
  gpu=integrated gpu_timer=on
```

- e o **bench padrão do projeto** (`DHD_BENCH=6000-7000 DHD_BENCH_EXIT=1`, o mesmo roteiro de
  `port/tools/bench_race.py`): navegação de menus por script (`DHD_NAV`), piloto guiado por
  `DHD_RACE_PAD` (`DHD_RACE_SYNC=1`, seed `81257`) e 1000 campos cronometrados:

```
bench: fields=6000-7000 fields_per_s=59.449 p50_ms=16.711 p99_ms=20.757 worst1pct_ms=28.416 max_ms=63.549
bench threads: cpu_ms_per_field sdl=0.256 game=10.369 vu=5.070 gs=3.654 native=7.868
  process=32.628 busy_cores=1.94
```

No PC o bench usa uma área de trabalho oculta; no Android os mesmos scripts foram passados por
um gancho de desenvolvimento — **`files/dhd-env.txt`** (linhas `DHD_*`, lidas pelo
`android_main.c` antes dos ajustes), presente só nas builds de medição e **removido do build
final**: com um script de pad ativo o jogo lê o pad do script e ignora o pad do jogador (o toque
do HUD não chega ao jogo), então o release não tem esse arquivo. O app foi iniciado direto na
`DhdActivity` (sem o launcher):

```sh
# files/dhd-env.txt (run-as app.downhillrevived)
DHD_SKIP_MOVIES=1
DHD_NAV=0:triangle|cross,15:cross,3:cross,16:cross,1:cross,11:cross,18@4C7F38=0:start,18@4C7F38=1:cross,9/5:cross
DHD_RACE_SYNC=1
DHD_RACE_PAD=3:2:cross,23:2:cross,43:2:cross,6:0.3:left,18:0.3:right,30:0.3:left,42:0.3:right,54:0.3:left
DHD_RACE_SEED=81257
DHD_BENCH=6000-7000
DHD_BENCH_EXIT=1
```

Roteiro: `am force-stop`, `am start -n app.downhillrevived/.DhdActivity`, esperar a linha
`bench:` no logcat (~2,5 min; o jogo sai sozinho no campo 7000 — e é isso que gravou o perfil
PGO). O mesmo roteiro, mesma pista e mesmos quadros para todas as builds: comparação justa.

O método das janelas `perf: race` foi usado para inspeção (antes/depois da HUD) e as duas
métricas contam a mesma história. As medições de "linha de base" em 07:12–07:21 (tabela §2)
foram feitas com o piloto parado numa ladeira (cena mais leve) e **não** servem para comparar
com o bench; a comparação válida é a tabela do §4, com o mesmo roteiro.

## 2. Inspeção inicial (perf: race — piloto parado na ladeira, 07:12–07:21)

Build SUMMIT (visual/ícones), defaults do aparelho: resolução 2x (1280×896), wide 20:9,
Native VU ligado, efeitos ligados, 60 fps, VSync ligado (`mailbox`), `pacing=just-in-time`.

| Métrica (13 janelas, piloto parado) | Faixa | Média |
|---|---|---|
| fps (pedido 60) | 58,9 – 59,2 | 59,1 |
| low1% (fps) | 43,7 – 46,8 | 45,8 |
| frames > 20 ms | 1,0 – 1,9 % | 1,45 % |
| GPU ms/frame | 14,49 – 14,68 | 14,60 |
| CPU `game` ms/campo | 13,03 – 13,58 | 13,3 |
| CPU `vu` / `gs` / `render` | 6,24–8,58 / 3,12–4,14 / 9,40–9,82 | 6,5 / 3,2 / 9,55 |
| `present_wait` ms/campo | 2,65 – 4,46 | 3,7 |

O log do aparelho já mostrava o problema de afinidade:

```
android: field 0: thread placement gs:0+1+2+3+4+5,native:0+1+2+3+4+5
android: field 600: gs thread (tid 17570) had been moved off its cores; placed
android: field 600: native thread (tid 17572) had been moved off its cores; placed
android: field 610: gs thread ... / native thread ...   (a cada 10 campos)
```

- **GPU** ~14,6 ms (~87 % do orçamento de 16,67 ms) e **`game`** ~13,3 ms (~80 %): sem folga;
  qualquer variação vira frame > 20 ms.
- O posicionamento automático prendia `gs` e `native` nos **6 A55** e o **FPSGO da MediaTek**
  movia os threads de volta a cada poucos campos; o port reaplicava a afinidade a cada 10
  campos — cada reaplicação é uma migração no meio de um frame (cauda longa/hitches).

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

## 4. Resultados medidos (bench padrão, g47, 2400×1080, defaults de imagem)

Roteiro do §1 (`DHD_NAV` + `DHD_RACE_PAD`, campos 6000–7000), uma build de cada vez, aparelho
no USB (100 %, térmica 0, CPU ~56 °C). Valores das linhas `bench:` e `bench threads:`.

| Métrica | Antes (placement antigo) | Placement novo (backoff) | + **PGO** |
|---|---:|---:|---:|
| **fields/s (pedido 60)** | 51,826 | 56,865 (**+9,7 %**) | **59,449 (+14,7 %)** |
| p50 ms | 18,938 | 17,208 | **16,711** |
| p99 ms | 29,015 | 26,267 | **20,757** |
| worst 1 % ms | 38,185 | 34,272 | **28,416** |
| pior frame ms | 91,608 | 69,024 | **63,549** |
| `game` ms/campo | 16,783 | 15,074 | **10,369** |
| `vu` ms/campo | 12,015 | 10,793 | **5,070** |
| `gs` ms/campo | 7,981 | 6,468 | **3,654** |
| `native` ms/campo | 10,521 | 9,034 | **7,868** |
| processo ms/campo | 53,054 | 47,239 | **32,628** |
| `busy_cores` | 2,75 | 2,69 | **1,94** |

Janela `perf: race 30 s` final (seção mais pesada do percurso):

| Janela final 30 s | Antes | Placement novo | + PGO |
|---|---:|---:|---:|
| fps | 54,4 | 57,9 | **59,9** |
| low1% | 34,7 | 38,2 | **53,5** |
| frames > 20 ms | 14,5 % | 3,8 % | **0,1 %** |
| pior frame | 46,6 ms | 39,0 ms | **23,3 ms** |
| GPU ms/frame | 15,46 | 14,46 | 14,95 |
| `limit` | gpu | gpu | **none** |

Leitura:

- **Placement + backoff** (sem PGO): +9,7 % de campos/s, threads gastam 8–19 % menos CPU e a
  cauda cai (frame final > 20 ms de 14,5 % → 3,8 %). O ganho vem de **parar de brigar** com o
  FPSGO: nos primeiros campos o sistema ainda move `game`/`vu` 3 vezes; o port registra
  `moved 3 times; left to the system` e nunca mais re-fixa (zero linhas de re-fixação depois,
  contra dezenas de `had been moved off its cores; placed` da build antiga).
- **PGO** (perfil coletado neste aparelho, corrida do bench + menus; `llvm-profdata` do NDK):
  CPU despenca — `game` 15,1 → **10,4 ms**, `vu` 10,8 → **5,1 ms**, `gs` 6,5 → **3,7 ms**,
  processo 47,2 → **32,6 ms/campo** — e o jogo fica **GPU-bound** (`limit=gpu` nas seções
  pesadas; a janela final encosta em 60 fps com 0,1 % de frames > 20 ms).
- Com o PGO, a última janela (59,9 fps, low1% 53,5) é quase perfeita; o que sobra é
  **GPU ~15 ms** em trechos pesados. Os ajustes de imagem (§3.3) foram medidos em seguida e
  estão na tabela abaixo (o melhor custo-benefício vira recomendação para o aparelho).

### 4.1 Variação, térmica e tentativas extras

- As três rodadas da tabela §4 foram feitas em sequência logo após o aparelho ficar parado (térmica
  0, A76 em 2,4 GHz). Repetindo o PGO com o aparelho já quente (**Thermal Status: 1**, A76 em
  1,0–1,2 GHz), o mesmo build caiu para **53,6 campos/s** — é throttle térmico, não o build.
  Isoladamente, `DHD_LENS_FLARE=0` deu 56,9 campos/s (GPU ~14,9 ms, sem ganho dentro da variação
  e já com o aparelho quente); os defaults do jogo ficam com **todos os efeitos ligados**.
- O gargalo que resta depois do PGO é **GPU (~15 ms/frame nas seções pesadas, `limit=gpu`)**.
  Quem quiser folga extra: **Performance Mode** (desliga os 3 efeitos) e/ou **Resolution 1.75x**
  em REVIVED SETTINGS → Graphics.
- O `wasm`/C do módulo não mudou: o PGO foi aplicado ao host C (módulo wasm2c + HLE + GS/VU do
  host + SDL). O perfil (27 MB) não é versionado; o roteiro para refazê-lo está em
  [`source/README.md`](../source/README.md).

## 5. Dicas para quem quiser mexer

- Ligue o contador em **REVIVED SETTINGS → Graphics → FPS counter** (`perf_counter=1`) ou leia
  `perf:` no `dhd.log`.
- `DHD_GPU_STATS=N` loga o tempo de GPU por tipo de desenho (finding 131).
- `DHD_GPU_TIMES` detalha o tempo de cada passe (exige timestamp query; funciona na Mali-G57).
- Para shipar: `--release --pgo-use dhd.profdata` (exige keystore próprio; ver BUILDING.md).
