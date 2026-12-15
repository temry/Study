# I2C 主机

*i2c_master*

---

## 模块简述

一次 start 只做地址加 1 字节。SCL 为高时把 SDA 拉低是 START，把 SDA 放开是 STOP。每个位先在 SCL 低时放数据，再拉高 SCL。第 9 拍释放 SDA 看从机有没有把线拉低。读完一字节主机回 NACK 再 STOP。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `CLK_DIV` | int | SCL 半周期对应的系统时钟个数，默认 50 |
| `ADDR_10` | bit | 0 使用 7 位地址，1 使用 10 位地址 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 系统时钟 |
| `rst_n` | input | 复位，**低有效** |
| `start` | input | 发起一次事务 |
| `addr` | input | 7 位地址在 `[6:0]`，10 位地址在 `[9:0]` |
| `rw` | input | 0 写，1 读 |
| `wr_data` | input | 要写出的一字节 |
| `rd_data` | output | 读回的一字节 |
| `busy` | output | 事务进行中 |
| `done` | output | 事务结束，高一拍 |
| `ack_err` | output | 从机没有应答 |
| `scl` | output | 时钟，1 为释放 |
| `sda_o` | output | 数据线输出，1 为释放 |
| `sda_i` | input | 数据线采样 |
| `scl_i` | input | 时钟采样，为 0 时暂停以支持时钟延展 |

## 原理介绍

