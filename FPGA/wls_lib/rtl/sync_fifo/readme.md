# sync_fifo

**同时钟域** FIFO：单 `clk`，二进制读写指针（多 1 bit 区分空/满），同步 RAM 阵列。

---

## 目录

| 子目录 | 内容 |
|--------|------|
| `pkg/` | `sync_fifo_pkg.sv` |
| `rtl/` | `sync_fifo.sv` |
| `tbc/` | `sync_fifo_tb.sv` |

---

## 端口

| 端口 | 说明 |
|------|------|
| `clk` / `rst_n` | 时钟、复位（低有效） |
| `wr_en` / `wr_data` | 写使能、写数据（`full` 时忽略写） |
| `rd_en` / `rd_data` | 读使能、读数据 |
| `empty` / `full` | 空、满 |
| `almost_full` | `count >= ALMOST_FULL_THRESH`（默认阈值为 `DEPTH-1`） |
| `count` | 当前 FIFO 内字数 `0..DEPTH`（`[$clog2(DEPTH):0]`） |
| `overflow` | 写溢出：`wr_en && full` 时下一拍为高（单周期指示） |

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `DATA_W` | 8 | 数据位宽 |
| `DEPTH` | 16 | 深度，**必须为 2 的幂** |
| `SHOW_AHEAD` | 0 | `0`：读数据在 `rd_en` 成功读时寄存；`1`：FWFT，顶数据组合可见（`!empty` 时） |
| `ALMOST_FULL_THRESH` | `0`（`ALMOST_FULL_AUTO`） | `0` = 自动 `DEPTH-1`；或显式 `[1, DEPTH]` |

---

## 指针 / 空满

- `wr_ptr`、`rd_ptr` 各 `ADDR_W+1` 位（`ADDR_W = $clog2(DEPTH)`），低位寻址 `mem[]`，最高位区分 **满** 与 **空**（指针值相等为空；低位相等、最高位不等为满）。

---

## Show-Ahead

- **`SHOW_AHEAD=0`**：`rd_data` 在 **`rd_en && !empty` 的上升沿** 采样 `mem[rd_ptr]`，经典 **1 拍读延迟**。
- **`SHOW_AHEAD=1`**：`rd_data` 组合等于 `mem[rd_ptr]`；`rd_en` 只在取走当前字时递增 `rd_ptr`。

## 编译

见 `wls_flists/wls_lib_rtl.f`。