# crc_8b

CRC-8，每拍 `valid` 吃一个字节，MSB first。默认多项式 `POLY=8'h07`（x^8+x^2+x+1），初值 `INIT=8'h00`。`clr` 回到初值。
