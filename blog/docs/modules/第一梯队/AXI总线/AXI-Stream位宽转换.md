# AXI-Stream 位宽转换

*axis_width_conv*

---

## 模块简述

两边位宽必须成整数倍。窄到宽时把先到的数据留在高位，凑满一拍再给下游；如果 s_tlast 提前来了，没凑满也输出，低位补 0。宽到窄时锁住输入，按拍切出高位到低位，tlast 只放在最后一拍。

## 原理介绍

输出还没被拿走时 s_tready 为 0。等宽时 valid/ready 直通。

## 完整代码

```systemverilog
// -----------------------------------------------------------------------------
// axis_width_conv — AXI4-Stream 位宽转换
// S_W 与 M_W 必须成整数倍。先到的拍放在高位。
// 窄到宽：收满比值后吐出一拍；s_tlast 不满也吐出，低位补 0。
// 宽到窄：一拍拆成多拍，tlast 只出现在最后一拍。
// -----------------------------------------------------------------------------
module axis_width_conv #(
        parameter int S_W = 8,
        parameter int M_W = 32
    )(
        input  logic              clk,
        input  logic              rst_n,
        input  logic [S_W-1:0]    s_tdata,
        input  logic              s_tlast,
        input  logic              s_tvalid,
        output logic              s_tready,
        output logic [M_W-1:0]    m_tdata,
        output logic              m_tlast,
        output logic              m_tvalid,
        input  logic              m_tready
    );
    `default_nettype none

    static_assert (S_W >= 1 && M_W >= 1, "axis_width_conv: widths must be >= 1");
    static_assert ((S_W >= M_W) ? ((S_W % M_W) == 0) : ((M_W % S_W) == 0),
                   "axis_width_conv: widths must be an integer ratio");

    generate
        if (S_W == M_W) begin : g_same
            assign s_tready = m_tready || !m_tvalid;
            assign m_tvalid = s_tvalid;
            assign m_tdata  = s_tdata;
            assign m_tlast  = s_tlast;
        end
        else if (S_W < M_W) begin : g_up
            localparam int RATIO = M_W / S_W;
            localparam int CNT_W = $clog2(RATIO);

            logic [M_W-1:0]   acc;
            logic [CNT_W-1:0] cnt;
            logic             hold_v;
            logic             hold_last;

            assign s_tready = !hold_v;
            assign m_tvalid = hold_v;
            assign m_tdata  = acc;
            assign m_tlast  = hold_last;

            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    acc       <= '0;
                    cnt       <= '0;
                    hold_v    <= 1'b0;
                    hold_last <= 1'b0;
                end
                else if (hold_v) begin
                    if (m_tready) begin
                        hold_v <= 1'b0;
                    end
                end
                else if (s_tvalid) begin
                    acc <= {acc[M_W-S_W-1:0], s_tdata};
                    if ((cnt == CNT_W'(RATIO - 1)) || s_tlast) begin
                        hold_v    <= 1'b1;
                        hold_last <= s_tlast;
                        cnt       <= '0;
                    end
                    else begin
                        cnt <= cnt + 1'b1;
                    end
                end
            end
        end
        else begin : g_down
            localparam int RATIO = S_W / M_W;
            localparam int CNT_W = $clog2(RATIO);

            logic [S_W-1:0]   hold;
            logic             hold_last;
            logic             hold_v;
            logic [CNT_W-1:0] idx;

            assign s_tready = !hold_v;
            assign m_tvalid = hold_v;
            assign m_tlast  = hold_last && (idx == CNT_W'(RATIO - 1));
            assign m_tdata  = hold[S_W-1-idx*M_W -: M_W];

            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    hold      <= '0;
                    hold_last <= 1'b0;
                    hold_v    <= 1'b0;
                    idx       <= '0;
                end
                else if (!hold_v) begin
                    if (s_tvalid) begin
                        hold      <= s_tdata;
                        hold_last <= s_tlast;
                        hold_v    <= 1'b1;
                        idx       <= '0;
                    end
                end
                else if (m_tready) begin
                    if (idx == CNT_W'(RATIO - 1)) begin
                        hold_v <= 1'b0;
                        idx    <= '0;
                    end
                    else begin
                        idx <= idx + 1'b1;
                    end
                end
            end
        end
    endgenerate

endmodule : axis_width_conv

`default_nettype wire
```

## 注意事项

- 学习用的单次传输版本：UART / SPI 一次一字，I2C 一次地址加一字节，AXI-Lite 一次读写。
- 开漏脚（I2C 的 SDA/SCL）在模块里用 0/1 表示拉低和释放，顶层再接上拉。