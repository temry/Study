# Blog 部署（VitePress）

本文件给 Agent 说明 **FPGA 学习博客** 的启动、写文章、构建与部署方式。

> 博客是 VitePress 项目，位于 Git 仓库根的 `blog/` 子目录，随整个 `Study` 仓库一起 push。

## 概览

| 项 | 值 |
|----|-----|
| 博客根目录 | `C:\Users\PKU PRCC\Desktop\FPGA\blog\` |
| 技术栈 | VitePress `1.6.4` + Vue `3.5.x` |
| 代码高亮 | Shiki + `@shikijs/langs/system-verilog` |
| 主题 | 强制深色（`appearance: 'force-dark'`）+ Night 配色 |
| Node.js | `C:\Program Files\nodejs\`（`node` / `npm`） |

## 目录结构

```
blog/
├── package.json                # scripts: dev / build / serve
├── package-lock.json
├── .gitignore                  # 忽略 node_modules、dist、**/.vitepress/cache/
└── docs/
    ├── index.md                # 首页（hero + features）
    ├── modules/                # 每篇博客一个 .md（中文文件名）
    │   ├── 异步复位同步释放.md
    │   └── 单比特同步器.md
    └── .vitepress/
        ├── config.ts           # 站点配置 + SV 高亮 + Edge 自动打开
        └── theme/
            ├── index.ts        # 引入自定义 style.css
            └── style.css       # Night 配色 + 标题间距
```

## 本地开发（预览）

```powershell
$env:Path = "C:\Program Files\nodejs;" + $env:Path
Set-Location "C:\Users\PKU PRCC\Desktop\FPGA\blog"
npm run dev
```

- 输出地址 `http://localhost:5173/`（若 5173 被占会自动切 5174）。
- **启动时自动用 Edge 打开**（见 config.ts 的 `BROWSER` + `vite.server.open`）。
- dev server 热更新，改 `.md` / `config.ts` 会自动刷新，无需重启。

## 写新文章

1. 在 `docs/modules/` 下新建 `xxx.md`（文件名建议中文，与现有风格一致）。
2. 文章结构（沿用现有模板）：

```markdown
# 标题

*模块名*

---

## 模块简述
...

## 参数定义
| 参数 | 类型 | 说明 |
|------|------|------|
| `X` | int | ... |

## 端口定义
| 端口 | 方向 | 说明 |
|------|------|------|

## 原理介绍
...

## 完整代码
```systemverilog
...
```

## 注意事项
...
```

3. 在 `docs/.vitepress/config.ts` 的 `sidebar` 对应分组 `items` 里加一条：

```ts
{ text: '新文章标题', link: '/modules/新文件名' }
```

4. 代码块语言标注用 ````systemverilog````，已配置别名映射到 `system-verilog`。

## 构建（生产）

```powershell
$env:Path = "C:\Program Files\nodejs;" + $env:Path
Set-Location "C:\Users\PKU PRCC\Desktop\FPGA\blog"
npm run build
```

产物输出到 `blog/docs/.vitepress/dist/`（被 `.gitignore` 忽略，不提交）。

## 部署

### 部署前必须先设置 base

仓库 `temry/Study` 是私有仓库。VitePress 部署到 GitHub Pages 前需在 `config.ts` 加：

```ts
base: '/Study/'
```

（对应 `https://<user>.github.io/Study/` 项目页路径；用户名主页则用 `'/'`。）

### GitHub Pages（需仓库公开或付费）

1. 仓库转公开：`gh repo edit temry/Study --visibility public`
2. 加 GitHub Actions workflow `.github/workflows/deploy.yml`，或本地：

```powershell
npm run build
# 把 dist 内容推到 gh-pages 分支（用 gh-pages 包或手动）
```

3. GitHub 仓库 Settings → Pages → Source 选 `gh-pages` 分支。

> 私有仓库的 GitHub Pages 需要 GitHub Pro/Team。若保持私有，改用 Vercel / Netlify / Cloudflare Pages 等免费托管。

## 关键配置说明（config.ts）

| 配置 | 作用 |
|------|------|
| `appearance: 'force-dark'` | 强制深色，用户不可切换 |
| `markdown.languages: [systemVerilog]` | 导入 `@shikijs/langs/system-verilog` 提供 SV 高亮 |
| `markdown.languageAlias` | 把 `systemverilog` 映射到 `system-verilog` |
| `process.env.BROWSER = '...msedge.exe'` | 指定 Edge |
| `vite.server.open: true` | dev 启动时自动打开浏览器 |

## Git 注意事项

- `blog/node_modules/`、`blog/docs/.vitepress/dist/`、`**/.vitepress/cache/` 均已忽略，勿手动 add。
- commit message 用**英文**，动词开头（`Add` / `Update` / `Fix`），末尾句号，例如：
  `Add blog post for sync_stage.`
- 仅用户明确要求时才 `commit / push`。
