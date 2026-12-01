`timescale 1ns / 1ps
module register_file_tb;
 reg clk=0,rst=1,we=0;
 reg [1:0] da=0,sa1=0,sa2=1,sa3=2,sa4=3;
 reg [3:0] din=0;
 wire [3:0] data1,data2,data3,data4;
 integer i;
 always #5 clk=~clk;
 register_file dut(.clk(clk),.rst(rst),.we(we),.da(da),.din(din),.sa1(sa1),.sa2(sa2),.sa3(sa3),.sa4(sa4),.data1(data1),.data2(data2),.data3(data3),.data4(data4));
 integer errors=0;

 initial begin
 repeat(2) @(negedge clk); rst=0;
 if({data1,data2,data3,data4}!==16'h0000) errors=errors+1;
 for(i=0;i<4;i=i+1) begin @(negedge clk); we=1; da=i; din=i+1; end
 @(negedge clk); we=0; din=15;
 #1; if({data1,data2,data3,data4}!==16'h1234) errors=errors+1;
 sa1=3; sa2=2; sa3=1; sa4=0;
 #1; if({data1,data2,data3,data4}!==16'h4321) errors=errors+1;
 @(negedge clk); rst=1;
 @(negedge clk); rst=0;
 if({data1,data2,data3,data4}!==0) errors=errors+1;
 if(errors==0) $display("ALL TESTS PASSED: register_file_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
