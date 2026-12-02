# fsm_3stage_demo

三段式模板：`always_ff` 打状态，`always_comb` 算次态，另一个 `always_comb` 算输出。

`start` 在 `IDLE` 时启动，路径为 IDLE → LOAD → RUN → DONE → IDLE。`busy` 在 LOAD/RUN，`done` 在 DONE。
