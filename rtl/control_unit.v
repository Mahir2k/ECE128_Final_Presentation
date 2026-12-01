`timescale 1ns / 1ps
module control_unit(
    input clk, rst, start, load_we,
    output reg [2:0] input_addr,
    output reg [1:0] da,
    output reg reg_we, mul_en, add_en, ram_we,
    output [1:0] ram_addr,
    output done, busy
);
    localparam IDLE=4'd0, LOAD1=4'd1, LOAD2=4'd2, LOAD3=4'd3,
               LOAD4=4'd4, MULTIPLY=4'd5, ADD=4'd6, WRITE=4'd7, DONE=4'd8;
    reg [3:0] state, next_state;
    // cell_index = {row, column} in row-major order.
    reg [1:0] cell_index;
    assign ram_addr = cell_index;
    assign done = (state == DONE);
    assign busy = (state != IDLE && state != DONE);
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            cell_index <= 2'd0;
        end else begin
            state <= next_state;
            if (!busy && start && !load_we) cell_index <= 2'd0;
            else if (state == WRITE && cell_index != 2'd3)
                cell_index <= cell_index + 2'd1;
        end
    end
    always @* begin
        next_state = state;
        input_addr = 3'd0;
        da = 2'd0;
        reg_we = 1'b0;
        mul_en = 1'b0;
        add_en = 1'b0;
        ram_we = 1'b0;
        case (state)
            IDLE: if (start && !load_we) next_state=LOAD1;
            LOAD1: begin // A[row][0]
                input_addr = {1'b0, cell_index[1], 1'b0};
                da = 2'd0; reg_we = 1'b1; next_state = LOAD2;
            end
            LOAD2: begin // B[0][column]
                input_addr = {2'b10, cell_index[0]};
                da = 2'd1; reg_we = 1'b1; next_state = LOAD3;
            end
            LOAD3: begin // A[row][1]
                input_addr = {1'b0, cell_index[1], 1'b1};
                da = 2'd2; reg_we = 1'b1; next_state = LOAD4;
            end
            LOAD4: begin // B[1][column]
                input_addr = {2'b11, cell_index[0]};
                da = 2'd3; reg_we = 1'b1; next_state = MULTIPLY;
            end
            MULTIPLY: begin mul_en=1'b1; next_state=ADD; end
            ADD: begin add_en=1'b1; next_state=WRITE; end
            WRITE: begin
                ram_we=1'b1;
                if (cell_index == 2'd3) next_state=DONE;
                else next_state=LOAD1;
            end
            DONE: begin
                if (load_we) next_state=IDLE;
                else if (start) next_state=LOAD1;
            end
            default: next_state=IDLE;
        endcase
    end
endmodule
