# 单端口 ROM

*rom_1port*

---

## 模块简述

单端口只读存储器。内容在 `initial` 里填好，运行中不能写。`REG_OUT=1` 时寄存读，延迟 1 拍；`REG_OUT=0` 时组合读，地址变了输出立刻跟着变。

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
// rom_1port — 单端口 ROM
// initial 填表；REG_OUT=1 寄存读（1 拍），REG_OUT=0 组合读。
module rom_1port #(
        parameter int DATA_W  = 8,
        parameter int DEPTH   = 16,
        parameter bit REG_OUT = 1'b1
    )(
        input  logic                         clk,
        input  logic [$clog2(DEPTH)-1:0]     addr,
        output logic [DATA_W-1:0]            dout
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "rom_1port: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "rom_1port: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = DATA_W'(i);
        end
    end

    generate
        if (REG_OUT) begin : g_reg
            always_ff @(posedge clk) begin
                dout <= mem[addr];
            end
        end
        else begin : g_comb
            assign dout = mem[addr];
        end
    endgenerate

endmodule : rom_1port

`default_nettype wire
```

## 注意事项

- 这里的表是学习用的，`mem[i] = i`。换成查找表时，只改 `initial` 里的赋值。
- `initial` 里的 `for` 在编译期展开，不是运行时一拍写一个地址。
- 组合读时 `clk` 悬空不用。要对外仍留这个端口，避免两种模式下端口列表不一样。
