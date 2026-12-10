// -----------------------------------------------------------------------------
// clk_div_odd — 奇数分频，占空比 50%
// 上升沿产生高电平 (DIV-1)/2 拍的 clk_pos，下降沿再延半拍，两者相或补成 50%。
// DIV 为奇数且 >= 3。
// -----------------------------------------------------------------------------
module clk_div_odd #(
        parameter int DIV = 5
    )(
        input  logic clk,
        input  logic rst_n,
        output logic clk_out
    );
    `default_nettype none

    localparam int CNT_W = $clog2(DIV);

    static_assert (DIV >= 3, "clk_div_odd: DIV must be >= 3");
    static_assert ((DIV % 2) == 1, "clk_div_odd: DIV must be odd");

    logic [CNT_W-1:0] cnt;
    logic             clk_pos;
    logic             clk_neg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt     <= '0;
            clk_pos <= 1'b0;
        end
        else begin
            if (cnt == CNT_W'(DIV - 1)) begin
                cnt <= '0;
            end
            else begin
                cnt <= cnt + 1'b1;
            end
            if (cnt == '0) begin
                clk_pos <= 1'b1;
            end
            else if (cnt == CNT_W'((DIV - 1) / 2)) begin
                clk_pos <= 1'b0;
            end
        end
    end

    always_ff @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_neg <= 1'b0;
        end
        else begin
            clk_neg <= clk_pos;
        end
    end

    assign clk_out = clk_pos | clk_neg;

endmodule : clk_div_odd

`default_nettype wire
