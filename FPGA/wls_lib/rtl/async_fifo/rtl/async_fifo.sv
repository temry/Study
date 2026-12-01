// -----------------------------------------------------------------------------
// async_fifo — 双时钟异步 FIFO（学习 / 面试默写）
// 等宽、二进制指针 + MSB 区分空满；Gray CDC；读数据在 rd_en 成功时寄存一拍。
// count 为写时钟域基于同步后读指针的保守计数。
// -----------------------------------------------------------------------------
import wls_param_pkg::*;

// Module
module async_fifo #(
        parameter int DATA_W           = 8,
        parameter int DEPTH            = 16,
        parameter int DEST_SYNC_STAGES = STAGES_DEFAULT
    )(
        input  logic                    wr_clk,
        input  logic                    wr_rst_n,
        input  logic                    wr_en,
        input  logic [DATA_W-1:0]       wr_data,
        input  logic                    rd_clk,
        input  logic                    rd_rst_n,
        input  logic                    rd_en,
        output logic [DATA_W-1:0]       rd_data,
        output logic                    empty,
        output logic                    full,
        output logic [$clog2(DEPTH):0]  count,
        output logic                    overflow
    );
    `default_nettype none

    localparam int ADDR_W = $clog2(DEPTH);

    static_assert (DEPTH >= 2, "async_fifo: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "async_fifo: DATA_W must be >= 1");
    static_assert ((DEPTH & (DEPTH - 1)) == 0, "async_fifo: DEPTH must be a power of 2");

    logic [DATA_W-1:0] mem [DEPTH];

    logic [ADDR_W:0] wr_ptr;
    logic [ADDR_W:0] rd_ptr;

    // 同步到写时钟域的读指针、同步到读时钟域的写指针
    logic [ADDR_W:0] rd_ptr_sync;
    logic [ADDR_W:0] wr_ptr_sync;

    gray_sync #(
            .WIDTH            (ADDR_W + 1),
            .DEST_SYNC_STAGES (DEST_SYNC_STAGES)
        ) u_rd_ptr_gray_sync(
            .src_clk   (rd_clk),
            .src_rst_n (rd_rst_n),
            .src_bin_i (rd_ptr),
            .dst_clk   (wr_clk),
            .dst_rst_n (wr_rst_n),
            .dst_bin_o (rd_ptr_sync)
        );

    gray_sync #(
            .WIDTH            (ADDR_W + 1),
            .DEST_SYNC_STAGES (DEST_SYNC_STAGES)
        ) u_wr_ptr_gray_sync(
            .src_clk   (wr_clk),
            .src_rst_n (wr_rst_n),
            .src_bin_i (wr_ptr),
            .dst_clk   (rd_clk),
            .dst_rst_n (rd_rst_n),
            .dst_bin_o (wr_ptr_sync)
        );

    assign empty = (wr_ptr_sync == rd_ptr);
    assign full  = (wr_ptr[ADDR_W] != rd_ptr_sync[ADDR_W]) &&
                   (wr_ptr[ADDR_W-1:0] == rd_ptr_sync[ADDR_W-1:0]);
    assign count = wr_ptr - rd_ptr_sync;

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr <= '0;
        end
        else if (wr_en && !full) begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr                  <= wr_ptr + 1'b1;
        end
    end

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr  <= '0;
            rd_data <= '0;
        end
        else if (rd_en && !empty) begin
            rd_data <= mem[rd_ptr[ADDR_W-1:0]];
            rd_ptr  <= rd_ptr + 1'b1;
        end
    end

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            overflow <= 1'b0;
        end
        else begin
            overflow <= wr_en && full;
        end
    end

endmodule : async_fifo

`default_nettype wire
