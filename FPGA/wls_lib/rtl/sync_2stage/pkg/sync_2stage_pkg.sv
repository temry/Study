// -----------------------------------------------------------------------------
// sync_2stage_pkg — constants for this IP only
// -----------------------------------------------------------------------------

`ifndef SYNC_2STAGE_PKG_SV
`define SYNC_2STAGE_PKG_SV

package sync_2stage_pkg;

    parameter int STAGES             = 2;
    parameter int OUT_DELAY_CYCLES   = 2;

endpackage : sync_2stage_pkg

`endif