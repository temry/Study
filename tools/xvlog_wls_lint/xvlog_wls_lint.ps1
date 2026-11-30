# Wrapper for Vivado xvlog: drop lint_gen entry when it matches the file being linted.
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]] $Passthrough
)

function Find-XvlogExe {
    if ($env:XILINX_VIVADO) {
        foreach ($name in @("xvlog.bat", "xvlog.exe", "xvlog")) {
            $cand = Join-Path $env:XILINX_VIVADO "bin\$name"
            if (Test-Path -LiteralPath $cand) { return $cand }
        }
    }
    if ($env:XILINX_VITIS) {
        $vivado = Join-Path (Split-Path $env:XILINX_VITIS -Parent) "Vivado"
        foreach ($name in @("xvlog.bat", "xvlog.exe", "xvlog")) {
            $cand = Join-Path $vivado "bin\$name"
            if (Test-Path -LiteralPath $cand) { return $cand }
        }
    }
    $cmd = Get-Command xvlog -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($root in @(
            "E:\S_AMDDesignTools",
            "C:\Xilinx",
            "D:\Xilinx",
            "E:\Xilinx",
            "C:\tools\Xilinx",
            "D:\tools\Xilinx"
        )) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        foreach ($name in @("xvlog.bat", "xvlog.exe")) {
            $hit = Get-ChildItem -LiteralPath $root -Filter $name -Recurse -Depth 6 -ErrorAction SilentlyContinue |
                Select-Object -First 1 -ExpandProperty FullName
            if ($hit) { return $hit }
        }
    }
    return $null
}

function Resolve-XvlogLauncher {
    param([string] $PinOrPath)
    if (-not $PinOrPath) { return $null }
    $p = $PinOrPath.Trim()
    if (Test-Path -LiteralPath $p -PathType Container) {
        foreach ($name in @("xvlog.bat", "xvlog.exe", "xvlog")) {
            $cand = Join-Path $p $name
            if (Test-Path -LiteralPath $cand) { return $cand }
        }
        return $null
    }
    if (Test-Path -LiteralPath $p) { return $p }
    return $null
}

function Invoke-VivadoXvlog {
    param([string] $Launcher, [string[]] $Args)
    $binDir = Split-Path $Launcher -Parent
    $vivadoRoot = Split-Path $binDir -Parent
    $settings = Join-Path $vivadoRoot "settings64.bat"
    $argQuoted = ($Args | ForEach-Object {
            if ($_ -match '[\s"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ }
        }) -join ' '
    if (Test-Path -LiteralPath $settings) {
        cmd /c "call `"$settings`" >nul 2>&1 && xvlog $argQuoted"
        return $LASTEXITCODE
    }
    & $Launcher @Args
    return $LASTEXITCODE
}

function Get-ActiveSourceFile {
    param([string[]] $Args)
    for ($i = $Args.Length - 1; $i -ge 0; $i--) {
        $a = $Args[$i].Trim('"')
        if ($a -match '\.(sv|svh|v|vhdl)$' -and (Test-Path -LiteralPath $a -ErrorAction SilentlyContinue)) {
            return $a
        }
    }
    return $null
}

function Test-SkipLintGenLine {
    param([string] $Line, [string] $ActiveBase)
    if (-not $ActiveBase) { return $false }
    $leaf = Split-Path -Leaf $Line.Trim()
    return $leaf -match ("_${ActiveBase}\.sv$") -or ($leaf -eq "${ActiveBase}.sv")
}

$xvlogPin = $null
$pinFile = Join-Path $PSScriptRoot "vivado_bin.txt"
if (Test-Path -LiteralPath $pinFile) {
    $xvlogPin = (Get-Content -LiteralPath $pinFile | Where-Object { $_ -and ($_ -notmatch '^\s*#') } | Select-Object -First 1).Trim()
}
$xvlog = Resolve-XvlogLauncher $xvlogPin
if (-not $xvlog) { $xvlog = Find-XvlogExe }
if (-not $xvlog) {
    Write-Error "xvlog not found. Set tools/xvlog_wls_lint/vivado_bin.txt or XILINX_VIVADO."
    exit 1
}

$active = Get-ActiveSourceFile -Args $Passthrough
$activeBase = if ($active) { [System.IO.Path]::GetFileNameWithoutExtension($active) } else { $null }

$outArgs = New-Object System.Collections.Generic.List[string]
$tempFiles = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $Passthrough.Length; $i++) {
    $tok = $Passthrough[$i]
    if ($tok -eq '-f' -and ($i + 1) -lt $Passthrough.Length) {
        $fpath = $Passthrough[$i + 1].Trim('"')
        $usePath = $fpath
        if ($activeBase -and (Test-Path -LiteralPath $fpath)) {
            $filtered = @(Get-Content -LiteralPath $fpath | ForEach-Object {
                    if (Test-SkipLintGenLine -Line $_ -ActiveBase $activeBase) { $null } else { $_ }
                } | Where-Object { $_ -ne $null })
            if ($filtered.Count -lt (Get-Content -LiteralPath $fpath).Count) {
                $tmp = [System.IO.Path]::Combine(
                    [System.IO.Path]::GetTempPath(),
                    ("wls_xvlog_lint_" + [System.Guid]::NewGuid().ToString("N") + ".f")
                )
                $utf8NoBom = New-Object System.Text.UTF8Encoding $false
                [System.IO.File]::WriteAllLines($tmp, $filtered, $utf8NoBom)
                $tempFiles.Add($tmp)
                $usePath = $tmp
            }
        }
        [void]$outArgs.Add('-f')
        [void]$outArgs.Add($usePath)
        $i++
    }
    else {
        [void]$outArgs.Add($tok)
    }
}

$code = Invoke-VivadoXvlog -Launcher $xvlog -Args $outArgs

foreach ($t in $tempFiles) {
    Remove-Item -LiteralPath $t -Force -ErrorAction SilentlyContinue
}

exit $code