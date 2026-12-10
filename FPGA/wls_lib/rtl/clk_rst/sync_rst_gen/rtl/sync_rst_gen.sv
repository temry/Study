// -----------------------------------------------------------------------------
// sync_rst_gen — 外部复位异步拉低、同步释放，再保持 HOLD_CYCLES 拍后拉高 rst_n
// -----------------------------------------------------------------------------
module sync_rst_gen #(
        parameter int SYNC_STAGES = 2,
        parameter int HOLD_CYCLES = 4
    )(
        input  logic clk,
        input  logic ext_rst_n,
        output logic rst_n
    );
    `default_nettype none

    localparam int CNT_W = $clog2(HOLD_CYCLES + 1);

    static_assert (SYNC_STAGES >= 2, "sync_rst_gen: SYNC_STAGES must be >= 2");
    static_assert (HOLD_CYCLES >= 1, "sync_rst_gen: HOLD_CYCLES must be >= 1");

    logic [SYNC_STAGES-1:0] sync_ff;
    logic                   synced;
    logic [CNT_W-1:0]       cnt;

    always_ff @(posedge clk or negedge ext_rst_n) begin
        if (!ext_rst_n) begin
            sync_ff <= '0;
        end
        else begin
            sync_ff <= {sync_ff[SYNC_STAGES-2:0], 1'b1};
        end
    end

    assign synced = sync_ff[SYNC_STAGES-1];

    always_ff @(posedge clk or negedge ext_rst_n) begin
        if (!ext_rst_n) begin
            cnt   <= '0;
            rst_n <= 1'b0;
        end
        else if (!synced) begin
            cnt   <= '0;
            rst_n <= 1'b0;
        end
        else if (cnt < CNT_W'(HOLD_CYCLES)) begin
            cnt   <= cnt + 1'b1;
            rst_n <= 1'b0;
        end
        else begin
            rst_n <= 1'b1;
        end
    end

endmodule : sync_rst_gen

`default_nettype wire
