# sync_fifo

同时钟域、**等宽** FIFO — 用于学习与面试默写。仅 `rtl/sync_fifo.sv` 单文件，无 pkg / testbench。

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `DATA_W` | 8 | 数据位宽 |
| `DEPTH` | 16 | 深度，**须为 2 的幂** |

## 端口要点

- **空满**：`wr_ptr == rd_ptr` 为空；低位相等且 **MSB 不等** 为满。
- **读（FWFT）**：`!empty` 时 `rd_data` 组合为 `mem[rd_ptr]`；`empty && wr_en` 时旁路 `wr_data`（首字同拍可见）；`rd_en && !empty` 递增 `rd_ptr`。
- **`count`**：`wr_ptr - rd_ptr`（0..DEPTH）。
- **`overflow`**：满时仍 `wr_en` 打一拍。

## 编译

`wls_flists/wls_lib_rtl.f` 中只列出 `rtl/sync_fifo.sv`。