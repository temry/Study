// -----------------------------------------------------------------------------
// parity_check — 校验 data 与 parity 位
// ODD 含义与 parity_gen 相同。err=1 表示校验失败。
// -----------------------------------------------------------------------------
module parity_check #(
        parameter int DATA_W = 8,
        parameter bit ODD    = 1'b0
    )(
        input  logic [DATA_W-1:0] data,
        input  logic              parity,
        output logic              err
    );
    `default_nettype none

    static_assert (DATA_W >= 1, "parity_check: DATA_W must be >= 1");

    assign err = (^{data, parity}) ^ ODD;

endmodule : parity_check

`default_nettype wire
