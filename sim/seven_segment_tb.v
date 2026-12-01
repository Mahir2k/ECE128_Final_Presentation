`timescale 1ns / 1ps
module seven_segment_tb;
 reg clk=0,rst=1,enable=1;
 reg [15:0] bcd=16'h0450;
 wire [6:0] seg; wire [3:0] an; wire dp;
 always #5 clk=~clk;
 seven_segment #(.SCAN_CYCLES(2)) dut(.clk(clk),.rst(rst),.enable(enable),.bcd(bcd),.seg(seg),.an(an),.dp(dp));
 integer errors=0;
 task check;
 input [3:0] expected_an;
 input [6:0] expected_seg;
 begin
 if(an!==expected_an || seg!==expected_seg || dp!==1) begin errors=errors+1; $display("FAIL an=%b seg=%b",an,seg); end
 else $display("PASS an=%b seg=%b",an,seg);
 end endtask
 initial begin
 repeat(2) @(negedge clk); rst=0; #1;
 check(4'b1110,7'b1000000); // ones 0
 repeat(2) @(negedge clk); #1; check(4'b1101,7'b0010010); // tens 5
 repeat(2) @(negedge clk); #1; check(4'b1011,7'b0011001); // hundreds 4
 repeat(2) @(negedge clk); #1; check(4'b1111,7'b1111111); // blank thousands
 repeat(2) @(negedge clk); bcd=0; #1; check(4'b1110,7'b1000000);
 repeat(2) @(negedge clk); #1; check(4'b1111,7'b1111111);
 enable=0; #1; check(4'b1111,7'b1111111);
 if(errors==0) $display("ALL TESTS PASSED: seven_segment_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
