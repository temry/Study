# AXI4-Lite 从机

*axi_lite_slave*

---

## 模块简述

内部 REG_N 个寄存器。AW、W 可以不同拍到达，两路都到齐才按 WSTRB 写字节，然后 BVALID 直到 BREADY。AR 握手的下一拍把寄存器值放到 RDATA 并拉高 RVALID。

## 原理介绍

地址先丢掉字节偏移（32 位时低 2 位），剩下的低位选择寄存器。BRESP 和 RRESP 固定为 OKAY。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// axi_lite_slave — AXI4-Lite 从机，REG_N 个寄存器
// 写：AW 与 W 都到齐后按 WSTRB 写入，再给 B 响应。
// 读：AR 握手的下一拍给出 RVALID。地址低位映射到 REG_N 个寄存器。
// -----------------------------------------------------------------------------
module axi_lite_slave #(
        parameter int ADDR_W = 8,
        parameter int DATA_W = 32,
        parameter int REG_N  = 4
    )(
        input  logic                      clk,
        input  logic                      rst_n,
        input  logic [ADDR_W-1:0]         s_axi_awaddr,
        input  logic                      s_axi_awvalid,
        output logic                      s_axi_awready,
        input  logic [DATA_W-1:0]         s_axi_wdata,
        input  logic [DATA_W/8-1:0]       s_axi_wstrb,
        input  logic                      s_axi_wvalid,
        output logic                      s_axi_wready,
        output logic [1:0]                s_axi_bresp,
        output logic                      s_axi_bvalid,
        input  logic                      s_axi_bready,
        input  logic [ADDR_W-1:0]         s_axi_araddr,
        input  logic                      s_axi_arvalid,
        output logic                      s_axi_arready,
        output logic [DATA_W-1:0]         s_axi_rdata,
        output logic [1:0]                s_axi_rresp,
        output logic                      s_axi_rvalid,
        input  logic                      s_axi_rready
    );
    `default_nettype none

    localparam int ADDR_LSB = $clog2(DATA_W / 8);
    localparam int IDX_W    = $clog2(REG_N);
    localparam logic [1:0] RESP_OK = 2'b00;

    static_assert (DATA_W >= 8 && (DATA_W % 8) == 0, "axi_lite_slave: DATA_W must be a multiple of 8");
    static_assert (REG_N >= 1 && (REG_N & (REG_N - 1)) == 0, "axi_lite_slave: REG_N must be a power of 2");
    static_assert (ADDR_W >= ADDR_LSB + IDX_W, "axi_lite_slave: ADDR_W is too small");

    logic [DATA_W-1:0]     regs [REG_N];
    logic                  aw_got;
    logic                  w_got;
    logic [ADDR_W-1:0]     awaddr_q;
    logic [DATA_W-1:0]     wdata_q;
    logic [DATA_W/8-1:0]   wstrb_q;
    logic                  wr_fire;
    logic [ADDR_W-1:0]     aw_eff;
    logic [DATA_W-1:0]     wd_eff;
    logic [DATA_W/8-1:0]   ws_eff;

    assign s_axi_awready = !aw_got && !s_axi_bvalid;
    assign s_axi_wready  = !w_got && !s_axi_bvalid;
    assign s_axi_arready = !s_axi_rvalid;
    assign wr_fire       = (aw_got || (s_axi_awvalid && s_axi_awready))
                        && (w_got  || (s_axi_wvalid  && s_axi_wready))
                        && !s_axi_bvalid;
    assign aw_eff        = (s_axi_awvalid && s_axi_awready) ? s_axi_awaddr : awaddr_q;
    assign wd_eff        = (s_axi_wvalid && s_axi_wready) ? s_axi_wdata : wdata_q;
    assign ws_eff        = (s_axi_wvalid && s_axi_wready) ? s_axi_wstrb : wstrb_q;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            aw_got       <= 1'b0;
            w_got        <= 1'b0;
            awaddr_q     <= '0;
            wdata_q      <= '0;
            wstrb_q      <= '0;
            s_axi_bvalid <= 1'b0;
            s_axi_bresp  <= RESP_OK;
            s_axi_rvalid <= 1'b0;
            s_axi_rresp  <= RESP_OK;
            s_axi_rdata  <= '0;
            for (int i = 0; i < REG_N; i++) begin
                regs[i] <= '0;
            end
        end
        else begin
            if (s_axi_awvalid && s_axi_awready) begin
                aw_got   <= 1'b1;
                awaddr_q <= s_axi_awaddr;
            end
            if (s_axi_wvalid && s_axi_wready) begin
                w_got   <= 1'b1;
                wdata_q <= s_axi_wdata;
                wstrb_q <= s_axi_wstrb;
            end

            if (wr_fire) begin
                aw_got       <= 1'b0;
                w_got        <= 1'b0;
                s_axi_bvalid <= 1'b1;
                s_axi_bresp  <= RESP_OK;
                for (int b = 0; b < DATA_W/8; b++) begin
                    if (ws_eff[b]) begin
                        regs[aw_eff[ADDR_LSB +: IDX_W]][8*b +: 8] <= wd_eff[8*b +: 8];
                    end
                end
            end
            else if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 1'b0;
            end

            if (s_axi_arvalid && s_axi_arready) begin
                s_axi_rvalid <= 1'b1;
                s_axi_rdata  <= regs[s_axi_araddr[ADDR_LSB +: IDX_W]];
                s_axi_rresp  <= RESP_OK;
            end
            else if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
            end
        end
    end

endmodule : axi_lite_slave

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。