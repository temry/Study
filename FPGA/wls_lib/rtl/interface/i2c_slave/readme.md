# i2c_slave

7 位地址从机。`clk` 里采样 `scl`/`sda`，时钟要高于 SCL。

`sda_oe=1` 把 SDA 拉低。地址等于 `DEV_ADDR` 才 ACK。写方向每收满 1 字节拉高 `rx_valid`。读方向 MSB 先把 `tx_data` 送出去，主机 NACK 后回到空闲。
