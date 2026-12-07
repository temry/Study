import { defineConfig } from 'vitepress'
import systemVerilog from '@shikijs/langs/system-verilog'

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
  markdown: {
    languages: [systemVerilog],
    languageAlias: {
      systemverilog: 'system-verilog'
    }
  },
  themeConfig: {
    nav: [
      { text: '首页', link: '/' },
      { text: '模块', link: '/modules/异步复位同步释放' }
    ],
    sidebar: {
      '/modules/': [
        {
          text: 'CDC / 复位',
          items: [
            { text: '异步复位同步释放', link: '/modules/异步复位同步释放' },
            { text: '单比特同步器', link: '/modules/单比特同步器' },
            { text: '脉冲同步器', link: '/modules/脉冲同步器' },
            { text: '格雷码同步器', link: '/modules/格雷码同步器' },
            { text: '二进制转格雷码', link: '/modules/二进制转格雷码' },
            { text: '格雷码转二进制', link: '/modules/格雷码转二进制' },
            { text: '同步复位发生器', link: '/modules/同步复位发生器' }
          ]
        },
        {
          text: 'FIFO / 存储',
          items: [
            { text: '同步 FIFO', link: '/modules/同步FIFO' },
            { text: '异步 FIFO', link: '/modules/异步FIFO' },
            { text: '单端口 RAM', link: '/modules/单端口RAM' },
            { text: '真双端口 RAM', link: '/modules/真双端口RAM' },
            { text: '伪双端口 RAM', link: '/modules/伪双端口RAM' },
            { text: '单端口 ROM', link: '/modules/单端口ROM' }
          ]
        },
        {
          text: '时钟 / 分频',
          items: [
            { text: '偶数分频器', link: '/modules/偶数分频器' },
            { text: '奇数分频器', link: '/modules/奇数分频器' },
            { text: '半整数分频器', link: '/modules/半整数分频器' },
            { text: '时钟使能发生器', link: '/modules/时钟使能发生器' }
          ]
        }
      ]
    }
  }
})
