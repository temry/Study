// -----------------------------------------------------------------------------
// parity_gen — 奇偶校验位
// ODD=0 偶校验：parity 使 {data,parity} 里 1 的个数为偶数
// ODD=1 奇校验
// -----------------------------------------------------------------------------
module parity_gen #(
        parameter int DATA_W = 8,
        parameter bit ODD    = 1'b0
    )(
        input  logic [DATA_W-1:0] data,
        output logic              parity
    );
    `default_nettype none

    static_assert (DATA_W >= 1, "parity_gen: DATA_W must be >= 1");

    assign parity = (^data) ^ ODD;

endmodule : parity_gen

`default_nettype wire
