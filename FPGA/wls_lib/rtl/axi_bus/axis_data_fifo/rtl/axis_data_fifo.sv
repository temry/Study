// -----------------------------------------------------------------------------
// axis_data_fifo — AXI4-Stream FIFO
// s_tready = 未满，m_tvalid = 非空。TDATA 与 TLAST 一起进 sync_fifo。
// DEPTH 必须是 2 的幂。
// -----------------------------------------------------------------------------
module axis_data_fifo #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic [DATA_W-1:0]     s_tdata,
        input  logic                  s_tlast,
        input  logic                  s_tvalid,
        output logic                  s_tready,
        output logic [DATA_W-1:0]     m_tdata,
        output logic                  m_tlast,
        output logic                  m_tvalid,
        input  logic                  m_tready
    );
    `default_nettype none

    static_assert (DATA_W >= 1, "axis_data_fifo: DATA_W must be >= 1");
    static_assert (DEPTH >= 2 && (DEPTH & (DEPTH - 1)) == 0, "axis_data_fifo: DEPTH must be a power of 2");

    logic                  wr_en;
    logic                  rd_en;
    logic                  full;
    logic                  empty;
    logic [DATA_W:0]       rd_pack;

    assign s_tready = !full;
    assign wr_en    = s_tvalid && s_tready;
    assign m_tvalid = !empty;
    assign rd_en    = m_tvalid && m_tready;
    assign m_tdata  = rd_pack[DATA_W-1:0];
    assign m_tlast  = rd_pack[DATA_W];

    sync_fifo #(
        .DATA_W (DATA_W + 1),
        .DEPTH  (DEPTH)
    ) u_fifo (
        .clk      (clk),
        .rst_n    (rst_n),
        .wr_en    (wr_en),
        .wr_data  ({s_tlast, s_tdata}),
        .rd_en    (rd_en),
        .rd_data  (rd_pack),
        .empty    (empty),
        .full     (full),
        .count    (),
        .overflow ()
    );

endmodule : axis_data_fifo

`default_nettype wire
