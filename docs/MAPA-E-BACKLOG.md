# MAPA E BACKLOG — StivenLVDK (fork VT)

Data: 2026-12-17 · Autor: subagente LCS (missão de mapeamento) · Alvo: launcher StivenLVDK v3.9 (`bin/launcher.ps1`, `bin/launch.ps1`, `bin/placa.ps1`) e ecossistema PortWatch VI.

Este documento é a única coisa criada no repo. Tudo fora dele foi lido, nunca alterado.

---

## 0. Resumo executivo

- O launcher é um único arquivo WPF/XAML (`bin/launcher.ps1`, 1.560 linhas) com 29 funções, 6 páginas e handlers de evento espalhados por todo o arquivo; `bin/launch.ps1` (144 linhas) executa o jogo e `bin/placa.ps1` (62 linhas) decide qual núcleo abrir.
- Pontos fortes reais: troca de núcleo por fabricante de GPU (NVIDIA→VODKA, AMD→Larp, GTX 16→núcleo próprio), editor gráfico dirigido por dados com 108 opções, checagem de HAGS pelo driver (D3DKMT, não só registro) e detecção de conflito com RivaTuner no clique de Jogar.
- **4 P0**: (1) `launch.ps1:63` apaga todas as `LARP_*` do usuário e derruba as mitigações AMD documentadas; (2) a UI recomenda FG ligada e 4x onde o perfil medido manda desligar; (3) o limite de FPS da UI é sobrescrito por `options.ini`; (4) JOGAR aborta se faltar uma chave no `settings.ini`.
- **15 P1**: escrita não atômica sem backup, "Restaurar padrão" sem confirmação que desfaz patches, nenhuma verificação de hash do núcleo, `LARP_PRELOAD_THREADS=4` fixo em CPU de 4 núcleos, ausência de warm-up de shaders, varredura de saves na thread da UI, update sem cache/download, sem diagnóstico, sem consciência de VRAM, entre outros.
- **14 P2**: casos de nicho e dívida (duplicatas latentes no INI, 5x/6x selecionável em driver antigo, estado não salvo ao mudar, parsing frouxo do `options.ini`, HAGS só em dlss/native…).
- Lacunas vs outros launchers: o do VODKA verifica SHA-256 + Authenticode, repara runtimes, tem guia de VRAM/Trim-to-fit e rollback de versão; o do XSEmu tem biblioteca multi-jogo, warm-up, sincronização de saves, gate de processo e diálogos de erro com nova tentativa. Nenhum dos dois troca de núcleo por GPU.
- PortWatch: o modelo de pontuação é escada até 50% (Playable) + 4 trilhas ponderadas (história 35%, imagem 25%, desempenho 20% = fps/30, estabilidade 20%); a pontuação da comunidade (Lab) comprime a escada em 0–30% e enche o resto com desempenho. Pelo modelo oficial aplicado ao tracker fresco, o líder AMD é **belobug, 91,3%** (privado, 22 fps) e o público AMD de maior pontuação é **dexnom, 77,4%** (nuked por DMCA).
- Os 25 tools do PortWatch são de asset/arquivamento/RE; só 4 tocam launcher: `GTA VI PC port hub`, `xseriesrecomp`, `xbox-hle-lab` e `XBOX-Inspector`.
- O que dá para importar: o modelo de pontuação como painel de prontidão do launcher, o estimador de FPS (GPU+CPU+RAM casados com relatos reais), o catálogo de mods e o feed de mudanças.

---

## 1. Inventário e método

### 1.1 Repo (`F:\arsenal\gta6\stivenlvdk-vt`)

| Arquivo | Tamanho / conteúdo | Papel |
|---|---|---|
| `bin\launcher.ps1` | 1.560 linhas, ~127 KB | UI WPF, páginas, gráficos, saves, update |
| `bin\launch.ps1` | 144 linhas | monta o ambiente e executa o núcleo |
| `bin\placa.ps1` | 62 linhas | detecção de GPU e escolha de fabricante |
| `bin\graficos-avancados.txt` | 108 linhas (uma opção por linha: seção·chave·nome·valores·descrição) | fonte de dados da página Gráficos Avançados |
| `patches\stivenlvdk-larp.patch` | 38 arquivos, 200 hunks | mudanças VT no núcleo AMD (larp-amd 4.7.3) |
| `patches\stivenlarp-6x-ptbr.patch` | 24 arquivos, 112 hunks | mudanças VT no núcleo NVIDIA (VODKA 0.7.1: 6x, PT-BR, F9/F10) |
| `docs\PERFIL-RX7600-i3-9100F.md` | 114 linhas | perfil medido da máquina alvo |
| `docs\VODKA-EVIDENCIA-2026-12-16.md` | 25 linhas | evidência de crashes/`device removed` em RDNA3 |

### 1.2 Pacote em uso (`E:\GTA6-PC\StivenLVDK\completo\StivenLVDK`, leitura)

