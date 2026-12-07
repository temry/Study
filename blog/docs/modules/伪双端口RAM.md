# 伪双端口 RAM

*ram_dp_simple*

---

## 模块简述

同一时钟上一个写口、一个读口，地址各自独立。写的时候不必停读。读延迟 1 拍；读写同一地址时，读到的是写入前的旧值。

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
| `waddr` | input | 写地址 |
| `din` | input | 写数据 |
| `raddr` | input | 读地址 |
| `dout` | output | 读数据，下一拍稳定 |

## 原理介绍

写和读走不同的地址。`we` 为 1 时 `mem[waddr] <= din`，每个时钟沿同时 `dout <= mem[raddr]`。读口没有写使能，所以这是伪双口，不是真双口。

`waddr == raddr` 时，非阻塞赋值让 `dout` 采到旧数据，新数据下一拍再用同一读地址才能看到。

## 完整代码

```systemverilog
// ram_dp_simple — 伪双端口 RAM（一写一读，同一时钟）
// 写口、读口地址独立；读延迟 1 拍。同地址同拍：读到写入前的旧值。
module ram_dp_simple #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                         clk,
        input  logic                         we,
        input  logic [$clog2(DEPTH)-1:0]     waddr,
        input  logic [DATA_W-1:0]            din,
        input  logic [$clog2(DEPTH)-1:0]     raddr,
        output logic [DATA_W-1:0]            dout
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "ram_dp_simple: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "ram_dp_simple: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    always_ff @(posedge clk) begin
        if (we) begin
            mem[waddr] <= din;
        end
        dout <= mem[raddr];
    end

endmodule : ram_dp_simple

`default_nettype wire
```

## 注意事项

- 读口不能写。两边都要写时用真双口 `ram_dp_true`。
- 单端口 RAM 只有一套地址，读写不能同时指向不同单元。伪双口可以一边写 `waddr`，一边读 `raddr`。
- 没有复位，上电内容未定义。
