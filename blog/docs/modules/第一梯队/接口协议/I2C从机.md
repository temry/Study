# I2C 从机

*i2c_slave*

---

## 模块简述

同样在系统时钟里看 SCL/SDA。SCL 为高时 SDA 下降是 START，上升是 STOP。先收 8 位，高 7 位等于 DEV_ADDR 才在第 9 拍把 SDA 拉低应答。最低位是读写方向：写则继续收数据并给 rx_valid，读则按 tx_data 从高位往外送。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DEV_ADDR` | logic [6:0] | 本机 7 位地址，默认 `7'h50` |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 系统时钟，应高于 SCL |
| `rst_n` | input | 复位，**低有效** |
| `scl` | input | 主机时钟 |
| `sda` | input | 数据线采样 |
| `sda_oe` | output | 1 时把 SDA 拉低 |
| `tx_data` | input | 主机来读时送出的一字节 |
| `rx_data` | output | 主机写来的一字节 |
| `rx_valid` | output | 收到一字节，高一拍 |
| `busy` | output | 地址已匹配，事务进行中 |

## 原理介绍

sda_oe=1 表示拉低 SDA。主机读完若回 NACK（第 9 拍 SDA 为高），从机回到空闲。这版只做 7 位地址。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// i2c_slave — 7 位地址从机
// clk 下采样 scl/sda（clk 应高于 SCL）。sda_oe=1 时把 SDA 拉低。
// 写：地址匹配后每收满 1 字节拉高 rx_valid。
// 读：地址匹配后 MSB 先送 tx_data，主机 NACK 后回到空闲。
// -----------------------------------------------------------------------------
module i2c_slave #(
        parameter logic [6:0] DEV_ADDR = 7'h50
    )(
        input  logic       clk,
        input  logic       rst_n,
        input  logic       scl,
        input  logic       sda,
        output logic       sda_oe,
        input  logic [7:0] tx_data,
        output logic [7:0] rx_data,
        output logic       rx_valid,
        output logic       busy
    );
    `default_nettype none

    typedef enum logic [2:0] {
        ST_IDLE, ST_SHIFT, ST_ACK, ST_ACK_END, ST_RD, ST_RD_END, ST_MACK
    } state_t;

    state_t     state;
    logic [1:0] scl_q;
    logic [1:0] sda_q;
    logic       scl_rise;
    logic       scl_fall;
    logic       start_c;
    logic       stop_c;
    logic [7:0] sh;
    logic [2:0] bit_i;
    logic       addr_phase;
    logic       matched;
    logic       rw_bit;
    logic       nack;
    logic [7:0] tx_sh;

    assign scl_rise = scl_q == 2'b01;
    assign scl_fall = scl_q == 2'b10;
    assign start_c  = scl_q[1] && (sda_q == 2'b10);
    assign stop_c   = scl_q[1] && (sda_q == 2'b01);
    assign busy     = (state != ST_IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scl_q      <= 2'b11;
            sda_q      <= 2'b11;
            state      <= ST_IDLE;
            sh         <= '0;
            bit_i      <= '0;
            addr_phase <= 1'b1;
            matched    <= 1'b0;
            rw_bit     <= 1'b0;
            nack       <= 1'b0;
            tx_sh      <= '0;
            sda_oe     <= 1'b0;
            rx_data    <= '0;
            rx_valid   <= 1'b0;
        end
        else begin
            scl_q    <= {scl_q[0], scl};
            sda_q    <= {sda_q[0], sda};
            rx_valid <= 1'b0;

            if (stop_c) begin
                state      <= ST_IDLE;
                sda_oe     <= 1'b0;
                addr_phase <= 1'b1;
            end
            else if (start_c) begin
                state      <= ST_SHIFT;
                bit_i      <= '0;
                sda_oe     <= 1'b0;
                addr_phase <= 1'b1;
            end
            else if (scl_rise && state == ST_SHIFT) begin
                sh <= {sh[6:0], sda_q[1]};
                if (bit_i == 3'd7) begin
                    state <= ST_ACK;
                end
                else begin
                    bit_i <= bit_i + 1'b1;
                end
            end
            else if (scl_rise && state == ST_MACK) begin
                nack <= sda_q[1];
            end
            else if (scl_fall) begin
                case (state)
                    ST_ACK: begin
                        if (addr_phase) begin
                            matched <= (sh[7:1] == DEV_ADDR);
                            rw_bit  <= sh[0];
                            sda_oe  <= (sh[7:1] == DEV_ADDR);
                        end
                        else begin
                            rx_data  <= sh;
                            rx_valid <= 1'b1;
                            sda_oe   <= 1'b1;
                        end
                        state <= ST_ACK_END;
                    end
                    ST_ACK_END: begin
                        bit_i  <= 3'd1;
                        sda_oe <= 1'b0;
                        if (addr_phase) begin
                            addr_phase <= 1'b0;
                        end
                        if (!matched && !addr_phase) begin
                            state <= ST_IDLE;
                        end
                        else if (addr_phase && (sh[7:1] != DEV_ADDR)) begin
                            state <= ST_IDLE;
                        end
                        else if (addr_phase ? sh[0] : rw_bit) begin
                            tx_sh  <= tx_data;
                            sda_oe <= ~tx_data[7];
                            state  <= ST_RD;
                        end
                        else begin
                            bit_i <= '0;
                            state <= ST_SHIFT;
                        end
                    end
                    ST_RD: begin
                        sda_oe <= ~tx_sh[7-bit_i];
                        if (bit_i == 3'd7) begin
                            state <= ST_RD_END;
                        end
                        else begin
                            bit_i <= bit_i + 1'b1;
                        end
                    end
                    ST_RD_END: begin
                        sda_oe <= 1'b0;
                        nack   <= 1'b0;
                        state  <= ST_MACK;
                    end
                    ST_MACK: begin
                        if (nack) begin
                            state <= ST_IDLE;
                        end
                        else begin
                            tx_sh  <= tx_data;
                            sda_oe <= ~tx_data[7];
                            bit_i  <= 3'd1;
                            state  <= ST_RD;
                        end
                    end
                    default: ;
                endcase
            end
        end
    end

endmodule : i2c_slave

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。