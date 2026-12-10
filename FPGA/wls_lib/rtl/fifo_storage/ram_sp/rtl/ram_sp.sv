// -----------------------------------------------------------------------------
// ram_sp — 单端口 RAM（行为级，读延迟 1 拍）
// 同一地址同拍读写：先读旧值（read-first），写在本拍写入存储体。
// -----------------------------------------------------------------------------
module ram_sp #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                         clk,
        input  logic                         we,
        input  logic [$clog2(DEPTH)-1:0]     addr,
        input  logic [DATA_W-1:0]            din,
        output logic [DATA_W-1:0]            dout
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "ram_sp: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "ram_sp: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    always_ff @(posedge clk) begin
        if (we) begin
            mem[addr] <= din;
        end
        dout <= mem[addr];
    end

endmodule : ram_sp

`default_nettype wire