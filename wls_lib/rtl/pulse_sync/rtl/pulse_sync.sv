// -----------------------------------------------------------------------------
// pulse_sync — 跨时钟域单拍脉冲同步（源域 toggle 握手 + 目标域边沿检测）
// pulse_i：源域单周期（或上升沿触发）；pulse_o：目标域单周期
// -----------------------------------------------------------------------------
import pulse_sync_pkg::*;

module pulse_sync #(
        parameter int DEST_SYNC_STAGES = DEST_SYNC_STAGES_DEFAULT
    ) (
        input  logic src_clk,
        input  logic src_rst_n,
        input  logic pulse_i,
        input  logic dst_clk,
        input  logic dst_rst_n,
        output logic pulse_o
    );
    `default_nettype none

    static_assert (
        DEST_SYNC_STAGES == 2 || DEST_SYNC_STAGES == 3,
        "pulse_sync: DEST_SYNC_STAGES must be 2 or 3"
    );

    logic pulse_i_q;
    logic pulse_rise;
    logic src_toggle;
    // 输入信号上升沿检测，pulse_rise 在任意宽度的输入端脉冲都仅维持一个源时钟周期(源时钟)
    always_ff @(posedge src_clk or negedge src_rst_n) begin
        if (!src_rst_n) begin
            pulse_i_q <= 1'b0;
        end else begin
            pulse_i_q <= pulse_i;
        end
    end
    assign pulse_rise = pulse_i & ~pulse_i_q;
    // 每次输入端传来一个脉冲，src_toggle 翻转一次(源时钟)
    always_ff @(posedge src_clk or negedge src_rst_n) begin
        if (!src_rst_n) begin
            src_toggle <= 1'b0;
        end
        else if (pulse_rise) begin
            src_toggle <= ~src_toggle;
        end
    end
    // 跨时钟域打拍(目标时钟)
    logic toggle_sync;
    generate
        if (DEST_SYNC_STAGES == 2) begin : g_sync2
            sync_2stage u_toggle_sync (
                .clk     (dst_clk),
                .rst_n   (dst_rst_n),
                .async_i (src_toggle),
                .sync_o  (toggle_sync)
            );
        end
        else begin : g_sync3
            sync_3stage u_toggle_sync (
                .clk     (dst_clk),
                .rst_n   (dst_rst_n),
                .async_i (src_toggle),
                .sync_o  (toggle_sync)
            );
        end
    endgenerate
    // 将输入信号的上升沿变为输出端的单时钟周期脉冲输出(目标时钟)
    logic toggle_sync_q;
    always_ff @(posedge dst_clk or negedge dst_rst_n) begin
        if (!dst_rst_n) begin
            toggle_sync_q <= 1'b0;
        end else begin
            toggle_sync_q <= toggle_sync;
        end
    end
    assign pulse_o = toggle_sync ^ toggle_sync_q;

endmodule : pulse_sync
`default_nettype wire