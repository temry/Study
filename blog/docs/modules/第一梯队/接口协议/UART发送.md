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

波特率分频是整数除法 CLK_HZ/BAUD，余数被丢掉。一帧的位序见下图。

![串口帧格式](../../../images/第一梯队/接口协议/串口_原理图.png)

<p class="fig-title">串口帧格式</p>

按上图来看，线上先是 1 个起始位，接着 5 到 9 个数据位，然后是 0 或 1 个校验位，最后 1 到 2 个停止位。本模块数据位宽由 `DATA_W` 决定，默认 8 位，低位先发。`PARITY = 0` 不发校验位，`1` 发偶校验，`2` 发奇校验。停止位固定 1 位。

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
        ST_IDLE  = 3'd0,
        ST_START = 3'd1,
        ST_DATA  = 3'd2,
        ST_PAR   = 3'd3,
        ST_STOP  = 3'd4
    } state_t;
    //
    logic [DIV_W-1:0]           div_cnt;
    logic [DATA_W-1:0]          sh;
    logic[$clog2(DATA_W)-1:0]   bit_i;
    logic                       par_bit;
    state_t state;
    state_t state_next;
    logic   baud_tick;
    assign baud_tick = (div_cnt == DIV_W'(BAUD_DIV - 1));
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
        // 默认需要等于当前状态
        state_next = state;
        case(state)
            ST_IDLE: begin
                if(tx_valid) begin
                    state_next = ST_START;
                end
            end
            ST_START: begin
                if(baud_tick) begin
                    state_next = ST_DATA;
                end
            end
            ST_DATA: begin
                if((bit_i == DATA_W-1)&&baud_tick) begin
                    if(PARITY) begin
                        state_next = ST_PAR;
                    end
                    else begin
                        state_next = ST_STOP;
                    end
                end
            end
            ST_PAR: begin
                if(baud_tick) begin
                    state_next = ST_STOP;
                end
            end
            ST_STOP: begin
                if(baud_tick) begin
                    state_next = ST_IDLE;
                end
            end
        endcase
    end
    // 状态机第三段：输出
    always_ff@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            tx_ready <= 1'b1;
            tx <= 1'b1;
            div_cnt <= '0;
            sh <= '0;
            bit_i <= '0;
            par_bit <= 1'b0;
        end
        else begin
            case(state)
                // 空闲状态
                ST_IDLE: begin
                    tx <= 1'b1;
                    div_cnt <= '0;
                    bit_i <= '0;
                    par_bit <= 1'b0;
                    if(tx_valid) begin
                        tx_ready <= 1'b0;
                        sh <= tx_data;
                    end
                    else begin
                        tx_ready <= 1'b1;
                        sh <= '0;
                    end
                end
                // 起始状态
                ST_START: begin
                    tx <= 1'b0;
                    if(baud_tick) begin
                        div_cnt <= '0;
                    end
                    else begin
                        div_cnt <= div_cnt+1'b1;
                    end
                end
                ST_DATA: begin
                    tx <= sh[0];
                    if(baud_tick) begin
                        div_cnt <= '0;
                        sh <= sh>>1;
                        bit_i <= bit_i+1'b1;
                        par_bit <= par_bit^sh[0];
                    end
                    else begin
                        div_cnt <= div_cnt+1'b1;
                    end
                end
                ST_PAR: begin
                    if(PARITY == 1) begin
                        tx <= par_bit;
                    end
                    else begin
                        tx <= !par_bit;
                    end
                    if(baud_tick) begin
                        div_cnt <= '0;
                    end
                    else begin
                        div_cnt <= div_cnt+1'b1;
                    end
                end
                ST_STOP: begin
                    tx <= 1'b1;
                    if(baud_tick) begin
                        div_cnt <= '0;
                    end
                    else begin
                        div_cnt <= div_cnt+1'b1;
                    end
                end
            endcase
        end
    end
    `default_nettype wire
endmodule
```

## 注意事项

- 假如采用奇校验，发送端发送的一个字符编码（含校验位）中，“1” 的个数一定为奇数个。
- UART 发送为 LSB，低位先发。I2C 为 MSB，高位先发。SPI 由 `LSB_FIRST` 决定，默认也是 MSB。