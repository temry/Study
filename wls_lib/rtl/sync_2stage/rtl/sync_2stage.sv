// -----------------------------------------------------------------------------
// sync_2stage — 单比特跨时钟域（目标域）两级同步器
// 输入 async_i 对 clk 异步变化；输出 sync_o 为稳定采样结果（约 2 拍延迟）
// -----------------------------------------------------------------------------
import sync_2stage_pkg::*;

// Module
module sync_2stage (
        input  logic clk,
        input  logic rst_n,
        input  logic async_i,
        output logic sync_o
    );
    `default_nettype none
    // 同步复位逻辑
    logic sync_ff1;
    logic sync_ff2;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_ff1 <= 1'b0;
            sync_ff2 <= 1'b0;
        end else begin
            sync_ff1 <= async_i;
            sync_ff2 <= sync_ff1;
        end
    end
    // 输出
    assign sync_o = sync_ff2;

endmodule : sync_2stage
`default_nettype wire