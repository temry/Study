# GitHub 与本仓库

Git / `gh` 安装在 **`E:\S_Git`**（见 `E:\S_Git\README.md`）。

## 工具路径

| 工具 | 路径 |
|------|------|
| git | `E:\S_Git\Git\cmd\git.exe` |
| gh | `E:\S_Git\gh\bin\gh.exe` |

用户 **Path** 已含 `E:\S_Git\shim`（`git`/`gh` 转发）、`Git\cmd`、`gh\bin`。**重开终端**后应能直接运行 `git`。

**PowerShell 注意**：`E:\S_Git\git-env.cmd` **不会**改当前 PS 的 PATH。若仍报错，执行：

`$env:Path = "E:\S_Git\shim;E:\S_Git\Git\cmd;E:\S_Git\gh\bin;" + $env:Path`

## 本地仓库

- 目录：`C:\Users\Temry\Desktop\Study`
- 分支：`main`，已有首笔提交
- `.gitignore` 已配置

## 推送到 GitHub（一次性）

```powershell
cd $env:USERPROFILE\Desktop\Study
gh auth login
gh auth setup-git
gh repo create Study --private --source=. --remote=origin --push
```

Cursor 设置里的 GitHub 连接与 `gh auth login` 是两套凭据，push 需要完成 `gh auth login`。