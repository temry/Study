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
            parameter int DATA_W = 8,
            parameter int DEPTH = 16,
            parameter int SYNC_STAGES = 2
        )(
        input  logic wr_clk,
        input  logic wr_rst_n,
        input  logic wr_en,
        input  logic[DATA_W-1:0] wr_data,

        input  logic rd_clk,
        input  logic rd_rst_n,
        input  logic rd_en,
        output logic[DATA_W-1:0] rd_data,

        output logic rd_empty,
        output logic wr_full,
        output logic wr_overflow,
    );
    `default_nettype none
    localparam int ADDR_W = $clog2(DEPTH);
    logic[DATA_W-1:0] mem[DEPTH];
    logic[ADDR_W:0] wr_ptr;
    logic[ADDR_W:0] rd_ptr;
    // 任一端复位，两边一起异步拉低，再按各自时钟同步释放
    logic rst_n_both;
    logic wr_rst_sync_n;
    logic rd_rst_sync_n;
    assign rst_n_both = wr_rst_n & rd_rst_n;
    sync_rst_gen #(
            .SYNC_STAGES(SYNC_STAGES)
        )sync_rst_gen_wr(
        .clk(wr_clk),
        .ext_rst_n(rst_n_both),
        .rst_n(wr_rst_sync_n)
    );
    sync_rst_gen #(
            .SYNC_STAGES(SYNC_STAGES)
        )sync_rst_gen_rd(
        .clk(rd_clk),
        .ext_rst_n(rst_n_both),
        .rst_n(rd_rst_sync_n)
    );
    // ptr 指针跨时钟域同步
    logic[ADDR_W:0] wr_ptr_on_rd;
    logic[ADDR_W:0] rd_ptr_on_wr;
    gray_sync #(
            .WIDTH(ADDR_W+1),
            .DEST_SYNC_STAGES(SYNC_STAGES)
        )gray_sync_u1(
        .src_clk(wr_clk),
        .src_rst_n(wr_rst_sync_n),
        .src_bin_i(wr_ptr),
        .dst_clk(rd_clk),
        .dst_rst_n(rd_rst_sync_n),
        .dst_bin_o(wr_ptr_on_rd)
    );
    gray_sync #(
            .WIDTH(ADDR_W+1),
            .DEST_SYNC_STAGES(SYNC_STAGES)
        )gray_sync_u2(
        .src_clk(rd_clk),
        .src_rst_n(rd_rst_sync_n),
        .src_bin_i(rd_ptr),
        .dst_clk(wr_clk),
        .dst_rst_n(wr_rst_sync_n),
        .dst_bin_o(rd_ptr_on_wr)
    );
    // 标志位判断
    assign rd_empty = (wr_ptr_on_rd==rd_ptr);
    assign wr_full = (wr_ptr[ADDR_W]!=rd_ptr_on_wr[ADDR_W])&&(wr_ptr[ADDR_W-1:0]==rd_ptr_on_wr[ADDR_W-1:0]);
    assign wr_overflow = wr_en&&wr_full;
    // 写指针、写数据控制
    always_ff@(posedge wr_clk or negedge wr_rst_sync_n) begin
         if(!wr_rst_sync_n) begin
            wr_ptr <= '0;
         end
         else if((!wr_full)&&wr_en)begin
            mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
            wr_ptr <= wr_ptr+1'b1;
         end
    end
    // 读指针控制
    always_ff@(posedge rd_clk or negedge rd_rst_sync_n) begin
         if(!rd_rst_sync_n) begin
            rd_ptr <= '0;
         end
         else if((!rd_empty)&&rd_en) begin
            rd_data <= mem[rd_ptr[ADDR_W-1:0]];
            rd_ptr <= rd_ptr+1'b1;
         end
    end
    `default_nettype wire
endmodule
```

## 注意事项

- `DEPTH` 必须为 2 的幂，否则 MSB 区分空满的机制失效。
- `wr_rst_n` 与 `rd_rst_n` 相与后送入两侧 `sync_rst_gen`。任一端拉低，两边指针同时清零；释放由各自时钟同步完成。
- 这个模块里不必留 count。异步 FIFO 没有时钟能同时看到两个指针的当前值，减出来的数一定滞后几拍，空满判断也不靠它。
- 空满标志存在同步延迟，会短暂**偏保守**（假满/假空），不会丢失数据或破坏 CDC 安全。
- 读数据是寄存读（`rd_en` 后一拍有效），与 `sync_fifo` 的 FWFT 组合读不同。
