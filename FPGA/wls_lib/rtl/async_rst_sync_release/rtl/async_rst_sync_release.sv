// -----------------------------------------------------------------------------
// async_rst_sync_release
// 异步复位（低有效）、同步释放。多级串联降低释放边沿亚稳态风险。
// Reference: Xilinx WP309
// -----------------------------------------------------------------------------
import async_rst_sync_release_pkg::*;

// Module
module async_rst_sync_release #(
        // 打拍拍数
        parameter int STAGES = STAGES_DEFAULT
    ) (
        input  logic clk,
        input  logic async_rst_n,
        output logic sync_rst_n
    );
    `default_nettype none
    // 断言，确保打拍拍数合适
    static_assert (
        STAGES >= STAGES_MIN,
        "async_rst_sync_release: STAGES must be >= STAGES_MIN (同步级数不得小于最小值)"
    );
    // 同步释放链
    logic [STAGES-1:0] chain;
    always_ff @(posedge clk or negedge async_rst_n) begin
        if (!async_rst_n) begin
            chain <= {STAGES{1'b0}};
        end
        else begin
            chain <= {chain[STAGES-2:0], 1'b1};
        end
    end
    // 复位输出
    assign sync_rst_n = chain[STAGES - 1];

endmodule : async_rst_sync_release

`default_nettype wire