// -----------------------------------------------------------------------------
// gray2bin — 格雷码转二进制
// 最高位相等；其余位 bin[i] = bin[i+1] ^ gray[i]
// -----------------------------------------------------------------------------
module gray2bin #(
        parameter int WIDTH = 4
    )(
        input  logic [WIDTH-1:0] gray,
        output logic [WIDTH-1:0] bin
    );
    `default_nettype none

    always_comb begin
        bin[WIDTH-1] = gray[WIDTH-1];
        for (int i = WIDTH - 2; i >= 0; i--) begin
            bin[i] = bin[i + 1] ^ gray[i];
        end
    end

endmodule : gray2bin

`default_nettype wire
