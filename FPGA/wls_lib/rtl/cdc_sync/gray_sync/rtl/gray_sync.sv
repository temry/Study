// -----------------------------------------------------------------------------
// gray_sync — 多比特 CDC：源域 Binary 采样 → Gray → 各位 N 级同步 → 目标域 Binary
// 典型用法：计数/指针等 Gray 相邻态只变 1 bit 的低速更新总线
// -----------------------------------------------------------------------------
import wls_param_pkg::*;
import wls_math_pkg::*;

module gray_sync #(
        parameter int WIDTH            = 4,
        // 同步器级数
        parameter int DEST_SYNC_STAGES = STAGES_DEFAULT
    ) (
        input  logic             src_clk,
        input  logic             src_rst_n,
        input  logic [WIDTH-1:0] src_bin_i,
        input  logic             dst_clk,
        input  logic             dst_rst_n,
        output logic [WIDTH-1:0] dst_bin_o
    );
    `default_nettype none
    // 断言
    static_assert (
        DEST_SYNC_STAGES >= STAGES_MIN,
        "gray_sync: DEST_SYNC_STAGES must be >= wls_param_pkg::STAGES_MIN"
    );
    // 输入信号打拍
    logic [WIDTH-1:0] src_bin_q;
    always_ff @(posedge src_clk or negedge src_rst_n) begin
        if (!src_rst_n) begin
            src_bin_q <= '0;
        end else begin
            src_bin_q <= src_bin_i;
        end
    end
    // 输入信号转格雷码
    logic [WIDTH-1:0] src_gray;
    assign src_gray = bin2gray #(WIDTH)(src_bin_q);
    // 多位信号打拍
    logic [WIDTH-1:0] gray_dst;
    generate
        for (genvar bit_idx = 0; bit_idx < WIDTH; bit_idx++) begin : g_gray_bit
            sync_stage #(
                    .STAGES(DEST_SYNC_STAGES)
                ) u_gray_sync(
                    .clk     (dst_clk),
                    .rst_n   (dst_rst_n),
                    .async_i (src_gray[bit_idx]),
                    .sync_o  (gray_dst[bit_idx])
            );
        end
    endgenerate
    // 格雷码转回二进制码输出
    assign dst_bin_o = gray2bin #(WIDTH)(gray_dst);

endmodule : gray_sync

`default_nettype wire