// -----------------------------------------------------------------------------
// crc_check_8b — 与 crc_8b 相同的 CRC-8
// 先送数据字节，再送收到的 CRC 字节；frame_end 时余数非 0 则 err=1。
// INIT=0、xorout=0 时，正确帧的余数为 0。
// -----------------------------------------------------------------------------
module crc_check_8b #(
        parameter logic [7:0] POLY = 8'h07,
        parameter logic [7:0] INIT = 8'h00
    )(
        input  logic       clk,
        input  logic       rst_n,
        input  logic       clr,
        input  logic       valid,
        input  logic [7:0] data,
        input  logic       frame_end,
        output logic [7:0] crc,
        output logic       err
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
            err <= 1'b0;
        end
        else if (clr) begin
            crc <= INIT;
            err <= 1'b0;
        end
        else begin
            if (valid) begin
                crc <= crc8_byte(crc, data);
            end
            if (frame_end) begin
                err <= (valid ? (crc8_byte(crc, data) != 8'h00) : (crc != 8'h00));
            end
        end
    end

endmodule : crc_check_8b

`default_nettype wire
