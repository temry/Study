// -----------------------------------------------------------------------------
// par2ser — 并串转换器（MUX 选通 + 串行输出）
// load 拉高一拍装载并行数据（busy 置位），随后每拍从最高位移出 1 bit 到 ser_out，
// WIDTH 拍后输出完毕，busy 清零；busy 期间不接受新装载。
// -----------------------------------------------------------------------------
module par2ser #(
        parameter int WIDTH = 8
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic                  load,
        input  logic [WIDTH-1:0]      par_in,
        output logic                  ser_out,
        output logic                  busy
    );
    `default_nettype none

    static_assert (WIDTH >= 2, "par2ser: WIDTH must be >= 2");

    localparam int CNT_W = $clog2(WIDTH);

    logic [WIDTH-1:0] shift_reg;
    logic [CNT_W-1:0] bit_cnt;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg <= '0;
            bit_cnt   <= '0;
            ser_out   <= 1'b0;
            busy      <= 1'b0;
        end
        else if (load && !busy) begin
            // 装载：shift_reg 存并行数据，剩余 WIDTH 拍
            shift_reg <= par_in;
            bit_cnt   <= CNT_W'(WIDTH - 1);
            busy      <= 1'b1;
        end
        else if (busy) begin
            // 每拍输出最高位，随后左移
            ser_out   <= shift_reg[WIDTH-1];
            shift_reg <= shift_reg << 1;
            if (bit_cnt == '0) begin
                busy <= 1'b0;
            end
            else begin
                bit_cnt <= bit_cnt - 1'b1;
            end
        end
    end

endmodule : par2ser

`default_nettype wire
