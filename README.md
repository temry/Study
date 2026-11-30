# Study

个人学习与工程仓库。**FPGA / SystemVerilog** 相关代码与文档在子目录 **[`FPGA/`](./FPGA/)** 下。

| 路径 | 内容 |
|------|------|
| [`FPGA/wls_lib/`](./FPGA/wls_lib/) | 可移植 RTL 库（WLS） |
| [`FPGA/wls_flists/`](./FPGA/wls_flists/) | Vivado filelist、xvlog lint |
| [`FPGA/wls_doc/`](./FPGA/wls_doc/) | 模块清单、学习笔记 |
| [`agent/对话与项目纪要.md`](./agent/对话与项目纪要.md) | Cursor 对话摘要（Agent 用） |
| [`GITHUB_SETUP.md`](./GITHUB_SETUP.md) | Git / GitHub 路径与推送说明 |
| [`agent/`](./agent/) | 给 Cursor Agent 用的说明与脚本（人也可读） |

用 Cursor 编辑 RTL 时，建议 **打开本目录 `Study`**（仓库根），`.git` 与 [`.vscode/settings.json`](./.vscode/settings.json) 在此生效。

Agent 每会话会先读 [`agent/`](./agent/)（见 `.cursor/rules/agent-bootstrap.mdc`）。