scl、sda_o 为 1 表示释放，靠板上拉。ADDR_10=1 时按 10 位地址发两字节地址，读操作中间加一次重复起始。scl_i 为 0 时暂停，用来做时钟延展。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// i2c_master — I2C 主机，一次事务：地址 + 1 字节数据
// ADDR_10=0：addr[6:0] 为 7 位地址。ADDR_10=1：addr[9:0] 为 10 位地址。
// rw=0 写 wr_data，rw=1 读一字节到 rd_data（主机回 NACK 后 STOP）。
// scl/sda_o：1 表示释放（靠上拉），0 表示拉低。sda_i 接总线。
// -----------------------------------------------------------------------------
module i2c_master #(
        parameter int CLK_DIV = 50,
        parameter bit ADDR_10 = 1'b0
    )(
        input  logic        clk,
        input  logic        rst_n,
        input  logic        start,
        input  logic [9:0]  addr,
        input  logic        rw,
        input  logic [7:0]  wr_data,
        output logic [7:0]  rd_data,
        output logic        busy,
        output logic        done,
        output logic        ack_err,
        output logic        scl,
        output logic        sda_o,
        input  logic        sda_i,
        input  logic        scl_i
    );
    `default_nettype none

    localparam int DIV_W = (CLK_DIV <= 1) ? 1 : $clog2(CLK_DIV);

    static_assert (CLK_DIV >= 2, "i2c_master: CLK_DIV must be >= 2");

    typedef enum logic [3:0] {
        ST_IDLE, ST_START, ST_BIT_LO, ST_BIT_HI, ST_ACK_LO, ST_ACK_HI,
        ST_RESTART, ST_RSTART2, ST_RX_LO, ST_RX_HI, ST_NACK_LO, ST_NACK_HI,
        ST_STOP_LO, ST_STOP_HI, ST_STOP_SDA
    } state_t;

    state_t           state;
    logic [DIV_W-1:0] div_cnt;
    logic             tick;
    logic             stretch;
    logic [7:0]       txb;
    logic [7:0]       rxb;
    logic [2:0]       bit_i;
    logic [1:0]       step;
    logic             rw_q;
    logic [9:0]       addr_q;
    logic [7:0]       wr_q;

    assign tick    = (div_cnt == DIV_W'(CLK_DIV - 1));
    assign stretch = scl && !scl_i;
    assign busy    = (state != ST_IDLE);

    function automatic logic [7:0] phase_byte(
        input logic [1:0] sel,
        input logic [9:0] a,
        input logic       r,
        input logic [7:0] d
    );
        if (!ADDR_10) begin
            return (sel == 2'd0) ? {a[6:0], r} : d;
        end
        else begin
            case (sel)
                2'd0:    return {5'b11110, a[9:8], 1'b0};
                2'd1:    return a[7:0];
                default: return r ? {5'b11110, a[9:8], 1'b1} : d;
            endcase
        end
    endfunction

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= ST_IDLE;
            div_cnt <= '0;
            txb     <= '0;
            rxb     <= '0;
            bit_i   <= '0;
            step    <= '0;
            rw_q    <= 1'b0;
            addr_q  <= '0;
            wr_q    <= '0;
            scl     <= 1'b1;
            sda_o   <= 1'b1;
            rd_data <= '0;
            done    <= 1'b0;
            ack_err <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (!stretch) begin
                if (tick) begin
                    div_cnt <= '0;
                end
                else if (state != ST_IDLE) begin
                    div_cnt <= div_cnt + 1'b1;
                end
            end

            if (tick && !stretch) begin
                case (state)
                    ST_IDLE: begin
                        scl   <= 1'b1;
                        sda_o <= 1'b1;
                        if (start) begin
                            rw_q    <= rw;
                            addr_q  <= addr;
                            wr_q    <= wr_data;
                            step    <= '0;
                            txb     <= phase_byte(2'd0, addr, rw, wr_data);
                            ack_err <= 1'b0;
                            sda_o   <= 1'b0;
                            state   <= ST_START;
                        end
                    end
                    ST_START: begin
                        scl   <= 1'b0;
                        bit_i <= 3'd7;
                        sda_o <= txb[7];
                        state <= ST_BIT_LO;
                    end
                    ST_BIT_LO: begin
                        scl   <= 1'b1;
                        state <= ST_BIT_HI;
                    end
                    ST_BIT_HI: begin
                        scl <= 1'b0;
                        if (bit_i == 3'd0) begin
                            sda_o <= 1'b1;
                            state <= ST_ACK_LO;
                        end
                        else begin
                            bit_i <= bit_i - 1'b1;
                            sda_o <= txb[bit_i - 1'b1];
                            state <= ST_BIT_LO;
                        end
                    end
                    ST_ACK_LO: begin
                        scl   <= 1'b1;
                        state <= ST_ACK_HI;
                    end
                    ST_ACK_HI: begin
                        scl <= 1'b0;
                        if (sda_i) begin
                            ack_err <= 1'b1;
                            sda_o   <= 1'b0;
                            state   <= ST_STOP_LO;
                        end
                        else if (!ADDR_10 && step == 2'd0 && !rw_q) begin
                            step  <= 2'd1;
                            txb   <= wr_q;
                            bit_i <= 3'd7;
                            sda_o <= wr_q[7];
                            state <= ST_BIT_LO;
                        end
                        else if (!ADDR_10 && step == 2'd0 && rw_q) begin
                            bit_i <= 3'd7;
                            sda_o <= 1'b1;
                            state <= ST_RX_LO;
                        end
                        else if (ADDR_10 && step == 2'd0) begin
                            step  <= 2'd1;
                            txb   <= addr_q[7:0];
                            bit_i <= 3'd7;
                            sda_o <= addr_q[7];
                            state <= ST_BIT_LO;
                        end
                        else if (ADDR_10 && step == 2'd1 && !rw_q) begin
                            step  <= 2'd2;
                            txb   <= wr_q;
                            bit_i <= 3'd7;
                            sda_o <= wr_q[7];
                            state <= ST_BIT_LO;
                        end
                        else if (ADDR_10 && step == 2'd1 && rw_q) begin
                            sda_o <= 1'b1;
                            scl   <= 1'b0;
                            state <= ST_RESTART;
                        end
                        else if (ADDR_10 && step == 2'd2 && rw_q) begin
                            bit_i <= 3'd7;
                            sda_o <= 1'b1;
                            state <= ST_RX_LO;
                        end
                        else begin
                            sda_o <= 1'b0;
                            state <= ST_STOP_LO;
                        end
                    end
                    ST_RESTART: begin
                        scl   <= 1'b1;
                        sda_o <= 1'b1;
                        state <= ST_RSTART2;
                    end
                    ST_RSTART2: begin
                        sda_o <= 1'b0;
                        step  <= 2'd2;
                        txb   <= {5'b11110, addr_q[9:8], 1'b1};
                        state <= ST_START;
                    end
                    ST_RX_LO: begin
                        scl   <= 1'b1;
                        state <= ST_RX_HI;
                    end
                    ST_RX_HI: begin
                        scl <= 1'b0;
                        rxb <= {rxb[6:0], sda_i};
                        if (bit_i == 3'd0) begin
                            rd_data <= {rxb[6:0], sda_i};
                            sda_o   <= 1'b1;
                            state   <= ST_NACK_LO;
                        end
                        else begin
                            bit_i <= bit_i - 1'b1;
                            state <= ST_RX_LO;
                        end
                    end
                    ST_NACK_LO: begin
                        scl   <= 1'b1;
                        state <= ST_NACK_HI;
                    end
                    ST_NACK_HI: begin
                        scl   <= 1'b0;
                        sda_o <= 1'b0;
                        state <= ST_STOP_LO;
                    end
                    ST_STOP_LO: begin
                        scl   <= 1'b1;
                        state <= ST_STOP_HI;
                    end
                    ST_STOP_HI: begin
                        sda_o <= 1'b1;
                        state <= ST_STOP_SDA;
                    end
                    ST_STOP_SDA: begin
                        done  <= 1'b1;
                        state <= ST_IDLE;
                    end
                    default: state <= ST_IDLE;
                endcase
            end
        end
    end

endmodule : i2c_master

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。