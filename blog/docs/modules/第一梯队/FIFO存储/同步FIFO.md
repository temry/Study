# 同步 FIFO

*sync_fifo*

---

## 模块简述

同时钟域、等宽 FIFO，用于数据缓冲。采用二进制指针 + 额外 MSB 位区分空满。读模式由 `FWFT` 参数选择：默认 1 = FWFT（First Word Fall Through，首字直通），0 = 标准读（读延迟 1 拍）。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 数据位宽，默认 8 |
| `DEPTH` | int | 深度，默认 16（须为 2 的幂） |
| `FWFT` | int | 读模式，默认 1：1 = 首字直通（组合输出），0 = 标准读（寄存输出，读延迟 1 拍） |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `clk` | input | 时钟 |
| `rst_n` | input | 复位，**低有效** |
| `wr_en` | input | 写使能 |
| `wr_data` | input | 写数据 |
| `rd_en` | input | 读使能 |
| `rd_data` | output | 读数据 |
| `empty` | output | 空标志 |
| `full` | output | 满标志 |
| `count` | output | 当前深度 |
| `overflow` | output | 溢出标志（满时仍写） |

## 原理介绍

FIFO 用读、写指针维护队列，核心是**空满判断**。本模块把指针多加一位 MSB（`ADDR_W+1` 位）：

- **空**：`wr_ptr == rd_ptr`（读追上了写）
- **满**：低位相等、MSB 不等（写比读多跑了一整圈 DEPTH）

读模式可选：**FWFT=1**（默认）时，非空 `rd_data` 组合逻辑直接输出队头 `mem[rd_ptr]`，`rd_en` 一拍取走并递增读指针；空时若有写，则旁路 `wr_data` 实现首字同拍可见。**FWFT=0** 时 `rd_data` 寄存输出，`rd_en` 有效的下一拍才给出队头，即读延迟 1 拍。

## 完整代码

```systemverilog
module sync_fifo #(
        parameter int DATA_W = 8,
        parameter int DEPTH  = 16,
        parameter int FWFT   = 1
    )(
        input  logic                    clk,
        input  logic                    rst_n,
        input  logic                    wr_en,
        input  logic [DATA_W-1:0]       wr_data,
        input  logic                    rd_en,
        output logic [DATA_W-1:0]       rd_data,
        output logic                    empty,
        output logic                    full,
        output logic [$clog2(DEPTH):0]  count,
        output logic                    overflow
    );
    `default_nettype none
    localparam int ADDR_W = $clog2(DEPTH);
    logic [DATA_W-1:0] mem [DEPTH];
    logic [ADDR_W:0] wr_ptr;
    logic [ADDR_W:0] rd_ptr;
	// 空判断
    assign empty  = (wr_ptr == rd_ptr);
    // 满判断
    assign full   = (wr_ptr[ADDR_W] != rd_ptr[ADDR_W]) && (wr_ptr[ADDR_W-1:0] == rd_ptr[ADDR_W-1:0]);
    // 数据量判断
    assign count  = wr_ptr - rd_ptr;
    // 队首元素
    logic [DATA_W-1:0] rd_head;
    assign rd_head = mem[rd_ptr[ADDR_W-1:0]];
	// 写指针与写数据控制
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end
        else if (wr_en && !full) begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr                  <= wr_ptr + 1'b1;
        end
    end
	// 读指针控制
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_ptr <= '0;
        end
        else if (rd_en && !empty) begin
            rd_ptr <= rd_ptr + 1'b1;
        end
    end
    // 读数据输出：FWFT=1 组合直通队头；FWFT=0 寄存输出，读延迟 1 拍
    generate
        if (FWFT) begin : g_fwft
            // 非空即输出队头；空且有写时旁路 wr_data，首字同拍可见
            assign rd_data = empty ? (wr_en ? wr_data : '0) : rd_head;
        end
        else begin : g_std
            logic [DATA_W-1:0] rd_data_q;
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    rd_data_q <= '0;
                end
                else if (rd_en && !empty) begin
                    rd_data_q <= rd_head;
                end
            end
            assign rd_data = rd_data_q;
        end
    endgenerate
    // 写溢出标志位
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            overflow <= 1'b0;
        end
        else begin
            overflow <= wr_en && full;
        end
    end

endmodule : sync_fifo

`default_nettype wire
```

## 注意事项

- `DEPTH` 必须为 2 的幂，否则 MSB 区分空满的机制失效。
- FWFT 模式下 `rd_data` 是组合逻辑输出，非空即可见队头，读取时序上需注意与 `rd_en` 的配合。
- `FWFT=0` 为标准读模式：`rd_data` 寄存输出，读延迟 1 拍，接口更接近带读使能的普通同步 FIFO。
- 同时钟域 FIFO 指针无需跨时钟域同步，空满判断是组合逻辑直接比较；跨时钟域场景需用 Gray 码指针。
