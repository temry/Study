# par2ser

`load` 拉高一拍装载并行数据（`busy` 置位），随后每拍从最高位移出 1 bit 到 `ser_out`，`WIDTH` 拍后输出完毕、`busy` 清零；`busy` 期间不接受新装载。

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `WIDTH` | 8 | 并行位宽（≥ 2） |

## 端口

| 端口 | 说明 |
|------|------|
| `clk` / `rst_n` | 时钟 / 复位（低有效） |
| `load` | 装载脉冲（`busy=0` 时有效） |
| `par_in` | 并行输入 |
| `ser_out` | 串行输出（MSB 先出） |
| `busy` | 忙碌标志（输出期间为 1） |

## 时序

- `load && !busy`：`shift_reg <= par_in`，`busy <= 1`。
- `busy` 期间每拍 `ser_out <= shift_reg[WIDTH-1]`，`shift_reg <= shift_reg << 1`。
- 共 `WIDTH` 拍（含装载拍）输出完毕。
