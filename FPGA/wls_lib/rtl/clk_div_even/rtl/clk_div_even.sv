// -----------------------------------------------------------------------------
// clk_div_even — 偶数分频（计数到半周期翻转，占空比 50%）
// DIV 为偶数且 >= 2。例：DIV=4 时，每 2 个 clk 翻转一次 clk_out。
// -----------------------------------------------------------------------------
module clk_div_even #(
        parameter int DIV = 4
    )(
        input  logic clk,
        input  logic rst_n,
        output logic clk_out
    );
    `default_nettype none

    localparam int HALF  = DIV / 2;
    localparam int CNT_W = (HALF <= 1) ? 1 : $clog2(HALF);

    static_assert (DIV >= 2, "clk_div_even: DIV must be >= 2");
    static_assert ((DIV % 2) == 0, "clk_div_even: DIV must be even");

    logic [CNT_W-1:0] cnt;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt     <= '0;
            clk_out <= 1'b0;
        end
        else if (cnt == CNT_W'(HALF - 1)) begin
            cnt     <= '0;
            clk_out <= ~clk_out;
        end
        else begin
            cnt <= cnt + 1'b1;
        end
    end

endmodule : clk_div_even

`default_nettype wire
