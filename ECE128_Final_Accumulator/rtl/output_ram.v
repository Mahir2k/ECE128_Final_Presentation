`timescale 1ns / 1ps
module output_ram(
    input clk, rst, we,
    input [1:0] write_addr, read_addr,
    input [8:0] din,
    output [8:0] dout
);
    reg [8:0] mem [0:3];
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i=0; i<4; i=i+1) mem[i] <= 9'd0;
        end else if (we) mem[write_addr] <= din;
    end
    assign dout = mem[read_addr];
endmodule
