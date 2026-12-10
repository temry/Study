// -----------------------------------------------------------------------------
// ram_dp_simple — 伪双端口 RAM（一写一读，同一时钟）
// 写口、读口地址独立；读延迟 1 拍。同地址同拍：读到写入前的旧值。
// -----------------------------------------------------------------------------
module ram_dp_simple #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                         clk,
        input  logic                         we,
        input  logic [$clog2(DEPTH)-1:0]     waddr,
        input  logic [DATA_W-1:0]            din,
        input  logic [$clog2(DEPTH)-1:0]     raddr,
        output logic [DATA_W-1:0]            dout
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "ram_dp_simple: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "ram_dp_simple: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    always_ff @(posedge clk) begin
        if (we) begin
            mem[waddr] <= din;
        end
        dout <= mem[raddr];
    end

endmodule : ram_dp_simple

`default_nettype wire
