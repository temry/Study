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
      { text: '模块', link: '/modules/第一梯队/CDC同步/异步复位同步释放' }
    ],
    sidebar: {
      '/modules/': [
        {
          text: '第一梯队',
          items: [
            {
              text: 'CDC / 同步',
              collapsed: false,
              items: [
                { text: '异步复位同步释放', link: '/modules/第一梯队/CDC同步/异步复位同步释放' },
                { text: '单比特同步器', link: '/modules/第一梯队/CDC同步/单比特同步器' },
                { text: '脉冲同步器', link: '/modules/第一梯队/CDC同步/脉冲同步器' },
                { text: '格雷码同步器', link: '/modules/第一梯队/CDC同步/格雷码同步器' },
                { text: '二进制转格雷码', link: '/modules/第一梯队/CDC同步/二进制转格雷码' },
                { text: '格雷码转二进制', link: '/modules/第一梯队/CDC同步/格雷码转二进制' }
              ]
            },
            {
              text: 'FIFO / 存储',
              collapsed: false,
              items: [
                { text: '同步 FIFO', link: '/modules/第一梯队/FIFO存储/同步FIFO' },
                { text: '异步 FIFO', link: '/modules/第一梯队/FIFO存储/异步FIFO' },
                { text: '单端口 RAM', link: '/modules/第一梯队/FIFO存储/单端口RAM' },
                { text: '真双端口 RAM', link: '/modules/第一梯队/FIFO存储/真双端口RAM' },
                { text: '伪双端口 RAM', link: '/modules/第一梯队/FIFO存储/伪双端口RAM' },
                { text: '单端口 ROM', link: '/modules/第一梯队/FIFO存储/单端口ROM' }
              ]
            },
            {
              text: '时钟 / 分频 / 复位',
              collapsed: false,
              items: [
                { text: '偶数分频器', link: '/modules/第一梯队/时钟分频复位/偶数分频器' },
                { text: '奇数分频器', link: '/modules/第一梯队/时钟分频复位/奇数分频器' },
                { text: '半整数分频器', link: '/modules/第一梯队/时钟分频复位/半整数分频器' },
                { text: '时钟使能发生器', link: '/modules/第一梯队/时钟分频复位/时钟使能发生器' },
                { text: '同步复位发生器', link: '/modules/第一梯队/时钟分频复位/同步复位发生器' }
              ]
            },
            {
              text: '串并 / 算子',
              collapsed: false,
              items: [
                { text: '串并转换器', link: '/modules/第一梯队/串并算子/串并转换器' },
                { text: '并串转换器', link: '/modules/第一梯队/串并算子/并串转换器' },
                { text: '超前进位加法器', link: '/modules/第一梯队/串并算子/超前进位加法器' },
                { text: '移位相加乘法器', link: '/modules/第一梯队/串并算子/移位相加乘法器' },
                { text: '桶形移位器', link: '/modules/第一梯队/串并算子/桶形移位器' }
              ]
            }
          ]
        }
      ]
    }
  }
})
