// -----------------------------------------------------------------------------
// Testbench : sync_fifo
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

import wls_sim_pkg::*;

module sync_fifo_tb;

    localparam int DATA_W = 8;
    localparam int DEPTH  = 4;

    logic             clk;
    logic             rst_n;
    logic             wr_en;
    logic [DATA_W-1:0] wr_data;
    logic             rd_en;
    logic [DATA_W-1:0] rd_data;
    logic             empty;
    logic             full;
    logic             almost_full;
    logic [$clog2(DEPTH):0] count;
    logic             overflow;

    sync_fifo #(
        .DATA_W             (DATA_W),
        .DEPTH              (DEPTH),
        .ALMOST_FULL_THRESH (DEPTH - 1)
    ) u_dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .wr_en        (wr_en),
        .wr_data      (wr_data),
        .rd_en        (rd_en),
        .rd_data      (rd_data),
        .empty        (empty),
        .full         (full),
        .almost_full  (almost_full),
        .count        (count),
        .overflow     (overflow)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic do_write(input logic [DATA_W-1:0] d);
        @(posedge clk);
        wr_en   = 1'b1;
        wr_data = d;
        @(posedge clk);
        wr_en   = 1'b0;
    endtask

    task automatic do_read(output logic [DATA_W-1:0] d);
        @(posedge clk);
        rd_en = 1'b1;
        @(posedge clk);
        d = rd_data;
        rd_en = 1'b0;
    endtask

    initial begin
        wls_banner("sync_fifo");

        rst_n  = 1'b0;
        wr_en  = 1'b0;
        rd_en  = 1'b0;
        wr_data = '0;
        #20;
        rst_n  = 1'b1;

        wls_banner("1. write until full");
        do_write(8'hA1);
        @(posedge clk);
        if (count !== 1) $error("count expect 1 got %0d", count);
        do_write(8'hA2);
        do_write(8'hA3);
        @(posedge clk);
        if (!almost_full) $error("expected almost_full at count=%0d", count);
        do_write(8'hA4);
        @(posedge clk);
        if (!full) begin
            $error("expected full after DEPTH writes");
        end
        if (count !== DEPTH) $error("count expect %0d got %0d", DEPTH, count);

        wls_banner("1b. overflow on write when full");
        @(posedge clk);
        wr_en   = 1'b1;
        wr_data = 8'hFF;
        @(posedge clk);
        wr_en   = 1'b0;
        if (!overflow) $error("expected overflow pulse");

        wls_banner("2. read back order");
        begin
            logic [DATA_W-1:0] r;
            do_read(r);
            if (r !== 8'hA1) $error("got %h expect A1", r);
            do_read(r);
            if (r !== 8'hA2) $error("got %h expect A2", r);
            do_read(r);
            if (r !== 8'hA3) $error("got %h expect A3", r);
            do_read(r);
            if (r !== 8'hA4) $error("got %h expect A4", r);
        end

        @(posedge clk);
        if (!empty) begin
            $error("expected empty");
        end

        $finish;
    end

    initial begin
        $dumpfile("sync_fifo.vcd");
        $dumpvars(0, sync_fifo_tb);
    end

endmodule