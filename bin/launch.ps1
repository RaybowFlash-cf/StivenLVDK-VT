# Starts the game with the program in this folder, in its window, and waits for it to end. Started by
# the StivenLVDK launcher (bin\launcher.ps1) or series-x/s-mvfg6x.cmd. -SeriesS: Xbox Series S;
# -Sm86 / -NativeFg / -Mvfg: frame generator mode; -Intro keeps the game's intro video.
#
# The game's folder is read from game-dir.txt (configure.cmd writes it), the frame-rate cap and the
# stream budget from options.ini, both in the package's folder, at each launch. The shader cache, the
# game's saves and settings, and the log stay there too: cache\, data\, logs\play.log (written anew at
# each launch).
# ETAPA 39 (2026-12-10): o nucleo agora e o VODKA (bin\vodka.exe, github.com/skuza-oss/vodka, GPL-3.0),
# fork do larp. O larp 1.2.4 foi para antigos\larp-1.2.4. O VODKA nao tem MVFG e vai ate 4x.
param([switch]$Intro, [switch]$SeriesS, [switch]$Mvfg, [switch]$Sm86, [switch]$NativeFg, [switch]$Larp,
    [switch]$SemJanela   # v4.0: aberto pelo launcher, sem a janela preta: os erros aparecem em um aviso
)
# v4.0: sem a janela, quem le o erro e o jogador, no aviso
function Show-Aviso([string]$texto) {
    if (-not $SemJanela) { return }
    Add-Type -AssemblyName PresentationFramework
    [void][Windows.MessageBox]::Show($texto, 'StivenLVDK', 'OK', 'Warning')
}
trap { Show-Aviso "O jogo não abriu.`n`n$($_.Exception.Message)"; break }
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin

# ETAPA 80: -Larp abre o nucleo do Larp (LarpCity, bin\larp-amd\larp.exe), para placas AMD: o VODKA e so NVIDIA.
# ETAPA 81: descobre a placa aqui tambem, para os atalhos series-s.cmd e series-x.cmd abrirem o nucleo certo.
. (Join-Path $bin 'placa.ps1')
$placa = Select-Gpu @(Get-GpuList)
if ($placa.Vendor -eq 'amd') { $Larp = $true }
# VT: build de performance do nucleo AMD e opcional (bin\larp-amd\larp-perf.exe).
# Se o arquivo nao estiver no pacote, cai no lvdkamd.exe de sempre - o original nunca e apagado nem substituido.
$larpPerf = Test-Path (Join-Path $bin 'larp-amd\larp-perf.exe')
$core = if ($Larp) { if ($larpPerf) { 'larp-amd\larp-perf.exe' } else { 'larp-amd\lvdkamd.exe' } } else { 'lvdknvidia.exe' }
# ETAPA 113: a GTX serie 16 (1630, 1650, 1660) nao tem o ray tracing que o jogo usa: sombras pretas e pixels coloridos.
# Nucleo so para ela, com a correcao do EkaL (KittyX FPS). As RTX continuam no vodka.exe de sempre.
$Gtx16 = -not $Larp -and $placa.Name -match '\bGTX\s*16\d\d' -and $placa.Name -notmatch 'RTX' -and
    (Test-Path (Join-Path $bin 'lvdkgtx.exe')) -and (Test-Path (Join-Path $bin 'shader-replace-gtx16'))
if ($Gtx16) { $core = 'lvdkgtx.exe' }
# ETAPA 26: sem o vodka.exe, quase sempre e o codigo-fonte do GitHub (Code > Download ZIP) no lugar do pacote da Release.
if (-not (Test-Path (Join-Path $bin $core))) {
    Write-Host ''
    Write-Host "  Falta o bin\$core`: esta pasta e o codigo-fonte do StivenLVDK, nao o pacote para jogar." -ForegroundColor Yellow
    Write-Host '  Baixe o StivenLVDK-vX.Y.zip em Assets, nesta pagina, e use a pasta dele:' -ForegroundColor Yellow
    Write-Host '  https://github.com/Stiven0101/StivenLVDK/releases/latest' -ForegroundColor Cyan
    Write-Host '  (o "Source code" e o botao Code > Download ZIP nao trazem o jogo pronto.)'
    Write-Host ''
    Show-Aviso "Falta o arquivo bin\$core nesta pasta.`n`nExtraia o pacote inteiro do StivenLVDK de novo, sem tirar nada de dentro da pasta."
    exit 1
}
$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim()
$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path $title)) { throw "no game at ${title}: run configure.cmd again" }
# v4.0: o TrueKeys (mod na pasta do jogo) impede o mouse de girar a camera
$trueKeys = ''
if (-not (Test-Path -LiteralPath (Join-Path $bin 'manter-truekeys.txt'))) {
    try { . (Join-Path $bin 'truekeys.ps1'); $trueKeys = Disable-LvdkTrueKeys $gameDir } catch { $trueKeys = "TrueKeys: $($_.Exception.Message)" }
    if ($trueKeys) { Write-Host $trueKeys }
}

