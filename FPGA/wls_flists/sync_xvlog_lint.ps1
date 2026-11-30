# 生成 wls_xvlog_lint.f（绝对路径，供 Verilog-HDL xvlog）
# 新增 IP：在 $ipPkg 中追加该 IP 的 pkg/*.sv
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$out  = Join-Path $PSScriptRoot "wls_xvlog_lint.f"
$lines = @()
$globalPkg = @(
    "wls_lib/pkg/wls_types_pkg.sv"
    "wls_lib/pkg/wls_gray_pkg.sv"
    "wls_lib/pkg/wls_sim_pkg.sv"
)
$ipPkg = @(
    "wls_lib/rtl/async_rst_sync_release/pkg/async_rst_sync_release_pkg.sv"
    "wls_lib/rtl/sync_2stage/pkg/sync_2stage_pkg.sv"
    "wls_lib/rtl/sync_3stage/pkg/sync_3stage_pkg.sv"
    "wls_lib/rtl/pulse_sync/pkg/pulse_sync_pkg.sv"
    "wls_lib/rtl/gray_sync/pkg/gray_sync_pkg.sv"
    "wls_lib/rtl/sync_fifo/pkg/sync_fifo_pkg.sv"
)
foreach ($rel in ($globalPkg + $ipPkg)) {
    $abs = (Join-Path $root $rel) -replace '\\', '/'
    $lines += $abs
}
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllLines($out, $lines, $utf8NoBom)
Write-Host "Wrote $out"