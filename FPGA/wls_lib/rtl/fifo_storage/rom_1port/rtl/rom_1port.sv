// -----------------------------------------------------------------------------
// rom_1port — 单端口 ROM
// initial 填表；REG_OUT=1 寄存读（1 拍），REG_OUT=0 组合读。
// -----------------------------------------------------------------------------
module rom_1port #(
        parameter int DATA_W  = 8,
        parameter int DEPTH   = 16,
        parameter bit REG_OUT = 1'b1
    )(
        input  logic                         clk,
        input  logic [$clog2(DEPTH)-1:0]     addr,
        output logic [DATA_W-1:0]            dout
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "rom_1port: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "rom_1port: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = DATA_W'(i);
        end
    end

    generate
        if (REG_OUT) begin : g_reg
            always_ff @(posedge clk) begin
                dout <= mem[addr];
            end
        end
        else begin : g_comb
            assign dout = mem[addr];
        end
    endgenerate

endmodule : rom_1port

`default_nettype wire
