// -----------------------------------------------------------------------------
// Testbench : gray_sync
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

import wls_sim_pkg::*;

module gray_sync_tb;

    localparam int WIDTH = 4;

    logic             src_clk;
    logic             src_rst_n;
    logic [WIDTH-1:0] src_bin_i;
    logic             dst_clk;
    logic             dst_rst_n;
    logic [WIDTH-1:0] dst_bin_o;

    gray_sync #(
        .WIDTH (WIDTH)
    ) u_dut (
        .src_clk   (src_clk),
        .src_rst_n (src_rst_n),
        .src_bin_i (src_bin_i),
        .dst_clk   (dst_clk),
        .dst_rst_n (dst_rst_n),
        .dst_bin_o (dst_bin_o)
    );

    initial src_clk = 1'b0;
    always #7 src_clk = ~src_clk;

    initial dst_clk = 1'b0;
    always #11 dst_clk = ~dst_clk;

    initial begin
        wls_banner("gray_sync");

        src_rst_n = 1'b0;
        dst_rst_n = 1'b0;
        src_bin_i = '0;
        repeat (4) @(posedge src_clk);
        src_rst_n = 1'b1;
        repeat (4) @(posedge dst_clk);
        dst_rst_n = 1'b1;

        wls_banner("1. slow counter on src (Gray-safe +1 steps)");
        repeat (16) begin
            @(posedge src_clk);
            src_bin_i <= src_bin_i + 1'b1;
            repeat (6) @(posedge dst_clk);
            $display(
                "t=%0t src_bin=%0d dst_bin=%0d",
                $time, src_bin_i, dst_bin_o
            );
        end

        $finish;
    end

    initial begin
        $dumpfile("gray_sync.vcd");
        $dumpvars(0, gray_sync_tb);
    end

endmodule