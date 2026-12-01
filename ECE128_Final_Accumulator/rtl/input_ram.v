`timescale 1ns / 1ps
module input_ram(
    input clk, rst, we,
    input [2:0] write_addr, read_addr,
    input [3:0] din,
    output [3:0] dout
);
    reg [3:0] mem [0:7];
    integer i;
    // Synchronous write/reset, asynchronous read.
    always @(posedge clk) begin
        if (rst) begin
            for (i=0; i<8; i=i+1) mem[i] <= 4'd0;
        end else if (we) mem[write_addr] <= din;
    end
    assign dout = mem[read_addr];
endmodule
