# crc_check_8b

算法与 `crc_8b` 相同。数据字节之后再送收到的 CRC 字节，然后拉 `frame_end`。余数不是 0 则 `err=1`（`INIT=0` 且无最终异或时）。

`frame_end` 与最后一拍 `valid` 可以同一拍。
