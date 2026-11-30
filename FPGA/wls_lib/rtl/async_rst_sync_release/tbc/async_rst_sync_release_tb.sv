// -----------------------------------------------------------------------------
// Testbench : async_rst_sync_release
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

import wls_sim_pkg::*;

module async_rst_sync_release_tb;

    logic clk;
    logic async_rst_n;
    logic sync_rst_n;

    async_rst_sync_release u_dut (
        .clk         (clk),
        .async_rst_n (async_rst_n),
        .sync_rst_n  (sync_rst_n)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        wls_banner("async_rst_sync_release");

        async_rst_n = 1'b1;

        wls_banner("1. assert then deassert");
        #100;
        async_rst_n = 1'b0;
        $display("t=%0t: assert async reset", $time);
        #20;
        async_rst_n = 1'b1;
        $display("t=%0t: deassert async reset", $time);
        #50;

        wls_banner("2. glitch during sync release");
        async_rst_n = 1'b0;
        #5;
        async_rst_n = 1'b1;
        #3;
        async_rst_n = 1'b0;
        #20;
        async_rst_n = 1'b1;
        #50;

        wls_banner("3. stable re-assert");
        async_rst_n = 1'b0;
        #100;
        async_rst_n = 1'b1;
        #100;

        $finish;
    end

    initial begin
        $dumpfile("async_rst_sync_release.vcd");
        $dumpvars(0, async_rst_sync_release_tb);
    end

    always @(posedge clk) begin
        $display("t=%0t clk:%b async_rst_n:%b sync_rst_n:%b",
                 $time, clk, async_rst_n, sync_rst_n);
    end

endmodule