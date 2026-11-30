// -----------------------------------------------------------------------------
// gray_sync — 多比特 CDC：源域 Binary 采样 → Gray → 各位 2/3 级同步 → 目标域 Binary
// 典型用法：计数/指针等 Gray 相邻态只变 1 bit 的低速更新总线
// -----------------------------------------------------------------------------
import gray_sync_pkg::*;
import wls_gray_pkg::*;

module gray_sync #(
        parameter int WIDTH              = WIDTH_DEFAULT,
        parameter int DEST_SYNC_STAGES   = DEST_SYNC_STAGES_DEFAULT
    ) (
        input  logic             src_clk,
        input  logic             src_rst_n,
        input  logic [WIDTH-1:0] src_bin_i,
        input  logic             dst_clk,
        input  logic             dst_rst_n,
        output logic [WIDTH-1:0] dst_bin_o
    );
    `default_nettype none

    static_assert (
        WIDTH >= WIDTH_MIN,
        "gray_sync: WIDTH must be >= WIDTH_MIN"
    );
    static_assert (
        DEST_SYNC_STAGES == 2 || DEST_SYNC_STAGES == 3,
        "gray_sync: DEST_SYNC_STAGES must be 2 or 3"
    );
    static_assert (
        WIDTH <= wls_gray_pkg::WLS_GRAY_MAX_W,
        "gray_sync: WIDTH exceeds wls_gray_pkg::WLS_GRAY_MAX_W"
    );
    logic [WIDTH-1:0] src_bin_q;
    logic [WIDTH-1:0] src_gray;
    // 打拍
    always_ff @(posedge src_clk or negedge src_rst_n) begin
        if (!src_rst_n) begin
            src_bin_q <= '0;
        end else begin
            src_bin_q <= src_bin_i;
        end
    end
    // 二进制码转格雷码
    assign src_gray = bin2gray(src_bin_q);
    // 跨时钟域
    logic [WIDTH-1:0] gray_dst;
    generate
        for (genvar bit_idx = 0; bit_idx < WIDTH; bit_idx++) begin : g_gray_bit
            if (DEST_SYNC_STAGES == 2) begin : g_sync2
                sync_2stage u_gray_sync (
                    .clk     (dst_clk),
                    .rst_n   (dst_rst_n),
                    .async_i (src_gray[bit_idx]),
                    .sync_o  (gray_dst[bit_idx])
                );
            end
            else begin : g_sync3
                sync_3stage u_gray_sync (
                    .clk     (dst_clk),
                    .rst_n   (dst_rst_n),
                    .async_i (src_gray[bit_idx]),
                    .sync_o  (gray_dst[bit_idx])
                );
            end
        end
    endgenerate
    // 跨时钟域后转回二进制码
    assign dst_bin_o = gray2bin(gray_dst, WIDTH);

endmodule : gray_sync

`default_nettype wire