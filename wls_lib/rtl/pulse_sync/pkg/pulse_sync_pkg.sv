// -----------------------------------------------------------------------------
// pulse_sync_pkg — constants for this IP only
// -----------------------------------------------------------------------------

`ifndef PULSE_SYNC_PKG_SV
`define PULSE_SYNC_PKG_SV

package pulse_sync_pkg;

    // 目标域 toggle 同步级数（复用 sync_2stage / sync_3stage）
    parameter int DEST_SYNC_STAGES_DEFAULT = 2;

    // 源域两次事件之间建议至少间隔的 src_clk 周期数（toggle 方案需上一跳变已被采样）
    parameter int MIN_SRC_EVENT_GAP_CYCLES = 4;

endpackage : pulse_sync_pkg

`endif