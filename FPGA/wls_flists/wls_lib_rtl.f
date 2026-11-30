# Synthesis: global pkg + per-IP pkg + RTL (paths relative to wls_flists/)

-f wls_pkg.f

../wls_lib/rtl/async_rst_sync_release/pkg/async_rst_sync_release_pkg.sv
../wls_lib/rtl/async_rst_sync_release/rtl/async_rst_sync_release.sv

../wls_lib/rtl/sync_2stage/pkg/sync_2stage_pkg.sv
../wls_lib/rtl/sync_2stage/rtl/sync_2stage.sv

../wls_lib/rtl/sync_3stage/pkg/sync_3stage_pkg.sv
../wls_lib/rtl/sync_3stage/rtl/sync_3stage.sv

../wls_lib/rtl/pulse_sync/pkg/pulse_sync_pkg.sv
../wls_lib/rtl/pulse_sync/rtl/pulse_sync.sv

../wls_lib/rtl/gray_sync/pkg/gray_sync_pkg.sv
../wls_lib/rtl/gray_sync/rtl/gray_sync.sv

../wls_lib/rtl/sync_fifo/pkg/sync_fifo_pkg.sv
../wls_lib/rtl/sync_fifo/rtl/sync_fifo.sv