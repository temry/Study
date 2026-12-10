// -----------------------------------------------------------------------------
// clk_div_half — 半整数分频（累加器）
// 每拍累加 2，达到 DIV_X2 则回绕并翻转 clk_out。
// 输出频率 = clk / (DIV_X2/2)。DIV_X2=5 → 2.5 分频。DIV_X2 须为 >= 3 的奇数。
// -----------------------------------------------------------------------------
module clk_div_half #(
        parameter int DIV_X2 = 5
    )(
        input  logic clk,
        input  logic rst_n,
        output logic clk_out
    );
    `default_nettype none

    localparam int ACC_W = $clog2(DIV_X2 + 1);

    static_assert (DIV_X2 >= 3, "clk_div_half: DIV_X2 must be >= 3");
    static_assert ((DIV_X2 % 2) == 1, "clk_div_half: DIV_X2 must be odd");

    logic [ACC_W-1:0] acc;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc     <= '0;
            clk_out <= 1'b0;
        end
        else if ((acc + ACC_W'(2)) >= ACC_W'(DIV_X2)) begin
            acc     <= acc + ACC_W'(2) - ACC_W'(DIV_X2);
            clk_out <= ~clk_out;
        end
        else begin
            acc <= acc + ACC_W'(2);
        end
    end

endmodule : clk_div_half

`default_nettype wire
