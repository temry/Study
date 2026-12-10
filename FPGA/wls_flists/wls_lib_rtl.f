# Synthesis: global pkg + per-IP pkg + RTL (paths relative to wls_flists/)

-f wls_pkg.f

../wls_lib/rtl/cdc_sync/async_rst_sync_release/pkg/async_rst_sync_release_pkg.sv
../wls_lib/rtl/cdc_sync/async_rst_sync_release/rtl/async_rst_sync_release.sv

../wls_lib/rtl/sync_2stage/pkg/sync_2stage_pkg.sv
../wls_lib/rtl/sync_2stage/rtl/sync_2stage.sv

../wls_lib/rtl/sync_3stage/pkg/sync_3stage_pkg.sv
../wls_lib/rtl/sync_3stage/rtl/sync_3stage.sv

../wls_lib/rtl/cdc_sync/sync_stage/rtl/sync_stage.sv

../wls_lib/rtl/cdc_sync/pulse_sync/pkg/pulse_sync_pkg.sv
../wls_lib/rtl/cdc_sync/pulse_sync/rtl/pulse_sync.sv

../wls_lib/rtl/cdc_sync/gray_sync/pkg/gray_sync_pkg.sv
../wls_lib/rtl/cdc_sync/gray_sync/rtl/gray_sync.sv

../wls_lib/rtl/cdc_sync/bin2gray/rtl/bin2gray.sv

../wls_lib/rtl/cdc_sync/gray2bin/rtl/gray2bin.sv

../wls_lib/rtl/fifo_storage/sync_fifo/rtl/sync_fifo.sv

../wls_lib/rtl/fifo_storage/async_fifo/rtl/async_fifo.sv

../wls_lib/rtl/fifo_storage/ram_sp/rtl/ram_sp.sv

../wls_lib/rtl/fifo_storage/ram_dp_true/rtl/ram_dp_true.sv

../wls_lib/rtl/fifo_storage/ram_dp_simple/rtl/ram_dp_simple.sv

../wls_lib/rtl/fifo_storage/rom_1port/rtl/rom_1port.sv

../wls_lib/rtl/clk_rst/clk_div_even/rtl/clk_div_even.sv

../wls_lib/rtl/clk_rst/clk_div_odd/rtl/clk_div_odd.sv

../wls_lib/rtl/clk_rst/clk_div_half/rtl/clk_div_half.sv

../wls_lib/rtl/clk_rst/clk_en_gen/rtl/clk_en_gen.sv

../wls_lib/rtl/clk_rst/sync_rst_gen/rtl/sync_rst_gen.sv

../wls_lib/rtl/fsm_basic/fsm_3stage_demo/rtl/fsm_3stage_demo.sv

../wls_lib/rtl/fsm_basic/parity_gen/rtl/parity_gen.sv

../wls_lib/rtl/fsm_basic/parity_check/rtl/parity_check.sv

../wls_lib/rtl/fsm_basic/crc_8b/rtl/crc_8b.sv

../wls_lib/rtl/fsm_basic/crc_check_8b/rtl/crc_check_8b.sv

../wls_lib/rtl/interface/uart_tx/rtl/uart_tx.sv

../wls_lib/rtl/interface/uart_rx/rtl/uart_rx.sv

../wls_lib/rtl/interface/spi_master/rtl/spi_master.sv

../wls_lib/rtl/interface/spi_slave/rtl/spi_slave.sv

../wls_lib/rtl/interface/i2c_master/rtl/i2c_master.sv

../wls_lib/rtl/interface/i2c_slave/rtl/i2c_slave.sv

../wls_lib/rtl/axi_bus/axi_lite_slave/rtl/axi_lite_slave.sv

../wls_lib/rtl/axi_bus/axi_lite_master/rtl/axi_lite_master.sv

../wls_lib/rtl/axi_bus/axis_data_fifo/rtl/axis_data_fifo.sv

../wls_lib/rtl/axi_bus/axis_width_conv/rtl/axis_width_conv.sv
