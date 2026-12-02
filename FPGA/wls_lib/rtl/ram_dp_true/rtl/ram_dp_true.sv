// -----------------------------------------------------------------------------
// ram_dp_true — 真双端口 RAM（同一时钟，两套独立读写）
// 读延迟 1 拍，read-first。同地址双写：端口 A 优先，B 的写丢弃。
// -----------------------------------------------------------------------------
module ram_dp_true #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                         clk,
        input  logic                         we_a,
        input  logic [$clog2(DEPTH)-1:0]     addr_a,
        input  logic [DATA_W-1:0]            din_a,
        output logic [DATA_W-1:0]            dout_a,
        input  logic                         we_b,
        input  logic [$clog2(DEPTH)-1:0]     addr_b,
        input  logic [DATA_W-1:0]            din_b,
        output logic [DATA_W-1:0]            dout_b
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "ram_dp_true: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "ram_dp_true: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    logic same_addr_wr;
    assign same_addr_wr = we_a && we_b && (addr_a == addr_b);

    always_ff @(posedge clk) begin
        if (we_a) begin
            mem[addr_a] <= din_a;
        end
        if (we_b && !same_addr_wr) begin
            mem[addr_b] <= din_b;
        end
        dout_a <= mem[addr_a];
        dout_b <= mem[addr_b];
    end

endmodule : ram_dp_true

`default_nettype wire
