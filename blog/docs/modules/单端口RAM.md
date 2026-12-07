# 单端口 RAM

*ram_sp*

---

## 模块简述

单端口 RAM：一个时钟、一套地址，读写共享端口。行为级描述，用于理解**读延迟 1 拍**和 **read-first（先读旧值）** 行为。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 数据位宽，默认 8 |
| `DEPTH` | int | 深度，默认 16（≥ 2） |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 时钟 |
| `we` | input | 写使能 |
| `addr` | input | 地址（$clog2(DEPTH) 位） |
| `din` | input | 写数据（DATA_W 位） |
| `dout` | output | 读数据（DATA_W 位），**下一拍才稳定** |

## 原理介绍

`dout` 是寄存输出（`always_ff` 内 `dout <= mem[addr]`），因此读数据在给出地址的**下一拍**才稳定——这就是"读延迟 1 拍"。当同一地址同拍读写时，由于非阻塞赋值，`dout <= mem[addr]` 采样的是**写入前**的旧值，新数据要下一拍再读才可见，即 read-first 行为。

## 完整代码

```systemverilog
// ram_sp — 单端口 RAM（行为级，读延迟 1 拍）
// 同一地址同拍读写：先读旧值（read-first），写在本拍写入存储体。
module ram_sp #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                         clk,
        input  logic                         we,
        input  logic [$clog2(DEPTH)-1:0]     addr,
        input  logic [DATA_W-1:0]            din,
        output logic [DATA_W-1:0]            dout
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "ram_sp: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "ram_sp: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    always_ff @(posedge clk) begin
        if (we) begin
            mem[addr] <= din;
        end
        dout <= mem[addr];
    end

endmodule : ram_sp

`default_nettype wire
```

## 注意事项

- 读数据有 **1 拍延迟**：本拍给地址，下一拍 `dout` 才有效。
- 同拍同地址读写是 **read-first**：`dout` 是写入前的旧值。
- 模块无复位端口，存储内容上电未定义；行为级描述通常会被综合工具推断为 BRAM 或分布式 RAM。
