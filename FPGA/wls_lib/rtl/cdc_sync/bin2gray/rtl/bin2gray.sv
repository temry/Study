// -----------------------------------------------------------------------------
// bin2gray — 二进制转格雷码（相邻码只差 1 bit）
// gray = bin ^ (bin >> 1)
// -----------------------------------------------------------------------------
module bin2gray #(
        parameter int WIDTH = 4
    )(
        input  logic [WIDTH-1:0] bin,
        output logic [WIDTH-1:0] gray
    );
    `default_nettype none

    assign gray = bin ^ (bin >> 1);

endmodule : bin2gray

`default_nettype wire
