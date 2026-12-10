# axi_lite_slave

AXI4-Lite 从机，内部 `REG_N` 个寄存器（2 的幂）。

写：`AW` 和 `W` 都到齐后按 `WSTRB` 写入，再拉 `BVALID`。读：`AR` 握手的下一拍 `RVALID`。地址字节对齐后的低位选寄存器。`BRESP`/`RRESP` 固定 OKAY。
