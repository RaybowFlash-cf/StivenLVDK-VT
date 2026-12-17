# Perfil ótimo — GTA VI no PC (i3-9100F / 16 GB / RX 7600 8 GB)

Atualizado em 15/12/2026. Fonte dos números: logs do próprio runner nesta máquina + pesquisa web.

## Hardware verificado

| Peça | Valor |
|---|---|
| CPU | Intel Core i3-9100F, 4 núcleos / 4 threads, 3,6 GHz |
| RAM | 16 GB (2x8 Kingston 2400 MHz, dual channel) |
| GPU | AMD Radeon RX 7600 8 GB (0x1002/0x7480), driver 32.0.32029.2010 (18/11/2026) |
| OS | Windows 11 build 26300 x64 |
| Discos | C: NVMe 256 GB (12,6 GB livres) · E: SSD SATA 480 GB (GTA VI, 208,6 GB) · F: HD USB 932 GB |

## Medição real do runner (não é palpite)

Último run com 1080p + FSR balanced, no mundo aberto:

```
2.2 fps, 462.8 ms/frame
5809 draws/frame
GPU ~74% busy
VRAM 5468 MB de 6275 MB de budget
shared 908 MB de 7488 MB
pico de memória retida: 13.6–16 GB
RAM livre mínima: 93–249 MB
presents: mediana 319 ms, 95th 685 ms
```

Conclusão dura: o custo dominante é **CPU de 4 núcleos traduzindo ~5.800 draws por frame** (~80 µs por draw). A GPU trabalha (74%) mas não é o limite.

## Pesquisa web (resumo com fonte)

- RX 7600 em GTA VI 1080p High: ~46 FPS **com CPU rápida**; com CPU fraca (classe i5-4460) cai para ~22 FPS (gta6-on.com). O i3-9100F está nessa faixa de CPU limitada.
- 8 GB de VRAM dão conta de 1080p High (~7,2 GB), mas 1440p Ultra pede ~10 GB (gta6-on.com). Não subir textura nem resolução interna.
- FSR Quality rende ~+48% sobre nativo na média dos testes estimados.
- VODKA 0.7.5 é a versão atual do fork; suporte a RDNA 2+ é experimental e o autor recomenda FSR com frame generation desligada no primeiro teste (everget.net). Em teste real com RTX 3070 Ti + Ryzen 5 7600: 27–28 FPS nativo, 55–56 com FG.
- VODKA 0.7.2 reduziu retenção de memória para PCs com 16 GB ou menos.
- A GTA VI oficial de PC ainda não tem data; GamesBeat reportou Q1/2027 e a Take-Two já confirmou o port em andamento (takedown no GitHub).

## Perfil aplicado no runner larp (Community, AMD)

Arquivo: `C:\Users\alvar\AppData\Local\XSEmu\runners\larp-community-amd\data\7952987A\settings.ini`
Backup: `settings.ini.bak_vt_20261214`

```
resolution = 1920x1080      (UI/menus nítidos)
upscaler = fsr
upscaler_mode = performance (mundo a 540p, upscalado)
frame_generation = off      (FSR FG no Series S sem DLSS = crash documentado)
frame_rate = 30
texture_detail = 2 levels down
texture_quality = medium
people_texture_limit = high
grass_lod = 0.3
small_cull_threshold = 3
texture_upgrades_a_frame = 2
pom_quality = low
particle_quality = low
shadow_particle_shadows = off
shadow_grass_shadows = off
```

`options.ini`: `frame_rate = 30`, `stream_budget = 2000`.

## O que ajuda e o que não ajuda

Ajuda:
- FSR upscale (GPU) com frame generation desligada.
- Redução de draw calls: LOD scale, small cull, grass LOD, sombras de grama/partículas.
- Pagefile grande (64 GB no E:) e RAM livre: o runner chegou a ocupar 16 GB.
- Prioridade High no processo.

Não ajuda:
- Baixar resolução além de 540p interno: o limite é CPU.
- Mip-drop nos `.ttpf`: o jogo valida descritores e quebra.
- settings.xml reduzido: aumentou thrashing e deu OOM.

## Pendências que mudam de patamar

1. Reiniciar o PC: HVCI/hypervisor desligados e pagefile de 64 GB no E: voltam a valer.
2. CPU: a placa B360 aceita i7-9700/9700F (8c/8t) no mesmo soquete — único caminho para 30 cravado.
3. Runner LITE 4 GB (launcher) como alternativa de baixo consumo para 16 GB de RAM.

## Otimizações do SO aplicadas em 15/12 (reversíveis)

- Defender: exclusões para `E:\GTA6.Xbox.v1.0.2.1-CYBERLEEK`, `%LOCALAPPDATA%\XSEmu` e `%LOCALAPPDATA%\victory` (o antivírus não varre mais 209 GB de jogo nem o cache de shader).
- Plano de energia: Alto Desempenho -> **Desempenho Máximo** (Ultimate Performance), estado mínimo do processador 100%, core parking desligado.
- `GlobalTimerResolutionRequests = 1` (melhor frame pacing; vale após reiniciar).
- GPU já está em MSI mode (`MSISupported=1`) - nada a mudar.
- Preferência por executável: `larp.exe` em alto desempenho com `SwapEffectUpgradeEnable=1` (jogos em janela otimizados).
- Game Mode ligado, Game DVR desligado.

## Candidatos a patch (minerados em 15/12)

Fonte do KaynVI: `F:\arsenal\gta6\KaynVI` - patch `kaynvi-city.patch` + `larp.exe` patcheado (SHA-256 do zip `f9b77020...946f6` conferido).

Do repositório LarpCity (git.larpcity.xyz), branches de CPU/memória com diffstat medido no clone `F:\arsenal\gta6\larp-branch-lab.git`:

| Branch | Commit | Diffstat |
|---|---|---|
| `molodayamama/perf/gpu-draw-submit-hotpath` | reuse HostList::list7, single-lock keep_pipeline, TLS SentObjects | 309+, 58- em draw/host/list |
| `zeref/perf-cpu-recording-and-shadow-hotpaths` | deduplicate draw state, batch barrier tracking, expand TLS caches | 540+, 85- em draw/barriers/shadow/subrender |
| `Mrppkk/perf/6c-cpu-scheduling` | 6C/6T worker caps, core reservation, pooled xasync timer | 158+, 18- (feito para 6 núcleos; avaliar em 4c) |
| `Omega248/perf/title-workers` | LARP_TITLE_WORKERS: confere os 4 sites antes de escrever | - |
| `zeref/feat-crowd-traffic-draw-sliders` | sliders de densidade de trânsito/pessoas | - |
| `4ledmt/feat/vram-pressure-governor` | governador de pressão de VRAM | - |

Regra: empilhar um por vez, compilar e manter só o que compila e mede ganho - todos tocam `draw.rs`/`host.rs`.

## Leitura fina do custo por frame

O runner reporta o próprio trabalho: ~5,2 ms preparando (0,1 ms de cópias, 0,0 ms na GPU) num frame de 462 ms. Ou seja, **o overhead do runner é pequeno perto do custo do próprio título rodando em 4 núcleos**. É por isso que ajuste de gráfico rende pouco e CPU rende tudo.

