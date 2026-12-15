# UART 发送

*uart_tx*

---

## 模块简述

空闲时 tx 为高。tx_ready 为高且 tx_valid 有效时锁存一字节，先拉低起始位，再按波特率节拍把数据从低位送到高位送出去，需要时再跟一位校验，最后拉高停止位。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `CLK_HZ` | int | 系统时钟频率，默认 50_000_000 |
| `BAUD` | int | 波特率，默认 115200 |
| `DATA_W` | int | 数据位数，默认 8（≥ 2） |
| `PARITY` | int | 0 无校验，1 偶校验，2 奇校验 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 系统时钟 |
| `rst_n` | input | 复位，**低有效** |
| `tx_valid` | input | 发送请求，`tx_ready` 为高时锁存一帧 |
| `tx_data` | input | 待发数据 |
| `tx_ready` | output | 空闲，可以接收下一字节 |
| `tx` | output | 串行输出，空闲为高 |

## 原理介绍

波特率分频是整数除法 CLK_HZ/BAUD，余数被丢掉。PARITY=0 无校验，1 偶校验，2 奇校验。

## 完整代码

```systemverilog
// Module
module uart_tx #(
            parameter int CLK_HZ = 50_000_000,
            parameter int BAUD = 115200,
            parameter int DATA_W = 8,
            parameter int PARITY = 1
        )(
        input  logic                clk,
        input  logic                rst_n,
        input  logic                tx_valid,
        input  logic[DATA_W-1:0]    tx_data,
        output logic                tx_ready,
        output logic                tx
    );
    `default_nettype none
    //
    localparam int BAUD_DIV = CLK_HZ/BAUD;
    localparam int DIV_W = $clog2(BAUD_DIV);
    // 状态编码
    typedef enum logic[3-1:0]{
        ST_IDLE = 3'd0,
        ST_START = 3'd1,
        ST_DATA = 3'd2,
        ST_PAR = 3'd3,
        ST_STOP = 3'd4
    } state_t;
    //
    logic [DIV_W-1:0]           div_cnt;
    logic [DATA_W-1:0]          sh;
    logic[$clog2(DATA_W)-1:0]   bit_i;
    logic                       par_bit;
    state_t state;
    state_t state_next;
    // 状态机第一段：状态转移
    always_ff@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state <= ST_IDLE;
        end
        else begin
            state <= state_next;
        end
    end
    // 状态机第二段：次态推导
    always_comb begin
        state_next = ST_IDLE;
        case(state)
            ST_IDLE: begin
                if(tx_valid) begin
                    state_next = ST_START;
                end
            end
            ST_START: begin
                if(div_cnt == BAUD_DIV-1) begin
                    state_next = ST_DATA;
                end
            end
            ST_DATA: begin
                if(bit_i == DATA_W-1) begin
                    state_next = ST_PAR;
                end
            end
            ST_PAR: begin
                state_next = ST_STOP;
            end
            ST_STOP: begin
                state_next = ST_IDLE;
            end
        endcase
    end
    // 状态机第三段：输出
    always_ff@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
        end
        else begin
            case(state)
                // 空闲状态
                ST_IDLE: begin
                    tx_ready <= 1'b1;
                    tx <= 1'b1;
                    div_cnt <= '0;
                    sh <= '0;
                    bit_i <= '0;
                    par_bit <= 1'b0;
                end
                // 起始状态
                ST_START: begin
                    tx_ready <= 1'b0;
                    tx <= 1'b0;
                    div_cnt <= div_cnt+1'b1;
                    sh <= tx_data;
                    bit_i <= '0;
                    par_bit <= 1'b0;
                end
                ST_DATA: begin

                end
            endcase
        end
    end
    `default_nettype wire
endmodule



























// -----------------------------------------------------------------------------
// uart_tx — UART 发送（起始 / 数据 LSB / 可选校验 / 停止）
// PARITY：0 无校验，1 偶校验，2 奇校验。tx_ready 高时给 tx_valid 锁存一帧。
// -----------------------------------------------------------------------------
module uart_tx #(
        parameter int CLK_HZ = 50_000_000,
        parameter int BAUD   = 115200,
        parameter int DATA_W = 8,
        parameter int PARITY = 0
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic                  tx_valid,
        input  logic [DATA_W-1:0]     tx_data,
        output logic                  tx_ready,
        output logic                  tx
    );
    `default_nettype none

    localparam int BAUD_DIV = CLK_HZ / BAUD;
    localparam int DIV_W    = $clog2(BAUD_DIV);

    static_assert (DATA_W >= 2, "uart_tx: DATA_W must be >= 2");
    static_assert (PARITY >= 0 && PARITY <= 2, "uart_tx: PARITY must be 0, 1, or 2");
    static_assert (BAUD_DIV >= 2, "uart_tx: CLK_HZ/BAUD must be >= 2");

    typedef enum logic [2:0] {
        ST_IDLE, ST_START, ST_DATA, ST_PAR, ST_STOP
    } state_t;

    state_t               state;
    logic [DIV_W-1:0]     div_cnt;
    logic [DATA_W-1:0]    sh;
    logic [$clog2(DATA_W):0] bit_i;
    logic                 par_bit;

    assign tx_ready = (state == ST_IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= ST_IDLE;
            div_cnt <= '0;
            sh      <= '0;
            bit_i   <= '0;
            par_bit <= 1'b0;
            tx      <= 1'b1;
        end
        else begin
                ST_IDLE: begin
                    tx <= 1'b1;
                    if (tx_valid) begin
                        sh      <= tx_data;
                        par_bit <= (^tx_data) ^ (PARITY == 2);
                        div_cnt <= '0;
                        bit_i   <= '0;
                        tx      <= 1'b0;
                        state   <= ST_START;
                    end
                end
                ST_START: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        tx      <= sh[0];
                        sh      <= sh >> 1;
                        bit_i   <= '0;
                        state   <= ST_DATA;
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                    end
                end
                ST_DATA: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        if (bit_i == ($clog2(DATA_W)+1)'(DATA_W - 1)) begin
                            if (PARITY == 0) begin
                                tx    <= 1'b1;
                                state <= ST_STOP;
                            end
                            else begin
                                tx    <= par_bit;
                                state <= ST_PAR;
                            end
                        end
                        else begin
                            tx    <= sh[0];
                            sh    <= sh >> 1;
                            bit_i <= bit_i + 1'b1;
                        end
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                    end
                end
                ST_PAR: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        tx      <= 1'b1;
                        state   <= ST_STOP;
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                    end
                end
                ST_STOP: begin
                    if (div_cnt == DIV_W'(BAUD_DIV - 1)) begin
                        div_cnt <= '0;
                        tx      <= 1'b1;
                        state   <= ST_IDLE;
                    end
                    else begin
                        div_cnt <= div_cnt + 1'b1;
                    end
                end
                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule : uart_tx

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。