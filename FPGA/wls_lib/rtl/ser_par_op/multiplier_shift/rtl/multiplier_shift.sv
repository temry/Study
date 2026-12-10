// -----------------------------------------------------------------------------
// multiplier_shift — 移位相加乘法器（shift-and-add）
// start 装载：acc = {0, b}（高 A_W 位清零，低 B_W 位存乘数）。
// 每拍：若 acc[0]=1 则高 A_W 位加被乘数，随后 acc 整体右移一拍。
// B_W 拍后 product 输出完整乘积并拉高 done。
// -----------------------------------------------------------------------------
module multiplier_shift #(
        parameter int A_W = 8,
        parameter int B_W = 8
    )(
        input  logic                 clk,
        input  logic                 rst_n,
        input  logic                 start,
        input  logic [A_W-1:0]       a,
        input  logic [B_W-1:0]       b,
        output logic [A_W+B_W-1:0]   product,
        output logic                 done
    );
    `default_nettype none

    static_assert (A_W >= 2, "multiplier_shift: A_W must be >= 2");
    static_assert (B_W >= 2, "multiplier_shift: B_W must be >= 2");

    localparam int CNT_W = $clog2(B_W);

    logic [A_W+B_W-1:0] acc;      // 累加器：高 A_W 位累加部分积，低 B_W 位存乘数
    logic [A_W-1:0]     mcand;    // 被乘数
    logic [CNT_W-1:0]   cnt;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc     <= '0;
            mcand   <= '0;
            cnt     <= '0;
            product <= '0;
            done    <= 1'b0;
        end
        else if (start) begin
            acc   <= {{A_W{1'b0}}, b};   // 高 A_W 位清零，低 B_W 位存乘数
            mcand <= a;
            cnt   <= '0;
            done  <= 1'b0;
        end
        else if (cnt == CNT_W'(B_W - 1)) begin
            product <= acc;
            done    <= 1'b1;
        end
        else begin
            // 最低位为 1 则高段加被乘数，然后整体右移
            acc <= (acc[0] ? { (acc[A_W+B_W-1:B_W] + mcand), acc[B_W-1:0] } : acc) >> 1;
            cnt <= cnt + 1'b1;
        end
    end

endmodule : multiplier_shift

`default_nettype wire
