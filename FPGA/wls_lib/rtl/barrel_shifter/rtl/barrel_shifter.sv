// -----------------------------------------------------------------------------
// barrel_shifter — 桶形移位器（多级 MUX 按 2 的幂移位）
// dir=0 左移，dir=1 右移，移入补 0。
// 每级由 shift_amt 对应位选通：第 s 级移位 2^s 位，各级级联后任意移位量
// 都只经过 $clog2(WIDTH) 级 MUX 的组合延迟。
// -----------------------------------------------------------------------------
module barrel_shifter #(
        parameter int WIDTH = 8
    )(
        input  logic [WIDTH-1:0]          data_in,
        input  logic [$clog2(WIDTH)-1:0]  shift_amt,
        input  logic                      dir,
        output logic [WIDTH-1:0]          data_out
    );
    `default_nettype none

    static_assert (WIDTH >= 2, "barrel_shifter: WIDTH must be >= 2");

    localparam int STAGES = $clog2(WIDTH);

    logic [WIDTH-1:0] stage [STAGES:0];

    assign stage[0] = data_in;

    generate
        for (genvar s = 0; s < STAGES; s++) begin : g_stage
            // 第 s 级：shift_amt[s]=1 时移位 2^s 位，否则直通
            assign stage[s+1] = shift_amt[s]
                ? (dir ? (stage[s] >> (2 ** s)) : (stage[s] << (2 ** s)))
                : stage[s];
        end
    endgenerate

    assign data_out = stage[STAGES];

endmodule : barrel_shifter

`default_nettype wire
