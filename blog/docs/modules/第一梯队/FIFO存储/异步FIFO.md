# 异步 FIFO

*async_fifo*

---

## 模块简述

异步（双时钟）FIFO，写/读端有独立时钟与复位。读写指针经 Gray 码跨时钟域同步，满标志在写域判定、空标志在读域判定。读数据为经典寄存读。

## 参数定义

| 参数 | 类型 | 说明 |
|------|------|------|
| `DATA_W` | int | 数据位宽，默认 8 |
| `DEPTH` | int | 深度，默认 16（须为 2 的幂） |
| `SYNC_STAGES` | int | Gray 指针同步级数，默认 2 |

## 端口定义

| 端口 | 方向 | 说明 |
|------|------|------|
| `wr_clk` | input | 写时钟 |
| `wr_rst_n` | input | 写域复位，**低有效** |
| `wr_en` | input | 写使能 |
| `wr_data` | input | 写数据 |
| `wr_full` | output | 满标志（写域判定） |
| `wr_overflow` | output | 溢出标志（满时仍写） |
| `rd_clk` | input | 读时钟 |
| `rd_rst_n` | input | 读域复位，**低有效** |
| `rd_en` | input | 读使能 |
| `rd_data` | output | 读数据 |
| `rd_empty` | output | 空标志（读域判定） |

## 原理介绍

异步 FIFO 用于两个独立时钟域之间的数据缓冲。核心难点是指针的跨时钟域传递：`wr_ptr` 和 `rd_ptr` 各为 `ADDR_W+1` 位（低位寻址存储，MSB 区分空满）。指针经 Gray 码编码后（相邻值只差 1 bit）由 `gray_sync` 同步到对端：写域拿到同步后的 `rd_ptr_on_wr` 判**满**，读域拿到同步后的 `wr_ptr_on_rd` 判**空**。同步延迟使空满标志略偏保守（短暂假满/假空），但不会破坏 CDC 安全。

## 完整代码

```systemverilog
// Module
module async_fifo #(
        parameter int DATA_W        = 8,
        parameter int DEPTH         = 16,
        parameter int SYNC_STAGES   = 2
    )(
        input  logic                    wr_clk,
        input  logic                    wr_rst_n,
        input  logic                    wr_en,
        input  logic [DATA_W-1:0]       wr_data,
        output logic                    wr_full,
        output logic                    wr_overflow,
        input  logic                    rd_clk,
        input  logic                    rd_rst_n,
        input  logic                    rd_en,
        output logic [DATA_W-1:0]       rd_data,
        output logic                    rd_empty
    );
    `default_nettype none

    localparam int ADDR_W = $clog2(DEPTH);
    localparam int PTR_W    = ADDR_W + 1;

    logic [DATA_W-1:0] mem [DEPTH];

    logic [PTR_W-1:0] wr_ptr;
    logic [PTR_W-1:0] rd_ptr;

    logic [PTR_W-1:0] wr_ptr_on_rd;
    logic [PTR_W-1:0] rd_ptr_on_wr;

    gray_sync #(
            .WIDTH(PTR_W),
            .DEST_SYNC_STAGES(SYNC_STAGES)
        ) u_wr_ptr_to_rd (
            .src_clk    (wr_clk),
            .src_rst_n  (wr_rst_n),
            .src_bin_i  (wr_ptr),
            .dst_clk    (rd_clk),
            .dst_rst_n  (rd_rst_n),
            .dst_bin_o  (wr_ptr_on_rd)
        );

    gray_sync #(
            .WIDTH(PTR_W),
            .DEST_SYNC_STAGES(SYNC_STAGES)
        ) u_rd_ptr_to_wr (
            .src_clk    (rd_clk),
            .src_rst_n  (rd_rst_n),
            .src_bin_i  (rd_ptr),
            .dst_clk    (wr_clk),
            .dst_rst_n  (wr_rst_n),
            .dst_bin_o  (rd_ptr_on_wr)
        );

    assign rd_empty = (wr_ptr_on_rd == rd_ptr);
    assign wr_full  = (wr_ptr[PTR_W-1] != rd_ptr_on_wr[PTR_W-1])
                   && (wr_ptr[PTR_W-2:0] == rd_ptr_on_wr[PTR_W-2:0]);

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr <= '0;
        end
        else if (wr_en && !wr_full) begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr                  <= wr_ptr + 1'b1;
        end
    end

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_overflow <= 1'b0;
        end
        else begin
            wr_overflow <= wr_en && wr_full;
        end
    end

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr <= '0;
        end
        else if (rd_en && !rd_empty) begin
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_data <= '0;
        end
        else if (rd_en && !rd_empty) begin
            rd_data <= mem[rd_ptr[ADDR_W-1:0]];
        end
    end

endmodule : async_fifo

`default_nettype wire
```

## 注意事项

- `DEPTH` 必须为 2 的幂，否则 MSB 区分空满的机制失效。
- 空满标志存在同步延迟，会短暂**偏保守**（假满/假空），不会丢失数据或破坏 CDC 安全。
- 读数据是寄存读（`rd_en` 后一拍有效），与 `sync_fifo` 的 FWFT 组合读不同。