# options.ini: `key = value` lines, `;` starts a comment. A key left out keeps the value below.
$ini = Join-Path $here 'options.ini'
$opt = @{ frame_rate = '60'; stream_budget = 'default'; fsr_fg_version = 'default'; amd_glass_prepass = 'default'; host_max_wave = 'default'; no_live_quads = 'default'; bvh_fences = 'default'; coherent_views = 'default'; heap_first_lane = 'default'; opt_view_mirror = 'default'; opt_release_held = 'default'; cold_skip = 'default'; d3d12_dred = 'default'; mem_log = 'default'; anisotropy = 'default'; texture_detail = 'default'; kept_mips_mb = 'default'; inflate_cache_mb = 'default'; host_ram_floor_mb = 'default'; dstorage_workers = 'default'; dstorage_staging_mb = 'default'; cores = 'default'; title_watchdog = 'default'; log_filter = 'default'; perf_overlay = 'default'; depth_of_field = 'default'; vignette = 'default'; record_priority = 'default'; opt_fence_wait = 'default'; opt_list_reuse = 'default'; opt_copy_batch = 'default'; alias_share = 'default'; residency_priority = 'default'; ownerless_views = 'default'; even_pacing = 'default'; no_tearing = 'default'; dstorage_file_reads = 'default'; rt_positions_mb = 'default'; tex_block_mb = 'default'; compact_textures = 'default'; thin_threads = 'default'; thin_priority = 'default'; submit_ahead = 'default'; send_as_prepared = 'default'; card_wait = 'default'; log_pipeline_compile = 'default'; dump_pipelines = 'default'; lazy_pipelines = 'default'; pipeline_background_threads = 'default'; pipeline_hold = 'default'; pipeline_recovery = 'default' }   # fsr_fg_version, amd_glass_prepass, host_max_wave, no_live_quads, bvh_fences, coherent_views, heap_first_lane, opt_view_mirror, opt_release_held, cold_skip, d3d12_dred, mem_log, anisotropy, texture_detail, kept_mips_mb, inflate_cache_mb, host_ram_floor_mb, dstorage_workers, dstorage_staging_mb e cores: so no nucleo do Larp; log_pipeline_compile, dump_pipelines, lazy_pipelines, pipeline_background_threads, pipeline_hold, pipeline_recovery tambem
if (Test-Path $ini) {
    foreach ($line in Get-Content $ini) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { throw "${ini}: not an option: $line" }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    throw "${ini}: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])"
}
if ($opt['stream_budget'] -notmatch '^(default|normal|[1-9][0-9]{0,6})$') {
    throw "${ini}: stream_budget is default, normal or a number of MB (as 2000), not $($opt['stream_budget'])"
}
# VT (VODKA make.rs:3086-3126): 0 pula o prepass de vidro, 1 tenta compilar, default = 0 no AMD.
if ($opt['amd_glass_prepass'] -notin 'default', '0', '1') {
    throw "${ini}: amd_glass_prepass is default, 0 or 1, not $($opt['amd_glass_prepass'])"
}
# VT (VODKA apps/larp/src/translate.rs:225-227): 32 = traduz como wave de 32 lanes (mitigacao da RX 7600).
if ($opt['host_max_wave'] -notin 'default', '32', '64') {
    throw "${ini}: host_max_wave is default, 32 or 64, not $($opt['host_max_wave'])"
}
# VT (VODKA emit/mod.rs:819-822): 1 = pixels mortos saem no kill, 0 = forma antiga, default = padrao da placa.
if ($opt['no_live_quads'] -notin 'default', '0', '1') {
    throw "${ini}: no_live_quads is default, 0 or 1, not $($opt['no_live_quads'])"
}
# VT (VODKA emit/lower.rs:3099-3102): 0 desliga o fence de memoria nos atomicos do BVH, default = padrao da placa.
if ($opt['bvh_fences'] -notin 'default', '0', '1') {
    throw "${ini}: bvh_fences is default, 0 or 1, not $($opt['bvh_fences'])"
}
# VT (VODKA emit/lower.rs:3092-3096): 0 desliga a marcacao de UAVs coerentes entre dispatches, default = padrao da placa.
if ($opt['coherent_views'] -notin 'default', '0', '1') {
    throw "${ini}: coherent_views is default, 0 or 1, not $($opt['coherent_views'])"
}
# VT (VODKA emit/lower.rs:3105-3110): 0 desliga a leitura first-lane + broadcast do indice de descritor, default = padrao da placa.
if ($opt['heap_first_lane'] -notin 'default', '0', '1') {
    throw "${ini}: heap_first_lane is default, 0 or 1, not $($opt['heap_first_lane'])"
}
# VT (Bogdy crates/bogdy-gpu/src/renderopt.rs:166): 1 liga o espelho de stride e bitmap de buffer por view no host, default = desligado.
if ($opt['opt_view_mirror'] -notin 'default', '0', '1') {
    throw "${ini}: opt_view_mirror is default, 0 or 1, not $($opt['opt_view_mirror'])"
}
# VT (Bogdy crates/bogdy-gpu/src/renderopt.rs:14): 1 solta os recursos retidos assim que o envio deles termina, default = desligado.
if ($opt['opt_release_held'] -notin 'default', '0', '1') {
    throw "${ini}: opt_release_held is default, 0 or 1, not $($opt['opt_release_held'])"
}
# VT (Bogdy crates/bogdy-gpu/src/shadow.rs:932): 1 salta paginas frias (sem escrita desde o ultimo refresh), alt alterna, 0 desliga, default = nao mexe.
if ($opt['cold_skip'] -notin 'default', '0', '1', 'alt') {
    throw "${ini}: cold_skip is default, 0, 1 or alt, not $($opt['cold_skip'])"
}
# VT (Bogdy crates/bogdy-gpu/src/host.rs:3908-3927): 1 (ou hw) liga o relatorio DRED de device removed;
# so a PRESENCA da variavel ja marca o pedido, por isso 0 nao e aceito - deixe a chave fora para nao pedir.
if ($opt['d3d12_dred'] -notin 'default', '1', 'hw') {
    throw "${ini}: d3d12_dred is default, 1 or hw, not $($opt['d3d12_dred'])"
}
# VT (Bogdy crates/bogdy-gpu/src/hostmem.rs:387): 1 liga a linha periodica de memoria no log (so o valor exato 1 liga).
if ($opt['mem_log'] -notin 'default', '0', '1') {
    throw "${ini}: mem_log is default, 0 or 1, not $($opt['mem_log'])"
}
# VT (Bogdy crates/bogdy-gpu/src/sampler.rs:75-89): anisotropia minima dos samplers lineares, 0 = a do jogo, 2/4/8/16.
if ($opt['anisotropy'] -notin 'default', '0', '2', '4', '8', '16') {
    throw "${ini}: anisotropy is default, 0, 2, 4, 8 or 16, not $($opt['anisotropy'])"
}
# LMB (larp-more-better docs\environment-variables.md:64; no nucleo 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6):
# LARP_TEXTURE_DETAIL deixa as texturas streamadas 1 ou 2 niveis mais grossas em todas as distancias -
# para placa cuja memoria enche. full = o que o jogo pede; 1/2 = um ou dois niveis abaixo.
if ($opt['texture_detail'] -notin 'default', 'full', '1', '2') {
    throw "${ini}: texture_detail is default, full, 1 or 2, not $($opt['texture_detail'])"
}
# LMB (environment-variables.md:132; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_KEPT_MIPS_MB e o teto
# do cache de mips sem uso (o padrao e 1/24 do alvo da placa, entre 128 e 512 MB). 0 desliga o cache.
if ($opt['kept_mips_mb'] -ne 'default') {
    $keptMips = 0
    if (-not [int]::TryParse($opt['kept_mips_mb'], [ref]$keptMips) -or $keptMips -lt 0 -or $keptMips -gt 1024) {
        throw "${ini}: kept_mips_mb is default or a number of MB from 0 to 1024, not $($opt['kept_mips_mb'])"
    }
}
# LMB (environment-variables.md:157; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_INFLATE_CACHE_MB e o cache
# de zlib decodificado do DirectStorage. Em 16 GB o automatico usa 192 MB; 0 desliga (o modo Low RAM usa 0).
if ($opt['inflate_cache_mb'] -ne 'default') {
    $inflateMb = 0
    if (-not [int]::TryParse($opt['inflate_cache_mb'], [ref]$inflateMb) -or $inflateMb -lt 0 -or $inflateMb -gt 2048) {
        throw "${ini}: inflate_cache_mb is default or a number of MB from 0 to 2048, not $($opt['inflate_cache_mb'])"
    }
}
# LMB (environment-variables.md:124; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_HOST_RAM_FLOOR_MB e a menor
# RAM fisica livre (MB) para fazer nova copia-sombra na placa; abaixo dela a copia fica no host. 0 desliga.
if ($opt['host_ram_floor_mb'] -ne 'default') {
    $ramFloor = 0
    if (-not [int]::TryParse($opt['host_ram_floor_mb'], [ref]$ramFloor) -or $ramFloor -lt 0 -or $ramFloor -gt 65536) {
        throw "${ini}: host_ram_floor_mb is default or a number of MB from 0 to 65536, not $($opt['host_ram_floor_mb'])"
    }
}
# LMB (environment-variables.md:118; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_DSTORAGE_WORKERS e o numero
# de workers de descompressao do DirectStorage (automatico: min(nucleos logicos, 4); 6 com 16+ e 24 GB).
if ($opt['dstorage_workers'] -notmatch '^([1-9]|[1-5][0-9]|6[0-4])$' -and $opt['dstorage_workers'] -ne 'default') {
    throw "${ini}: dstorage_workers is default or a number from 1 to 64, not $($opt['dstorage_workers'])"
}
# LMB (environment-variables.md:119; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_DSTORAGE_STAGING_MB e o
# buffer de staging do DirectStorage em MiB (16 a 512; o padrao e o tamanho que o jogo pede, 32).
if ($opt['dstorage_staging_mb'] -ne 'default' -and $opt['dstorage_staging_mb'] -notmatch '^(1[6-9]|[2-9][0-9]|[1-4][0-9]{2}|50[0-9]|51[0-2])$') {
    throw "${ini}: dstorage_staging_mb is default or a number of MB from 16 to 512, not $($opt['dstorage_staging_mb'])"
}
# LMB (environment-variables.md:162; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_CORES e a politica de
# colocacao da CPU (fast, free, title, spread; tiers so em CPU hibrida).
if ($opt['cores'] -notin 'default', 'fast', 'free', 'title', 'spread', 'tiers') {
    throw "${ini}: cores is default, fast, free, title, spread or tiers, not $($opt['cores'])"
}
# LMB (environment-variables.md:122; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_TITLE_WATCHDOG=0 manda o
# watchdog de 30 s do jogo desistir, para um stall longo de compilacao ou disco nao virar crash
# (docs\troubleshooting-and-crashes.md:110-114). Diagnostico: um travamento real deixa de terminar sozinho.
if ($opt['title_watchdog'] -notin 'default', 'off', '0') {
    throw "${ini}: title_watchdog is default, off or 0, not $($opt['title_watchdog'])"
}
# LMB (environment-variables.md:117; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_LOG e o filtro de log do
# play.log (ex.: larp_loader=trace,info). Sem valor, o nucleo usa info (build de release).
if ($opt['log_filter'] -ne 'default' -and $opt['log_filter'] -notmatch '^[a-z0-9_=,.:-]+$') {
    throw "${ini}: log_filter is default or a log filter as larp_loader=trace,info, not $($opt['log_filter'])"
}
# LMB (environment-variables.md:89; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_PERF_OVERLAY abre o painel
# de desempenho ja no inicio (mini/small = painel pequeno; medium = medio; off = nenhum). F9 alterna.
if ($opt['perf_overlay'] -notin 'default', 'off', 'mini', 'small', 'medium') {
    throw "${ini}: perf_overlay is default, off, mini, small or medium, not $($opt['perf_overlay'])"
}
# LMB (environment-variables.md:165; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_DEPTH_OF_FIELD=0 desliga
# o depth of field (custa GPU; o padrao do jogo e ligado).
if ($opt['depth_of_field'] -notin 'default', 'on', 'off') {
    throw "${ini}: depth_of_field is default, on or off, not $($opt['depth_of_field'])"
}
# LMB (environment-variables.md:165; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_VIGNETTE=0 desliga a vinheta.
if ($opt['vignette'] -notin 'default', 'on', 'off') {
    throw "${ini}: vignette is default, on or off, not $($opt['vignette'])"
}
# Clancy (docs\environment-variables.md:303; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6, linha 293): LARP_RECORD_PRIORITY
# poe as threads do jogo que gravam listas de comando na prioridade "highest" do Windows (+11% de FPS medido
# num run preso a 4 nucleos). 1 liga; sem valor o nucleo decide (no VODKA so 1/on/true liga).
if ($opt['record_priority'] -notin 'default', '0', '1') {
    throw "${ini}: record_priority is default, 0 or 1, not $($opt['record_priority'])"
}
# Clancy (docs\environment-variables.md:325; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6, linha 277): LARP_OPT_FENCE_WAIT
# troca a espera ocupada do fence do jogo por WaitOnAddress nativo (nao fica girando a CPU). Ja vem ligado;
# 0 desliga, so para comparar (larpcity/larp#4477).
if ($opt['opt_fence_wait'] -notin 'default', '0', '1') {
    throw "${ini}: opt_fence_wait is default, 0 or 1, not $($opt['opt_fence_wait'])"
}
# Clancy (docs\environment-variables.md:321; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 8, linha 718): LARP_OPT_LIST_REUSE
# evita limpar de novo listas ja soltas, protege lista vazia e agrupa travas do recycle de listas (custo de CPU
# por frame). 1 liga; sem valor o nucleo decide. So muda a ordem/quantidade de trabalho, nao o desenho.
if ($opt['opt_list_reuse'] -notin 'default', '0', '1') {
    throw "${ini}: opt_list_reuse is default, 0 or 1, not $($opt['opt_list_reuse'])"
}
# Clancy (docs\environment-variables.md:296; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 8, linha 717): LARP_OPT_COPY_BATCH
# junta copias pequenas e de pedacos soltos num unico envio, ordena/coalesce as contiguas e ordena as sobrepostas
# com barreira global de COPY_DEST. 1 liga; sem valor o nucleo decide. So muda como as copias sao enviadas.
if ($opt['opt_copy_batch'] -notin 'default', '0', '1') {
    throw "${ini}: opt_copy_batch is default, 0 or 1, not $($opt['opt_copy_batch'])"
}
# Clancy (docs\environment-variables.md:76; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6, linha 164): LARP_ALIAS_SHARE
# diz se as render targets do jogo dividem a memoria da placa. Sem valor: automatico (numa 8 GB, divide conforme a
# resolucao). 1 forca dividir (cerca de 1,1 GB a menos em 8 GB a 1440p nativo); 0 nunca divide, e o que tira os
# pontilhados coloridos nas beiradas da agua em algumas placas (RX 9070 XT, RTX 3060/5060).
if ($opt['alias_share'] -notin 'default', '0', '1') {
    throw "${ini}: alias_share is default, 0 or 1, not $($opt['alias_share'])"
}
# Clancy (docs\environment-variables.md:326; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 8, linha 731): LARP_RESIDENCY_PRIORITY
# pede prioridade de residencia (WDDM) alta para render targets, depth-stencil e alvos de frame generation ja
# comprometidos - o Windows os tira da placa por ultimo quando falta memoria. Ja vem ligado; 0 desliga (diagnostico).
if ($opt['residency_priority'] -notin 'default', '0', '1') {
    throw "${ini}: residency_priority is default, 0 or 1, not $($opt['residency_priority'])"
}
# Clancy (docs\environment-variables.md:288; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 8, linha 719): LARP_OWNERLESS_VIEWS
# e o teto de entradas da tabela de views sem recurso para liberar (sobras de views placed). Sem teto elas se
# acumulam: 16,7 GB em 70 minutos e o frame time dobra. O padrao do Clancy e 1048576; 0 guarda todas (o antigo).
if ($opt['ownerless_views'] -ne 'default') {
    $ownerless = 0
    if (-not [int]::TryParse($opt['ownerless_views'], [ref]$ownerless) -or $ownerless -lt 0 -or $ownerless -gt 1048576) {
        throw "${ini}: ownerless_views is default or a number from 0 to 1048576, not $($opt['ownerless_views'])"
    }
}
# Clancy (docs\environment-variables.md:332; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 8, linha 664): LARP_EVEN_PACING
# espaca os frames: um frame so comeca um intervalo depois do anterior e nunca adianta para "recuperar" um atrasado
# (um frame de 45 ms seguido de um de 14 ms aparece como tremor). 1 liga; sem valor o nucleo decide.
if ($opt['even_pacing'] -notin 'default', '0', '1') {
    throw "${ini}: even_pacing is default, 0 or 1, not $($opt['even_pacing'])"
}
# Clancy (docs\environment-variables.md:96; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6, linha 272): LARP_NO_TEARING=1
# desliga o present com tearing (ALLOW_TEARING) mesmo quando o driver aceita - use se aparecer faixa rasgada em
# borderless/fullscreen com foco; deixe sem valor (0) com VRR. Nao muda o limite de FPS.
if ($opt['no_tearing'] -notin 'default', '0', '1') {
    throw "${ini}: no_tearing is default, 0 or 1, not $($opt['no_tearing'])"
}
# Clancy (docs\environment-variables.md:378; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 8, linha 660): LARP_DSTORAGE_FILE_READS
# limita as leituras simultaneas dos arquivos do DirectStorage, separado da descompressao. Sem valor: o numero de
# workers. Num SSD lento ou HD, 2 costuma ajudar. 1 a 64.
if ($opt['dstorage_file_reads'] -notmatch '^([1-9]|[1-5][0-9]|6[0-4])$' -and $opt['dstorage_file_reads'] -ne 'default') {
    throw "${ini}: dstorage_file_reads is default or a number from 1 to 64, not $($opt['dstorage_file_reads'])"
}
# VODKA (VODKA-MAPA-MEMORIA.md:264; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_RT_POSITIONS_MB e o
# tamanho do pool esparso de posicoes do Ray Tracing, em MiB (1 a 4095; o padrao e 512). Ele e mapeado
# sob demanda (rt.rs:113-130): numa placa de 8 GB, um pool menor devolve VRAM.
if ($opt['rt_positions_mb'] -ne 'default') {
    $rtPositions = 0
    if (-not [int]::TryParse($opt['rt_positions_mb'], [ref]$rtPositions) -or $rtPositions -lt 1 -or $rtPositions -gt 4095) {
        throw "${ini}: rt_positions_mb is default or a number of MB from 1 to 4095, not $($opt['rt_positions_mb'])"
    }
}
# VODKA (VODKA-MAPA-MEMORIA.md:237; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_TEX_BLOCK_MB forca o
# tamanho do bloco do heap de texturas D3D12MA (8 a 256 MiB). Numa placa de 8 GB o automatico e 32 MiB:
# bloco menor deixa menos folga desperdicada por heap, bloco maior reduz a paginacao do WDDM (texheap.rs:104-146).
if ($opt['tex_block_mb'] -ne 'default') {
    $texBlock = 0
    if (-not [int]::TryParse($opt['tex_block_mb'], [ref]$texBlock) -or $texBlock -lt 8 -or $texBlock -gt 256) {
        throw "${ini}: tex_block_mb is default or a number of MB from 8 to 256, not $($opt['tex_block_mb'])"
    }
}
# VODKA (VODKA-MAPA-MEMORIA.md:267; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_COMPACT_TEXTURES move
# texturas para heaps cheios e fura a fragmentacao do heap de textura (ganha quando ha >= 3 blocos livres
# e 1/4 dos heaps, ou acima do alvo). Ausente = worker; 0/off desliga, 1/sync compacta na hora, always e worker.
if ($opt['compact_textures'] -notin 'default', '0', 'off', '1', 'sync', 'always', 'worker') {
    throw "${ini}: compact_textures is default, 0, off, 1, sync, always or worker, not $($opt['compact_textures'])"
}
# VODKA (VODKA-MAPA-SUBMISSAO.md:284; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_THIN_THREADS e o numero
# de threads que traduzem as listas de comando. Sem valor, threads_for() da 2 em 4c/4t (thin.rs:1637-1655);
# 1 alivia a CPU do titulo, mais que 2 paraleliza a traducao (o intervalo 1..32 e o limite do launcher).
if ($opt['thin_threads'] -ne 'default') {
    $thinThreads = 0
    if (-not [int]::TryParse($opt['thin_threads'], [ref]$thinThreads) -or $thinThreads -lt 1 -or $thinThreads -gt 32) {
        throw "${ini}: thin_threads is default or a number from 1 to 32, not $($opt['thin_threads'])"
    }
}
# VODKA (VODKA-MAPA-SUBMISSAO.md:286; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_THIN_PRIORITY e a
# prioridade das threads tradutoras: demand (padrao) = normal em regime e heranca so ao traduzir o que
# bloqueia o titulo; normal (README) = prioridade normal sempre (thin.rs:745-798).
if ($opt['thin_priority'] -notin 'default', 'demand', 'normal') {
    throw "${ini}: thin_priority is default, demand or normal, not $($opt['thin_priority'])"
}
# VODKA (VODKA-MAPA-SUBMISSAO.md:279; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_SUBMIT_AHEAD (opt-in
# 1/on/true) tira a preparacao e o envio das submissoes da thread do titulo e os poe numa thread propria
# (larp-submit-ahead, FIFO). So vale no modo late (o padrao), e nao vale com LARP_GPU_TIMING. Em 4c/4t ela
# disputa CPU com o titulo, por isso e opcional (submitahead.rs:59-75, queue.rs:241-247, :903-909).
if ($opt['submit_ahead'] -notin 'default', '0', 'off', 'false', '1', 'on', 'true') {
    throw "${ini}: submit_ahead is default, 0, off, false, 1, on or true, not $($opt['submit_ahead'])"
}
# VODKA (VODKA-MAPA-SUBMISSAO.md:287; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_SEND_AS_PREPARED
# (ligado) divide uma submissao grande em grupos fechados por dependencia e envia cada grupo assim que
# pronto: mais ExecuteCommandLists, menos GPU ociosa. 0 desliga (um envio so). O padrao em 4c/4t ja e 2 grupos.
if ($opt['send_as_prepared'] -notin 'default', '0', 'off', '1', 'on') {
    throw "${ini}: send_as_prepared is default, 0, off, 1 or on, not $($opt['send_as_prepared'])"
}
# VODKA (VODKA-MAPA-SUBMISSAO.md:295; 4.7.3: LARP-AMD-ENV-AUDIT.md secao 6): LARP_CARD_WAIT e o modo de
# espera pela placa: watchdog (padrao) espera em fatias de 1 s com diagnostico de remocao do device; report
# espera inteira sem fatiar; 0/off espera direto (menos wakeups em 4c/4t, sem o diagnostico) (host/cardwait.rs:14-23).
if ($opt['card_wait'] -notin 'default', '0', 'off', 'report', 'watchdog') {
    throw "${ini}: card_wait is default, 0, off, report or watchdog, not $($opt['card_wait'])"
}
# VT (LARP-AMD-ENV-AUDIT.md linha 699): LARP_LOG_PIPELINE_COMPILE existe no lvdkamd.exe 4.7.3 mas nao no
# fonte do VODKA 0.7.6: a SEMANTICA e UNKNOWN (so o nome, auto-descritivo - log da compilacao de pipelines;
# testar A/B). 0/1 liga ou desliga o log; default nao mexe.
if ($opt['log_pipeline_compile'] -notin 'default', '0', '1') {
    throw "${ini}: log_pipeline_compile is default, 0 or 1, not $($opt['log_pipeline_compile'])"
}
# VT (LARP-AMD-ENV-AUDIT.md linha 663): LARP_DUMP_PIPELINES existe no lvdkamd.exe 4.7.3 mas nao no fonte
# do VODKA 0.7.6: a SEMANTICA e UNKNOWN (so o nome, auto-descritivo - despeja as pipelines; testar A/B).
# 0/1 liga ou desliga o despejo; default nao mexe.
if ($opt['dump_pipelines'] -notin 'default', '0', '1') {
    throw "${ini}: dump_pipelines is default, 0 or 1, not $($opt['dump_pipelines'])"
}
# VT (LARP-AMD-ENV-AUDIT.md linha 449): LARP_LAZY_PIPELINES aparece no fonte auditado (pipeline/make.rs:1662)
# mas nao no lvdkamd.exe 4.7.3: a SEMANTICA e UNKNOWN (so o nome, auto-descritivo - compila pipelines sob
# demanda; testar A/B). 0/1 liga ou desliga; default nao mexe.
if ($opt['lazy_pipelines'] -notin 'default', '0', '1') {
    throw "${ini}: lazy_pipelines is default, 0 or 1, not $($opt['lazy_pipelines'])"
}
# VT (LARP-AMD-ENV-AUDIT.md linha 725): LARP_PIPELINE_BACKGROUND_THREADS existe no lvdkamd.exe 4.7.3 mas
# nao no fonte do VODKA 0.7.6: a SEMANTICA e UNKNOWN (so o nome, auto-descritivo - threads de fundo da
# compilacao de pipelines; testar A/B). Numero de 1 a 16; default nao mexe.
if ($opt['pipeline_background_threads'] -ne 'default') {
    $pipeThreads = 0
    if (-not [int]::TryParse($opt['pipeline_background_threads'], [ref]$pipeThreads) -or $pipeThreads -lt 1 -or $pipeThreads -gt 16) {
        throw "${ini}: pipeline_background_threads is default or a number from 1 to 16, not $($opt['pipeline_background_threads'])"
    }
}
# VT (LARP-AMD-ENV-AUDIT.md linha 728): LARP_PIPELINE_HOLD existe no lvdkamd.exe 4.7.3 mas nao no fonte do
# VODKA 0.7.6: a SEMANTICA e UNKNOWN (so o nome, auto-descritivo - segura a compilacao de pipelines;
# testar A/B). 0/1 liga ou desliga; default nao mexe.
if ($opt['pipeline_hold'] -notin 'default', '0', '1') {
    throw "${ini}: pipeline_hold is default, 0 or 1, not $($opt['pipeline_hold'])"
}
# VT (LARP-AMD-ENV-AUDIT.md linha 498): LARP_PIPELINE_RECOVERY (pipeline/make.rs:3230 no fonte auditado):
# a SEMANTICA e UNKNOWN (so o nome, auto-descritivo - recuperacao de pipelines; testar A/B). 0/1 liga ou
# desliga; default nao mexe.
if ($opt['pipeline_recovery'] -notin 'default', '0', '1') {
    throw "${ini}: pipeline_recovery is default, 0 or 1, not $($opt['pipeline_recovery'])"
}

