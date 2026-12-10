// -----------------------------------------------------------------------------
// adder_cla — 超前进位加法器（carry lookahead adder）
// g = a & b（进位生成），p = a ^ b（进位传播）。
// 进位递推 c[i+1] = g[i] | (p[i] & c[i])，组合逻辑链由综合工具展开为并行进位，
// 进位不再逐级串行等待，比行波进位（ripple carry）更快。
// -----------------------------------------------------------------------------
module adder_cla #(
        parameter int WIDTH = 4
    )(
        input  logic [WIDTH-1:0] a,
        input  logic [WIDTH-1:0] b,
        input  logic             cin,
        output logic [WIDTH-1:0] sum,
        output logic             cout
    );
    `default_nettype none

    static_assert (WIDTH >= 2, "adder_cla: WIDTH must be >= 2");

    logic [WIDTH-1:0] g;   // generate
    logic [WIDTH-1:0] p;   // propagate
    logic [WIDTH:0]   c;   // 进位链（含 cin 与 cout）

    assign g = a & b;
    assign p = a ^ b;

    assign c[0] = cin;
    generate
        for (genvar i = 0; i < WIDTH; i++) begin : g_carry
            assign c[i+1] = g[i] | (p[i] & c[i]);
        end
    endgenerate

    assign sum  = p ^ c[WIDTH-1:0];
    assign cout = c[WIDTH];

endmodule : adder_cla

`default_nettype wire
