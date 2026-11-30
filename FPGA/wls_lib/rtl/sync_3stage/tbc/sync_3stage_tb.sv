// -----------------------------------------------------------------------------
// Testbench : sync_3stage
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

import wls_sim_pkg::*;

module sync_3stage_tb;

    logic clk;
    logic rst_n;
    logic async_i;
    logic sync_o;

    sync_3stage u_dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .async_i  (async_i),
        .sync_o   (sync_o)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        wls_banner("sync_3stage");

        rst_n     = 1'b0;
        async_i   = 1'b0;
        #20;
        rst_n     = 1'b1;

        wls_banner("1. async_i low -> high");
        #30;
        async_i   = 1'b1;
        #100;

        wls_banner("2. async_i high -> low");
        async_i   = 1'b0;
        #100;

        wls_banner("3. toggle faster than 3 cycles");
        async_i   = 1'b1;
        #8;
        async_i   = 1'b0;
        #8;
        async_i   = 1'b1;
        #120;

        $finish;
    end

    initial begin
        $dumpfile("sync_3stage.vcd");
        $dumpvars(0, sync_3stage_tb);
    end

    always @(posedge clk) begin
        $display("t=%0t clk:%b rst_n:%b async_i:%b sync_o:%b",
                 $time, clk, rst_n, async_i, sync_o);
    end

endmodule