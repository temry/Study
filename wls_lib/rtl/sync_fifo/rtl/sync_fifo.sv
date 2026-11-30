// -----------------------------------------------------------------------------
// sync_fifo — 同时钟域 FIFO（二进制指针 + 空满；可选 Show-Ahead / FWFT）
// -----------------------------------------------------------------------------
import sync_fifo_pkg::*;

module sync_fifo #(
        parameter int DATA_W            = DATA_W_DEFAULT,
        parameter int DEPTH             = DEPTH_DEFAULT,
        parameter bit SHOW_AHEAD        = SHOW_AHEAD_DEFAULT,
        parameter int ALMOST_FULL_THRESH = ALMOST_FULL_AUTO
    ) (
        input  logic             clk,
        input  logic             rst_n,
        input  logic             wr_en,
        input  logic [DATA_W-1:0] wr_data,
        input  logic             rd_en,
        output logic [DATA_W-1:0] rd_data,
        output logic             empty,
        output logic             full,
        output logic                        almost_full,
        output logic [$clog2(DEPTH):0]      count,
        output logic                        overflow
    );
    `default_nettype none

    localparam int ADDR_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ALMOST_THRESH = (ALMOST_FULL_THRESH == ALMOST_FULL_AUTO) ? (DEPTH - 1) : ALMOST_FULL_THRESH;

    static_assert (DEPTH >= DEPTH_MIN, "sync_fifo: DEPTH must be >= DEPTH_MIN");
    static_assert (DATA_W >= DATA_W_MIN, "sync_fifo: DATA_W must be >= DATA_W_MIN");
    static_assert ((DEPTH & (DEPTH - 1)) == 0, "sync_fifo: DEPTH must be a power of 2");
    static_assert (
        ALMOST_FULL_THRESH == ALMOST_FULL_AUTO
        || (ALMOST_FULL_THRESH >= 1 && ALMOST_FULL_THRESH <= DEPTH),
        "sync_fifo: ALMOST_FULL_THRESH use 0 (auto) or [1, DEPTH]"
    );

    logic [DATA_W-1:0] mem [DEPTH];

    logic [ADDR_W:0] wr_ptr;
    logic [ADDR_W:0] rd_ptr;

    logic [ADDR_W:0] occupancy;

    assign occupancy  = wr_ptr - rd_ptr;
    assign count      = occupancy;
    assign empty      = (wr_ptr == rd_ptr);
    assign full       = (wr_ptr[ADDR_W] != rd_ptr[ADDR_W])
                     && (wr_ptr[ADDR_W-1:0] == rd_ptr[ADDR_W-1:0]);
    assign almost_full = (occupancy >= ALMOST_THRESH[ADDR_W:0]);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end else if (wr_en && !full) begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_ptr <= '0;
        end else if (rd_en && !empty) begin
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            overflow <= 1'b0;
        end else begin
            overflow <= wr_en && full;
        end
    end

    generate
        if (SHOW_AHEAD) begin : g_fwft
            assign rd_data = mem[rd_ptr[ADDR_W-1:0]];
        end
        else begin : g_registered
            always_ff @(posedge clk) begin
                if (rd_en && !empty) begin
                    rd_data <= mem[rd_ptr[ADDR_W-1:0]];
                end
            end
        end
    endgenerate

endmodule : sync_fifo

`default_nettype wire