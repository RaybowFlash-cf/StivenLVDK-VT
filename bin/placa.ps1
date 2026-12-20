# ETAPA 81: descobre a placa de video. NVIDIA -> VODKA, AMD -> Larp. Usado pelo launcher.ps1 e pelo launch.ps1.
# Vale o codigo do fabricante gravado no hardware (PCI VEN_10DE = NVIDIA, VEN_1002 = AMD, VEN_8086 = Intel), nao o nome.

function Get-GpuList {
    # so as placas presentes e ativas; 22 = desativada no Gerenciador de Dispositivos
    $list = @()
    try {
        $list = @(Get-CimInstance Win32_VideoController -ErrorAction Stop |
            Where-Object { $_.PNPDeviceID -like 'PCI\VEN_*' -and $_.ConfigManagerErrorCode -ne 22 } |
            ForEach-Object { [pscustomobject]@{ Name = [string]$_.Name; Id = [string]$_.PNPDeviceID } })
    } catch { }
    if ($list.Count) { return $list }
    # reserva: o WMI do Windows pode estar quebrado; pergunta direto ao user32
    try {
        if (-not ('StivenPlaca' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class StivenPlaca {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct DD {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Device;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Name;
        public int Flags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Id;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Key; }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevicesW(string dev, uint i, ref DD d, uint flags);
    public static string[] List() {
        var l = new List<string>();
        for (uint i = 0; ; i++) {
            DD d = new DD(); d.cb = Marshal.SizeOf(typeof(DD));
            if (!EnumDisplayDevicesW(null, i, ref d, 0)) break;
            string s = d.Name + "|" + d.Id;
            if (d.Id.StartsWith("PCI\\VEN_", StringComparison.OrdinalIgnoreCase) && !l.Contains(s)) l.Add(s);
        }
        return l.ToArray();
    }
}
'@
        }
        $list = @([StivenPlaca]::List() | ForEach-Object { $n, $i = $_ -split '\|', 2; [pscustomobject]@{ Name = $n; Id = $i } })
    } catch { }
    $list
}

function Select-Gpu($list) {
    # devolve a placa que vai rodar o jogo: Vendor = nvidia | amd | intel | '' (nao descobriu), Name = nome dela
    $of = { param($ven) @($list | Where-Object { $_ -and $_.Id -match "VEN_$ven" }) }
    $nv = & $of '10DE'; $amd = & $of '1002'; $intel = & $of '8086'
    $rx = @($amd | Where-Object { $_.Name -match '\bRX\s*(Vega|\d{3,4})' })       # Radeon RX = placa separada
    $rtx = @($nv | Where-Object { $_.Name -match 'RTX' })
    $arc = @($intel | Where-Object { $_.Name -match '\bArc\b.*\b[AB]\d{3}' })      # Arc A770, B580...
    $vendor, $pick = if ($rtx) { 'nvidia', $rtx }
        elseif ($nv -and -not $rx) { 'nvidia', $nv }      # inclui notebook com AMD integrada + NVIDIA
        elseif ($rx) { 'amd', $rx }                       # inclui PC com Radeon RX e uma NVIDIA antiga
        elseif ($arc) { 'intel', $arc }                   # Arc + video integrado do Ryzen: quem joga e a Arc
        elseif ($amd) { 'amd', $amd }
        elseif ($intel) { 'intel', $intel }
        else { '', @() }
    @{ Vendor = $vendor; Name = (@($pick | ForEach-Object { $_.Name } | Select-Object -Unique) -join ' / ') }
}

# VT (vodka-rdna hardware.rs:223-272): a versao do Adrenalin vem do RadeonSoftwareVersion gravado
# na subchave da placa em HKLM\...\Class\{4d36e968...} (a mesma que tem o DriverDesc), com reserva
# em HKLM\SOFTWARE\AMD\CN. Leitura de registro apenas; nada e alterado.
function ConvertTo-DrVersion([string]$raw) {
    $m = [regex]::Match(([string]$raw).Trim(), '^(\d+)\.(\d+)(?:\.(\d+))?')
    if (-not $m.Success) { return $null }
    $p3 = if ($m.Groups[3].Success) { [int]$m.Groups[3].Value } else { 0 }
    [version]"$($m.Groups[1].Value).$($m.Groups[2].Value).$p3"
}

function Get-AdrenalinVersion([string]$gpuName) {
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
    $best = $null; $matched = $null
    foreach ($key in @(Get-ChildItem $base -ErrorAction SilentlyContinue)) {
        $p = Get-ItemProperty $key.PSPath -ErrorAction SilentlyContinue
        if (-not $p -or -not $p.RadeonSoftwareVersion) { continue }
        $v = ConvertTo-DrVersion $p.RadeonSoftwareVersion
        if (-not $v) { continue }
        if ($gpuName -and $p.DriverDesc -eq $gpuName -and (-not $matched -or $v -gt $matched.Version)) {
            $matched = @{ Version = $v; Text = [string]$p.RadeonSoftwareVersion }
        }
        if (-not $best -or $v -gt $best.Version) { $best = @{ Version = $v; Text = [string]$p.RadeonSoftwareVersion } }
    }
    $pick = if ($matched) { $matched } elseif ($best) { $best } else {
        $raw = (Get-ItemProperty 'HKLM:\SOFTWARE\AMD\CN' -Name RadeonSoftwareVersion -ErrorAction SilentlyContinue).RadeonSoftwareVersion
        if ($raw) { @{ Version = (ConvertTo-DrVersion $raw); Text = [string]$raw } } else { $null }
    }
    if ($pick -and $pick.Version) { $pick.Text } else { $null }
}

# VT (vodka-rdna presets.rs:13-15): minimo verificado 26.11.2. Devolve o texto do aviso quando o
# driver e anterior, ou $null quando esta ok / nao deu para ler. Nunca bloqueia o JOGAR.
function Test-AdrenalinDriver([string]$version) {
    $min = '26.11.2'
    $have = ConvertTo-DrVersion $version
    if (-not $have) { return $null }
    if ($have -ge (ConvertTo-DrVersion $min)) { return $null }
    "O driver AMD Adrenalin instalado e o $version, anterior ao $min verificado com este nucleo. Atualize o Adrenalin pelo site da AMD. O jogo abre igual: isto e so um aviso."
}

# VT (vodka-rdna vram-model.json, presets.rs:57-74): VRAM da placa em GiB, para o modelo "Trim to fit".
# O AdapterRAM do WMI satura em 4 GB; o tamanho real esta em HardwareInformation.qwMemorySize, na
# mesma subchave de registro da placa. Sem isso, cai no AdapterRAM (aproximado).
function Get-GpuVramGb([string]$gpuName) {
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
    try {
        foreach ($key in @(Get-ChildItem $base -ErrorAction SilentlyContinue)) {
            $p = Get-ItemProperty $key.PSPath -ErrorAction SilentlyContinue
            if (-not $p -or -not $p.DriverDesc) { continue }
            if ($gpuName -and $p.DriverDesc -ne $gpuName) { continue }
            $bytes = [int64]$p.'HardwareInformation.qwMemorySize'
            if ($bytes -gt 0) { return [math]::Round($bytes / 1GB, 1) }
        }
        $cim = Get-CimInstance Win32_VideoController -ErrorAction Stop |
            Where-Object { ($gpuName -and $_.Name -eq $gpuName) -or (-not $gpuName) } | Select-Object -First 1
        if ($cim -and $cim.AdapterRAM -gt 0) { return [math]::Round([int64]$cim.AdapterRAM / 1GB, 1) }
    } catch { }
    return 0
}
