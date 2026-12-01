`timescale 1ns / 1ps
module control_unit_tb;
 reg clk=0,rst=1,start=0,load_we=0;
 wire [2:0] input_addr;
 wire [1:0] da,ram_addr;
 wire reg_we,mul_en,add_en,ram_we,done,busy;
 integer i,j,expected_addr;
 always #5 clk=~clk;
 control_unit dut(.clk(clk),.rst(rst),.start(start),.load_we(load_we),.input_addr(input_addr),.da(da),.reg_we(reg_we),.mul_en(mul_en),.add_en(add_en),.ram_we(ram_we),.ram_addr(ram_addr),.done(done),.busy(busy));
 integer errors=0;

 initial begin
 repeat(2) @(negedge clk); rst=0; start=1;
 @(negedge clk); start=0;
 for(i=0;i<4;i=i+1) begin
   for(j=0;j<4;j=j+1) begin
     case(j)
       0: expected_addr=2*(i/2);
       1: expected_addr=4+(i%2);
       2: expected_addr=2*(i/2)+1;
       3: expected_addr=6+(i%2);
     endcase
     if(reg_we!==1 || da!==j || input_addr!==expected_addr || busy!==1 || done!==0 || {mul_en,add_en,ram_we}!==0) errors=errors+1;
     @(negedge clk);
   end
   if({reg_we,mul_en,add_en,ram_we}!==4'b0100) errors=errors+1;
   @(negedge clk);
   if({reg_we,mul_en,add_en,ram_we}!==4'b0010) errors=errors+1;
   @(negedge clk);
   if({reg_we,mul_en,add_en,ram_we}!==4'b0001 || ram_addr!==i) errors=errors+1;
   @(negedge clk);
 end
 if(done!==1 || busy!==0) errors=errors+1;
 $display("Checked operand addresses and control signals for four cells");
 if(errors==0) $display("ALL TESTS PASSED: control_unit_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
