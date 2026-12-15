# SPI 从机

*spi_slave*

---

## 模块简述

不把 SCLK 当时钟用，而是在系统时钟里对 sclk 和 cs_n 同步后再检测边沿。前沿或后沿由 CPOL/CPHA 决定哪一边采样 MOSI、哪一边换 MISO。片选下降时装入 tx_data。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 一次传输的位数，默认 8 |
| `CPOL` | bit | 与主机相同的空闲电平 |
| `CPHA` | bit | 与主机相同的相位 |
| `LSB_FIRST` | bit | 与主机相同的位序 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 系统时钟，应明显高于 SCLK |
| `rst_n` | input | 复位，**低有效** |
| `sclk` | input | 主机时钟 |
| `cs_n` | input | 片选，低有效 |
| `mosi` | input | 主机发来的数据 |
| `miso` | output | 从机发出的数据 |
| `tx_data` | input | 片选下降时装入、准备送出的数据 |
| `rx_data` | output | 收齐的数据 |
| `rx_valid` | output | 收齐，高一拍 |
| `busy` | output | 片选有效且正在移位 |

## 原理介绍

系统时钟要明显高于 SCLK，否则边沿会采丢。CPOL、CPHA、LSB_FIRST 必须和主机一致。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// spi_slave — SPI 从机（系统时钟里对 SCLK/CS 做边沿检测）
// clk 应明显高于 SCLK。CPOL/CPHA/LSB_FIRST 与主机一致。
// cs_n 拉低时装入 tx_data；收满一字节拉高 rx_valid 一拍。
// -----------------------------------------------------------------------------
module spi_slave #(
        parameter int DATA_W    = 8,
        parameter bit CPOL      = 1'b0,
        parameter bit CPHA      = 1'b0,
        parameter bit LSB_FIRST = 1'b0
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic                  sclk,
        input  logic                  cs_n,
        input  logic                  mosi,
        output logic                  miso,
        input  logic [DATA_W-1:0]     tx_data,
        output logic [DATA_W-1:0]     rx_data,
        output logic                  rx_valid,
        output logic                  busy
    );
    `default_nettype none

    localparam int IDX_W = $clog2(DATA_W + 1);

    static_assert (DATA_W >= 2, "spi_slave: DATA_W must be >= 2");

    logic [2:0]           sclk_q;
    logic [2:0]           cs_q;
    logic                 sclk_rise;
    logic                 sclk_fall;
    logic                 cs_sync;
    logic                 cs_fall;
    logic                 lead;
    logic                 trail;
    logic                 sample_e;
    logic                 shift_e;
    logic [DATA_W-1:0]    sh_tx;
    logic [DATA_W-1:0]    sh_rx;
    logic [IDX_W-1:0]     bit_i;

    assign sclk_rise = sclk_q[2:1] == 2'b01;
    assign sclk_fall = sclk_q[2:1] == 2'b10;
    assign cs_sync   = cs_q[1];
    assign cs_fall   = cs_q[2:1] == 2'b10;
    assign lead      = CPOL ? sclk_fall : sclk_rise;
    assign trail     = CPOL ? sclk_rise : sclk_fall;
    assign sample_e  = CPHA ? trail : lead;
    assign shift_e   = CPHA ? lead  : trail;
    assign busy      = !cs_sync;

    function automatic logic pick(input logic [DATA_W-1:0] v, input logic [IDX_W-1:0] i);
        if (LSB_FIRST) begin
            return v[i];
        end
        else begin
            return v[DATA_W-1-i];
        end
    endfunction

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_q   <= '0;
            cs_q     <= '1;
            sh_tx    <= '0;
            sh_rx    <= '0;
            bit_i    <= '0;
            miso     <= 1'b0;
            rx_data  <= '0;
            rx_valid <= 1'b0;
        end
        else begin
            sclk_q   <= {sclk_q[1:0], sclk};
            cs_q     <= {cs_q[1:0], cs_n};
            rx_valid <= 1'b0;

            if (cs_q[1]) begin
                bit_i <= '0;
                miso  <= 1'b0;
            end
            else if (cs_fall) begin
                bit_i <= '0;
                sh_tx <= tx_data;
                sh_rx <= '0;
                if (!CPHA) begin
                    miso <= LSB_FIRST ? tx_data[0] : tx_data[DATA_W-1];
                end
            end
            else begin
                if (sample_e) begin
                    sh_rx <= LSB_FIRST ? {mosi, sh_rx[DATA_W-1:1]}
                                       : {sh_rx[DATA_W-2:0], mosi};
                    if (bit_i == IDX_W'(DATA_W - 1)) begin
                        rx_data  <= LSB_FIRST ? {mosi, sh_rx[DATA_W-1:1]}
                                              : {sh_rx[DATA_W-2:0], mosi};
                        rx_valid <= 1'b1;
                        bit_i    <= '0;
                        sh_tx    <= tx_data;
                    end
                    else begin
                        bit_i <= bit_i + 1'b1;
                    end
                end
                if (shift_e) begin
                    miso <= pick(sh_tx, bit_i);
                end
            end
        end
    end

endmodule : spi_slave

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。