# sync_rst_gen

外部 `ext_rst_n` **异步拉低、同步释放**（`SYNC_STAGES` 级，默认 2）。同步链看到释放后，再保持 `rst_n` 为低 **`HOLD_CYCLES` 拍**（默认 4），然后拉高。

上电时若 `ext_rst_n` 已为高，同步链从 0 移入 1，同样会先保持若干拍再释放。
