# AXI4-Lite 主机

*axi_lite_master*

---

## 模块简述

start 触发一次传输。写的时候 AWVALID 和 WVALID 一起拉高，从机先准备好哪一路就先握手，两路都完成后等 BVALID。读的时候只发 AR，等到 RVALID 把 RDATA 锁住。done 只维持一拍。

## 原理介绍

busy 在空闲以外都为 1。resp 写操作来自 BRESP，读操作来自 RRESP。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// axi_lite_master — AXI4-Lite 主机，一次 start 完成单次读或写
// write=1 时 AW/W 同时拉高，哪边先握手就先收，两边都完成后收 B。
// done 拉高一拍，resp 为 BRESP 或 RRESP。
// -----------------------------------------------------------------------------
module axi_lite_master #(
        parameter int ADDR_W = 8,
        parameter int DATA_W = 32
    )(
        input  logic                      clk,
        input  logic                      rst_n,
        input  logic                      start,
        input  logic                      write,
        input  logic [ADDR_W-1:0]         addr,
        input  logic [DATA_W-1:0]         wdata,
        input  logic [DATA_W/8-1:0]       wstrb,
        output logic [DATA_W-1:0]         rdata,
        output logic [1:0]                resp,
        output logic                      busy,
        output logic                      done,
        output logic [ADDR_W-1:0]         m_axi_awaddr,
        output logic                      m_axi_awvalid,
        input  logic                      m_axi_awready,
        output logic [DATA_W-1:0]         m_axi_wdata,
        output logic [DATA_W/8-1:0]       m_axi_wstrb,
        output logic                      m_axi_wvalid,
        input  logic                      m_axi_wready,
        input  logic [1:0]                m_axi_bresp,
        input  logic                      m_axi_bvalid,
        output logic                      m_axi_bready,
        output logic [ADDR_W-1:0]         m_axi_araddr,
        output logic                      m_axi_arvalid,
        input  logic                      m_axi_arready,
        input  logic [DATA_W-1:0]         m_axi_rdata,
        input  logic [1:0]                m_axi_rresp,
        input  logic                      m_axi_rvalid,
        output logic                      m_axi_rready
    );
    `default_nettype none

    static_assert (DATA_W >= 8 && (DATA_W % 8) == 0, "axi_lite_master: DATA_W must be a multiple of 8");

    typedef enum logic [2:0] {
        ST_IDLE, ST_AW, ST_W, ST_AW_W, ST_B, ST_AR, ST_R
    } state_t;

    state_t state;

    assign busy          = (state != ST_IDLE);
    assign m_axi_awvalid = (state == ST_AW) || (state == ST_AW_W);
    assign m_axi_wvalid  = (state == ST_W) || (state == ST_AW_W);
    assign m_axi_bready  = (state == ST_B);
    assign m_axi_arvalid = (state == ST_AR);
    assign m_axi_rready  = (state == ST_R);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= ST_IDLE;
            m_axi_awaddr <= '0;
            m_axi_wdata  <= '0;
            m_axi_wstrb  <= '0;
            m_axi_araddr <= '0;
            rdata        <= '0;
            resp         <= '0;
            done         <= 1'b0;
        end
        else begin
            done <= 1'b0;
            case (state)
                ST_IDLE: begin
                    if (start && write) begin
                        m_axi_awaddr <= addr;
                        m_axi_wdata  <= wdata;
                        m_axi_wstrb  <= wstrb;
                        state        <= ST_AW_W;
                    end
                    else if (start) begin
                        m_axi_araddr <= addr;
                        state        <= ST_AR;
                    end
                end
                ST_AW_W: begin
                    if (m_axi_awready && m_axi_wready) begin
                        state <= ST_B;
                    end
                    else if (m_axi_awready) begin
                        state <= ST_W;
                    end
                    else if (m_axi_wready) begin
                        state <= ST_AW;
                    end
                end
                ST_AW: begin
                    if (m_axi_awready) begin
                        state <= ST_B;
                    end
                end
                ST_W: begin
                    if (m_axi_wready) begin
                        state <= ST_B;
                    end
                end
                ST_B: begin
                    if (m_axi_bvalid) begin
                        resp  <= m_axi_bresp;
                        done  <= 1'b1;
                        state <= ST_IDLE;
                    end
                end
                ST_AR: begin
                    if (m_axi_arready) begin
                        state <= ST_R;
                    end
                end
                ST_R: begin
                    if (m_axi_rvalid) begin
                        rdata <= m_axi_rdata;
                        resp  <= m_axi_rresp;
                        done  <= 1'b1;
                        state <= ST_IDLE;
                    end
                end
                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule : axi_lite_master

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。