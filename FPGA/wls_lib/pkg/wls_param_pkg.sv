// -----------------------------------------------------------------------------
// wls_param_pkg — shared parameters (CDC / sync chain defaults)
// -----------------------------------------------------------------------------

`ifndef WLS_PARAM_PKG_SV
`define WLS_PARAM_PKG_SV
package wls_param_pkg;

    // Minimum synchronizer chain length (single-bit CDC)
    parameter int STAGES_MIN = 2;
    // Default chain length for sync_stage and similar
    parameter int STAGES_DEFAULT = 2;
    // Optional higher-MTBF default (e.g. fast destination clock)
    parameter int STAGES_HIGH_MTBF_DEFAULT = 3;

endpackage : wls_param_pkg
`endif