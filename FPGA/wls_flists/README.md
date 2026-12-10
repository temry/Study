# wls_flists — 唯一 filelist 目录

所有 **Vivado 用的 `.f`** 只放在这里；与 **Cursor xvlog** 的关系见下表。

| 文件 | 用途 |
|------|------|
| `wls_pkg.f` | 仅库级 package（Vivado） |
| `wls_lib_rtl.f` | package + 综合 RTL（Vivado） |
| `wls_sim.f` | 仿真：package + `wls_sim_pkg` + RTL + `tbc` |

路径均相对于 **`wls_flists/`**。在 Vivado 里可先 `cd` 到本目录再 `read_verilog -sv -f ...`。

## Cursor / Verilog-HDL（xvlog）

扩展 1.29 在**临时目录**里跑 xvlog，**不能**用本目录相对路径的 `-f`（会找不到 `../wls_lib/...`）。

因此 Cursor lint 使用 **`wls_xvlog_lint.f`**（绝对路径，由脚本生成）+ **仓库根** `Study/.vscode/settings.json`：

- `verilog.linting.xvlog.arguments` = `-f C:/Users/.../Study/FPGA/wls_flists/wls_xvlog_lint.f`（扩展**不会**展开 `${workspaceFolder}`，必须写绝对路径或跑脚本后改 settings）。
- 当前打开的 `.sv` 会**自动追加**在命令末尾。

**工作区**：用 Cursor 打开 **`Study`**（Git 根），不要只打开 `FPGA` 子文件夹，否则读不到根目录 `.vscode`。

**首次 / 新增 package 后**：

```powershell
# 在 Study/ 下
.\FPGA\wls_flists\sync_xvlog_lint.ps1
```

然后 **重载窗口**，再 **Verilog: Rerun lint tool**。

**新增全局 package**（几乎全体 IP 共用）：`wls_pkg.f` + `sync_xvlog_lint.ps1` 的 `$globalPkg`。

**新增 IP 局部 package**：写入 `rtl/<分类>/<ip>/pkg/`，并加入 `wls_lib_rtl.f` 与 `sync_xvlog_lint.ps1` 的 `$ipPkg`。

**新增 RTL / tb**：只改 `wls_lib_rtl.f` 或 `wls_sim.f`；lint 会带上你正在编辑的那个源文件。

保存或执行 **Verilog: Rerun lint tool**；可用 **Verilog: Doctor** 确认 `xvlog` 路径。

### `wls_lib/pkg/*.sv` 第一行就红线？

扩展会把**当前文件**追加在 `xvlog` 命令末尾。若 `wls_xvlog_lint.f` 里又列了同一份 `wls_param_pkg.sv`，会编两次，`ifndef` 跳过正文 → **假报错**。

`sync_xvlog_lint.ps1` 现在只把 **`lint_gen/` 里的副本**写进 `wls_xvlog_lint.f`（真源仍在 `wls_lib/`）。编辑 RTL 时用副本提供 `import`；编辑某个 pkg 时，`tools/xvlog_wls_lint/xvlog.cmd` 会**自动从 -f 里去掉对应的 lint_gen 行**，避免 `package ...` 重复（黄线/红线）。改 pkg 后记得重跑脚本，再 **Verilog: Rerun lint tool**。

`Study/.vscode/settings.json` 里 **`verilog.linting.path`** 指向上述目录（让扩展调用包装后的 `xvlog.cmd`，而不是系统 PATH 里的裸 `xvlog`）。

本机 Vivado 若不在默认搜索路径：复制 `tools/xvlog_wls_lint/vivado_bin.txt.example` → `vivado_bin.txt`，写入 **`.../Vivado/bin` 目录**（AMD 安装常无 `xvlog.exe`，只有 `xvlog.bat`）。改完后 **重载窗口** + **Rerun lint tool**。

## 为什么改 pkg 后 RTL 红线要关开文件才变？

Verilog-HDL 的 xvlog **只对「当前被打开 / 被保存」的那个 `.sv`」** 重跑 lint，**不会**因为你改了 `wls_lib/pkg/*.sv` 就自动重检已打开的 RTL。

| 你的操作 | 会发生什么 |
|----------|------------|
| 保存 / 打开 `async_rst_sync_release.sv` | 会 lint（带 `wls_xvlog_lint.f`） |
| 只改并保存某全局 `wls_lib/pkg/*.sv` | **只** lint 这个 pkg，RTL 上的旧诊断会留着 |
| 关掉再打开 RTL | 触发 `onDidOpen` → 才更新 RTL 诊断 |

**不必关开文件**，任选其一：

1. 改完 pkg 后，切到 RTL 标签 → **Ctrl+Alt+L**（已绑定 **Verilog: Rerun lint tool**）
2. 命令面板：**Verilog: Rerun lint tool**
3. 在 RTL 里随便改一个字符再 **Ctrl+S**（触发保存 lint）

这是扩展 1.29 的固定行为，不是 filelist 配错了。

## Vivado 示例

```tcl
# 在 Tcl 里先切到 filelist 目录
cd C:/Users/.../Study/FPGA/wls_flists
read_verilog -sv -f wls_lib_rtl.f
# 仿真
read_verilog -sv -f wls_sim.f
```

## 新增 IP checklist

1. `wls_lib_rtl.f` — 增加 `../wls_lib/rtl/<分类>/<ip>/rtl/<file>.sv`
2. `wls_sim.f` — 若有 tb，增加对应 `tbc/*.sv`
3. 新 package — `wls_pkg.f` + `sync_xvlog_lint.ps1` + 仓库根 `Study/.vscode/settings.json` 的 `arguments`（若绝对路径变）