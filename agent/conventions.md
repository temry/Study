# Conventions（Agent 改代码前）

## 新增 IP `rtl/<name>/`

最小集（空目录可保留占位，用户曾要求勿删空文件夹概念）：

- `pkg/<name>_pkg.sv` — 仅本 IP 的 parameter / localparam / enum
- `rtl/<name>.sv`
- `tbc/<name>_tb.sv`（有仿真时）
- `readme.md`

可选：`doc/`、`ifc/`（interface）、`drv/`（验证 BFM，非顶层库）

## filelist 三处同步

1. `FPGA/wls_flists/wls_lib_rtl.f` — RTL + 每 IP pkg
2. `FPGA/wls_flists/wls_sim.f` — 加 `tbc`
3. `FPGA/wls_flists/sync_xvlog_lint.ps1` — `$ipPkg`（局部 pkg）；全局 pkg 在 `$globalPkg`

全局 pkg 另改 `wls_pkg.f`。

## 全局 package（当前）

- `wls_types_pkg.sv`
- `wls_gray_pkg.sv`（`bin2gray` / `gray2bin` function，不强制独立 IP）
- `wls_sim_pkg.sv`（仿真）

## RTL 风格（用户问过、已采纳）

- 文件头尾：`default_nettype none` … `default_nettype wire`
- 参数非法：优先 **`static_assert`**，少用静默 clamp
- `static_assert` 消息用 **英文 ASCII**
- `endmodule : module_name` 可用

## 文档

- 人读学习笔记：`FPGA/wls_doc/`
- 模块进度清单：`FPGA/wls_doc/常用模块.md`
- 历史对话摘要：本目录 [`对话与项目纪要.md`](./对话与项目纪要.md)

## `skills.md` / `SystemVerilog.md`

- 只由**用户**编辑；Agent 未经同意不得修改或追加。
- `SystemVerilog.md`：**不要**在每次改 RTL 时自动套用；仅用户明确要求「按 SystemVerilog.md 检查」时读取并逐条核对。