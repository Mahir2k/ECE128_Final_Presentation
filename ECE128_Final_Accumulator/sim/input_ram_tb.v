`timescale 1ns / 1ps
module input_ram_tb;
 reg clk=0, rst=1, we=0;
 reg [2:0] write_addr=0, read_addr=0;
 reg [3:0] din=0;
 wire [3:0] dout;
 integer i;
 always #5 clk=~clk;
 input_ram dut(.clk(clk),.rst(rst),.we(we),.write_addr(write_addr),.read_addr(read_addr),.din(din),.dout(dout));
 integer errors=0;

 initial begin
 repeat(2) @(negedge clk); rst=0;
 for(i=0;i<8;i=i+1) begin
   read_addr=i; #1; if(dout!==0) errors=errors+1;
 end
 for(i=0;i<8;i=i+1) begin
   @(negedge clk); we=1; write_addr=i; din=15-i;
 end
 @(negedge clk); we=0; din=0;
 for(i=0;i<8;i=i+1) begin
   read_addr=i; #1;
   if(dout!==(15-i)) begin $display("FAIL address %0d got %0d",i,dout); errors=errors+1; end
   else $display("PASS address %0d data %0d",i,dout);
 end
 @(negedge clk); rst=1;
 @(negedge clk); rst=0;
 for(i=0;i<8;i=i+1) begin read_addr=i; #1; if(dout!==0) errors=errors+1; end
 if(errors==0) $display("ALL TESTS PASSED: input_ram_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
