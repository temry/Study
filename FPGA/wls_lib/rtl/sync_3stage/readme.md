# sync_3stage

单比特信号进入 **目标时钟域** 时的 **3 级触发器同步器**，在 2 级基础上多一级采样以提高 **MTBF**（输出 `sync_o` 相对 `async_i` 通常有 **3 个 `clk` 周期** 延迟）。

仅做 **dst 域采样**，不包含源域 clock；源信号允许相对 `clk` 异步变化。

---

## 目录

| 子目录 | 内容 |
|--------|------|
| `pkg/` | `sync_3stage_pkg.sv`（`STAGES=3`、延迟说明） |
| `rtl/` | `sync_3stage.sv` |
| `tbc/` | `sync_3stage_tb.sv` |

---

## 端口

| 端口 | 说明 |
|------|------|
| `clk` | 目标时钟域 |
| `rst_n` | 同步复位，低有效（三级 FF 清零） |
| `async_i` | 待同步单比特（对 `clk` 异步） |
| `sync_o` | 同步后输出 |

---

## 与 sync_2stage 选型

| 模块 | 级数 | 延迟 | 典型用途 |
|------|------|------|----------|
| `sync_2stage` | 2 | 2 clk | 一般速度、面积更小 |
| `sync_3stage` | 3 | 3 clk | 更快时钟或更高可靠性要求 |

---

## 注意

- 不能用于 **单周期窄脉冲**（脉宽 < 目标域周期），需用 `pulse_sync` 等。
- 多比特总线请用 Gray / FIFO 等，勿复制多个 `sync_3stage` 当总线 CDC。

## 编译顺序

见 `wls_flists/wls_lib_rtl.f`；本 IP 局部 pkg → rtl。