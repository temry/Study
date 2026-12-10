# Generate wls_xvlog_lint.f (absolute paths for Verilog-HDL xvlog).
# Lint copies live under lint_gen/ so the open .sv is not listed twice in -f.
# After changing any pkg under wls_lib, rerun this script (or refresh-xvlog-lint.ps1).
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$out  = Join-Path $PSScriptRoot "wls_xvlog_lint.f"
$lintDir = Join-Path $PSScriptRoot "lint_gen"
$globalPkg = @(
    "wls_lib/pkg/wls_types_pkg.sv"
    "wls_lib/pkg/wls_param_pkg.sv"
    "wls_lib/pkg/wls_math_pkg.sv"
    "wls_lib/pkg/wls_sim_pkg.sv"
)
$ipPkg = @(
    "wls_lib/rtl/cdc_sync/pulse_sync/pkg/pulse_sync_pkg.sv"
    "wls_lib/rtl/cdc_sync/gray_sync/pkg/gray_sync_pkg.sv"
)

function ConvertTo-LintGenPkg {
    param([string]$SrcPath, [string]$DstPath)
    $text = [System.IO.File]::ReadAllText($SrcPath)
  # Drop include guards (second compile of same pkg is avoided; RTL lint uses lint_gen only).
    $lines = $text -split "`r?`n"
    $outLines = New-Object System.Collections.Generic.List[string]
    foreach ($line in $lines) {
        $t = $line.TrimStart()
        if ($t -match '^`ifndef\s') { continue }
        if ($t -match '^`define\s') { continue }
        if ($t -match '^`endif\b') { continue }
        [void]$outLines.Add($line)
    }
    $dstDir = Split-Path -Parent $DstPath
    if (-not (Test-Path $dstDir)) {
        New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
    }
    $header = "// AUTO-GENERATED for xvlog lint only — do not edit. Source: $SrcPath`r`n"
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($DstPath, $header + ($outLines -join "`r`n") + "`r`n", $utf8NoBom)
}

if (-not (Test-Path $lintDir)) {
    New-Item -ItemType Directory -Path $lintDir -Force | Out-Null
}

$lintLines = @()
foreach ($rel in ($globalPkg + $ipPkg)) {
    $src = Join-Path $root $rel
    if (-not (Test-Path $src)) {
        Write-Warning "Missing source (skipped): $src"
        continue
    }
    $dstName = ($rel -replace '[\\/]', '_')
    $dst = Join-Path $lintDir $dstName
    ConvertTo-LintGenPkg -SrcPath $src -DstPath $dst
    $lintLines += (($dst -replace '\\', '/'))
}

$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllLines($out, $lintLines, $utf8NoBom)
Write-Host "Wrote $out ($($lintLines.Count) lint_gen entries)"