# 单端口 ROM

*rom_1port*

---

## 模块简述

单端口只读存储器。表的内容在 `initial` 里写好，运行过程中不能再写。`REG_OUT=1` 时，读数据先打一拍，地址变化后要等下一个时钟才出现在输出上。`REG_OUT=0` 时是组合读，地址一变，输出立刻跟着变。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 数据位宽，默认 8 |
| `DEPTH` | int | 深度，默认 16（≥ 2） |
| `REG_OUT` | bit | 1：寄存读（默认）；0：组合读 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 时钟。组合读时不使用 |
| `addr` | input | 读地址 |
| `dout` | output | 读数据 |

## 原理介绍

`initial` 把 `mem[i]` 写成 `i`，综合时这些初值进 ROM 初始化。没有写端口，所以存储体不会被运行中的逻辑改掉。

`generate` 按 `REG_OUT` 二选一：

- 寄存读：`dout <= mem[addr]`，和 RAM 一样晚 1 拍，时序更好。
- 组合读：`dout = mem[addr]`，本拍地址对应本拍数据，组合路径更长。

## 完整代码

```systemverilog
// 单端口 ROM
module rom_1port #(
            parameter int DATA_W = 8,
            parameter int DEPTH = 16,
            parameter bit REG_OUT = 1'b1
        )(
        input  logic                    clk,
        input  logic [$clog2(DEPTH)-1:0] addr,
        output logic [DATA_W-1:0]        dout
    );
    `default_nettype none
    // mem[DEPTH]和mem[DEPTH-1:0]效果一致，下标都是0到DEPTH-1
    logic[DATA_W-1:0] mem[DEPTH-1:0];
    // initial 里的值必须在编译时就能算成常数，综合才会把它写进比特流。
    // 用到输入、时钟，或者要等仿真跑起来才知道的值，综合会报错或丢掉。
    initial begin
        for(int i=0; i<DEPTH; i++) begin
            // '1和'b1是有区别的，赋值给8位变量时：'1:1111_1111 ；'b1:0000_0001
            mem[i] = '0;
        end
    end
    generate
        // 这里的 begin-end 块的命名 g_ff 和 g_comb 可以删掉
        // 两种情况下一定不能删除: 
        // 1. 块里面新声明了线或寄存器，外面要用层次路径访问，例如 u_rom.g_ff.xxx
        // 2. generate for 复制出多份，外面要区分是第几份，例如 g_rom[i].dout
        if(REG_OUT) begin: g_ff
            always_ff@(posedge clk) begin
                dout <= mem[addr];
            end
        end
        else begin: g_comb
            assign dout = mem[addr];
        end
    endgenerate
    `default_nettype wire
endmodule: rom_1port
```

## 注意事项

- 组合读时 `clk` 悬空不用。要对外仍留这个端口，避免两种模式下端口列表不一样。
