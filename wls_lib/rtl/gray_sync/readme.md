# gray_sync

**多比特跨时钟域**传递缓慢变化的计数/指针类数据：源域对 Binary 打一拍 → 转 **Gray** → 各位独立 **2/3 级同步** → 目标域 **Gray2Bin** 输出。

适用场景与异步 FIFO 指针 CDC 同类：**相邻有效值之间 Gray 只差 1 bit**（典型为每次只 ±1）。

---

## 目录

| 子目录 | 内容 |
|--------|------|
| `pkg/` | `gray_sync_pkg.sv` |
| `rtl/` | `gray_sync.sv` |
| `tbc/` | `gray_sync_tb.sv` |

---

## 端口

| 端口 | 说明 |
|------|------|
| `src_clk` / `src_rst_n` | 源时钟域 |
| `src_bin_i[WIDTH-1:0]` | 源域二进制（在 `src_clk` 上采样） |
| `dst_clk` / `dst_rst_n` | 目标时钟域 |
| `dst_bin_o[WIDTH-1:0]` | 目标域二进制（组合 `gray2bin`，相对 Gray 同步链有组合延迟） |

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `WIDTH` | 4 | 位宽，`>= 2` |
| `DEST_SYNC_STAGES` | 2 | 每 bit Gray 同步级数，`2` 或 `3` |

---

## 约束（重要）

- **不要**把 Gray 同步当成任意总线 CDC：若 `src_bin_i` 在一次更新里跳变多个 bit（Gray 同时多位变化），目的域可能采到非法中间态。
- 安全用法：**计数器 / 指针** 等每拍最多变化 ±1，或长时间保持稳定后再跳变。
- 输出 `dst_bin_o` 相对 `src_bin_i` 有 **多拍 CDC 延迟**（每 bit 2/3 级 + `src_bin` 寄存）。

编解码：`wls_lib/pkg/wls_gray_pkg.sv`（`bin2gray` / `gray2bin(gray, w)`，`WLS_GRAY_MAX_W=32`）。独立 `bin2gray` / `gray2bin` 模块可再包一层。

---

## 依赖

`sync_2stage` / `sync_3stage` 须在 `gray_sync` 之前编译（见 `wls_flists/wls_lib_rtl.f`）。