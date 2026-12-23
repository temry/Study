# UART 接收

*uart_rx*

---

## 模块简述

rx 先打两拍。看到下降沿就进入起始位，在位中点确认仍为 0，否则当成毛刺回到空闲。数据位同样在中点采样，LSB 先进移位寄存器。停止位不是 1 则 frame_err，校验不符则 parity_err。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `CLK_HZ` | int | 系统时钟频率，默认 50_000_000 |
| `BAUD` | int | 波特率，默认 115200 |
| `DATA_W` | int | 数据位数，默认 8 |
| `PARITY` | int | 0 无校验，1 偶校验，2 奇校验 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 系统时钟 |
| `rst_n` | input | 复位，**低有效** |
| `rx` | input | 串行输入 |
| `rx_data` | output | 收到的一字节 |
| `rx_valid` | output | 一帧接收完成，高一拍 |
| `frame_err` | output | 停止位不是 1 |
| `parity_err` | output | 校验不符 |

## 原理介绍

每位占 CLK_HZ/BAUD 个系统时钟（50 MHz / 115200 ≈ 434 拍）。看到下降沿后从 0 开始计数，数到半位 MID = BAUD_DIV/2 时采样一次，数满一位（BAUD_DIV 拍）清零并切到下一位，只用一个分频计数器，不需要过采样。PARITY=0 无校验，1 偶校验，2 奇校验。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// uart_rx — UART 接收（直接数系统时钟，每位中点采样。LSB 先入）
// PARITY：0 无校验，1 偶校验，2 奇校验。
// -----------------------------------------------------------------------------
module uart_rx #(
        parameter int CLK_HZ = 50_000_000,
        parameter int BAUD   = 115200,
        parameter int DATA_W = 8,
        parameter int PARITY = 0
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic                  rx,
        output logic [DATA_W-1:0]     rx_data,
        output logic                  rx_valid,
        output logic                  frame_err,
        output logic                  parity_err
    );
    `default_nettype none

    localparam int BAUD_DIV = CLK_HZ / BAUD;   // 每位系统时钟数
    localparam int DIV_W    = $clog2(BAUD_DIV);
    localparam int MID      = BAUD_DIV / 2;    // 位中点

    static_assert (DATA_W >= 2, "uart_rx: DATA_W must be >= 2");
    static_assert (PARITY >= 0 && PARITY <= 2, "uart_rx: PARITY must be 0, 1, or 2");
    static_assert (BAUD_DIV >= 4, "uart_rx: CLK_HZ/BAUD must be >= 4");

    typedef enum logic [2:0] {
        ST_IDLE, ST_START, ST_DATA, ST_PAR, ST_STOP
    } state_t;

    state_t                  state;
    logic                    rx_meta;
    logic                    rx_sync;
    logic                    rx_d;
    logic [DIV_W-1:0]        div_cnt;
    logic [DATA_W-1:0]       sh;
    logic [$clog2(DATA_W):0] bit_i;
    logic                    par_bit;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_meta    <= 1'b1;
            rx_sync    <= 1'b1;
            rx_d       <= 1'b1;
            state      <= ST_IDLE;
            div_cnt    <= '0;
            sh         <= '0;
            bit_i      <= '0;
            par_bit    <= 1'b0;
            rx_data    <= '0;
            rx_valid   <= 1'b0;
            frame_err  <= 1'b0;
            parity_err <= 1'b0;
        end
        else begin
            rx_meta  <= rx;
            rx_sync  <= rx_meta;
            rx_d     <= rx_sync;
            rx_valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    div_cnt <= '0;
                    if (rx_d && !rx_sync) begin
                        frame_err  <= 1'b0;
                        parity_err <= 1'b0;
                        state      <= ST_START;
                    end
                end
                ST_START: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        bit_i   <= '0;
                        state   <= ST_DATA;
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                        if (div_cnt == DIV_W'(MID - 1) && rx_sync) begin
                            state <= ST_IDLE;
                        end
                    end
                end
                ST_DATA: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        if (bit_i == ($clog2(DATA_W)+1)'(DATA_W - 1)) begin
                            par_bit <= (^sh) ^ (PARITY == 2);
                            state   <= (PARITY == 0) ? ST_STOP : ST_PAR;
                        end
                        else begin
                            bit_i <= bit_i + 1'b1;
                        end
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                        if (div_cnt == DIV_W'(MID - 1)) begin
                            sh <= {rx_sync, sh[DATA_W-1:1]};
                        end
                    end
                end
                ST_PAR: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        state   <= ST_STOP;
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                        if (div_cnt == DIV_W'(MID - 1)) begin
                            parity_err <= (rx_sync != par_bit);
                        end
                    end
                end
                ST_STOP: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        state   <= ST_IDLE;
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                        if (div_cnt == DIV_W'(MID - 1)) begin
                            frame_err <= !rx_sync;
                            rx_data   <= sh;
                            rx_valid  <= 1'b1;
                        end
                    end
                end
                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule : uart_rx

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。
