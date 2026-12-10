# FPGA — WLS SystemVerilog 库

可移植 RTL、仿真与学习文档的根目录（Git 仓库仍在上级 **`Study/`**）。

## 布局

| 目录 | 说明 |
|------|------|
| [`wls_lib/`](./wls_lib/) | `pkg/` 全局 package + `rtl/<分类>/<ip>/` 各 IP |
| [`wls_flists/`](./wls_flists/) | 唯一 filelist 目录；`sync_xvlog_lint.ps1` 生成 xvlog 用绝对路径 |
| [`wls_doc/`](./wls_doc/) | [常用模块](./wls_doc/常用模块.md) 等；对话纪要 → [`agent/对话与项目纪要.md`](../agent/对话与项目纪要.md) |

## 快速命令

```powershell
# 在仓库根 Study/ 下
.\FPGA\wls_flists\sync_xvlog_lint.ps1   # 新增 pkg / 改目录后更新 lint filelist
```

Vivado：先 `cd` 到 `FPGA/wls_flists`，再 `read_verilog -sv -f wls_lib_rtl.f`（见 [wls_flists/README.md](./wls_flists/README.md)）。

Git / 远程：见上级 [`GITHUB_SETUP.md`](../GITHUB_SETUP.md)。