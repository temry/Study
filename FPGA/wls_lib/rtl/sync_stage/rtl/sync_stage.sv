// -----------------------------------------------------------------------------
// sync_stage — 单比特跨时钟域（目标域）N级同步器
// 输入 async_i 对 clk 异步变化；输出 sync_o 为稳定采样结果（约 STAGES 拍延迟）
// -----------------------------------------------------------------------------
import wls_param_pkg::*;
// Module
module sync_stage #(
        // 同步器级数
        parameter int STAGES = STAGES_DEFAULT
    ) (
        input  logic clk,
        input  logic rst_n,
        input  logic async_i,
        output logic sync_o
    );
    `default_nettype none
    // 断言: 同步器级数不能小于 STAGES_MIN
    static_assert (
        STAGES >= STAGES_MIN,
        "sync_stage: STAGES must be >= wls_param_pkg::STAGES_MIN"
    );
    // 移位寄存器打拍
    logic[STAGES-1:0] sync_ff;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_ff <= {STAGES{1'b0}};
        end
        else begin
            sync_ff <= {sync_ff[STAGES-2:0],async_i};
        end
    end
    // 输出
    assign sync_o = sync_ff[STAGES - 1];

endmodule: sync_stage
`default_nettype wire