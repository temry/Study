// -----------------------------------------------------------------------------
// sync_3stage — 单比特跨时钟域（目标域）三级同步器
// 输入 async_i 对 clk 异步变化；输出 sync_o 为稳定采样结果（约 3 拍延迟，MTBF 高于 2 级）
// -----------------------------------------------------------------------------
import sync_3stage_pkg::*;

// Module
module sync_3stage (
        input  logic clk,
        input  logic rst_n,
        input  logic async_i,
        output logic sync_o
    );
    `default_nettype none
    // 同步复位逻辑
    logic sync_ff1;
    logic sync_ff2;
    logic sync_ff3;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_ff1 <= 1'b0;
            sync_ff2 <= 1'b0;
            sync_ff3 <= 1'b0;
        end else begin
            sync_ff1 <= async_i;
            sync_ff2 <= sync_ff1;
            sync_ff3 <= sync_ff2;
        end
    end
    // 输出
    assign sync_o = sync_ff3;

endmodule : sync_3stage
`default_nettype wire