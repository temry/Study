// -----------------------------------------------------------------------------
// Testbench : pulse_sync
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

import wls_sim_pkg::*;

module pulse_sync_tb;

    logic src_clk;
    logic src_rst_n;
    logic pulse_i;
    logic dst_clk;
    logic dst_rst_n;
    logic pulse_o;

    pulse_sync u_dut (
        .src_clk    (src_clk),
        .src_rst_n  (src_rst_n),
        .pulse_i    (pulse_i),
        .dst_clk    (dst_clk),
        .dst_rst_n  (dst_rst_n),
        .pulse_o    (pulse_o)
    );

    initial src_clk = 1'b0;
    always #7 src_clk = ~src_clk;

    initial dst_clk = 1'b0;
    always #11 dst_clk = ~dst_clk;

    task automatic pulse_src(input int hold_cycles);
        int c;
        pulse_i = 1'b1;
        for (c = 0; c < hold_cycles; c++) begin
            @(posedge src_clk);
        end
        pulse_i = 1'b0;
    endtask

    int dst_pulse_cnt;

    always @(posedge dst_clk) begin
        if (pulse_o) begin
            dst_pulse_cnt++;
            $display("t=%0t: dst pulse_o asserted (count=%0d)", $time, dst_pulse_cnt);
        end
    end

    initial begin
        wls_banner("pulse_sync");

        src_rst_n      = 1'b0;
        dst_rst_n      = 1'b0;
        pulse_i        = 1'b0;
        dst_pulse_cnt  = 0;
        repeat (4) @(posedge src_clk);
        src_rst_n      = 1'b1;
        repeat (4) @(posedge dst_clk);
        dst_rst_n      = 1'b1;

        wls_banner("1. single src pulse");
        @(posedge src_clk);
        pulse_src(1);
        repeat (40) @(posedge dst_clk);

        wls_banner("2. second pulse after gap");
        repeat (8) @(posedge src_clk);
        pulse_src(1);
        repeat (40) @(posedge dst_clk);

        if (dst_pulse_cnt < 2) begin
            $error("expected >=2 dst pulses, got %0d", dst_pulse_cnt);
        end

        $finish;
    end

    initial begin
        $dumpfile("pulse_sync.vcd");
        $dumpvars(0, pulse_sync_tb);
    end

endmodule