- `bin\` com `vodka.exe`, `vodka-gtx16.exe`, `larp-amd\larp.exe`, `sm86\`, `streamline\`, `fsr\`, `dlss\`, `D3D12\`, `mods\`, `configure.ps1`, `launcher.json`.
- `data\7952987A\settings.ini` (107 chaves, seções `[picture]`, `[untested]`, `[layer]`), `padrao-stivenlarp\`, `cache-amd\`, `options.ini`, `series-s.cmd`/`series-x.cmd`.
- `BUILD.txt` documenta os núcleos: VODKA v0.7.1 para NVIDIA (`BUILD.txt:3`), GTX 16 em v0.6.3 (`BUILD.txt:13`) e larp-amd 4.7.3 para AMD (`BUILD.txt:18`).

### 1.3 Método e evidência

- Leitura integral dos três scripts: `bin/launcher.ps1` (linhas 1–1560), `bin/launch.ps1` (1–144), `bin/placa.ps1` (1–62).
- Sintaxe validada nesta sessão com o parser do PowerShell: `launcher.ps1` 7.981 tokens · 0 erros; `launch.ps1` 906 tokens · 0 erros; `placa.ps1` 363 tokens · 0 erros.
- SHA-256 comparado com o pacote em uso: `launcher.ps1` `E4F24CF0A7AC…`, `launch.ps1` `B6CE09E024B3…`, `placa.ps1` `79444643C97B…`, `graficos-avancados.txt` `B13BA3CFAECB…` — todos **idênticos** entre repo e pacote. Logo, cada `arquivo:linha` deste documento vale para o que o usuário executa.
- Nada do launcher foi executado (é GUI). A análise é estática, mais os cruzamentos de dados descritos em cada seção.
- PortWatch: `tracker.json` fresco, `updated 2026-12-17T15:17:12.830Z` (77 efforts, 25 tools, 30 notícias, 30 candidatos, 8 flagged, 80 mudanças, 27 entradas de histórico, 21 DMCA, 10 builds nuked), mais o `scoring.js` público do site para o cálculo exato das pontuações.

---

## 2. Mapa do launcher

### 2.1 Fluxo de inicialização

1. **Preparação** (`bin/launcher.ps1:4-13`): carrega `PresentationFramework`/`PresentationCore`/`WindowsBase`, define `$bin` (`PSScriptRoot`), `$here` (pai de `bin`), os três caminhos de persistência (`settings.ini`, `dlssg_sm86.ini`, `launcher.json`) e a versão (`3.9`).
2. **Estado** (`:15-18`): lê `bin\launcher.json` com `ConvertFrom-Json` e faz merge sobre os defaults `console=S, mode=dlss, mult=4x, preset=A`; erro de leitura é engolido (`catch {}`).
3. **UI** (`:20-820`): o XAML inteiro embutido como here-string; 1 janela de 1120×860 sem moldura (`:23`), tema preto/rosa, páginas Jogar, Gráficos Avançados, Correções realizadas, Sobre e créditos, Orientações e Apoie (esta última só aparece no ZIP/`pix.png`).
4. **Janela e mapeamento** (`:822-826`): `XamlReader.Load`, dicionário `$ui` com os controles por nome.
5. **Barra de título e páginas** (`:828-840`): `DragMove`, minimizar/fechar, `Show-Page` e handlers dos 5 itens do trilho.
6. **Assets e links** (`:843-873`): logo/ícone opcionais, copiar usuário do Discord, abrir servidor, Pix opcional, hyperlink handler, ícone da janela.
7. **Pasta do jogo** (`:876-921`): `game-dir.txt` → valida `game_scarlett_master.exe` → overlay de boas-vindas ou botão Jogar habilitado.
8. **GPU e adaptação da UI** (`:924-998`): `placa.ps1` decide fabricante; a UI esconde/mostra geradores, marca recomendados e ajusta textos.
9. **Modo/multiplicador** (`:1000-1046`): `Get-Mode`, `Get-Mult`, `Update-Ui`, aplicação do estado salvo e defaults por GPU.
10. **Orientação do pagefile** (`:1056-1077`): diagnóstico do pagefile no popup de primeira abertura e na aba Orientações.
11. **Gráficos Avançados** (`:1091-1273`): monta a página a partir de `graficos-avancados.txt` + valores do `settings.ini`.
12. **HAGS** (`:1275-1331`) e **RivaTuner** (`:1333-1338`): HAGS só é consultado quando se clica em Jogar com FG ligada em dlss/native (`:1368-1381`); RivaTuner só no modo dlss e fora de AMD (`:1359-1366`).
13. **Jogar** (`:1340-1399`): validações, gravação do `settings.ini`/`dlssg_sm86.ini`/`launcher.json`, `Start-Process powershell … launch.ps1 <flags>` e fecha a janela.
14. **Restaurar padrão** (`:1401-1412`), **saves** (`:1416-1513`), **update** (`:1515-1546`), **snapshot de teste** (`:1549-1559`) e `ShowDialog` (`:1560`).

### 2.2 Mapa de funções

| Função | Linha | Responsabilidade |
|---|---|---|
| `Show-Page` | `:833` | alterna a visibilidade entre as páginas do trilho |
| `Read-Image` | `:843` | carrega PNG no WPF (`OnLoad` + `Freeze`); devolve `$null` se faltar |
| `Get-GameDir` | `:878` | lê a 1ª linha do `game-dir.txt` e valida a presença do exe do jogo |
| `Show-GameDir` | `:883` | atualiza o texto, o overlay de boas-vindas e o `IsEnabled` do Jogar |
| `Select-GameDir` | `:893` | `FolderBrowserDialog`; aceita a pasta do exe ou o pai com uma única subpasta que o tenha (`:903-904`) |
| `Invoke-GameDirPick` | `:907` | salva `game-dir.txt` (UTF-8, `:912`) e atualiza a UI |
| `Get-Mode` | `:1000` | radio marcado → `dlss`/`native`/`fsr`/`xess`/`mvfg` (fallback `mvfg`) |
| `Get-Mult` | `:1001` | `Tag` (2x…6x) do pill marcado |
| `Update-Ui` | `:1003` | habilita/desabilita gerador, multiplicador e preset; escreve a dica contextual (`:1022-1028`) |
| `Get-PagefileText` | `:1057` | consulta `Win32_PageFileUsage` e monta a frase de diagnóstico |
| `Set-IniValue` | `:1081` | substitui a **primeira** ocorrência da chave no arquivo inteiro (regex, sem seção) e reescreve |
| `Test-GameOpen` | `:1089` | `Get-Process vodka, vodka-gtx16, larp` |
| `Get-ValueName` | `:1102` | traduz valor bruto para rótulo |
| `Read-IniValues` | `:1104` | parser INI `seção|chave → valor` |
| `Set-IniKey` | `:1114` | upsert por seção, reescrevendo o arquivo inteiro com CRLF (`:1129`) |
| `Get-GraphicsCategory` | `:1147` | regex chave → aba |
| `Update-GraphicsPage` | `:1166` | monta os cartões WPF da aba atual a partir do txt + INI |
| `Set-GraphicsResolution` | `:1254` | caso especial da resolução (`:1213-1233`) |
| `Step-GraphicsValue` | `:1262` | cicla a opção e grava no INI |
| `Get-HagsState` | `:1275` | `D3DKMTQueryAdapterInfo` (WDDM 2.7) + registro → `on`/`off`/`reboot`/`unknown` |
| `Test-RivaTuner` | `:1335` | `Get-Process RTSS, RTSSHooksLoader, RTSSHooksLoader64` |
| `Get-SaveProfiles` | `:1418` | perfis com `SARC*`/`Player~*`, profundidade até 6 |
| `Get-SaveSummary` | `:1425` | contagem de slots `SARC*` e data do último arquivo |
| `Show-Saves` | `:1432` | texto do resumo na aba Jogar |
| `Find-SaveSource` | `:1437` | escolhe o perfil mais novo, fora do nosso save e do `saves-backup` |
| `Find-KnownSaves` | `:1444` | varre `%LOCALAPPDATA%` por pastas `larp|americas|gta|vodka` até 3 níveis |
| `Import-Save` | `:1466` | backup, troca do perfil e cópia do save escolhido |
| `Test-Newer` | `:1517` | compara `[version]` da tag do GitHub com `3.9` |
| `Show-Update` | `:1518` | exibe o botão rosa de update |

Classes C# embutidas: `StivenHags` (`:1283-1320`, P/Invoke de `gdi32!D3DKMTEnumAdapters2`/`D3DKMTQueryAdapterInfo`) e `StivenPlaca` (`placa.ps1:15-40`, fallback `user32!EnumDisplayDevicesW`).

Handlers de evento: arrastar `:828`; minimizar/fechar `:829-831`; navegação `:836-840`; Discord `:851-856`; servidor `:858`; Pix `:866-869`; hyperlinks `:871`; escolher pasta `:917` e `:918-921`; modos `:1044`; guia `:1076-1077`; jogar `:1340-1399`; restaurar `:1401-1412`; abrir pasta `:1414`; saves `:1507-1512`; update `:1523`.

### 2.3 O que o launcher grava

| Arquivo | Escritor | Formato | Risco |
|---|---|---|---|
| `data\7952987A\settings.ini` | `Set-IniValue :1081` e `Set-IniKey :1114` | texto INI via `[IO.File]::WriteAllText` (`:1086`, `:1129`) | não atômico, sem backup, sem retry |
| `bin\sm86\dlssg_sm86.ini` | `:1388` | INI (`Preset`) | falha se o arquivo não existir (aborta o Jogar) |
| `bin\launcher.json` | `:1074` e `:1390` | JSON (`Set-Content -Encoding utf8`) | não atômico; sem esquema/versão |
| `game-dir.txt` | `:912` | caminho em UTF-8 | BOM do PowerShell 5.1 para consumidores não-PowerShell |
| `data\7952987A\saves\…` | `Import-Save :1490-1505` | árvore de arquivos | `Remove-Item -Recurse -Force` no perfil atual (`:1497`) |
| `data\7952987A\saves-backup\<data>` | `:1493-1495` | cópia recursiva | único backup existente no launcher |
| `settings.ini`, `launch.ps1`, `vodka.exe`, `options.ini`, `menu_style.ini` | “Restaurar padrão” `:1405-1409` | `Copy-Item -Force` | sobrescreve sem confirmação e sem backup |

### 2.4 Caminhos hardcoded e suposições frágeis

| Suposição | Evidência | Por que quebra |
|---|---|---|
| O launcher mora em `<raiz>\bin` | `launcher.ps1:6-7` | mover o ps1 para outra pasta desalinha `settings.ini`, `data`, `padrao-*` |
| Título do jogo = `7952987A` | `:8`, `:1417`, `:1457` | outro build/título muda o ID e o launcher escreve no lugar errado |
| Nome do exe do jogo | `:877` (`game_scarlett_master.exe`) | outra revisão renomeia |
| Nomes dos processos | `:1089` | o jogo com exe renomeado não é detectado como aberto |
| Caminhos dos núcleos | `:1343`, `launch.ps1:21` | pacote sem `vodka.exe`/`larp-amd\larp.exe` só é tratado no clique (`:1344`) |
| `padrao-stivenlarp\` | `:1403` | renomear a pasta quebra o Restaurar |
| Heurística de saves em `%LOCALAPPDATA%` | `:1444-1454` | não acha `XSEmu`, `victory` nem instalações fora dos nomes `larp/americas/gta/vodka` |
| Placa por regex de nome | `placa.ps1:51-59` | nome de placa fora do padrão (ou Intel) cai no default errado |
| PowerShell 5.1 com WPF | `launcher.ps1:4` | o `pwsh` 7 pode não carregar `PresentationFramework` sem o runtime Windows Desktop; o wrapper `.exe` provavelmente usa `powershell.exe` 5.1 |
| URLs fixas do GitHub/Discord | `:12-13`, `:1346`, `:1532` | repo renomeado/removido derruba update e mensagem de download |

### 2.5 `launch.ps1` — fluxo de execução

1. Parâmetros: `-Intro`, `-SeriesS`, `-Mvfg`, `-Sm86`, `-NativeFg`, `-Larp` (`:11`).
2. Re-detecta a GPU (`:18-20`): AMD força `-Larp` mesmo sem a flag.
3. Escolhe o núcleo (`:21`) e o caso GTX 16 (`:22-26`: `vodka-gtx16.exe` + `shader-replace-gtx16`); aborta com instruções se faltar (`:28-36`).
4. Lê `game-dir.txt` e valida o exe (`:37-41`).
5. Lê `options.ini` (`:44-60`): `frame_rate` (30/40/60), `stream_budget`, `fsr_fg_version`; **lowercasa o valor** (`:50`) e **aborta em chave desconhecida** (`:51`).
6. Limpa **todo** `env:LARP_*` (`:63`) e define o ambiente próprio (`:64-85`): cache/data locais, FPS, caminhos de DLSS/FSR, preset `K`, `LARP_PRELOAD_THREADS=4` (`:73`), `LARP_DS_TRIGGERS=1`, tema rosa do overlay (`:85`).
7. Ramo AMD (`:94-105`): cache em `cache-amd`, remove preset/tema/resolução (`:97`), `LARP_LANGUAGE=pt-BR` (`:98`), limpa shaders velhos (`:100`), força `mvfg` se o INI pedir dlss (`:102`), liga HDR se `hdr=on` (`:104`).
8. Ramos de gerador (`:106-121`): Super Motion (`version.dll` do sm86 + streamline), DLSS FG nativo (streamline), MVFG (nada: o VODKA não tem), senão modo antigo.
9. Cria pastas, monta argumentos (`run <exe> --execute --console series-s --stream-budget N -- -skipToIIS`), inicia o núcleo redirecionando stdout/stderr para `logs\play.log` e espera o fim (`:124-143`).

### 2.6 `placa.ps1` — detecção de GPU

- `Get-GpuList` (`:4-45`): `Win32_VideoController` filtrando `PCI\VEN_*` e `ConfigManagerErrorCode -ne 22` (placa desativada) e, se o WMI falhar ou vier vazio, cai para `EnumDisplayDevicesW` via P/Invoke (`:13-44`).
- `Select-Gpu` (`:47-62`): prioridade **RTX > qualquer NVIDIA sem RX > RX > Arc > qualquer AMD > qualquer Intel** (`:54-59`). Retorna fabricante (`nvidia|amd|intel|''`) e nome(s) concatenados.
- O launcher usa só `Nvidia`/`Amd` (`launcher.ps1:932-939`): para Intel ele mostra o aviso de “não suportada” (`:983`), para nome vazio não mostra nada, e nos dois casos o núcleo continua sendo `vodka.exe` (`:1343`).

---

## 3. Backlog priorizado

Critério: **P0** quebra a missão atual (AMD 8 GB) ou impede abrir o jogo/induz crash; **P1** perda de dado, integridade ou lacuna central que outros launchers já cobrem; **P2** polimento, nicho e dívida.

Legenda de esforço: **P** pequeno (até ~1 dia), **M** médio (2–5 dias), **G** grande (1–2 semanas).

| ID | Título | Impacto | Esforço |
|---|---|---|---|
| P0-1 | Preservar as `LARP_*` de mitigação do usuário | estabilidade | P |
| P0-2 | Recomendações de FG/multiplicador conscientes de GPU/VRAM | estabilidade | M |
| P0-3 | Fim do conflito entre o limite de FPS da UI e `options.ini` | fps/pacing | P |
| P0-4 | JOGAR não pode abortar por chave ausente no INI | disponibilidade | P |
| P1-1 | Escrita atômica + backup + retry no `settings.ini`/`launcher.json` | dados | M |
| P1-2 | “Restaurar padrão” com confirmação, backup e escopo correto | dados | P |
| P1-3 | Verificação de integridade do núcleo e runtimes | segurança | G |
| P1-4 | `LARP_PRELOAD_THREADS` derivado do hardware | estabilidade | P |
| P1-5 | Prioridade High no processo do jogo | fps | P |
| P1-6 | Preparação/warm-up de shaders no launcher | fps (1ª sessão) | G |
| P1-7 | Varredura de saves fora da thread da UI | UX | M |
| P1-8 | Update com cache, rate-limit e download verificado | UX/segurança | M |
| P1-9 | Janela redimensionável, teclado e acessibilidade | UX | M |
| P1-10 | Instância única | dados | P |
| P1-11 | Idioma pt-BR no núcleo NVIDIA e exposição da opção | UX | P |
| P1-12 | Diagnóstico e coleta de logs (DRED, zip) no launcher | suporte | M |
| P1-13 | Consciência de VRAM (orçamento DXGI) e guia de ajuste | estabilidade | G |
| P1-14 | Paridade entre UI gráfica e `settings.ini` (33 ausentes / 32 fora) | UX/correção | G |
| P1-15 | Gestão de mods (`bin\mods`) | features | M |
| P1-16 | Núcleo AMD de performance opcional (`larp-perf.exe`) | fps | P |
| P2-1 | Chaves duplicadas no `settings.ini` (latente) | correção | M |
| P2-2 | 5x/6x selecionável em RTX 50 com driver antigo | UX | P |
| P2-3 | Estado salvo a cada mudança, não só no JOGAR | UX | P |
| P2-4 | “Fechar” do boas-vindas fecha o app inteiro | UX | P |
| P2-5 | Opções só válidas na build 1.0.2.1 sem checagem de versão | UX | M |
| P2-6 | Resoluções ultrawide fora da UI | UX | P |
| P2-7 | Intel Arc/desconhecida cai no `vodka.exe` | estabilidade | P |
| P2-8 | Múltiplas GPUs: sem escolha e sem a preferência do Windows | estabilidade | M |
| P2-9 | Parsing frouxo do `options.ini` (lowercase e aborto em chave desconhecida) | robustez | P |
| P2-10 | HAGS não é checado para MVFG/FSR | estabilidade | P |
| P2-11 | Tema rosa removido no núcleo AMD vs promessa da aba de correções | UX | P |
| P2-12 | Cache de shaders sem backup/limpeza | suporte | P |
| P2-13 | Status truncado e handlers sem try/catch | UX/robustez | P |
| P2-14 | Checagens pré-Jogar (disco, pagefile, RivaTuner em todos os modos) | estabilidade | M |

### P0

#### P0-1 · Preservar as `LARP_*` de mitigação do usuário
- **Evidência**: `bin/launch.ps1:63` faz `Get-ChildItem env:LARP_* | Remove-Item`; `docs/VODKA-EVIDENCIA-2026-12-16.md:15-17` documenta `LARP_AMD_GLASS_PREPASS=0`, `LARP_SKIP_PIPELINES=03e3e26783a5799b`, `LARP_HOST_MAX_WAVE=32` como mitigações aplicadas, e `:25` manda "remover as variáveis LARP_ do usuário" para desfazer. O launcher é o caminho oficial de abertura (`LEIA-STIVENLVDK.txt:11-13`), então essas variáveis nunca chegam ao núcleo.
- **Impacto**: estabilidade (device removed/`0x887A0006` já observado em RDNA3, `docs/VODKA-EVIDENCIA-2026-12-16.md:3`). **Esforço**: P.
- **Patch**: antes da limpeza, copiar os pares nome/valor de `env:LARP_*` para um hashtable; depois de montar o ambiente do script, reaplicar só as chaves que o script não define. Alternativa mais estreita: uma seção `[mitigacoes]` no `options.ini` lida em `launch.ps1:44-60` e aplicada depois da limpeza.

#### P0-2 · Recomendações de FG/multiplicador conscientes de GPU/VRAM
- **Evidência**: a UI mostra “Recomendado: **ligada**” (`bin/launcher.ps1:330`) e o selo RECOMENDADO no 4x (`:410`), com dicas de até 6x (`:1022-1028`), inclusive na AMD (`:985-994`). O perfil medido desta máquina diz o contrário: frame generation **desligada** é o gatilho de crash documentado nessa classe de placa (`README.md:24`) e FSR FG no Series S sem DLSS crasha (`docs/PERFIL-RX7600-i3-9100F.md:50`).
- **Impacto**: estabilidade (crash na abertura). **Esforço**: M.
- **Patch**: em `$gpu.Amd`, default `FgOff` e multiplicador `2x`; esconder `Mult4Badge`/`DlssBadge` (o corte por 8 GB depende de P1-13, até lá o default é conservador para toda AMD); trocar a dica por um aviso com link para o perfil medido.
- **Estado (2026-12-17)**: FEITO no fork VT (agora com o perfil medido inteiro, `docs/PERFIL-RX7600-i3-9100F.md`). Na primeira abertura em AMD o launcher marca **geração de quadros desligada** (o gatilho do `0x887A0006`), deixa FSR 2x pré-selecionado caso liguem, troca “Recomendado: ligada” por “desligada” e, uma única vez (`amd_profile`/`amd_ini` no `launcher.json`), grava `upscaler = fsr`, `texture_detail = 2 levels down` no `settings.ini` e `stream_budget = 2000` no `options.ini` (backup + escrita atômica do `Set-IniValue`; só chaves ainda no padrão do jogo, escolha do usuário nunca é sobrescrita, chave duplicada fica intocada). **Impacto esperado**: menos `device removed`/hitch por VRAM em 8 GB, ao custo de textura mais leve e upscale a 540p–1080p conforme o modo.

#### P0-3 · Fim do conflito entre o limite de FPS da UI e `options.ini`
- **Evidência**: a UI expõe `frame_rate` (“Limite de FPS”, `bin/graficos-avancados.txt:4`) e grava em `settings.ini`, mas `bin/launch.ps1:45` e `:66` exportam `LARP_FRAME_RATE` a partir de `options.ini`, e `options.ini:3-5` traz `frame_rate = 60`. O próprio `settings.ini:21-23` diz “LARP_FRAME_RATE wins over it”.
- **Impacto**: fps/frame pacing e temperatura; a escolha do usuário é silenciosamente ignorada. **Esforço**: P.
- **Patch**: em `launch.ps1`, quando `options.ini` declarar `frame_rate`, usar esse valor como hoje; quando não declarar, herdar o de `settings.ini` (mesma regex de `:91`). Alternativa mínima: gravar a escolha da UI também no `options.ini` ou remover `frame_rate` da página Gráficos para não prometer o que é sobrescrito.

#### P0-4 · JOGAR não pode abortar por chave ausente no INI
- **Evidência**: `Set-IniValue` lança `"$key não encontrado em $path"` (`bin/launcher.ps1:1084`); as chamadas `frame_generator`, `frame_generation` e `Preset` (`:1386-1388`) estão dentro do `try` que só escreve `Erro: …` no status (`:1398`) e não abre o jogo.
- **Impacto**: disponibilidade (JOGAR morto em instalação limpa, INI de outra versão ou `dlssg_sm86.ini` ausente). **Esforço**: P.
- **Patch**: usar o upsert `Set-IniKey` (já existe, `:1114`) para essas três chaves, com seção explícita (`[picture]` para o settings, a seção real do sm86 para o preset); manter `Set-IniValue` só para valores que precisam preservar formatação.

### P1

#### P1-1 · Escrita atômica + backup + retry no `settings.ini`/`launcher.json`
- **Evidência**: `bin/launcher.ps1:1086` e `:1129` fazem `WriteAllText` direto; `:1390` grava o JSON direto; não há backup nem retry. O launcher do VODKA já trata exatamente esse caso: “Atomic `settings.ini` and `bindings.ini` persist retry on transient Windows antivirus `PermissionDenied` locks” (`E:\GTA6-PC\VODKA\extract\CHANGELOG.md:84`).
- **Impacto**: dados (INI corrompido = jogo não abre ou perde configuração). **Esforço**: M.
- **Patch**: escrever em `<arquivo>.tmp`, `Flush(true)`, `[IO.File]::Replace($tmp, $dest, $bak)` com retry exponencial (3–5 tentativas) em `IOException`/`UnauthorizedAccessException`; manter um `.bak` datado por sessão.

#### P1-2 · “Restaurar padrão” com confirmação, backup e escopo correto
- **Evidência**: `bin/launcher.ps1:1401-1412` sobrescreve `settings.ini`, `launch.ps1`, `vodka.exe`, `options.ini` e `menu_style.ini` sem diálogo e sem backup (`:1405-1409`). Isso desfaz qualquer patch futuro em `launch.ps1` e o estado `launcher.json` continua o antigo (não é restaurado).
- **Impacto**: dados/UX (perda de ajustes e de patches). **Esforço**: P.
- **Patch**: `MessageBox` de confirmação com a lista de arquivos; backup em `backups\restore-<data>`; restaurar também `sm86\dlssg_sm86.ini` e `launcher.json` (ou resetar o estado); nunca sobrescrever `launch.ps1` sem aviso explícito.

#### P1-3 · Verificação de integridade do núcleo e runtimes
- **Evidência**: antes de executar, o launcher só faz `Test-Path` no núcleo (`bin/launcher.ps1:1344`); `launch.ps1:28-36` idem. Não há hash de `vodka.exe`, `larp.exe`, `vodka-gtx16.exe`, `version.dll` do sm86 nem dos shaders. O VODKA verifica SHA-256 **e** assinatura Authenticode antes de instalar runtime (`E:\GTA6-PC\VODKA\extract\scripts\get-runtimes.ps1:165-187`, `:265-267`) e faz troca atômica (`:269-283`).
- **Impacto**: segurança (execução de binário trocado) e suporte (build misturado). **Esforço**: G.
- **Patch**: `bin\integrity.json` com SHA-256 por arquivo, gerado na release e verificado em `Test-Core` antes do `Start-Process`; botão “Reparar” que re-baixa só o que falhou; aviso claro e opção de continuar para builds de dev.

#### P1-4 · `LARP_PRELOAD_THREADS` derivado do hardware
- **Evidência**: `bin/launch.ps1:73` fixa `4`; a máquina alvo tem 4 núcleos/4 threads e 16 GB (`README.md:11-12`), e o próprio LEIA avisa para trocar para 2 se faltar RAM (`LEIA-STIVENLVDK.txt:77-78`).
- **Impacto**: estabilidade (pressão de RAM durante compilação de shaders). **Esforço**: P.
- **Patch**: `$n = [Math]::Min([Math]::Max([Environment]::ProcessorCount - 1, 1), 4)` e reduzir para 2 quando a RAM livre < 4 GB; expor `preload_threads` no `options.ini`.

#### P1-5 · Prioridade High no processo do jogo
- **Evidência**: `bin/launch.ps1:137-140` inicia e espera sem ajustar prioridade; o perfil medido lista “Prioridade High no processo” entre o que ajuda (`docs/PERFIL-RX7600-i3-9100F.md:72`).
- **Impacto**: fps/pacing em CPU limitada. **Esforço**: P.
- **Patch**: logo após o `Start-Process`, `try { $p.PriorityClass = 'High' } catch {}` (e, opcional, afinidade para os 4 núcleos físicos).
- **Estado (2026-12-17)**: FEITO no fork VT. `bin/launch.ps1` sobe o processo do núcleo para `High` logo depois do `Start-Process -PassThru` (`try/catch`, falha só avisa e o jogo abre igual). **Impacto esperado**: menos engasgo do processo do jogo quando a CPU (4 núcleos) é o gargalo; não muda FPS médio quando a GPU é o limite.

#### P1-6 · Preparação/warm-up de shaders no launcher
- **Evidência**: não existe no launcher (nada em `bin/launcher.ps1`); a própria UI diz que a primeira abertura compila pipelines e demora (`:471-521`). O VODKA expõe `prepare-shaders … --pipelines` (`E:\GTA6-PC\VODKA\extract\README.md:208-216`) e o XSEmu tem página de warm-up (`C:\Users\alvar\AppData\Local\Temp\opencode\XSEmu-src\src\shell\MainWindow.cpp:106-112`).
- **Impacto**: fps na 1ª sessão e hitches. **Esforço**: G.
- **Patch**: botão “Preparar shaders” que roda `vodka.exe prepare-shaders <pasta do jogo> --pipelines` (ou o equivalente do Larp) com progresso lido do stdout, em processo separado, bloqueado enquanto o jogo está aberto.
- **Estado (2026-12-17)**: NÃO IMPLEMENTADO nesta rodada (ordem do operador: só documentar; não inventar UI). **Não existe mecanismo de warm-up no launcher para corrigir** — o único texto existente é a orientação da aba Orientações (aguardar “Compilando pipelines” na primeira abertura, não apagar o cache). Plano verificado para quando for feito:
  1. **NVIDIA/VODKA**: `& bin\vodka.exe prepare-shaders '<pasta do jogo>' --pipelines`, com o jogo fechado (`Test-GameOpen`), `$env:LARP_CACHE_DIR` apontando para `cache\` (o mesmo que o `launch.ps1` usa) e progresso lido do stdout em processo separado.
  2. **AMD/Larp**: o cache é `cache-amd\` e tem a subpasta `pipelines` (por isso o mesmo mecanismo é provável), mas o subcomando do `larp.exe` não foi verificado nesta missão (não se executa o núcleo só para testar `--help`) e o BUILD só diz que “todos os shaders são compilados de novo uma vez na primeira abertura depois de atualizar” (`bin\larp-amd\LARP-BUILD-ORIGINAL.txt`). Antes de implementar: conferir `larp.exe --help` numa máquina de teste e, se não houver `prepare-shaders`, deixar só o caminho VODKA e manter a orientação atual para AMD.
  3. **UI**: um botão “Preparar shaders” na aba Jogar com progresso no `Status`, desabilitado enquanto o jogo está aberto; nunca apagar `cache\`/`cache-amd\` (só o comando de warm-up decide o que recompilar).
- **Impacto esperado quando implementado**: menos travadas na 1ª sessão e em cutscenes/áreas movimentadas; nenhum ganho de FPS médio depois que o cache já está quente.

#### P1-7 · Varredura de saves fora da thread da UI
- **Evidência**: `Find-KnownSaves` (`bin/launcher.ps1:1444-1465`) percorre `%LOCALAPPDATA%` até 3 níveis e `Get-SaveSummary` (`:1425-1431`) ordena todos os arquivos recursivamente, tudo síncrono no clique (`Import-Save :1469`).
- **Impacto**: UX (janela congelada com muitos saves). **Esforço**: M.
- **Patch**: executar em `[powershell]::Create()` assíncrono (padrão já usado no update, `:1529-1545`) com `DispatcherTimer` de polling e um “Procurando saves…”.

#### P1-8 · Update com cache, rate-limit e download verificado
- **Evidência**: cada abertura chama `https://api.github.com/repos/.../releases/latest` (`bin/launcher.ps1:1532`) sem cache nem tratamento de 403/rate-limit (`:1529-1545`); clicar só abre a página de releases (`:1523`), apesar de a aba de correções falar em “pacote de atualização” (`:645`).
- **Impacto**: UX/segurança (update manual e sem verificação). **Esforço**: M.
- **Patch**: cachear `tag + ETag + data` em `launcher.json` e só re-consultar após 24 h; no clique, baixar o zip, conferir SHA-256 publicado e abrir o instalador/extrair com backup.

