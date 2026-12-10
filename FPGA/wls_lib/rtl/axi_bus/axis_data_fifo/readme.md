# axis_data_fifo

AXI4-Stream FIFO，内部例化 `sync_fifo`，把 `{tlast, tdata}` 一起存。

`s_tready` 在未满时为 1，`m_tvalid` 在非空时为 1。`DEPTH` 必须是 2 的幂。读侧是 FWFT：非空时 `m_tdata` 已经是队头。