# v4.0: memoria das texturas conforme a placa. So quando o options.ini esta em "default": um numero do jogador vale sempre, e "normal" desliga.
function Get-PlacaGB([string]$nomes) {
    $gb = 0.0
    try {
        $lista = @($nomes -split ' / ')
        foreach ($k in Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue) {
            $v = $k.'HardwareInformation.qwMemorySize'
            if ($null -eq $v -or $lista -notcontains [string]$k.DriverDesc) { continue }
            if ($v -is [byte[]]) { $v = [BitConverter]::ToUInt64($v, 0) }
            $gb = [Math]::Max($gb, [double]$v / 1GB)
        }
    } catch { }
    $gb
}
function Get-StreamAuto([double]$gb) {
    if ($gb -ge 9.5) { 'default' }        # 10 GB ou mais: o do jogo
    elseif ($gb -ge 7.5) { '2600' }       # 8 GB
    elseif ($gb -ge 5.5) { '2200' }       # 6 GB
    elseif ($gb -ge 3.5) { '2000' }       # 4 GB
    else { 'default' }                    # nao deu para ler, ou video integrado
}
$streamAuto = ''; $streamNormal = $opt['stream_budget'] -eq 'normal'
if ($streamNormal) { $opt['stream_budget'] = 'default' }
elseif ($opt['stream_budget'] -eq 'default' -and -not $Gtx16) {
    $placaGB = Get-PlacaGB $placa.Name
    $opt['stream_budget'] = Get-StreamAuto $placaGB
    $streamAuto = " (automatico, placa de $([Math]::Round($placaGB)) GB)"
}
# Only these switches: none taken over from the shell this is started in.
# VT: o que o usuario definiu no ambiente e guardado e reaplicado no fim, para nao
# derrubar mitigacoes de driver (ex.: LARP_AMD_GLASS_PREPASS=0, que evita o
# travamento do shader de vidro na RX 7600; LARP_SKIP_PIPELINES; LARP_KILLS_GO_ON).
$userLarp = @{}
Get-ChildItem env:LARP_* | ForEach-Object { $userLarp[$_.Name] = $_.Value; Remove-Item "env:$($_.Name)" }
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
# v4.0: F9, F10, Mod Menu, conquistas e pipelines no idioma do launcher (bin\idiomas)
. (Join-Path $bin 'idioma.ps1')
$escolhaIdioma = ''; try { $escolhaIdioma = ([IO.File]::ReadAllText((Join-Path $bin 'launcher.json')) | ConvertFrom-Json).idioma } catch { }
$env:STIVENLVDK_IDIOMA = Get-LvdkIdioma $escolhaIdioma
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
# VT (P0-3): o limite de FPS escolhido no F10/settings.ini ganha do options.ini.
$setIniEarly = Join-Path $here 'data\7952987A\settings.ini'
$iniRate = $null
if (Test-Path $setIniEarly) {
    $m = Select-String -Path $setIniEarly -Pattern '^\s*frame_rate\s*=\s*(\d+)' | Select-Object -First 1
    if ($m) { $iniRate = $m.Matches[0].Groups[1].Value }
}
$env:LARP_FRAME_RATE = if ($iniRate) { $iniRate } else { $opt['frame_rate'] }
$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
$env:LARP_DLSS_PRESET = 'K'   # DLSS K. Etapa 11: E -> K (E deu menos fluidez). Original do larp: M.
# ETAPA 1 (2026-12-07, docs larpcity/larp): menos engasgos. Para voltar, apague estas 3 linhas.
# $env:LARP_PIPELINE_WAIT_MS = '8'   # ETAPA 39: o VODKA nao tem esta chave (ele espera pelos shaders do seu jeito)
# $env:LARP_KEEP_WORLD_LOAD = '1'    # ETAPA 13: desligado, segurava shaders extras na RAM (16 GB ficava sem RAM livre)
$env:LARP_PRELOAD_THREADS = '4'      # ETAPA 30/31: 4 threads compilando shaders, como o larp original (mais rapido; usa mais RAM ao compilar). Faltou RAM? Use '2'.
# $env:LARP_SKIP_INTRO = '1'       # ETAPA 39: o VODKA nao tem esta chave; o -skipToIIS abaixo ja pula a abertura
# ETAPA 2: resolucao interna fina. 0.5 = performance (atual). Tire o # e teste 0.45 (mais FPS) ou 0.55 (mais nitido).
# $env:LARP_UPSCALER_SCALE = '0.5'
$env:LARP_DS_TRIGGERS = '1'
# v4.0: correcao do clima (VODKA/Larp, experimental): a sequencia do clima nao fica presa depois de missoes e de carregar o save. Nao recompila shaders.
if (-not (Test-Path -LiteralPath (Join-Path $bin 'sem-correcao-clima.txt'))) { $env:LARP_WEATHER_FIX = '1' }
# v4.0: Rain Fix ligado por padrao. So o nucleo NVIDIA novo tem; nos outros a chave refaria o cache de shaders. O F10 ainda liga e desliga.
if (-not $Larp -and -not $Gtx16) { $env:LARP_RAIN_FIX = '1' }
if ($Gtx16) {   # ETAPA 113
    $env:LARP_RT = 'miss'
    $env:LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace-gtx16'
    # v4.0: luz nos interiores sem ray tracing (Larp-Fall e AURA, GPL-3.0). Para desligar, crie o arquivo bin\sem-luz-interior.txt
    $env:STIVENLVDK_AMBIENTE = $(if (Test-Path -LiteralPath (Join-Path $bin 'sem-luz-interior.txt')) { '0' } else { '0.85' })
    # v4.0: menos memoria de video para texturas, se o jogador nao escolheu outro valor. 3200 nas de 6 GB e o numero do EkaL.
    if ($opt['stream_budget'] -eq 'default' -and -not $streamNormal) { $opt['stream_budget'] = $(if ($placa.Name -match '1660') { '3200' } else { '2000' }) }
} else { Remove-Item env:STIVENLVDK_AMBIENTE -ErrorAction SilentlyContinue }
$env:LARP_PROMPTS = 'auto'
# ETAPA 40: cores do StivenLVDK (preto e rosa) no F9 (HUD), no F10 (menu) e no aviso "Compiling pipelines".
# Formato do VODKA: preset base + cores trocadas, separados por ';'. Para voltar ao laranja do VODKA, apague a linha.
# VT (VODKA-RDNA-LAUNCHER.md:192): o larp.exe 4.7.3 nao le LARP_OVERLAY_THEME (LARP-AMD-ENV-AUDIT.md:486);
# no caminho AMD ele nao e setado. O visual do 4.7.3 e LARP_PANEL_COLOR/CORNER/OPACITY (auditoria L720-723),
# mas os valores aceitos sao presets nomeados (black/plum/graphite/navy/petrol/forest/wine/violet/brown/midnight,
# canto top-left/... e opacidade em %), sem cor de destaque: o rosa #FF2E88 nao e reproduzivel por elas,
# entao o caminho AMD fica com o padrao do nucleo.
if (-not $Larp) { $env:LARP_OVERLAY_THEME = 'obsidian;bg=#0B0B0F;bg-elevated=#121218;surface=#18141A;surface-hover=#24161F;border=#2A2A36;border-strong=#5A2440;fg=#F2F2F5;fg-muted=#A3A3B5;fg-subtle=#7C7C8E;accent=#FF2E88' }
# $env:LARP_TRAINER = '1'          # ETAPA 39: o VODKA nao tem esta chave
# ETAPA 100: o nosso vodka.exe le a "resolution" do settings.ini, e ela tambem muda no F10. LARP_RESOLUTION nao e mais usada
# (ela travava a linha no F10); STIVENLVDK_RESOLUTION so avisa o tamanho cedo, para as resolucoes 16:10.
$setIni = Join-Path $here 'data\7952987A\settings.ini'
if (Test-Path $setIni) {
    $res = Select-String -Path $setIni -Pattern '^\s*resolution\s*=\s*([0-9]+x[0-9]+)' | Select-Object -First 1
    if ($res) { $env:STIVENLVDK_RESOLUTION = $res.Matches[0].Groups[1].Value } else { Remove-Item env:STIVENLVDK_RESOLUTION -ErrorAction SilentlyContinue }
}
if ($Larp) {
    # ETAPA 80: nucleo do Larp (AMD). Os shaders dele nao servem no VODKA: cache em outra pasta. Saves e settings.ini sao os mesmos.
    # VT: workaround AMD documentado no VODKA (README): o shader de vidro dos carros e compilado por padrao
    # nas RX 7000 e alguns drivers travam nele. Na nossa RX 7600 isso derrubou a GPU varias vezes; 0 = pular.
    # options.ini amd_glass_prepass = 1 tenta compilar (VODKA make.rs:3086-3126); default mantem 0.
    $env:LARP_AMD_GLASS_PREPASS = if ($opt['amd_glass_prepass'] -eq 'default') { '0' } else { $opt['amd_glass_prepass'] }
    # VT (VODKA host.rs:354-360 e :11023-11034): na AMD, novos mapeamentos de tile vao atras
    # das copias pendentes por padrao; sem essa ordem o D3D12 acusa a mensagem 1047 (copia e
    # mapeamento do mesmo recurso fora de ordem). O larp.exe 4.7.3 conhece a chave.
    $env:LARP_TILES_AFTER_COPIES = '1'
    # VT (VODKA pipeline/compiler_guard.rs:1-2 e :95-114): no AMD nativo o compile de PSO roda
    # dentro de SEH - uma falha de leitura no amdxc64.dll vira erro de criacao de pipeline em vez
    # de derrubar o processo. Ausente ja e ligado em AMD no VODKA; explicitamos para o 4.7.3.
    $env:LARP_COMPILER_GUARD = '1'
    # VT (VODKA pipeline/make.rs:3149-3160): o compilador AMD pode crashar com mais de 8 jobs em
    # voo, e cada worker ocupa 400-600 MB. Com valor explicito o VODKA retorna antes do proprio
    # teto (o "asked" ignora o cap), entao o teto e calculado aqui: nucleos logicos, cortados
    # pela RAM (16 GB = 4, 24 GB = 6, acima = 8). Em 4c/4t da 4, igual ao que ja se usava.
    $vtRamGb = 16
    try { $vtRamGb = [Math]::Ceiling((Get-CimInstance Win32_ComputerSystem -Property TotalPhysicalMemory).TotalPhysicalMemory / 1GB) } catch {}
    $vtWorkers = [Math]::Min([Environment]::ProcessorCount, $(if ($vtRamGb -le 16) { 4 } elseif ($vtRamGb -le 24) { 6 } else { 8 }))
    if ($vtWorkers -gt 0) { $env:LARP_PIPELINE_WORKERS = [string]$vtWorkers }
    # VT (VODKA apps/larp/src/translate.rs:225-227): forca a traducao para wave de N lanes; 32 e a
    # mitigacao registrada na RX 7600 (docs\VODKA-EVIDENCIA-2026-12-16.md). Sem valor, vale o device.
    if ($opt['host_max_wave'] -ne 'default') { $env:LARP_HOST_MAX_WAVE = $opt['host_max_wave'] }
    # VT (VODKA emit/mod.rs:819-822): no AMD, pixels mortos saem no kill em vez de continuar com o
    # quad (a outra forma perdeu o device; larp #353/#430). 0 = forma antiga, so para diagnostico.
    if ($opt['no_live_quads'] -ne 'default') { $env:LARP_NO_LIVE_QUADS = $opt['no_live_quads'] }
    # VT (VODKA emit/lower.rs:3099-3102): na AMD os atomicos do construtor de BVH passam depois de um fence de
    # memoria do device (port do larp-amd). Ja vem ligado; 0 desliga so para diagnostico.
    if ($opt['bvh_fences'] -ne 'default') { $env:LARP_BVH_FENCES = $opt['bvh_fences'] }
    # VT (VODKA emit/lower.rs:3092-3096): UAVs de compute que trocam dados entre dispatches sao marcados
    # coerentes (larp #1119). Ja vem ligado na AMD; 0 desliga so para diagnostico.
    if ($opt['coherent_views'] -ne 'default') { $env:LARP_COHERENT_VIEWS = $opt['coherent_views'] }
    # VT (VODKA emit/lower.rs:3105-3110): indice de descritor uniforme nao-constante vira leitura first-lane +
    # broadcast. Ja vem ligado na AMD; 0 desliga so para diagnostico.
    if ($opt['heap_first_lane'] -ne 'default') { $env:LARP_HEAP_FIRST_LANE = $opt['heap_first_lane'] }
    # VT (Bogdy renderopt.rs:166, Mirror::new): o host guarda stride e bitmap de buffer de cada view, para nao reler o
    # descritor a cada uso (economia de CPU). No Bogdy o caminho AMD liga sozinho nos scripts; aqui so quando pedido.
    if ($opt['opt_view_mirror'] -ne 'default') { $env:LARP_OPT_VIEW_MIRROR = $opt['opt_view_mirror'] }
    # VT (Bogdy renderopt.rs:14, release_held): libera os objetos da tarjeta presos a um envio assim que ele termina,
    # em vez de guarda-los. No Bogdy o caminho AMD liga sozinho nos scripts; aqui so quando pedido.
    if ($opt['opt_release_held'] -ne 'default') { $env:LARP_OPT_RELEASE_HELD = $opt['opt_release_held'] }
    # Clancy (docs\environment-variables.md:321): reaproveitamento de listas de comando (menos trabalho de CPU por frame).
    if ($opt['opt_list_reuse'] -ne 'default') { $env:LARP_OPT_LIST_REUSE = $opt['opt_list_reuse'] }
    # Clancy (docs\environment-variables.md:296): copias pequenas/contiguas num envio so (menos envios por frame).
    if ($opt['opt_copy_batch'] -ne 'default') { $env:LARP_OPT_COPY_BATCH = $opt['opt_copy_batch'] }
    # Clancy (docs\environment-variables.md:326): prioridade de residencia WDDM alta nos alvos do jogo (0 desliga).
    if ($opt['residency_priority'] -ne 'default') { $env:LARP_RESIDENCY_PRIORITY = $opt['residency_priority'] }
    # Clancy (docs\environment-variables.md:288): teto das views sem recurso (0 = guarda todas, como antes).
    if ($opt['ownerless_views'] -ne 'default') { $env:LARP_OWNERLESS_VIEWS = $opt['ownerless_views'] }
    # Clancy (docs\environment-variables.md:332): espacamento par dos frames (1 liga).
    if ($opt['even_pacing'] -ne 'default') { $env:LARP_EVEN_PACING = $opt['even_pacing'] }
    # Clancy (docs\environment-variables.md:378): leituras simultaneas do DirectStorage (2 em disco lento).
    if ($opt['dstorage_file_reads'] -ne 'default') { $env:LARP_DSTORAGE_FILE_READS = $opt['dstorage_file_reads'] }
    # VODKA (VODKA-MAPA-MEMORIA.md:264): pool de posicoes do RT em MiB; menor devolve VRAM em 8 GB.
    if ($opt['rt_positions_mb'] -ne 'default') { $env:LARP_RT_POSITIONS_MB = $opt['rt_positions_mb'] }
    # VODKA (VODKA-MAPA-MEMORIA.md:237): tamanho do bloco do heap de texturas (MiB).
    if ($opt['tex_block_mb'] -ne 'default') { $env:LARP_TEX_BLOCK_MB = $opt['tex_block_mb'] }
    # VODKA (VODKA-MAPA-MEMORIA.md:267): compactacao do heap de textura (worker/sync/always/off).
    if ($opt['compact_textures'] -ne 'default') { $env:LARP_COMPACT_TEXTURES = $opt['compact_textures'] }
    # VODKA (VODKA-MAPA-SUBMISSAO.md:284): threads tradutoras das listas de comando (2 no i3 sem valor).
    if ($opt['thin_threads'] -ne 'default') { $env:LARP_THIN_THREADS = $opt['thin_threads'] }
    # VODKA (VODKA-MAPA-SUBMISSAO.md:286): prioridade das threads tradutoras (demand/normal).
    if ($opt['thin_priority'] -ne 'default') { $env:LARP_THIN_PRIORITY = $opt['thin_priority'] }
    # VODKA (VODKA-MAPA-SUBMISSAO.md:279): preparacao/envio das submissoes numa thread propria (opt-in).
    if ($opt['submit_ahead'] -ne 'default') { $env:LARP_SUBMIT_AHEAD = $opt['submit_ahead'] }
    # VODKA (VODKA-MAPA-SUBMISSAO.md:287): divide a submissao grande em grupos por dependencia (0 desliga).
    if ($opt['send_as_prepared'] -ne 'default') { $env:LARP_SEND_AS_PREPARED = $opt['send_as_prepared'] }
    # VODKA (VODKA-MAPA-SUBMISSAO.md:295): modo de espera pela placa (watchdog/report/off).
    if ($opt['card_wait'] -ne 'default') { $env:LARP_CARD_WAIT = $opt['card_wait'] }
    # VT (LARP-AMD-ENV-AUDIT.md linha 699): log da compilacao de pipelines; semantica UNKNOWN (nome auto-descritivo).
    if ($opt['log_pipeline_compile'] -ne 'default') { $env:LARP_LOG_PIPELINE_COMPILE = $opt['log_pipeline_compile'] }
    # VT (LARP-AMD-ENV-AUDIT.md linha 663): despejo das pipelines; semantica UNKNOWN (nome auto-descritivo).
    if ($opt['dump_pipelines'] -ne 'default') { $env:LARP_DUMP_PIPELINES = $opt['dump_pipelines'] }
    # VT (LARP-AMD-ENV-AUDIT.md linha 449): pipelines sob demanda; semantica UNKNOWN (nome auto-descritivo).
    if ($opt['lazy_pipelines'] -ne 'default') { $env:LARP_LAZY_PIPELINES = $opt['lazy_pipelines'] }
    # VT (LARP-AMD-ENV-AUDIT.md linha 725): threads de fundo da compilacao de pipelines; semantica UNKNOWN.
    if ($opt['pipeline_background_threads'] -ne 'default') { $env:LARP_PIPELINE_BACKGROUND_THREADS = $opt['pipeline_background_threads'] }
    # VT (LARP-AMD-ENV-AUDIT.md linha 728): segura a compilacao de pipelines; semantica UNKNOWN.
    if ($opt['pipeline_hold'] -ne 'default') { $env:LARP_PIPELINE_HOLD = $opt['pipeline_hold'] }
    # VT (LARP-AMD-ENV-AUDIT.md linha 498): recuperacao de pipelines; semantica UNKNOWN (nome auto-descritivo).
    if ($opt['pipeline_recovery'] -ne 'default') { $env:LARP_PIPELINE_RECOVERY = $opt['pipeline_recovery'] }
    # VT (Bogdy shadow.rs:932-944): refresh de sombras pula trechos sem escrita desde o ultimo passe; no Bogdy vem
    # ligado, aqui so quando o options pedir (0 desliga, alt alterna).
    if ($opt['cold_skip'] -ne 'default') { $env:LARP_COLD_SKIP = $opt['cold_skip'] }
    # VT (Bogdy host.rs:3908-3927): a proxima partida traz os dados DRED (comando que falhou) se a GPU cair.
    # Diagnostico apenas: nao muda o desenho. Tirar a chave do options.ini desliga.
    if ($opt['d3d12_dred'] -ne 'default') { $env:LARP_D3D12_DRED = $opt['d3d12_dred'] }
    # VT (Bogdy hostmem.rs:382-387): linha periodica de memoria (heaps, texturas, copias) no play.log. So log.
    if ($opt['mem_log'] -eq '1') { $env:LARP_MEM_LOG = '1' }
    # VT (Bogdy sampler.rs:75-89): anisotropia minima dos samplers lineares do jogo (0 = a do proprio jogo).
    # Nao muda pipeline nenhum, so a filtragem das texturas.
    if ($opt['anisotropy'] -ne 'default') { $env:LARP_ANISOTROPY = $opt['anisotropy'] }
    # LMB (environment-variables.md:64): texturas streamadas mais grossas; 8 GB enche rapido (F9, linha da VRAM).
    if ($opt['texture_detail'] -ne 'default') { $env:LARP_TEXTURE_DETAIL = $opt['texture_detail'] }
    # LMB (environment-variables.md:132): teto do cache de mips ociosos; 0 o desliga (devolve VRAM).
    if ($opt['kept_mips_mb'] -ne 'default') { $env:LARP_KEPT_MIPS_MB = $opt['kept_mips_mb'] }
    # LMB (environment-variables.md:157): cache de zlib do DirectStorage; 0 devolve a RAM (Low RAM usa 0).
    if ($opt['inflate_cache_mb'] -ne 'default') { $env:LARP_INFLATE_CACHE_MB = $opt['inflate_cache_mb'] }
    # LMB (environment-variables.md:124): piso de RAM livre para copias-sombra na placa; 0 desliga o piso.
    if ($opt['host_ram_floor_mb'] -ne 'default') { $env:LARP_HOST_RAM_FLOOR_MB = $opt['host_ram_floor_mb'] }
    # LMB (environment-variables.md:118): workers do DirectStorage; menos workers alivia CPU fraca.
    if ($opt['dstorage_workers'] -ne 'default') { $env:LARP_DSTORAGE_WORKERS = $opt['dstorage_workers'] }
    # LMB (environment-variables.md:119): staging do DirectStorage; maior para NVMe rapido, menor economiza RAM.
    if ($opt['dstorage_staging_mb'] -ne 'default') { $env:LARP_DSTORAGE_STAGING_MB = $opt['dstorage_staging_mb'] }
    # LMB (environment-variables.md:162): colocacao da CPU; em 4c/4t o padrao do jogo (fast) ja e o certo.
    if ($opt['cores'] -ne 'default') { $env:LARP_CORES = $opt['cores'] }
    $env:LARP_CACHE_DIR = Join-Path $here 'cache-amd'
    Remove-Item env:LARP_DLSS_PRESET, env:LARP_OVERLAY_THEME, env:STIVENLVDK_RESOLUTION -ErrorAction SilentlyContinue   # o Larp le a resolution do settings.ini
    $env:LARP_LANGUAGE = $(if ($env:STIVENLVDK_IDIOMA -eq 'pt') { 'pt-BR' } else { 'en' })
    # ETAPA 111: sobras do nucleo AMD ate a v3.7, que nao combinam com os shaders do 4.7.3 (quem atualiza copiando por cima)
    foreach ($s in '6871d6e4b3ac9a10', '926c46bab3b86bd6') { Remove-Item -LiteralPath (Join-Path $bin "larp-amd\shader-replace\$s.compute.interface") -ErrorAction SilentlyContinue }
    # o gerador da NVIDIA (dlss) nao existe na AMD: usa o MVFG
    if ((Test-Path $setIni) -and (Select-String -Path $setIni -Pattern '^\s*frame_generator\s*=\s*dlss\s*$' -Quiet)) { $env:LARP_FRAME_GENERATOR = 'mvfg' }
    # ETAPA 102: o nucleo AMD 4.7.3 so liga o HDR10 pela variavel: vale a opcao hdr do settings.ini
    if ((Test-Path $setIni) -and (Select-String -Path $setIni -Pattern '^\s*hdr\s*=\s*on\s*$' -Quiet)) { $env:LARP_HDR = '1' }
    if ($opt['fsr_fg_version'] -ne 'default') { $env:LARP_FSR_FG_VERSION = $opt['fsr_fg_version'] }
} elseif ($Sm86) {
    # ETAPA 14/39: MFG Super Motion (dlssg_sm86) libera o DLSS Frame Generation na RTX 30 -> gerador 'dlss' no F10.
    # No VODKA, LARP_MFG_UNLOCKER recebe o caminho da DLL (bin\sm86\version.dll + dlssg_sm86.ini + dlssg_sm86\).
    # O VODKA vai ate 4x (o Super Motion aceitaria 6x: MaxGeneratedFrames=5 no dlssg_sm86.ini).
    $env:LARP_MFG_UNLOCKER = Join-Path $bin 'sm86\version.dll'
    # v4.0: o VODKA 0.8 pula a espera do Reflex com o Super Motion; mantemos o comportamento do 0.7.7 (fechamento em nvwgf2umx.dll)
    $env:LARP_SL_REFLEX_SLEEP = '1'
    $env:LARP_SL_REFLEX_MARKERS_OPT = '1'
    $env:LARP_FLIP_REBASE = '0'
    $env:LARP_STREAMLINE_DIR = Join-Path $bin 'streamline'
} elseif ($NativeFg) {
    # ETAPA 18/39: DLSS Frame Generation nativo da NVIDIA (RTX 40/50), sem nenhum mod: so o Streamline.
    # No VODKA o multiplicador vai ate 4x (RTX 40 pode ficar em 2x, conforme o driver).
    # v4.0: ritmo e marcadores do Reflex como na v3.9, iguais aos do Super Motion (relatos de rastro na RTX 5000)
    $env:LARP_SL_REFLEX_SLEEP = '1'
    $env:LARP_SL_REFLEX_MARKERS_OPT = '1'
    $env:LARP_FLIP_REBASE = '0'
    $env:LARP_STREAMLINE_DIR = Join-Path $bin 'streamline'
} elseif ($Mvfg) {
    # ETAPA 39: o VODKA nao tem o MVFG. Sem mod: no F10 sobra o FSR 2x.
} else {
    # ETAPA 19: o modo antigo (DLSS Enabler, bin\mfg\winmm.dll) foi para antigos\. Sem chave nenhuma,
    # abre como -Mvfg (gerador do proprio larp). Para voltar o modo antigo, veja HISTORICO-MUDANCAS.txt.
}
# LMB (environment-variables.md:122): 0 manda o watchdog de 30 s do jogo desistir - diagnostico de stall.
if ($opt['title_watchdog'] -ne 'default') { $env:LARP_TITLE_WATCHDOG = '0' }
# LMB (environment-variables.md:117): filtro do play.log (os valores do options.ini sao lidos em minusculas).
if ($opt['log_filter'] -ne 'default') { $env:LARP_LOG = $opt['log_filter'] }
# LMB (environment-variables.md:89): painel de desempenho no inicio; off = 0 (nenhum), F9 ainda alterna.
if ($opt['perf_overlay'] -ne 'default') { $env:LARP_PERF_OVERLAY = $(if ($opt['perf_overlay'] -eq 'off') { '0' } else { $opt['perf_overlay'] }) }
# LMB (environment-variables.md:165): 0 desliga o depth of field; 'on' e o padrao do jogo (nada a setar).
if ($opt['depth_of_field'] -eq 'off') { $env:LARP_DEPTH_OF_FIELD = '0' }
# LMB (environment-variables.md:165): 0 desliga a vinheta; 'on' e o padrao do jogo (nada a setar).
if ($opt['vignette'] -eq 'off') { $env:LARP_VIGNETTE = '0' }
# Clancy (docs\environment-variables.md:303): prioridade "highest" nas threads que gravam listas de comando.
if ($opt['record_priority'] -ne 'default') { $env:LARP_RECORD_PRIORITY = $opt['record_priority'] }
# Clancy (docs\environment-variables.md:325): espera do fence por WaitOnAddress nativo; 0 volta a espera ocupada.
if ($opt['opt_fence_wait'] -ne 'default') { $env:LARP_OPT_FENCE_WAIT = $opt['opt_fence_wait'] }
# Clancy (docs\environment-variables.md:76): memoria das render targets dividida (1) ou propria (0); sem valor, automatico.
if ($opt['alias_share'] -ne 'default') { $env:LARP_ALIAS_SHARE = $opt['alias_share'] }
# Clancy (docs\environment-variables.md:96): 1 desliga o tearing; 0 (ou sem valor) deixa como esta.
if ($opt['no_tearing'] -eq '1') { $env:LARP_NO_TEARING = '1' }
# $env:LARP_HDR = '1'