#### P1-9 · Janela redimensionável, teclado e acessibilidade
- **Evidência**: `ResizeMode="CanMinimize"`, 1120×860 fixos (`bin/launcher.ps1:23`); sem `Maximize`, sem `Esc`, sem atalhos, sem foco inicial (`:828-831`); a janela de 860 px de altura tende a passar do que cabe numa tela 1366×768.
- **Impacto**: UX. **Esforço**: M.
- **Patch**: `ResizeMode="CanResize"` + `ScrollViewer` já existente; `KeyDown` na janela (Esc fecha, Enter no Jogar); `TabIndex`/`AutomationProperties.Name` nos controles principais.

#### P1-10 · Instância única
- **Evidência**: nada no arquivo impede dois launchers; `launcher.json` e `settings.ini` são escritos sem lock (`bin/launcher.ps1:1074`, `:1390`). A única trava existente é `Test-GameOpen` (`:1089`).
- **Impacto**: dados (última escrita vence / INI corrompido). **Esforço**: P.
- **Patch**: `$mutex = New-Object Threading.Mutex($false, 'Local\StivenLVDK-Launcher')` no topo; se `-not $mutex.WaitOne(0)`, focar/avisar e sair.

#### P1-11 · Idioma pt-BR no núcleo NVIDIA e exposição da opção
- **Evidência**: `LARP_LANGUAGE='pt-BR'` só é definido no ramo AMD (`bin/launch.ps1:98`); a chave `language` existe no `settings.ini:13-15` mas **não** aparece na UI gráfica (está entre as 32 chaves do INI fora da UI, ver P1-14).
- **Impacto**: UX (menus em inglês fora do Windows pt-BR). **Esforço**: P.
- **Patch**: definir `$env:LARP_LANGUAGE = 'pt-BR'` antes dos ramos (ou ler `language` do INI) e adicionar a opção à página Gráficos, seção de outros.

