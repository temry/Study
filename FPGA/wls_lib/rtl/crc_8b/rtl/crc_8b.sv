// -----------------------------------------------------------------------------
// crc_8b — CRC-8，按字节并行更新（MSB first）
// 默认多项式 x^8+x^2+x+1（0x07）。clr 清成 INIT。
// -----------------------------------------------------------------------------
module crc_8b #(
        parameter logic [7:0] POLY = 8'h07,
        parameter logic [7:0] INIT = 8'h00
    )(
        input  logic       clk,
        input  logic       rst_n,
        input  logic       clr,
        input  logic       valid,
        input  logic [7:0] data,
        output logic [7:0] crc
    );
    `default_nettype none

    function automatic logic [7:0] crc8_byte(
            input logic [7:0] crc_in,
            input logic [7:0] din
        );
        logic [7:0] c;
        c = crc_in ^ din;
        for (int i = 0; i < 8; i++) begin
            if (c[7]) begin
                c = {c[6:0], 1'b0} ^ POLY;
            end
            else begin
                c = {c[6:0], 1'b0};
            end
        end
        return c;
    endfunction

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            crc <= INIT;
        end
        else if (clr) begin
            crc <= INIT;
        end
        else if (valid) begin
            crc <= crc8_byte(crc, data);
        end
    end

endmodule : crc_8b

`default_nettype wire
