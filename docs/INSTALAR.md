# Instalação — Downhill Domination Android (SUMMIT)

## Requisitos

| | |
|---|---|
| Android | 10 ou mais recente, **arm64-v8a** |
| GPU | Vulkan 1.1 (Mali-G52/G57/G68, Adreno 6xx e superiores; o mínimo prático é um chip classe Helio G80/85 ou Snapdragon 680) |
| RAM | 4 GB ou mais |
| Espaço livre | ~3 GB (cópia privada da ISO USA, ~2,5 GB, + dados do jogo) |
| Outros | Android System WebView 80+ (o launcher é uma página WebView) — atualize pelo Play Store se estiver antigo |
| ISO | **Downhill Domination (USA)** — `SCUS_971.77`, SHA-1 `4e25a222ad8a475b5d26c2e928e90b5f2b7075eb`. A ISO europeia (`SLES_522.02`) **não** é aceita. O APK não inclui o jogo nem dados dele. |

Testado no **moto g47 5G** (MediaTek Dimensity 6100+, Mali-G57 MC2, Android 16, 2400×1080).

## 1. Baixar

- APK: [`apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk`](../apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk)
  (~36,6 MB, **debug-assinado** com a chave de debug padrão — o mesmo esquema do upstream; serve
  para instalar por cima de versões de desenvolvimento sem apagar a ISO importada).
- Hash: [`apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk.sha256`](../apk/Downhill-Revived-0.9.0-SUMMIT-debug.apk.sha256).
  No PC: `sha256sum -c Downhill-Revived-0.9.0-SUMMIT-debug.apk.sha256` deve imprimir `OK`.

## 2. Instalar

### Pelo celular (sem PC)

1. Copie o `.apk` para o celular (Downloads, cabo USB, Drive…).
2. Abra o arquivo no **Files/Arquivos**.
3. O Android 14+ pede a permissão *“Instalar apps desconhecidos”* para o app que abriu o APK —
   permita.
4. Se o Play Protect mostrar *“A verificação do app é recomendada”*, toque em **Mais detalhes →
   Instalar sem análise** (o APK é debug-assinado, fora da Play Store).

### Pelo PC (adb)

```sh
adb install -r Downhill-Revived-0.9.0-SUMMIT-debug.apk
```

Atualização: instale por cima (`install -r`); a ISO já importada e os ajustes continuam.
Ajustes e ISO ficam na pasta privada `app.downhillrevived/files/` (desinstalar apaga — faça uma
cópia do `dhd.ini` se quiser guardar ajustes).

## 3. Primeiro uso

1. Abra **Downhill Revived**. O launcher abre em **“Pronto para pilotar”** (PT-BR).
2. Toque em **Jogar**.
3. O Android pergunta onde está a ISO: **escolha o seu `Downhill Domination (USA).iso`**
   (no seletor: menu ☰ → Downloads/onde o arquivo estiver).
4. O launcher confere a ISO (tamanho, SHA-1 do ELF e hash dos arquivos do jogo) e copia o
   arquivo escolhido para o armazenamento privado (`SCUS-97177.iso`, ~2,5 GB — leva um tempo;
   deixe o aparelho com espaço livre e tela ligada).
5. O jogo sobe: **PRESSIONE ✕ PARA COMEÇAR**. Toque na tela = ✕.
6. Menu principal: **SINGLE PLAYER → RACE → SINGLE EVENT** (corrida comum), ou CAREER, ARCADE,
   MOSHBOWL, SUPER JUMP, TRAINING.

Detalhes dos menus, gestos e painéis: [CONTROLES.md](CONTROLES.md). O HUD: [HUD-SUMMIT.md](HUD-SUMMIT.md).

## 4. Ajustes e desempenho

- No jogo: **OPTIONS → REVIVED SETTINGS** (trocas de aba com L1/R1) — resolução, efeitos
  (Performance Mode), Native VU, toque, tela, som. No launcher: **Ajustes**.
- Defaults do port no Android: renderizador **nativo** (Vulkan), resolução **2x** (picture
  1280×896), **wide** (20:9 Hor+), **Native VU** ligado, efeitos (sombras/brilho do sol, lens
  flare, partículas) ligados, 60 fps, VSync ligado, HUD SUMMIT opacidade 60 %.
- Otimização e números medidos no aparelho: [PERFORMANCE.md](PERFORMANCE.md).

## Problemas comuns

| Sintoma | Causa / solução |
|---|---|
| “This is not Downhill Domination (USA)” | ISO europeia/errada. Use a USA (`SCUS_971.77`), SHA-1 `4e25a222…`. |
| Ficou uma cópia antiga na pasta privada | O app confere e substitui ao escolher de novo; se faltar espaço, desinstale/reinstale. |
| Launcher em branco ou antigo | Atualize o **Android System WebView** (Play Store). |
| Jogo pesado/lento em aparelho fraco | REVIVED SETTINGS → Graphics: **Performance Mode ON** e/ou **Resolution 1.5x/1.25x**. |
| O HUD de toque sumiu | Um controle/teclado físico foi usado: toque na tela para ele voltar (ou *With A Controller: Show*). |
| Aparece aviso de atualização | O jogo consulta as releases oficiais do upstream; pode desligar em Ajustes → Atualizações (auto_update = off). |
