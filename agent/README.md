# agent — Cursor Agent 工作区

本目录里的 **Markdown / 脚本** 主要给 **Cursor Agent** 读和执行，不是给 Vivado 或综合用的。

人类可读，但内容与 `FPGA/wls_doc/` 的学习笔记分工不同：这里放**仓库约定、路径、命令、协作偏好**的「机器友好」摘要。

## 文件

| 文件 | 用途 |
|------|------|
| [`workspace.md`](./workspace.md) | 目录树、绝对路径、Git/xvlog、开仓库方式 |
| [`conventions.md`](./conventions.md) | 加 IP / pkg / filelist 的硬性约定 |
| [`skills.md`](./skills.md) | **仅用户填写** — 希望 Agent 长期记住的说明 |
| [`SystemVerilog.md`](./SystemVerilog.md) | **仅用户填写** — SV 检查规则；**仅在你点名时**才对照检查 |
| [`对话与项目纪要.md`](./对话与项目纪要.md) | 历史对话摘要、IP 原理、Git/xvlog 答疑 |
| [`refresh-xvlog-lint.ps1`](./refresh-xvlog-lint.ps1) | 重生成 `wls_xvlog_lint.f`（改 pkg 或挪目录后） |
| [`blog.md`](./blog.md) | 博客（VitePress）启动、写文章、构建、部署 |

新开会话时：**`workspace.md`** → **`skills.md`**（用户备忘，可能为空）→ **`conventions.md`**（动 RTL）→ **`对话与项目纪要.md`**（查历史）。

已由 Cursor 项目规则 **`.cursor/rules/agent-bootstrap.mdc`**（`alwaysApply: true`）强制执行上述顺序（本地生效；`.cursor/` 默认不进 Git）。