# VT: as variaveis do usuario voltam por cima dos padroes acima.
foreach ($k in $userLarp.Keys) { Set-Item "env:$k" $userLarp[$k] }

$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'play.log'
# v4.0: guarda os 3 ultimos logs (play-anterior-1.log e o mais novo): abrir o jogo de novo apagava o log da queda
if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).Length -gt 0) {
    try {
        foreach ($i in 2, 1) { $a = Join-Path $logs "play-anterior-$i.log"; if (Test-Path -LiteralPath $a) { Move-Item -LiteralPath $a (Join-Path $logs "play-anterior-$($i + 1).log") -Force } }
        Move-Item -LiteralPath $log (Join-Path $logs 'play-anterior-1.log') -Force
    } catch { }
}
# v4.0: os nucleos com os nomes antigos (ate a v3.9) saem quando o novo ja esta no lugar
foreach ($par in @('vodka.exe', 'lvdknvidia.exe'), @('vodka-gtx16.exe', 'lvdkgtx.exe'), @('larp-amd\larp.exe', 'larp-amd\lvdkamd.exe')) {
    if (Test-Path (Join-Path $bin $par[1])) { Remove-Item -LiteralPath (Join-Path $bin $par[0]) -Force -ErrorAction SilentlyContinue }
}
Set-Location $here
$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
if ($opt['stream_budget'] -ne 'default') { $args_ += @('--stream-budget', $opt['stream_budget']) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }
Write-Host "placa: $($placa.Name) -> nucleo $core"
Write-Host "game: $title, as an Xbox Series $(if ($SeriesS) { 'S' } else { 'X' })"
Write-Host "options.ini: $($opt['frame_rate']) frames a second, stream budget $($opt['stream_budget'])$streamAuto"
Write-Host "log:  $log"
$p = Start-Process -FilePath (Join-Path $bin $core) -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
# VT (P1-5): CPU de 4 nucleos e o gargalo desta maquina - prioridade High reduz engasgo do jogo
# (docs\PERFIL-RX7600-i3-9100F.md: "Prioridade High no processo" entre o que ajuda). Falha nao derruba a abertura.
try { $p.PriorityClass = 'High' } catch { Write-Host "prioridade High indisponivel: $($_.Exception.Message)" -ForegroundColor Yellow }
$inicio = Get-Date
# v4.0: tempo de jogo e conquistas. Guarda a cada minuto (se o PC desligar, perde no maximo 1). Um erro aqui nunca atrapalha o jogo.
$contado = 0; $fim = $false
while (-not $fim) {
    $fim = $p.WaitForExit(60000)
    $sessao = [int]((Get-Date) - $inicio).TotalSeconds
    if ($sessao -lt 60 -or $sessao -le $contado) { continue }
    try {
        if ($contado -eq 0) { . (Join-Path $bin 'conquistas.ps1'); $marcas = @(Get-LvdkMarcas) }
        Add-LvdkTempo $sessao ($sessao - $contado) ($contado -eq 0) ($env:STIVENLVDK_MODMENU -eq '1') (Get-Date) @($marcas)
        $contado = $sessao
    } catch { }
}
$p.WaitForExit()
Get-Content "$log.err" | Add-Content $log
Remove-Item -LiteralPath "$log.err"
Add-Content $log "stivenlvdk: memoria das texturas = $($opt['stream_budget'])$streamAuto"   # para o suporte
if ($trueKeys) { Add-Content $log "stivenlvdk: $trueKeys" }   # para o suporte
Write-Host "exit $($p.ExitCode)"
# v4.0: fechou com erro logo ao abrir: sem a janela preta, o jogador nao veria nada
if ($p.ExitCode -ne 0 -and ((Get-Date) - $inicio).TotalSeconds -lt 60) {
    Show-Aviso "O jogo fechou logo ao abrir (código $($p.ExitCode)).`n`nO motivo está no arquivo:`n$log`n`nEnvie esse arquivo no suporte do Discord."
}
exit $p.ExitCode
