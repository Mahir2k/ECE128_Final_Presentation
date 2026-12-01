`timescale 1ns / 1ps
module register_file(
    input clk, rst, we,
    input [1:0] da,
    input [3:0] din,
    input [1:0] sa1, sa2, sa3, sa4,
    output [3:0] data1, data2, data3, data4
);
    reg [3:0] regs [0:3];
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i=0; i<4; i=i+1) regs[i] <= 4'd0;
        end else if (we) regs[da] <= din;
    end
    assign data1 = regs[sa1];
    assign data2 = regs[sa2];
    assign data3 = regs[sa3];
    assign data4 = regs[sa4];
endmodule
