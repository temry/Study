// -----------------------------------------------------------------------------
// wls_sim_pkg — simulation-only (do not import in synthesis top)
// -----------------------------------------------------------------------------

`ifndef WLS_SIM_PKG_SV
`define WLS_SIM_PKG_SV

package wls_sim_pkg;

    task automatic wls_banner(input string msg);
        $display("=== WLS: %s ===", msg);
    endtask

endpackage : wls_sim_pkg

`endif