// -----------------------------------------------------------------------------
// ser2par — 串并转换器（移位 + 数据有效标志）
// 每拍移入 1 bit（ser_in），收满 WIDTH 拍后 par_out 输出并行数据并拉高 valid 一拍。
// -----------------------------------------------------------------------------
module ser2par #(
        parameter int WIDTH = 8
    )(
        input  logic                  clk,
        input  logic                  rst_n,
        input  logic                  ser_in,
        output logic [WIDTH-1:0]      par_out,
        output logic                  valid
    );
    `default_nettype none

    static_assert (WIDTH >= 2, "ser2par: WIDTH must be >= 2");

    localparam int CNT_W = $clog2(WIDTH);

    logic [WIDTH-1:0] shift_reg;
    logic [CNT_W-1:0] bit_cnt;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg <= '0;
            bit_cnt   <= '0;
            par_out   <= '0;
            valid     <= 1'b0;
        end
        else begin
            // 先移位（最新 bit 进入最高位，旧数据右移）
            shift_reg <= {ser_in, shift_reg[WIDTH-1:1]};
            if (bit_cnt == CNT_W'(WIDTH - 1)) begin
                // 收满一拍：输出并行数据 + valid
                bit_cnt <= '0;
                par_out <= {ser_in, shift_reg[WIDTH-1:1]};
                valid   <= 1'b1;
            end
            else begin
                bit_cnt <= bit_cnt + 1'b1;
                valid   <= 1'b0;
            end
        end
    end

endmodule : ser2par

`default_nettype wire
