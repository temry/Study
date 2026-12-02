# async_fifo

异步（双时钟）FIFO：写/读独立时钟与复位，指针 Gray 跨域（`gray_sync`），空满在各自时钟域判定。

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `DATA_W` | 8 | 数据位宽 |
| `DEPTH` | 16 | 深度，**2 的幂** |
| `SYNC_STAGES` | `wls_param_pkg::STAGES_DEFAULT` (2) | `gray_sync` 级数 |

## 端口

| 写时钟域 | | 读时钟域 |
|----------|--|----------|
| `wr_clk`, `wr_rst_n` | | `rd_clk`, `rd_rst_n` |
| `wr_en`, `wr_data`, `wr_full`, `wr_overflow` | | `rd_en`, `rd_data`, `rd_empty` |

## 原理（面试要点）

- `wr_ptr` / `rd_ptr` 各 **PTR_W = $clog2(DEPTH)+1** 位；低位寻址 `mem`，MSB 区分满/空（与 `sync_fifo` 相同）。
- 写域 `gray_sync(rd_ptr → wr_clk)` 得 `rd_ptr_on_wr` → **`wr_full`**。
- 读域 `gray_sync(wr_ptr → rd_clk)` 得 `wr_ptr_on_rd` → **`rd_empty`**。
- 读数据 **经典寄存读**（`rd_en && !rd_empty` 采样 `mem`）。
- 同步延迟会使 `empty`/`full` **略保守**（短暂多满或少空），不会破坏 CDC 安全。

## 依赖

`wls_param_pkg`, `wls_math_pkg`, `gray_sync`, `sync_stage`

## 编译

见 `wls_flists/wls_lib_rtl.f`。