import { defineConfig } from 'vitepress'
import systemVerilog from '@shikijs/langs/system-verilog'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import publishIndex from '../上线索引.json'

const docsDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')

type Page = { text: string; link: string }
type Group = { text: string; items: Page[] }
type Tier = { text: string; items: Group[] }

const tiers = (publishIndex as { sidebar: Tier[] }).sidebar

function pageFiles(items: Page[]): string[] {
  return items.map((item) => item.link.replace(/^\//, '') + '.md')
}

const published = new Set(tiers.flatMap((tier) => tier.items.flatMap((group) => pageFiles(group.items))))

function walkMd(dir: string): string[] {
  const out: string[] = []
  for (const name of fs.readdirSync(dir)) {
    const abs = path.join(dir, name)
    if (fs.statSync(abs).isDirectory()) {
      out.push(...walkMd(abs))
    } else if (name.endsWith('.md') && name !== 'index.md') {
      out.push(path.relative(docsDir, abs).split(path.sep).join('/'))
    }
  }
  return out
}

const srcExclude = walkMd(path.join(docsDir, 'modules')).filter((file) => !published.has(file))

const sidebar = tiers
  .map((tier) => ({
    text: tier.text,
    items: tier.items
      .filter((group) => group.items.length > 0)
      .map((group) => ({
        text: group.text,
        collapsed: false,
        items: group.items
      }))
  }))
  .filter((tier) => tier.items.length > 0)

const firstLink = sidebar[0]?.items[0]?.items[0]?.link ?? '/'

// 指定 dev server 自动打开时使用 Edge 浏览器
process.env.BROWSER = 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe'

export default defineConfig({
  base: '/Study/',
  lang: 'zh-CN',
  title: 'FPGA 学习笔记',
  description: 'FPGA 工程师学习笔记：SystemVerilog 模块、通信协议、面试题',
  appearance: 'force-dark',
  vite: {
    server: {
      open: true
    }
  },
  srcExclude,
  markdown: {
    languages: [systemVerilog],
    languageAlias: {
      systemverilog: 'system-verilog'
    }
  },
  themeConfig: {
    nav: [
      { text: '首页', link: '/' },
      { text: '模块', link: firstLink }
    ],
    sidebar: {
      '/modules/': sidebar
    }
  }
})
