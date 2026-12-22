# Controles de toque — HUD SUMMIT

O port usa o HUD de toque do Downhill Revived com o visual **SUMMIT**: todos os controles são
**desenhados** (ícones de ação geométricos, sem nomes de botão do controle) e **animam a cada
toque** (ripple + faíscas + pop do ícone + mola/brilho; veja [HUD-SUMMIT.md](HUD-SUMMIT.md)).

![Controles no chão](screenshots/01_hud_corrida.jpg)

## Layout Classic (padrão)

```
   [mão L1]  [mão+volta L1+L2]            [bota+hop R1+R2]        [câmera] [pausa]
   [volta L2]                [slide L3]   [bota R1]  [hop R2]
  (stick)                                [sprint R3]        △ freio
                                                       ◻ punho  ○ punho
                                                            ✕ pedal
```

- **Stick** (canto inferior esquerdo, gelo): direção e inclinação. Arraste para longe do centro
  para esterçar mais; para cima/baixo inclina a bike. **Toque duplo para a esquerda/direita**
  (ou empurrão lateral rápido) dá o *powerslide*.
- **✕ Pedal** (coroa + pedal): **segure para pedalar**. **Toque duplo e segure** para *sprint*.
  Durante o pedal, o aro dourado de tração gira até encher e pulsa.
- **◻ / ○ Punhos**: soco (esquerdo/direito) para atacar quem estiver ao lado. (No modo de
  ataque por *flick*, em vez disso deslize o ✕ para o lado.)
- **△ Freio**: freia no chão; **no ar vira ★ Estrela** (superstyle) quando disponível.
- **L1** (mão) — One Hander · **L2** (volta) — Saran Wrap · **L1+L2** — Table Top
- **R1** (bota) — One Legger · **R2** (bicicleta + seta) — **hop**: segure para agachar e
  **solte para pular**; no ar o ícone vira **elo** (link) · **R1+R2** combina os dois
- **L3** (roda derrapando) — *powerslide*; **R3** (`»`) — *sprint*
- **Câmera** (canto superior direito, cápsula de gelo): toca e troca a câmera (normal, perto,
  primeira pessoa, longe…). Segurada junto com outro botão funciona como SELECT (com L2: olhar
  para trás).
- **Pausa** (cápsula de gelo ao lado da câmera): abre o painel de pausa (ver abaixo).
- **+**: discos dourados que abrem os mesmos atalhos do pad (ataques/combinações configuráveis
  no layout).

### No ar

A linha do chão dá lugar à **roda de truque** (no preset Thumb zones) e às figuras aéreas:
△ vira ★, R2 vira elo, R1+R2 vira bota+elo. Os truques saem segurando os ombros (e soltando no
ponto certo) antes de aterrissar.

## Menus do jogo

O overlay some nos menus; os toques vão para o mouse nativo do port:

- **Título**: toque na tela = ✕ (PRESS X TO START). Se a demo (attract) começar, aparece o botão
  **SKIP** (canto inferior direito) — toque nele (equivale a START).
- **Linhas**: toque em uma linha para levar o cursor até ela e confirmar (✕).
- **Legenda** (rodapé): as palavras **PREV / NEXT / INFO / SELECT / BACK** são botões — toque
  nelas como faria com o botão do controle.
- **Voo de apresentação da pista / vídeos**: botão **SKIP**; em replay, **MENU**.
- **° Back** (botão do Android): abre o painel de pausa do overlay; de novo fecha.

## Painel de pausa do overlay

Toque na **Pausa** ou no **Back** do Android:

| Linha | O que faz |
|---|---|
| RESUME | volta à corrida |
| RESTART RACE | reinicia a corrida (confirma) |
| QUIT RACE | sai da corrida (confirma; usado também para voltar ao menu) |
| CONTROLS | mostra a página de ajuda dos controles |
| BAIL OUT | desiste da descida (volta ao checkpoint) |
| CODES | abre o teclado de códigos (d-pad + ✕○△□) |
| MORE | passa o controle para o menu de pausa do próprio jogo (OPTIONS, TRICK LIST, MÚSICA…); toque nas linhas e nas palavras da legenda; o botão Pausa continua disponível |

## Configurações de toque

**OPTIONS → REVIVED SETTINGS → TOUCH CONTROLS** (páginas 1–3) e pelo launcher (Ajustes):

- **Layout**: Classic pad (padrão, 1:1 com o PS2) ou Thumb zones
- **Mão**: Direita / Esquerda (espelha o layout)
- **Steer With**: Stick, Tilt (giroscópio), D-pad, Stick + D-pad
- **Size**, **Opacity** (padrão 60 %), **Stick** (floating/fixed), **Stick Range** (8–20 mm),
  **Trick Stick** (25–37 mm), **Trick Labels**, **Attacks** (flick ou botões ◻/○), **Button
  Style** (o HUD é sempre SUMMIT), **Vibration**, **With A Controller** (esconder/mostrar),
  **Tilt Strength** e **Set Tilt Centre**, **Show Hints Again**
- **Edit Layout**: arraste para mover, **−/+** (ou pinça com dois dedos) para o tamanho
  (25 %–600 %), **HIDE** para esconder/mostrar botões, **UNDO/REDO/RESET**, **DONE** salva em
  `dhd.ini` (`touch_edits`). O editor mostra o nome do controle selecionado (**CAMERA**,
  **PAUSE**, **PEDAL**, **L1**… — os nomes de *ação* do HUD).

## Dicas

- O **Sprint** é um toque duplo e **segurar** no pedal (ou R3). O pedal fica ainda mais rápido
  com o medidor cheio.
- **Hop**: segure R2 para agachar; solte no ponto para pular mais alto.
- **Truques**: L1/R1/L2/R2 e combinações; no ar o △ (estrela) dá o superstyle quando o medidor
  permite. O HUD muda as figuras no ar para você ver o que cada ombro faz.
- **Powerslide** também sai com toque duplo no stick para o lado.
- Um controle físico (ou teclado, no PC) esconde o HUD de toque; o primeiro toque na tela o
  traz de volta (ou mude *With A Controller* para **Show**).
- A vibração do toque (motor do aparelho) liga em *Vibration*.
