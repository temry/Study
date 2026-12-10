# async_rst_sync_release

异步复位、同步释放（Reset Synchronizer）：`async_rst_n` **可随时异步拉低**；**撤销复位**时经 `clk` 域内多级触发器同步后再驱动 `sync_rst_n`，减轻释放边沿上的亚稳态风险。

参考：Xilinx WP309 *Asynchronous Reset Synchronizer*。

---

## 本 IP 目录

| 子目录 | 本 IP 内容 |
|--------|------------|
| `pkg/` | `async_rst_sync_release_pkg.sv`（仅本 IP 的 STAGES 缺省） |
| `rtl/` | `async_rst_sync_release.sv` |
| `tbc/` | `async_rst_sync_release_tb.sv` |

---

## 依赖（编译顺序）

| 顺序 | 文件 |
|------|------|
| 1 | `wls_lib/pkg/wls_types_pkg.sv`（若将来本 IP 不用可删此项） |
| 2 | `pkg/async_rst_sync_release_pkg.sv` |
| 3 | `rtl/async_rst_sync_release.sv` |
| 4 | 仿真 | `wls_lib/pkg/wls_sim_pkg.sv` + `tbc/*.sv` |

RTL：`import async_rst_sync_release_pkg::*;`

---

## 接口

### 端口

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 目标时钟 |
| `async_rst_n` | input | 异步复位，**低有效** |
| `sync_rst_n` | output | 同步释放后复位，**低有效** |

### 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `STAGES` | `STAGES_DEFAULT`（2） | 同步级数；`< STAGES_MIN` 时 **static_assert** 失败 |

更高 MTBF 可例化 `.STAGES(async_rst_sync_release_pkg::STAGES_HIGH_MTBF)`（3）。

---

## 行为说明

1. **拉低复位**：`async_rst_n = 0` 时各级异步清零，`sync_rst_n` 尽快为 0。
2. **释放复位**：`async_rst_n` 由 0→1 后，在 `posedge clk` 下逐级释放；约 **STAGES 个时钟周期**后 `sync_rst_n` 稳定为 1。
3. **非法 STAGES**：elaborate 阶段报错，不静默改级数。

---

## 例化

```systemverilog
import async_rst_sync_release_pkg::*;

async_rst_sync_release #(
    .STAGES (STAGES_DEFAULT)
) u_sync_rst (
    .clk         (sys_clk),
    .async_rst_n (board_rst_n),
    .sync_rst_n  (sys_rst_n)
);
```

---

## 仿真

`tbc/async_rst_sync_release_tb.sv`；filelist 见 `wls_flists/wls_sim.f`。