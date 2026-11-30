# sync_2stage

单比特信号进入 **目标时钟域** 时的 **2 级触发器同步器**，减轻亚稳态传播（输出 `sync_o` 相对 `async_i` 通常有 **2 个 `clk` 周期** 延迟）。

仅做 **dst 域采样**，不包含源域 clock；源信号允许相对 `clk` 异步变化。

---

## 目录

| 子目录 | 内容 |
|--------|------|
| `pkg/` | `sync_2stage_pkg.sv`（`STAGES=2`、延迟说明） |
| `rtl/` | `sync_2stage.sv` |
| `tbc/` | `sync_2stage_tb.sv` |
| `doc/` | `电路图.jpg`（可选示意） |

---

## 端口

| 端口 | 说明 |
|------|------|
| `clk` | 目标时钟域 |
| `rst_n` | 同步复位，低有效（两级 FF 清零） |
| `async_i` | 待同步单比特（对 `clk` 异步） |
| `sync_o` | 同步后输出 |

---

## 注意

- 不能用于 **单周期窄脉冲**（脉宽 < 目标域周期），需用 `pulse_sync` 等。
- 多比特总线请用 Gray / FIFO 等，勿复制多个 `sync_2stage` 当总线 CDC。

## 编译顺序

见 `wls_flists/wls_lib_rtl.f`；本 IP 局部 pkg → rtl。