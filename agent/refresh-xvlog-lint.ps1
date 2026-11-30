# 从仓库根调用：更新 FPGA/wls_flists/wls_xvlog_lint.f
$script = Join-Path $PSScriptRoot "..\FPGA\wls_flists\sync_xvlog_lint.ps1"
if (-not (Test-Path $script)) {
    Write-Error "Missing: $script"
    exit 1
}
& $script
Write-Host "If Study/.vscode/settings.json -f path moved, update verilog.linting.xvlog.arguments and reload window."