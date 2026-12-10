# wls_lib — 可移植 RTL 库

## 顶层布局

| 路径 | 内容 |
|------|------|
| `pkg/` | **全库共享** package（`wls_types_pkg`、`wls_gray_pkg` 的 bin2gray/gray2bin 等） |
| `rtl/<分类>/<ip名>/` | 单 IP：`pkg/`（仅本 IP）、`rtl/`、`tbc/`；需要时再加 `doc/`、`ifc/`、`drv/` |

分类（对应 [`wls_doc/常用模块.md`](../wls_doc/常用模块.md) 第一梯队）：`cdc_sync`（CDC / 同步）、`fifo_storage`（FIFO & 存储）、`clk_rst`（时钟 / 分频 / 复位辅助）、`fsm_basic`（FSM & 基础逻辑）、`ser_par_op`（串并 & 算子）、`interface`（接口协议）、`axi_bus`（AXI 总线）。

**约定**：只有本模块用的常数 / enum → `rtl/<分类>/<ip>/pkg/`；两个以上无关 IP 都会用时才提升到 `wls_lib/pkg/`。

## 已有 IP

| IP | 局部 pkg | RTL | 仿真 |
|----|----------|-----|------|
| `async_rst_sync_release` | `pkg/async_rst_sync_release_pkg.sv` | `rtl/*.sv` | `tbc/*.sv` |
| `sync_2stage` | `pkg/sync_2stage_pkg.sv` | `rtl/*.sv` | `tbc/*.sv` |
| `sync_3stage` | `pkg/sync_3stage_pkg.sv` | `rtl/*.sv` | `tbc/*.sv` |
| `pulse_sync` | `pkg/pulse_sync_pkg.sv` | `rtl/*.sv` | `tbc/*.sv` |
| `gray_sync` | `pkg/gray_sync_pkg.sv` | `rtl/*.sv` | `tbc/*.sv` |
| `sync_fifo` | — | `rtl/sync_fifo.sv`（学习/面试，无 pkg/tb） | — |

## Vivado 添加顺序

1. `pkg/wls_types_pkg.sv`、`wls_gray_pkg.sv`（及以后的其它**全局** pkg）
2. 各 IP：`rtl/<分类>/<ip>/pkg/*.sv`（若有）→ `rtl/<分类>/<ip>/rtl/*.sv`
3. 仿真：`pkg/wls_sim_pkg.sv` + `tbc/*.sv`

filelist 见 [`wls_flists`](../wls_flists/README.md)。缩进：Tab = 4 空格（仓库根 `Study/.vscode/settings.json`）。