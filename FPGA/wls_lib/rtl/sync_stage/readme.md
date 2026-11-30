# sync_stage

单比特信号在 **目标时钟域** 内经 **N 级触发器链** 同步（默认 **2 级**）。参数 `STAGES` 可配置级数；输出 `sync_o` 相对稳定后的 `async_i` 通常有约 **`STAGES` 个 `clk` 周期** 延迟。

仅做 **目标域采样**，不含源时钟；`async_i` 允许相对 `clk` 异步变化。

---

## 目录

| 子目录 | 内容 |
|--------|------|
| `rtl/` | `sync_3stage.sv`（模块名 **`sync_stage`**，建议后续改名为 `sync_stage.sv`） |
| `pkg/` | 局部 pkg（若有；`STAGES_MIN` / 默认值等） |
| `tbc/` | 仿真 testbench |

---

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `STAGES` | `wls_param_pkg::STAGES_DEFAULT`（2） | 同步 FF 级数，**`>= STAGES_MIN`（2）**（`static_assert`） |

例化示例：

```systemverilog
sync_stage #(.STAGES(2)) u_sync2 (...);
sync_stage #(.STAGES(3)) u_sync3 (...);
```

---

## 端口

| 端口 | 说明 |
|------|------|
| `clk` | 目标时钟域 |
| `rst_n` | 复位，低有效（异步清零整链 FF） |
| `async_i` | 待同步单比特（对 `clk` 异步） |
| `sync_o` | 同步后输出（链末级） |

---

## 与固定 2/3 级模块的关系

| 级数 | 做法 |
|------|------|
| 2 | `sync_stage #(.STAGES(2))`（等价原 `sync_2stage` 功能） |
| 3 | `sync_stage #(.STAGES(3))`（等价原 `sync_3stage` 功能） |
| 更高 | 更快 `clk` 或更高 MTBF 需求时可加大 `STAGES`（面积/延迟随之增加） |

库内 `pulse_sync`、`gray_sync` 等可通过 **`DEST_SYNC_STAGES`** 例化本模块，无需再维护多套 RTL。

---

## 注意

- 不能用于 **单周期窄脉冲**（脉宽 < 目标域周期），请用 `pulse_sync` 等。
- **多比特** 慢变量可用 `gray_sync`；勿把多个 `sync_stage` 拼成任意总线 CDC。
- `rst_n` 为 **异步复位** 时，顶层宜 **同步释放**（见 `async_rst_sync_release`）后再驱动下游逻辑。

---

## 编译

见 `wls_flists/wls_lib_rtl.f`；列入本 IP 的 `rtl/*.sv` 及局部 `pkg/*.sv`（若有）。