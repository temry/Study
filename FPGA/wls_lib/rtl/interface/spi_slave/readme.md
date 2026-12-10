# spi_slave

SPI 从机。在系统时钟里对 `sclk`、`cs_n` 做同步和边沿检测，所以 `clk` 要明显高于 SCLK。

`cs_n` 下降沿装入 `tx_data`。收满 `DATA_W` 位后 `rx_valid` 拉高一拍。`CPOL`、`CPHA`、`LSB_FIRST` 要和主机一致。
