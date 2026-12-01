// -----------------------------------------------------------------------------
// sync_fifo — 同时钟域 FIFO（学习 / 面试默写）
// 等宽、二进制指针 + MSB 区分空满；FWFT：非空时 rd_data 组合见队头，rd_en 取走并递增 rd_ptr。
// -----------------------------------------------------------------------------

// Module
module sync_fifo #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                    clk,
        input  logic                    rst_n,
        input  logic                    wr_en,
        input  logic [DATA_W-1:0]       wr_data,
        input  logic                    rd_en,
        output logic [DATA_W-1:0]       rd_data,
        output logic                    empty,
        output logic                    full,
        output logic [$clog2(DEPTH):0]  count,
        output logic                    overflow
    );
    `default_nettype none

    localparam int ADDR_W = $clog2(DEPTH);

    static_assert (DEPTH >= 2, "sync_fifo: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "sync_fifo: DATA_W must be >= 1");
    static_assert ((DEPTH & (DEPTH - 1)) == 0, "sync_fifo: DEPTH must be a power of 2");

    logic [DATA_W-1:0] mem [DEPTH];

    logic [ADDR_W:0] wr_ptr;
    logic [ADDR_W:0] rd_ptr;

    assign empty  = (wr_ptr == rd_ptr);
    assign full   = (wr_ptr[ADDR_W] != rd_ptr[ADDR_W]) && (wr_ptr[ADDR_W-1:0] == rd_ptr[ADDR_W-1:0]);
    assign count  = wr_ptr - rd_ptr;

    logic [DATA_W-1:0] rd_head;

    assign rd_head = mem[rd_ptr[ADDR_W-1:0]];
    // FWFT：非空组合见 mem[rd_ptr]；空时本拍 wr_en 旁路 wr_data（首字 fall-through）
    assign rd_data = empty ? (wr_en ? wr_data : '0) : rd_head;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end
        else if (wr_en && !full) begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr                  <= wr_ptr + 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_ptr <= '0;
        end
        else if (rd_en && !empty) begin
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            overflow <= 1'b0;
        end
        else begin
            overflow <= wr_en && full;
        end
    end

endmodule : sync_fifo

`default_nettype wire