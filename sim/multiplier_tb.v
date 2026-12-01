`timescale 1ns / 1ps
module multiplier_tb;
 reg [3:0] a=0,b=0;
 wire [7:0] product;
 integer i,j;
 multiplier dut(.a(a),.b(b),.product(product));
 integer errors=0;

 initial begin
 for(i=0;i<16;i=i+1) for(j=0;j<16;j=j+1) begin
   a=i; b=j; #10;
   if(product!==(i*j)) begin errors=errors+1; $display("FAIL %0d * %0d = %0d",i,j,product); end
 end
 $display("Checked all 256 operand pairs");
 if(errors==0) $display("ALL TESTS PASSED: multiplier_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
