# 真双端口 RAM

*ram_dp_true*

---

## 模块简述

同一时钟上有两套端口，A 和 B 都能读也能写。读延迟 1 拍，同拍同地址读到的是写入前的旧值。两边同时写同一地址时，只保留 A 的数据。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 数据位宽，默认 8 |
| `DEPTH` | int | 深度，默认 16（≥ 2） |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 时钟 |
| `we_a` / `we_b` | input | 端口 A / B 写使能 |
| `addr_a` / `addr_b` | input | 各自地址 |
| `din_a` / `din_b` | input | 各自写数据 |
| `dout_a` / `dout_b` | output | 各自读数据，下一拍稳定 |

## 原理介绍

两个端口各用自己的地址访问同一块 `mem`。`dout_* <= mem[addr_*]` 是非阻塞赋值，所以本拍读到的是旧值。

同时写不同地址时，两笔都写入。同时写同一地址时，`same_addr_wr` 挡住 B，只执行 `mem[addr_a] <= din_a`，避免同一存储单元被赋两次、结果不确定。

## 完整代码

```systemverilog
// ram_dp_true — 真双端口 RAM（同一时钟，两套独立读写）
// 读延迟 1 拍，read-first。同地址双写：端口 A 优先，B 的写丢弃。
module ram_dp_true #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16
    )(
        input  logic                         clk,
        input  logic                         we_a,
        input  logic [$clog2(DEPTH)-1:0]     addr_a,
        input  logic [DATA_W-1:0]            din_a,
        output logic [DATA_W-1:0]            dout_a,
        input  logic                         we_b,
        input  logic [$clog2(DEPTH)-1:0]     addr_b,
        input  logic [DATA_W-1:0]            din_b,
        output logic [DATA_W-1:0]            dout_b
    );
    `default_nettype none

    static_assert (DEPTH >= 2, "ram_dp_true: DEPTH must be >= 2");
    static_assert (DATA_W >= 1, "ram_dp_true: DATA_W must be >= 1");

    logic [DATA_W-1:0] mem [DEPTH];

    logic same_addr_wr;
    assign same_addr_wr = we_a && we_b && (addr_a == addr_b);

    always_ff @(posedge clk) begin
        if (we_a) begin
            mem[addr_a] <= din_a;
        end
        if (we_b && !same_addr_wr) begin
            mem[addr_b] <= din_b;
        end
        dout_a <= mem[addr_a];
        dout_b <= mem[addr_b];
    end

endmodule : ram_dp_true

`default_nettype wire
```

## 注意事项

- 和伪双口的差别：这里两个口都能写。伪双口只有一个写口、一个读口。
- 同地址双写的优先级是约定出来的，A 优先。不写这条规则时，综合结果不一定可预测。
- 两个口共用一个时钟。FPGA 里的真双口 BRAM 还可以两边各用一个时钟，那是另一类模型。
