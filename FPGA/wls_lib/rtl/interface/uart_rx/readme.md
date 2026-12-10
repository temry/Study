# uart_rx

UART 接收。线先打两拍，下降沿对齐起始位，再按 `OVERSAMPLE` 倍过采样，在每位中点取样。LSB 先入。

## 参数

| 参数 | 默认 | 说明 |
|------|------|------|
| `CLK_HZ` / `BAUD` | 50 MHz / 115200 | 过采样分频 `CLK_HZ/BAUD/OVERSAMPLE` ≥ 1 |
| `DATA_W` | 8 | 数据位（≥ 2） |
| `PARITY` | 0 | 0 无，1 偶，2 奇 |
| `OVERSAMPLE` | 16 | ≥ 3，所以 3 倍和 16 倍都可以 |

## 端口

| 端口 | 说明 |
|------|------|
| `rx` | 串行输入 |
| `rx_data` / `rx_valid` | 收完一帧，`rx_valid` 拉高一拍 |
| `frame_err` | 停止位不是 1 |
| `parity_err` | 校验位不符 |
