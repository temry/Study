// -----------------------------------------------------------------------------
// gray_sync_pkg — constants for this IP only
// -----------------------------------------------------------------------------

`ifndef GRAY_SYNC_PKG_SV
`define GRAY_SYNC_PKG_SV

package gray_sync_pkg;

    parameter int WIDTH_DEFAULT           = 4;
    parameter int WIDTH_MIN               = 2;
    parameter int DEST_SYNC_STAGES_DEFAULT = 2;

endpackage : gray_sync_pkg

`endif