# Skills（用户写给 Agent）

> **只放你希望 Agent 长期记住的事。**  
> Agent **不得**在未征得你同意时修改、追加或往本文件里塞其它内容。

---

1. **上传 / 推送分支**：新建分支名按 **Cursor 编辑器当前日期时间（UTC+8）** 命名，样式示例：`2026_11.30_15:26 by Cursor`  
   - 模板：`{年}_{月}.{日}_{时}:{分} by Cursor`（示例里月为 `11`、日为 `30`，中间一点号，不强制补零）  
   - 实际 `git checkout -b` 时：Windows 分支名不能含 `:` 和空格，改为 `{年}_{月}.{日}_{时}-{分}_by_Cursor`（例：`2026_11.30_15-26_by_Cursor`），与上为同一规则的可提交写法。

2. **上传分支时的范围与远程**：把 **`Study` 文件夹（Git 仓库根，`C:\Users\Temry\Desktop\Study`）** 里已纳入版本管理的内容推到 **`Study` 仓库**（如 GitHub `temry/Study`）。在仓库根执行 `git add` / `commit` / `push`，包含 `FPGA/`、`agent/` 等子目录，**不要**只推送 `FPGA` 子目录或假定另一套独立仓库。

3. **`git push` 前走代理（Clash Verge 等）**：先设  
   `HTTP_PROXY=http://127.0.0.1:7897`、`HTTPS_PROXY=http://127.0.0.1:7897`（或对应当前会话再执行 `git -c http.proxy=http://127.0.0.1:7897`）。  
   若推送仍失败（如 `Connection was reset`）：**先查清本机可用的 HTTP 代理**，再按查到的地址推送，顺序建议：  
   - 读 Windows 系统代理：`ProxyEnable=1` 时的 `ProxyServer`（常为 `127.0.0.1:端口`）  
   - 若无或未开，探测本机常见端口是否在监听（如 7897、7890、7891、10808、10809 等），取 **TcpTestSucceeded** 的端口拼成 `http://127.0.0.1:<端口>`  
   - 用找到的代理重试 `git push`（可再加 `-c http.version=HTTP/1.1`）

4. **推送成功后改 GitHub 默认主分支**：每次按第 1 条新建并 **push 成功** 后，把 **`Study` 仓库**（如 `temry/Study`）在 GitHub 上的 **Default 分支** 设为**刚推送上去的那条分支名**（不再保持 `main` 为默认，除非本次 push 的就是 `main`）。优先在仓库根用：  
   `gh repo edit --default-branch <刚推送的分支名>`  
   或在同一代理环境下调用 GitHub API；失败时告知用户到 **Settings → General → Default branch** 手动切换。

5. **改代码时保留你的注释**：修改 RTL、pkg、脚本等时，**不要改动或删除你已写好的注释**（`//`、`/* */`、`///` 等）；只改逻辑所必需的最小范围。若必须动到某段注释（例如行号对不上、与代码矛盾），**先说明原因并征得你同意**；未经同意可新增注释，勿覆盖或删掉你的原话。