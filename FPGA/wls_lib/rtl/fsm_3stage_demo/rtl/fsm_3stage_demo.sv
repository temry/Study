// -----------------------------------------------------------------------------
// fsm_3stage_demo — 三段式状态机模板
// 1) 状态寄存器  2) 组合次态  3) 组合输出
// 示例：IDLE -> LOAD -> RUN -> DONE -> IDLE，start 启动。
// -----------------------------------------------------------------------------
module fsm_3stage_demo (
        input  logic clk,
        input  logic rst_n,
        input  logic start,
        output logic busy,
        output logic done
    );
    `default_nettype none

    typedef enum logic [1:0] {
        S_IDLE = 2'd0,
        S_LOAD = 2'd1,
        S_RUN  = 2'd2,
        S_DONE = 2'd3
    } state_e;

    state_e state;
    state_e state_n;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE;
        end
        else begin
            state <= state_n;
        end
    end

    always_comb begin
        state_n = state;
        unique case (state)
            S_IDLE: begin
                if (start) begin
                    state_n = S_LOAD;
                end
            end
            S_LOAD: state_n = S_RUN;
            S_RUN:  state_n = S_DONE;
            S_DONE: state_n = S_IDLE;
            default: state_n = S_IDLE;
        endcase
    end

    always_comb begin
        busy = (state == S_LOAD) || (state == S_RUN);
        done = (state == S_DONE);
    end

endmodule : fsm_3stage_demo

`default_nettype wire
