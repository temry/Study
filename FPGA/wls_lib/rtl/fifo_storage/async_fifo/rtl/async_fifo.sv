// -----------------------------------------------------------------------------
// async_fifo — 异步 FIFO（双时钟 + Gray 指针跨域 + MSB 空满）
// DEPTH 须为 2 的幂；写域判满、读域判空（同步指针有延迟，标志偏保守、安全）。
// -----------------------------------------------------------------------------
import wls_param_pkg::*;

module async_fifo #(
        parameter int DATA_W        = 8,
        parameter int DEPTH         = 16,
        parameter int SYNC_STAGES   = STAGES_DEFAULT
    )(
        input  logic                    wr_clk,
        input  logic                    wr_rst_n,
        input  logic                    wr_en,
        input  logic [DATA_W-1:0]       wr_data,
        output logic                    wr_full,
        output logic                    wr_overflow,
        input  logic                    rd_clk,
        input  logic                    rd_rst_n,
        input  logic                    rd_en,
        output logic [DATA_W-1:0]       rd_data,
        output logic                    rd_empty
    );
    `default_nettype none

    localparam int ADDR_W = $clog2(DEPTH);
    localparam int PTR_W    = ADDR_W + 1;

    static_assert (DEPTH >= 2, "async_fifo: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "async_fifo: DATA_W must be >= 1");
    static_assert ((DEPTH & (DEPTH - 1)) == 0, "async_fifo: DEPTH must be a power of 2");
    static_assert (
        SYNC_STAGES >= STAGES_MIN,
        "async_fifo: SYNC_STAGES must be >= wls_param_pkg::STAGES_MIN"
    );

    logic [DATA_W-1:0] mem [DEPTH];

    logic [PTR_W-1:0] wr_ptr;
    logic [PTR_W-1:0] rd_ptr;

    logic [PTR_W-1:0] wr_ptr_on_rd;
    logic [PTR_W-1:0] rd_ptr_on_wr;

    gray_sync #(
            .WIDTH(PTR_W),
            .DEST_SYNC_STAGES(SYNC_STAGES)
        ) u_wr_ptr_to_rd (
            .src_clk    (wr_clk),
            .src_rst_n  (wr_rst_n),
            .src_bin_i  (wr_ptr),
            .dst_clk    (rd_clk),
            .dst_rst_n  (rd_rst_n),
            .dst_bin_o  (wr_ptr_on_rd)
        );

    gray_sync #(
            .WIDTH(PTR_W),
            .DEST_SYNC_STAGES(SYNC_STAGES)
        ) u_rd_ptr_to_wr (
            .src_clk    (rd_clk),
            .src_rst_n  (rd_rst_n),
            .src_bin_i  (rd_ptr),
            .dst_clk    (wr_clk),
            .dst_rst_n  (wr_rst_n),
            .dst_bin_o  (rd_ptr_on_wr)
        );

    assign rd_empty = (wr_ptr_on_rd == rd_ptr);
    assign wr_full  = (wr_ptr[PTR_W-1] != rd_ptr_on_wr[PTR_W-1])
                   && (wr_ptr[PTR_W-2:0] == rd_ptr_on_wr[PTR_W-2:0]);

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr <= '0;
        end
        else if (wr_en && !wr_full) begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr                  <= wr_ptr + 1'b1;
        end
    end

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_overflow <= 1'b0;
        end
        else begin
            wr_overflow <= wr_en && wr_full;
        end
    end

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr <= '0;
        end
        else if (rd_en && !rd_empty) begin
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_data <= '0;
        end
        else if (rd_en && !rd_empty) begin
            rd_data <= mem[rd_ptr[ADDR_W-1:0]];
        end
    end

endmodule : async_fifo

`default_nettype wire