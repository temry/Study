// -----------------------------------------------------------------------------
// clk_en_gen — 时钟使能：每 DIV 个 clk 拉高 ce 一拍
// 后级用 always_ff @(posedge clk) if (ce) 降速，不另生时钟。
// -----------------------------------------------------------------------------
module clk_en_gen #(
        parameter int DIV = 4
    )(
        input  logic clk,
        input  logic rst_n,
        output logic ce
    );
    `default_nettype none

    localparam int CNT_W = (DIV <= 1) ? 1 : $clog2(DIV);

    static_assert (DIV >= 1, "clk_en_gen: DIV must be >= 1");

    logic [CNT_W-1:0] cnt;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= '0;
            ce  <= 1'b0;
        end
        else if (DIV == 1) begin
            ce <= 1'b1;
        end
        else if (cnt == CNT_W'(DIV - 1)) begin
            cnt <= '0;
            ce  <= 1'b1;
        end
        else begin
            cnt <= cnt + 1'b1;
            ce  <= 1'b0;
        end
    end

endmodule : clk_en_gen

`default_nettype wire
