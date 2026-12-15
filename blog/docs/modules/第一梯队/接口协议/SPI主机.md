# SPI 主机

*spi_master*

---

## 模块简述

start 拉低 cs_n，每个 SCLK 半周期用 CLK_DIV 个系统时钟。CPHA=0 时第一位在片选下降时就放到 mosi，前沿采样 miso，后沿换下一位。CPHA=1 时前沿换数据，后沿采样。传完 DATA_W 位后 cs_n 拉高，done 一拍。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 一次传输的位数，默认 8 |
| `CLK_DIV` | int | 半个 SCLK 对应的系统时钟个数，默认 4 |
| `CPOL` | bit | SCLK 空闲电平，默认 0 |
| `CPHA` | bit | 0 前沿采样，1 后沿采样 |
| `LSB_FIRST` | bit | 0 高位先发，1 低位先发 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 系统时钟 |
| `rst_n` | input | 复位，**低有效** |
| `start` | input | 开始一次传输 |
| `tx_data` | input | 要发出的数据 |
| `rx_data` | output | 收回的数据 |
| `busy` | output | 传输进行中 |
| `done` | output | 传完，高一拍 |
| `sclk` | output | SPI 时钟 |
| `cs_n` | output | 片选，低有效 |
| `mosi` | output | 主机发送 |
| `miso` | input | 主机接收 |

## 原理介绍

LSB_FIRST=0 时高位先发。SCLK 空闲电平等于 CPOL。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// spi_master — SPI 主机
// CPOL：空闲电平。CPHA=0 前沿采样、后沿换数据；CPHA=1 相反。
// LSB_FIRST=0 时 MSB 先发。CLK_DIV 是半个 SCLK 周期占多少个 clk。
// -----------------------------------------------------------------------------
module spi_master #(
        parameter int DATA_W    = 8,
        parameter int CLK_DIV   = 4,
        parameter bit CPOL      = 1'b0,
        parameter bit CPHA      = 1'b0,
        parameter bit LSB_FIRST = 1'b0
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic                  start,
        input  logic [DATA_W-1:0]     tx_data,
        output logic [DATA_W-1:0]     rx_data,
        output logic                  busy,
        output logic                  done,
        output logic                  sclk,
        output logic                  cs_n,
        output logic                  mosi,
        input  logic                  miso
    );
    `default_nettype none

    localparam int DIV_W = (CLK_DIV <= 1) ? 1 : $clog2(CLK_DIV);
    localparam int IDX_W = $clog2(DATA_W + 1);

    static_assert (DATA_W >= 2, "spi_master: DATA_W must be >= 2");
    static_assert (CLK_DIV >= 1, "spi_master: CLK_DIV must be >= 1");

    logic [DIV_W-1:0]     div_cnt;
    logic [DATA_W-1:0]    sh_tx;
    logic [DATA_W-1:0]    sh_rx;
    logic [IDX_W-1:0]     bit_i;
    logic                 phase;
    logic                 tick;

    assign tick = (CLK_DIV <= 1) || (div_cnt == DIV_W'(CLK_DIV - 1));
    assign busy = !cs_n;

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
            div_cnt <= '0;
            sh_tx   <= '0;
            sh_rx   <= '0;
            bit_i   <= '0;
            phase   <= 1'b0;
            sclk    <= CPOL;
            cs_n    <= 1'b1;
            mosi    <= 1'b0;
            rx_data <= '0;
            done    <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (cs_n) begin
                sclk  <= CPOL;
                phase <= 1'b0;
                if (start) begin
                    cs_n    <= 1'b0;
                    sh_tx   <= tx_data;
                    sh_rx   <= '0;
                    bit_i   <= '0;
                    div_cnt <= '0;
                    mosi    <= CPHA ? 1'b0 : (LSB_FIRST ? tx_data[0] : tx_data[DATA_W-1]);
                end
            end
            else if (tick) begin
                div_cnt <= '0;
                if (!phase) begin
                    sclk  <= ~CPOL;
                    phase <= 1'b1;
                    if (CPHA == 1'b0) begin
                        sh_rx <= LSB_FIRST ? {miso, sh_rx[DATA_W-1:1]}
                                           : {sh_rx[DATA_W-2:0], miso};
                    end
                    else begin
                        mosi <= pick(sh_tx, bit_i);
                    end
                end
                else begin
                    sclk  <= CPOL;
                    phase <= 1'b0;
                    if (CPHA == 1'b1) begin
                        sh_rx <= LSB_FIRST ? {miso, sh_rx[DATA_W-1:1]}
                                           : {sh_rx[DATA_W-2:0], miso};
                    end
                    else if (bit_i != IDX_W'(DATA_W - 1)) begin
                        mosi <= pick(sh_tx, bit_i + 1'b1);
                    end
                    if (bit_i == IDX_W'(DATA_W - 1)) begin
                        if (CPHA == 1'b1) begin
                            rx_data <= LSB_FIRST ? {miso, sh_rx[DATA_W-1:1]}
                                                 : {sh_rx[DATA_W-2:0], miso};
                        end
                        else begin
                            rx_data <= sh_rx;
                        end
                        cs_n  <= 1'b1;
                        done  <= 1'b1;
                        bit_i <= '0;
                    end
                    else begin
                        bit_i <= bit_i + 1'b1;
                    end
                end
            end
            else begin
                div_cnt <= div_cnt + 1'b1;
            end
        end
    end

endmodule : spi_master

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。