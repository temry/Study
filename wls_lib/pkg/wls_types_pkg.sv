// -----------------------------------------------------------------------------
// wls_types_pkg — library-wide types (wls_lib/pkg)
// -----------------------------------------------------------------------------

`ifndef WLS_TYPES_PKG_SV
`define WLS_TYPES_PKG_SV

package wls_types_pkg;

    typedef enum logic {
        ACTIVE_LOW  = 1'b0,
        ACTIVE_HIGH = 1'b1
    } active_level_e;

    typedef struct packed {
        logic valid;
        logic ready;
    } valid_ready_t;

endpackage : wls_types_pkg

`endif