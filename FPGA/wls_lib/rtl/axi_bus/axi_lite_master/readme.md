# axi_lite_master

AXI4-Lite 主机，一次 `start` 做单次读或写。

`write=1`：`AWVALID` 和 `WVALID` 同时拉高，先握手完的通道先撤，两路都完成后等 `B`。`write=0`：发 `AR`，再等 `R`。`done` 一拍，`resp` 是 `BRESP` 或 `RRESP`。