#### P1-12 · Diagnóstico e coleta de logs no launcher
- **Evidência**: `launch.ps1:124-142` só grava `logs\play.log` (+ `.err` apagado); o launcher não mostra nem empacota logs, e não liga DRED/telemetria. O VODKA tem “GPU crash details” e uma tabela de variáveis de diagnóstico (`E:\GTA6-PC\VODKA\extract\README.md:218-243`).
- **Impacto**: suporte (tempo para diagnosticar crash). **Esforço**: M.
- **Patch**: botão “Enviar diagnóstico” que zipa `logs\`, `settings.ini`, `launcher.json`, GPU/driver e versões dos núcleos para um arquivo; opção “detalhes de crash de GPU” que exporta `LARP_D3D12_DRED=hw` só na próxima execução.

#### P1-13 · Consciência de VRAM (orçamento DXGI) e guia de ajuste
- **Evidência**: o launcher lê apenas o **nome** da placa (`bin/launcher.ps1:931-939`); não consulta VRAM nem orçamento. O VODKA tem “GPU architecture detection, a shared VRAM fit estimator… segmented Approx. VRAM fit bar… inline dismissible Trim to fit” (`E:\GTA6-PC\VODKA\extract\CHANGELOG.md:41`).
- **Impacto**: estabilidade (VRAM estourando = hitch/textura/ crash). **Esforço**: G.
- **Patch**: `D3DKMT` (mesmo padrão do HAGS, `:1283-1320`) ou `DXGI` via P/Invoke para `LocalBudget`/`LocalUsage`; barra “cabe? não cabe” na aba Jogar; botão “Ajustar para caber” que baixa textura/LOD/resolução por uma tabela de custo.

#### P1-14 · Paridade entre UI gráfica e `settings.ini`
- **Evidência**: cruzamento nesta sessão: das 108 opções da UI, **33 não existem** no `settings.ini` distribuído (ex.: `display_mode`, `hdr`, `draw_scale`, `crowd_density`, `traffic_density`, `ray_reconstruction`, `depth_of_field`, `vignette`, `manual_mip_bias`); e **32 chaves** do INI não aparecem na UI (ex.: `language`, `exposure`, `hud_placement`, `hud_scale`, `nvapi_cvv`, `fov_third_on_foot`, `antilag2` e as `texture_distance_*`). O próprio INI avisa que chaves desconhecidas são “reported in the log and ignored” (`settings.ini:7-8`).
- **Impacto**: UX/correção (a UI promete o que o jogo pode ignorar, e esconde o que funciona). **Esforço**: G.
- **Patch**: gerar a lista da UI a partir do `settings.ini` (comentários viram descrição) em vez de um txt paralelo; validar no startup e marcar “lido pelo jogo / não confirmado” com base no log da sessão; incluir as 32 órfãs.

#### P1-15 · Gestão de mods (`bin\mods`)
- **Evidência**: o pacote tem `bin\mods\` (e o `Kerosene.asi` fica em `E:\GTA6-PC\VODKA\extract\mods\`), mas o launcher não tem página de mods; VODKA tem (`E:\GTA6-PC\VODKA\extract\README.md:119-123`) e XSEmu tem `ModsPage` (`C:\Users\alvar\AppData\Local\Temp\opencode\XSEmu-src\src\shell\MainWindow.cpp:82-83`).
- **Impacto**: features. **Esforço**: M.
- **Patch**: página “Mods” que lista `bin\mods\*.asi|*.dll`, liga/desliga renomeando para `.off`, mostra erros do log e abre a pasta.

#### P1-16 · Núcleo AMD de performance opcional (`larp-perf.exe`)
- **Evidência**: o núcleo AMD padrão é o `bin\larp-amd\larp.exe` (larp-amd 4.7.3, `BUILD.txt:18`); o fork VT também tem um build de performance próprio, identificado pelo SHA-256 começando em `CE8C7185…`.
- **Estado (2026-12-17)**: FEITO no fork VT por detecção de arquivo (sem UI nova): se `bin\larp-amd\larp-perf.exe` existir, o `launcher.ps1` e o `launch.ps1` o usam; se não existir, cai no `larp-amd\larp.exe` de sempre. O `larp.exe` original **nunca** é apagado, movido ou substituído; `Test-GameOpen` reconhece o processo `larp-perf` também. Conferir o build com `Get-FileHash bin\larp-amd\larp-perf.exe -Algorithm SHA256` (prefixo `CE8C7185`).
- **Impacto esperado**: FPS/estabilidade melhores quando o build de performance estiver no pacote, com risco zero para quem não o tem (fallback idêntico ao comportamento atual).


### P2

#### P2-1 · Chaves duplicadas no `settings.ini` (latente)
- **Evidência**: o INI tem 17 chaves repetidas na seção `[untested]` (ex.: `texture_distance_low_mat` em `settings.ini:229`, `:457` e `:471`; `vehicle_texture_limit` em `:365` e `:433`); `Set-IniKey` edita a primeira ocorrência e para (`bin/launcher.ps1:1121`). Hoje nenhuma delas está na UI (cruzamento verificado), então o defeito é latente.
- **Impacto**: correção. **Esforço**: M.
- **Patch**: no `Set-IniKey`, percorrer a seção inteira e substituir **todas** as ocorrências (ou resolver a última, que é a que parsers INI costumam ler) e registrar no status quando havia duplicata.

#### P2-2 · 5x/6x selecionável em RTX 50 com driver antigo
- **Evidência**: a dica avisa “o jogo fica em até 4x” com driver < 595.97 (`bin/launcher.ps1:1025`), mas a lógica que desabilita 5x/6x não cobre `native` em RTX 50 (`:1008-1016`).
- **Impacto**: UX. **Esforço**: P.
- **Patch**: acrescentar a condição de driver ao bloco que desabilita 5x/6x (`:1013-1016`), sem forçar 2x: `($gpu.Rtx50 -and $mode -eq 'native' -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597)`.

#### P2-3 · Estado salvo a cada mudança, não só no JOGAR
- **Evidência**: `bin/launcher.ps1:1389-1390` é o único ponto que persiste console/modo/multiplicador/preset/FG.
- **Impacto**: UX. **Esforço**: P.
- **Patch**: `Save-State` chamado no `Checked` dos grupos (debounce de 300 ms via `DispatcherTimer`).

#### P2-4 · “Fechar” do boas-vindas fecha o app inteiro
- **Evidência**: `bin/launcher.ps1:831` (`BtnWelcomeClose` → `$win.Close()`).
- **Impacto**: UX. **Esforço**: P.
- **Patch**: trocar por `$ui.Welcome.Visibility = 'Collapsed'` e manter o texto “Fechar” significando só o overlay.

#### P2-5 · Opções só válidas na build 1.0.2.1 sem checagem de versão
- **Evidência**: `first_person` e `aim_vignette` dizem “Só na versão 1.0.2.1 do jogo” (`bin/graficos-avancados.txt:13` e `:15`), e o launcher só valida a existência do exe (`bin/launcher.ps1:877-881`).
- **Impacto**: UX. **Esforço**: M.
- **Patch**: ler `FileVersionInfo` do `game_scarlett_master.exe` e desabilitar/anotar as opções incompatíveis.

#### P2-6 · Resoluções ultrawide fora da UI
- **Evidência**: a UI monta a lista de resolução a partir de `bin/graficos-avancados.txt:1` (1280x720…3840x2160) e só mostra outro valor se já estiver no INI (`bin/launcher.ps1:1192-1194`); o `settings.ini:18` documenta também `5120x1440` e `3440x1440`.
- **Impacto**: UX. **Esforço**: P.
- **Patch**: acrescentar 3440x1440 e 5120x1440 ao txt (ou ler os “Values:” dos comentários do INI).

#### P2-7 · Intel Arc/desconhecida cai no `vodka.exe`
- **Evidência**: `$core = if ($gpu.Amd) { 'larp-amd\larp.exe' } else { 'vodka.exe' }` (`bin/launcher.ps1:1343`); `placa.ps1:57` reconhece `intel` mas o launcher nunca olha `$gpuPick.Vendor -eq 'intel'` (só Nvidia/Amd em `:932-939`).
- **Impacto**: estabilidade (núcleo errado para Intel). **Esforço**: P.
- **Patch**: rotear Intel para o núcleo do Larp (ou bloquear com explicação), e incluir `$gpu.Intel` no hashtable.

#### P2-8 · Múltiplas GPUs: sem escolha e sem a preferência do Windows
- **Evidência**: `Select-Gpu` escolhe por heurística (`bin/placa.ps1:54-59`) e o launcher confia nela (`bin/launcher.ps1:931`); a preferência de GPU por executável do Windows não é lida nem mencionada (a única menção a configurações gráficas do Windows é a de HAGS, `:532`). Em notebook híbrido o núcleo pode rodar na iGPU.
- **Impacto**: estabilidade. **Esforço**: M.
- **Patch**: quando houver mais de uma GPU, mostrar um seletor no launcher; permitir forçar; documentar a configuração do Windows.

#### P2-9 · Parsing frouxo do `options.ini`
- **Evidência**: `bin/launch.ps1:50` lowercasa **valor** (além da chave) e `:51` lança exceção em qualquer chave desconhecida — uma chave nova ou um typo derruba a abertura.
- **Impacto**: robustez. **Esforço**: P.
- **Patch**: `$k = $k.Trim().ToLowerInvariant(); $v = $v.Trim()`; ignorar (com aviso) chaves desconhecidas em vez de abortar.

#### P2-10 · HAGS não é checado para MVFG/FSR
- **Evidência**: a checagem só roda com `$fgOn -and $mode -in 'dlss','native'` (`bin/launcher.ps1:1368`), então no MVFG (AMD) e no FSR nada é avisado.
- **Impacto**: estabilidade. **Esforço**: P.
- **Patch**: checar sempre que FG estiver ligado; manter o texto específico por gerador.

#### P2-11 · Tema rosa removido no núcleo AMD
- **Evidência**: `bin/launch.ps1:97` remove `LARP_OVERLAY_THEME` no ramo AMD, enquanto a aba de correções promete “AMD (experimental): F9, F10 e aviso de compilação com o mesmo visual preto e rosa” (`bin/launcher.ps1:651`).
- **Impacto**: UX (promessa vs realidade). **Esforço**: P.
- **Patch**: se o núcleo Larp lê o mesmo formato, manter a variável; se não, ajustar o texto da aba de correções (ou portar o tema no patch do núcleo).

#### P2-12 · Cache de shaders sem backup/limpeza
- **Evidência**: o launcher só cria `cache`/`cache-amd` (`bin/launch.ps1:125`); não há ação de backup/limpar, embora a orientação diga para não apagar (`bin/launcher.ps1:520`).
- **Impacto**: suporte. **Esforço**: P.
- **Patch**: botões “Backup do cache” e “Limpar cache (recompila)” com confirmação e tamanho exibido.

#### P2-13 · Status truncado e handlers sem try/catch
- **Evidência**: `Status` com `MaxWidth=460` sem tooltip (`bin/launcher.ps1:746`); `$ErrorActionPreference='Stop'` global (`:5`) e handlers como `Start-Process $discordUrl` (`:858`), `explorer.exe` (`:1414`) e `BtnSaveOpen` (`:1507-1511`) sem proteção.
- **Impacto**: UX/robustez. **Esforço**: P.
- **Patch**: `ToolTip=$Text`; envolver cada handler em `try { } catch { $ui.Status.Text = … }` ou baixar para `Continue` dentro dos handlers.

#### P2-14 · Checagens pré-Jogar (disco, pagefile, RivaTuner em todos os modos)
- **Evidência**: RivaTuner só é checado em `mode=dlss` e fora de AMD (`bin/launcher.ps1:1359`); pagefile é só informativo (`:1057-1068`); não há checagem de espaço livre.
- **Impacto**: estabilidade. **Esforço**: M.
- **Patch**: pré-voo único antes do `Start-Process` (espaço livre em `$here` e no disco do jogo, pagefile presente, RTSS quando houver hook de FG) com avisos não bloqueantes.

---

## 4. Lacunas vs outros launchers

### 4.1 Matriz

| Capacidade | StivenLVDK | Launcher do VODKA | Launcher do XSEmu |
|---|---|---|---|
| Troca de núcleo por fabricante de GPU | **sim**: NVIDIA→VODKA, AMD→Larp, GTX 16→núcleo próprio (`launcher.ps1:924-998`, `:1343`; `launch.ps1:22-26`) | não (núcleo único) | não: o usuário escolhe o runner (`MainWindow.cpp:112`, `:183-189`) |
| Editor gráfico antes do jogo | **sim**, 108 opções (`graficos-avancados.txt`, `launcher.ps1:1166-1250`) | sim, páginas de gráficos do launcher Tauri (`README.md:41`) | sim, `SettingsPage` (`MainWindow.cpp:187`) |
| HAGS checado pelo driver | **sim**, D3DKMT (`launcher.ps1:1275-1331`) | sim, “hardware-accelerated GPU scheduling” na PC Setup (`README.md:115`) | não citado |
| Conflito com overlay (RTSS) | **sim**, no clique (`launcher.ps1:1359-1366`) | “overlays” na PC Setup (`README.md:115`) | não citado |
| Verificação de hash/assinatura dos runtimes | **não** (`launcher.ps1:1344` só `Test-Path`) | **sim**: SHA-256 + Authenticode + troca atômica (`get-runtimes.ps1:165-187`, `:269-283`) | não citado |
| Reparo de arquivos | não | **sim**, “Repair for files that fail verification” (`README.md:41`) | “Clean shader cache” (`ShadersSection.cpp:146`) |
| Update pelo próprio launcher | só aviso + link (`launcher.ps1:1518-1546`) | “Check updates” + rollback de versão (`README.md:45`) | não citado |
| Guia de VRAM / Trim-to-fit | não (só nome da GPU, `:931`) | **sim** (`CHANGELOG.md:41`) | não citado |
| Warm-up de shaders | não | **sim**, `prepare-shaders` (`README.md:208-216`) | **sim**, `WarmupPage` (`MainWindow.cpp:106-112`) |
| Mods com UI | não (`bin\mods` sem página) | **sim** (`README.md:119-123`) | **sim**, `ModsPage` (`MainWindow.cpp:82-83`, `:113-116`) |
| Biblioteca multi-jogo | não | não (um título) | **sim**, `LibraryPage` (`MainWindow.cpp:78`) |
| Save: importar com backup | **sim** (`launcher.ps1:1466-1506`) | sim, importa saves do LarpCity com backup (`README.md:115`) | **sim**, sincronização (`MainWindow.cpp:83`, gate de save em `LaunchErrors.cpp:214-219`) |
| Gate “um jogo por vez” | parcial: `Test-GameOpen` por nome (`launcher.ps1:1089`) | n/d | **sim**, `ProcessGate` + diálogo de “pare antes” (`LaunchErrors.cpp:194-277`) |
| Diálogo de erro com “tentar de novo” | não: erro no status (`launcher.ps1:1398`) | n/d | **sim** (`LaunchErrors.cpp:279-300`, `MainWindow.cpp:136-154`) |
| Janela em jogo / barra flutuante | não | não | **sim**, `InGameView` + `FloatingBar` (`MainWindow.cpp:128-130`, `:117-125`) |
| Ultrawide integrado | não | **sim** (`README.md:127-131`) | não citado |
| Modo portátil | **sim por natureza** (data/bin no pacote, `launch.ps1:64-65`) | **sim**, arquivo `vodka-portable.txt` (`README.md:29`) | n/d |
| Localização do launcher | só pt-BR | 13 idiomas (`README.md:31`, `CHANGELOG.md:86`) | inglês no código |
| Resolução de janela | fixa 1120×860 (`launcher.ps1:23`) | launcher Tauri; redimensionamento não verificado | redimensionável via `WM_NCHITTEST` (`MainWindow.cpp:301-330`) |

### 4.2 O que só ele faz

- Escolhe o núcleo pela GPU e adapta a UI ao fabricante (`bin/launcher.ps1:924-998`), inclusive escondendo geradores que não existem na AMD (`:990-992`) e marcando o gerador certo por família de placa (`:944-977`).
- Edita as opções gráficas do F10 **fora do jogo** a partir de um catálogo de texto versionado, com valor “padrão do jogo”, tag “NÃO TESTADO” (`:1204-1208`) e descrição por opção.
- Detecta HAGS pelo driver (WDDM 2.7 caps), não pelo registro (`:1275-1331`).
- Abre sem WebView2 (WPF puro) enquanto o launcher do VODKA depende do runtime Evergreen (`E:\GTA6-PC\VODKA\extract\README.md:41`).

### 4.3 O que os outros fazem e ele não

- **VODKA**: verificação criptográfica dos runtimes e reparo, rollback de versão, update com download, trim-to-fit/VRAM, ultrawide, warm-up, mods, 13 idiomas, PC Setup completo (pagefile, shader cache, overlays, remappers, RAM/disco/driver).
- **XSEmu**: biblioteca com vários jogos, warm-up, runners gerenciados, sincronização de saves, mods, gate de processo com diálogo, pausa/retomada, visualizador em jogo, barra flutuante, busca (Ctrl+K), perfis por jogo e erros com retry.
- **PortWatch tools** (só os que tocam launcher): `GTA VI PC port hub` (inventário de pacote, formato de censo de shaders, blockers comuns), `xseriesrecomp` (um launcher sobre 4 projetos), `xbox-hle-lab` (probes de GPU e scripts de VM para testar em sandbox), `XBOX-Inspector` (inventário read-only de build Xbox + checagem de headers RPF9).

---

## 5. PortWatch VI

Fonte: `C:\Users\alvar\AppData\Local\Temp\opencode\portwatch-tracker-fresh.json` (`updated 2026-12-17T15:17:12.830Z`). Citações no formato `tracker.json → campo`.

### 5.1 Como builds são pontuadas (modelo exato)

O site explica a ideia em `https://portwatch-vi.xyz/` (“Getting in is a ladder… Playing well fills the other 70%…100% means console looks at 30 fps on a mid-range PC”). A implementação pública está em `https://portwatch-vi.xyz/assets/js/scoring.js` (cópia local baixada nesta sessão em `%TEMP%\pw-scoring.js`):

