# Workspace（Agent 上下文）

> 路径以 Windows 为准；用户时区 UTC+8。

## 根与打开方式

| 项 | 值 |
|----|-----|
| Git 仓库根 | `C:\Users\Temry\Desktop\Study` |
| RTL / 文档工程 | `Study\FPGA\` |
| **Cursor 工作区** | 打开 **`Study`**（不要只打开 `FPGA`），否则读不到根 `.vscode` |
| GitHub 远程（可能） | `temry/Study`（private） |
| Git / gh | `E:\S_Git`；`Study/.vscode/settings.json` 里 `git.path` 已指向 |

## 目录树（简）

```
Study/
├── agent/              ← 本目录（含 对话与项目纪要.md）
├── .vscode/settings.json
├── GITHUB_SETUP.md
├── FPGA/
│   ├── wls_lib/        # pkg/ + rtl/<ip>/
│   ├── wls_flists/     # 唯一 .f 目录
│   └── wls_doc/        # 人读笔记、模块清单
```

## xvlog / Verilog-HDL

- 扩展 **Verilog-HDL 1.29** + Vivado **xvlog**
- filelist（绝对路径）：`C:/Users/Temry/Desktop/Study/FPGA/wls_flists/wls_xvlog_lint.f`
- 生成：`Study/agent/refresh-xvlog-lint.ps1` 或 `FPGA/wls_flists/sync_xvlog_lint.ps1`
- `verilog.linting.xvlog.arguments` 在 **`Study/.vscode/settings.json`**；扩展不展开 `${workspaceFolder}`
- 改全局/局部 pkg 后：重跑脚本 → 重载窗口 → **Verilog: Rerun lint tool**（不必关开 RTL，但扩展常只 lint 当前文件）

## Git 协作

- 仅用户明确要求时再 **commit / push**
- 勿改 `git config`；勿 force push main
- push 凭据走 **`gh auth login`**，与 Cursor GitHub UI 登录无关

## 用户偏好（编码）

- Tab = **4 空格**（`editor.tabSize` 已设）
- 改动 **尽量小**，沿用现有 WLS 目录与命名
- `wls_lib/pkg` 只放**几乎所有 IP 共用**内容；每 IP 专用 → `rtl/<ip>/pkg/`
- 无单独顶层 `wls_drv`；filelist 只在 `wls_flists/`

## 仓库任务速查（Agent）

| 用户意图 | Agent 应做 |
|----------|------------|
| 新 IP / 实现模块 | 按 [`conventions.md`](./conventions.md)；改 `wls_lib_rtl.f`、`wls_sim.f`、`sync_xvlog_lint.ps1`；更新 `FPGA/wls_doc/常用模块.md` |
| import 红线 / xvlog | 核对 `wls_xvlog_lint.f` 与 `Study/.vscode/settings.json`；跑 `refresh-xvlog-lint.ps1` |
| 学习笔记 / 面试题 | `FPGA/wls_doc/` |
| Agent 约定 / 历史纪要 | `Study/agent/` |
| commit / push | 仅用户明确要求；见 `GITHUB_SETUP.md` |

## 常用命令

```powershell
# 仓库根 Study/
.\agent\refresh-xvlog-lint.ps1
```

```tcl
cd C:/Users/Temry/Desktop/Study/FPGA/wls_flists
read_verilog -sv -f wls_lib_rtl.f
```