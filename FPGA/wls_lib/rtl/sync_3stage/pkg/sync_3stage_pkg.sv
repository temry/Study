// -----------------------------------------------------------------------------
// sync_3stage_pkg — constants for this IP only
// -----------------------------------------------------------------------------

`ifndef SYNC_3STAGE_PKG_SV
`define SYNC_3STAGE_PKG_SV

package sync_3stage_pkg;

    parameter int STAGES             = 3;
    parameter int OUT_DELAY_CYCLES   = 3;

endpackage : sync_3stage_pkg

`endif