- **Escada (0 → 50)**: marcos fixos em `MILESTONES` (`pw-scoring.js:12-22`) — `Groundwork 0`, `Exe runs 10`, `First frame 20`, `Main menu 30`, `In the world 40`, `Playable 50`, `Complete 100`. Cada degrau exige o anterior; valor parcial (0,5, “chega ao menu mas quebrado”) interpola só dentro do degrau (`scoreEffort`, `:108-127`).
- **Groundwork (só os 10 primeiros pontos)**: partes ponderadas em `GROUNDWORK` (`:46-51`) — loader 20%, tradução de shaders 28%, camada gráfica 32%, provado em outro jogo 20%.
- **Trilhas (50 → 100)**: só contam depois de Playable (`:129-135`), com pesos em `TRACKS` (`:24-43`): história 35%, imagem 25%, desempenho 20% (fps médio ÷ 30, `:84`), estabilidade 20% (rótulos de “crasha sempre” a “estável”, convertidos em `STABILITY`).
- **Regras de contagem** (metodologia da página): um degrau só conta quando **3 testadores** o alcançam; a partir de “In the world” exige screenshot ou log; as trilhas só contam depois de Playable.
- **Escala do Lab (comunidade)**: o score comunitário comprime a escada do site em **0–30%** (`app.js:598-602`: “The Lab squeezes the site's ladder into 0-30% (Playable at LADDER_SHARE)… `LAB_SCALE = LADDER_SHARE / 50`”) e o restante vem de desempenho, fidelidade e memória. É daqui que vem a descrição “escada até 30% + desempenho até 100%”.
- **Privados e nuked**: builds privadas não são ranqueadas mas contam no headline (`isPrivateBuild`, `pw-scoring.js:153`); builds nuked saem do headline salvo `keepScore` (`countsInHeadline`, `:157`). Aplicando o modelo ao tracker fresco (sem `manualScore` em nenhum effort, verificado): líder **belobug 91,3%**, top-3 médio 89,3%, 68 efforts no headline (77 menos 9 nuked sem `keepScore`).

### 5.2 Efforts relevantes para AMD / 8 GB

13 efforts têm AMD no campo `gpu` (9 públicos, 4 privados). O tracker **não tem campo de VRAM**; a relevância para 8 GB vem dos blockers que citam memória e do modelo acima (memória não é trilha própria: entra em desempenho e estabilidade). Score entre parênteses = calculado com o `scoring.js` oficial sobre o tracker fresco.

**Só AMD**

- **belobug** · privado · `gpu: AMD` · Compatibility layer · GTA VI only · fps 22 · história 0,80 · imagem 0,80 · estabilidade 1,0 · **score 91,3**.
  Blockers: código e conta removidos pelo GitHub em 27/11 por violação de ToS (ninguém de fora testa); README anterior dizia 5–7 fps e “not playable yet”; testado em um único PC AMD.
- **dexnom** · `DexNom/VIctory` · AMD · Compatibility layer · RX 7900 XTX · fps 3 · história 0,50 · imagem 0,85 · estabilidade 0,70 · **77,4** · stars 1.738 · pushed 2026-12-01 · DMCA 2026-12-15.
  Blockers: ~1 fps com ray tracing ligado e 3,5–4 fps sem; README ainda chama RT de experimental e o relatório de teste aponta iluminação interna errada; testado em uma única placa AMD.
- **avatarmanz** · privado · AMD · Compatibility layer · RX 7900 XTX · fps 16 · história 0,50 · imagem 0,70 · estabilidade 0,90 · **81,8**.
  Blockers: conta/código removidos em 27/11; perseguições em rua cheia caem para 6–10 fps; usou **40–46 GB de memória** (recomendado 64 GB de RAM); testado em um PC.
- **notnozy** · privado · AMD · fps 16 (herdado do AvatarManz, sem medição própria) · história 0,80 · imagem 0,70 · estabilidade 0,90 · **87,1**.
  Blockers: sem fps/registro de crash/PC de teste declarados; código privado.
- **marvis** · `Marvisak/VIctory` · AMD · Compatibility layer · RX 6700 XT · fps 1 · história 0 · imagem 0 · estabilidade desconhecida · **50,3** · stars 14.667 · DMCA 2026-12-01.
  Blockers: ~1 fps; faltam sombras RT e luz indireta; um único PC; README ainda diz “not playable”.

**AMD + NVIDIA**

- **doomsday** · privado · AMD+NVIDIA · fps 4 · história 0,80 · imagem 0,70 · estabilidade 0,80 · **82,1**.
  Blockers: RT ligado funciona mas texturas piores que as do DexNom; 3–5 fps; código privado.
- **xcl** · `xcl-dev/xcl` · AMD+NVIDIA · Compatibility layer · Any Xbox Series game · fps 0 · história 0 · imagem 0 · **35,0** · stars 9.080 · DMCA 2026-12-03.
  Blockers: branch NVIDIA não mergeado chega ao mundo a ~5 fps com partes da imagem faltando; watchdog da GPU encerra a run entre 3 e 14 min em AMD e NVIDIA; pipelines atrasam no carregamento.
- **xbox2windows** · `R0Y00/Xbox2Windows` · NVIDIA+AMD+Intel · Static recompilation · fps 0 · **25,0** · stars 2.095 · DMCA 2026-12-03.
  Blockers: intro/texto de setup vêm de um exe de diagnóstico modificado; 865 de 26.503 shaders com saída verificada.
- **anyxboxx** · `LooperSalty/AnyXboxX` · NVIDIA+AMD · HLE emulator · **2,5** · stars 600 · DMCA 2026-12-01.
  Blockers: maior parte da tradução de shader de GPU por fazer; nenhum jogo retail rodou.
- **seriesx-emulator** · `anrq0/SeriesX-Emulator` · AMD · Emulator · **0,3** · stars 4.
  Blockers: nenhum título Xbox rodou; sem GPU/kernel/tradução de shader.
- **gta6-compat-layer** · `SSTGxf/ScarlettCompat` · AMD · Compatibility layer · GTA VI · **10,0** · stars 11.
  Blockers: nenhum frame/menu; para nas funções de command list D3D12 que faltam; tradutor de shader novo ainda fora da run.
- **port-of-the-americas** · `Steinkoloss/port-of-the-americas` · AMD · Compatibility layer (Linux/Proton) · **25,0** · stars 16.
  Blockers: o mundo carrega mas desenha preto; depende das traduções de shader do Leonida; testado em uma máquina AMD.
- **gta6-boottest** · `OnlyMoisties/GTA6-BootTest` · AMD · Compatibility layer · **10,0** · stars 47.
  Blockers: alegação da primeira tela sem screenshot; tradutor de shaders só cobre o que a run registrou; um desenvolvedor.

Leitura para 8 GB: o melhor resultado AMD em fps é o **belobug (22 fps, estável, mas morto e privado)**; o melhor vivo em fps é o **avatarmanz (16, privado)** e, entre os públicos, o **dexnom (3–4 fps, melhor imagem)**. Os únicos modelos de placa citados nos blockers AMD são RX 7900 XTX (DexNom, AvatarManz) e RX 6700 XT (Marvis); nenhum modelo de 8 GB aparece declarado, e o campo `gpu` só registra o fabricante (`tracker.json → efforts[...].gpu`). O dado de 8 GB ainda não existe de forma explícita na base do PortWatch, e é exatamente o que o nosso perfil medido (`docs/PERFIL-RX7600-i3-9100F.md`) pode fornecer.

### 5.3 Os 25 tools

| # | Tool | Tipo | O que faz |
|---|---|---|---|
| 1 | Rage Tools VI | Archive toolkit | RPF9 em Python: reconstrói entradas a partir de payloads verificados, decodifica áudio e o schema de scripts |
| 2 | GTA VI PC port hub | Coordination hub | Notas compartilhadas: inventário de pacotes, formato do censo de shaders, blockers comuns |
| 3 | SixNG | Asset extractor | CLI/app desktop: modelos para glTF, texturas e dados de mapa da sua instalação |
| 4 | PercyStar | Archive explorer | Explorador RPF9 em Rust com player Bink2 e decodificador Opus/ADAT |
| 5 | rpf9-explorer | Archive explorer | Explorador RPF9 para Windows com preview de modelo, textura, áudio e vídeo |
| 6 | bcpack-rs | Texture codec | Decodificador clean-room de texturas BCPack do Xbox (BC1 pronto, BC7 em progresso) |
| 7 | RageForge | RE toolkit | Explora e analisa arquivos RPF9/TTPF |
| 8 | ttpf-studio | Texture tool | Ver, exportar e trocar texturas `.ttpf`; playback Bink |
| 9 | GTA6-Asset-Info | Format notes | Notas de formato: RPF9, texturas, BCPack, modelos e mapas |
| 10 | awesome-gta6-RE | Curated list | Lista de ferramentas/camadas open-source de RE de GTA VI |
| 11 | gta6-explorer | Asset explorer | Toolkit Python read-only: navega pacotes e extrai textura, áudio, vídeo e shaders |
| 12 | 6stars | World viewer | Engine em Swift/Metal (macOS) que renderiza mapa, vegetação e clima dos seus arquivos |
| 13 | rage9-re | Data decoder | Decodifica arquivos de script e animação (PSO) com export glTF |
| 14 | AWC from RPF9 | Audio extractor | Extrai streams de música (AWC) de arquivos RPF9 |
| 15 | 0x52504639 | Format research | Notas, catálogos e ferramentas de RPF9 |
| 16 | rpf9-research | Format research | RE em espanhol do header, TOC e tabela de nomes do RPF9 |
| 17 | Vice Lens | Asset explorer | Explorador desktop de mapa, modelos, animações, filmes e som da própria cópia |
| 18 | xseriesrecomp | Front end | Um launcher sobre snapshots empacotados de quatro projetos rastreados; não testado com jogo |
| 19 | xbox-hle-lab | Test tools | Probes de GPU, scripts de VM e patches para o XCL, para teste em VM sandbox |
| 20 | XBOX-Inspector | Build inspector | App Rust que inventaria uma build Xbox desempacotada read-only e confere headers RPF9 e ranges de dados |
| 21 | forge9 | Archive toolkit | Toolkit RPF9 em Rust: inspeciona, extrai e reempacota com chaves da sua cópia |
| 22 | OpenVI | Archive explorer | Explorador estilo OpenIV dos RPF9 da sua instalação; vê modelos e catálogos |
| 23 | OpenRage (openragee) | File editor / CLI / lib Rust | Toolkit de modding para arquivos de GTA V, GTA VI e RDR2; não roda GTA VI |
| 24 | OpenRage (ragetools) | Asset editor / CLI / lib Rust | Editor e CLI para abrir/editar/salvar arquivos RAGE, incluindo arquivos Xbox e PS5 de GTA VI |
| 25 | gta6-scarlett-research | RE research | Docs e ferramentas Python da build Xbox: decriptação RPF9, catálogos, símbolos do exe e patches de memória |

Observação de qualidade de dados: #23 e #24 são o mesmo projeto (mesmos stars 54 e mesmo `pushedAt`), listado sob dois owners (`openragee/openrage` e `ragetools/openrage`) — vale deduplicar no tracker.

### 5.4 O que o PortWatch ensina e o que dá para importar

1. **Painel de prontidão em vez de um selo.** Hoje o launcher mostra “Pronto para jogar.” (`bin/launcher.ps1:746`). O modelo do PortWatch separa “entrou” (escada) de “está bom” (trilhas). Importação: um painel com degraus verificáveis localmente (jogo achado → núcleo escolhido → runtimes presentes → shaders preparados → save existente) e trilhas medidas (fps, estabilidade da sessão, uso de VRAM), com os pesos do `scoring.js:24-51`.
2. **Estimador de FPS por hardware.** A página `/fps/` pede GPU, CPU, RAM e sistema e estima a partir de relatos reais. Importação: usar o perfil medido (`README.md:19-20`: 25,9 fps medianos no LarpCity e melhor minuto de 17,5 fps no VODKA) e o mesmo formato de relato para mostrar “esperado no seu PC: X–Y fps” no launcher.
3. **Formato de relato por build.** O `gta` do tracker (`loads/boots/menu/world/playable/story/render/fps/stability`) é um schema simples para registrar uma sessão. Importação: o launcher grava um `relato.json` por sessão (fps médio, crashes, settings, núcleo, versão) e mostra o histórico; é a base do item anterior.
4. **Seleção de núcleo por placa.** `Select-Gpu` (`bin/placa.ps1:47-62`) é mais do que os launchers comparados fazem; o PortWatch confirma que 13 efforts declaram AMD e que nenhum modelo de 8 GB aparece nos blockers (`tracker.json → efforts[...].gpu`). Importação: usar essa constatação para justificar o default conservador na AMD (P0-2).
5. **Tools de validação de build.** `XBOX-Inspector` (inventário read-only + checagem de RPF9) e `GTA VI PC port hub` (inventário de pacote/censo de shaders) são o modelo para um “pré-voo” do launcher: conferir arquivos do jogo e do pacote antes de abrir (P1-3).
6. **Launcher sobre múltiplos projetos.** `xseriesrecomp` (#18) empacota quatro projetos sob um launcher: o mesmo padrão serviria para gerenciar nossos três núcleos (VODKA, larp-amd, GTX 16) com perfis por GPU.
7. **Catálogo de mods e feed de mudanças.** `mods/` e o `changes` do tracker são as páginas que faltam no launcher (P1-15) e na aba estática “Correções realizadas” (`bin/launcher.ps1:572-655`).
8. **Disponibilidade upstream.** Os campos `dmca`/`nukedBuilds` (21 e 10 entradas) mostram que projetos somem; o launcher deveria checar antes de mandar o usuário para um release que não existe mais (P1-8).

### 5.5 O que mudou desde a captura anterior

Comparando o tracker fresco com o anterior (`updated 2026-12-16T15:17:30Z`): mesmas contagens de 77 efforts, 25 tools, 30 notícias, 30 candidatos, 8 flagged, 80 mudanças, 21 DMCA e 10 builds nuked. Mudou: 1 entrada nova no histórico (2026-11-21: líder 6,3%, top-3 5,6%, 17 rastreados) e 18 efforts com `stats` e/ou `readmeSha` atualizados (ex.: `kelvaroq`, `anyxboxseries`, `butucas-build`, `blackwall-core`, `port-gellhorn`, `ravana`). Nenhum effort ou tool entrou ou saiu.

---

## 6. Anexo — como reproduzir

```powershell
# sintaxe dos três scripts (0 erros esperado)
foreach ($f in 'launcher.ps1','launch.ps1','placa.ps1') { $t=$null;$e=$null;[System.Management.Automation.Language.Parser]::ParseFile("F:\arsenal\gta6\stivenlvdk-vt\bin\$f",[ref]$t,[ref]$e) | Out-Null; "$f : $($e.Count) erros" }

# paridade repo x pacote
foreach ($n in 'launcher.ps1','launch.ps1','placa.ps1','graficos-avancados.txt') { (Get-FileHash "F:\arsenal\gta6\stivenlvdk-vt\bin\$n").Hash -eq (Get-FileHash "E:\GTA6-PC\StivenLVDK\completo\StivenLVDK\bin\$n").Hash }

# duplicatas no settings.ini
Select-String -Path 'E:\GTA6-PC\StivenLVDK\completo\StivenLVDK\data\7952987A\settings.ini' -Pattern '^\s*([A-Za-z0-9_]+)\s*=' | ForEach-Object { $_.Matches[0].Groups[1].Value } | Group-Object | Where-Object Count -gt 1
```

---

## 7. Pipelines-list e rota de teste (avaliação de 2026-12-20)

Fonte: `VODKA-RDNA-LAUNCHER.md` §7 e §8. Nenhum dos dois foi implementado nesta rodada: o custo não cabe numa mudança barata de launcher.

- **`pipelines-list` (encurtar o primeiro start).** O fork só embarca o README; a lista em si (`created-pipelines.bin` + `quad-pipelines.txt`) tem de ser gerada numa run real nossa, com cache limpo, até o mundo carregar, e depois empacotada. Compilar ~23.500 pipelines custa ~10 minutos no primeiro start, então o ganho é real, mas a produção exige uma run completa descartável e um `build-release.ps1` que não temos. Fica no backlog como P1 (junto do warm-up, P1-6).
- **`test-route.ps1` (medir mudanças sem ruído).** A ferramenta do fork usa `LARP_INPUT_SCRIPT` (existe no 4.7.3, auditoria L253), `LARP_INPUT_SCRIPT_OUT` e `LARP_INPUT_RECORD` (não constam no 4.7.3), uma save congelada e `scene.ini` por cena. Portar só a parte que funciona exigiria reescrever a captura de frame times e o player de input, além de fixar uma save de referência: é refactor grande, não um ajuste de launcher. Backlog como P1 de processo.
- **Decisão:** registrados no backlog; nenhuma mudança de código nesta rodada.
