// -----------------------------------------------------------------------------
// async_rst_sync_release_pkg — constants for this IP only
// -----------------------------------------------------------------------------

`ifndef ASYNC_RST_SYNC_RELEASE_PKG_SV
`define ASYNC_RST_SYNC_RELEASE_PKG_SV

package async_rst_sync_release_pkg;

    parameter int STAGES_MIN     = 2;
    parameter int STAGES_DEFAULT = 2;
    parameter int STAGES_HIGH_MTBF = 3;

endpackage : async_rst_sync_release_pkg

`endif