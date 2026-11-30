// -----------------------------------------------------------------------------
// sync_fifo_pkg — constants for this IP only
// -----------------------------------------------------------------------------

`ifndef SYNC_FIFO_PKG_SV
`define SYNC_FIFO_PKG_SV

package sync_fifo_pkg;

    parameter int DATA_W_DEFAULT      = 8;
    parameter int DEPTH_DEFAULT       = 16;
    parameter bit SHOW_AHEAD_DEFAULT  = 1'b0;
    // 0 = 自动使用 DEPTH-1；否则为 almost_full 阈值 [1, DEPTH]
    parameter int ALMOST_FULL_AUTO      = 0;

    parameter int DATA_W_MIN = 1;
    parameter int DEPTH_MIN  = 2;

endpackage : sync_fifo_pkg

`endif