# pulse_sync

将 **源时钟域** 的单拍事件（`pulse_i`）同步到 **目标时钟域**，在 `pulse_o` 上产生 **单周期脉冲**。

实现：**源域上升沿检测 → toggle 翻转（事件握手状态）→ 目标域 `sync_2stage`/`sync_3stage` → XOR 边沿检测**。

---

## 目录

| 子目录 | 内容 |
|--------|------|
| `pkg/` | `pulse_sync_pkg.sv` |
| `rtl/` | `pulse_sync.sv` |
| `tbc/` | `pulse_sync_tb.sv` |

---

## 端口

| 端口 | 说明 |
|------|------|
| `src_clk` / `src_rst_n` | 源时钟域 |
| `pulse_i` | 源域请求脉冲（对本模块以 **上升沿** 触发一次事件；可单周期拉高） |
| `dst_clk` / `dst_rst_n` | 目标时钟域 |
| `pulse_o` | 目标域单周期脉冲（与 `dst_clk` 同步，高电平 1 拍） |

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `DEST_SYNC_STAGES` | `2` | 目标域 toggle 同步级数，仅 `2` 或 `3`（内部例化 `sync_2stage` / `sync_3stage`） |

---

## 时序 / CDC 约束

- 两次 `pulse_i` 事件之间，建议在源域至少间隔 **`MIN_SRC_EVENT_GAP_CYCLES`（pkg 中 = 4）** 个 `src_clk`，以便上一 toggle 已被目标域采样；更保守可取 `2 × max(T_src, T_dst)` 量级。
- `pulse_i` 脉宽 **不能** 小于 `src_clk` 周期；极窄异步毛刺请先滤除。
- 本模块 **无** `pulse_o` 回传应答；若需严格背压，请在系统层增加 busy/ack 逻辑。

---

## 依赖

编译顺序（见 `wls_flists/wls_lib_rtl.f`）：

1. `sync_2stage`、`sync_3stage`（子模块）
2. `pulse_sync` pkg → rtl

---

## 编译顺序

`import pulse_sync_pkg::*;`；子模块无需手动例化。