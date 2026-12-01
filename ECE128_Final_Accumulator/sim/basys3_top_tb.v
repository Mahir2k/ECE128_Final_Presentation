`timescale 1ns / 1ps
module basys3_top_tb;
 reg clk=0,btnU=0,btnC=0,btnD=1;
 reg [8:0] sw=0;
 wire [1:0] led; wire [6:0] seg; wire [3:0] an; wire dp;
 integer i, timeout;
 always #5 clk=~clk;
 basys3_top #(.DEBOUNCE_CYCLES(3),.SCAN_CYCLES(4)) dut(.clk(clk),.btnU(btnU),.btnC(btnC),.btnD(btnD),.sw(sw),.led(led),.seg(seg),.an(an),.dp(dp));
 integer errors=0;
 task check;
 input [1:0] sel;
 input [8:0] expected;
 input [15:0] expected_bcd;
 begin
 sw[8:7]=sel; repeat(4) @(negedge clk); #1;
 if(dut.result!==expected || dut.bcd!==expected_bcd) begin errors=errors+1; $display("FAIL sel=%0d result=%0d BCD=%h",sel,dut.result,dut.bcd); end
 else $display("PASS sel=%0d result=%0d BCD=%h",sel,dut.result,dut.bcd);
 end endtask
 initial begin
 repeat(6) @(negedge clk); btnD=0;
 repeat(6) @(negedge clk);
 for(i=0;i<8;i=i+1) begin
   sw[6:4]=i; sw[3:0]=i+1;
   repeat(4) @(negedge clk); btnU=1;
   repeat(10) @(negedge clk); btnU=0;
   repeat(10) @(negedge clk);
 end
 btnC=1; repeat(10) @(negedge clk); btnC=0;
 timeout=0;
 while(led[0]!==1 && timeout<60) begin @(negedge clk); timeout=timeout+1; end
 if(led!==2'b01) errors=errors+1;
 check(0,19,16'h0019); check(1,22,16'h0022); check(2,43,16'h0043); check(3,50,16'h0050);
 btnD=1; repeat(6) @(negedge clk);
 if(led!==0 || an!==4'b1111 || seg!==7'b1111111) errors=errors+1;
 if(errors==0) $display("ALL TESTS PASSED: basys3_top_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
