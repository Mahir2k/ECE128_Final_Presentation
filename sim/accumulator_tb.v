`timescale 1ns / 1ps
module accumulator_tb;
 reg clk=0,rst=1,mul_en=0,add_en=0;
 reg [3:0] data1=0,data2=0,data3=0,data4=0;
 wire [8:0] result;
 always #5 clk=~clk;
 accumulator dut(.clk(clk),.rst(rst),.mul_en(mul_en),.add_en(add_en),.data1(data1),.data2(data2),.data3(data3),.data4(data4),.result(result));
 integer errors=0;
 task test_case;
 input [3:0] a,b,c,d;
 input [8:0] expected;
 begin
 @(negedge clk); data1=a; data2=b; data3=c; data4=d; mul_en=1;
 @(negedge clk); mul_en=0; add_en=1;
 @(negedge clk); add_en=0;
 if(result!==expected) begin errors=errors+1; $display("FAIL got %0d expected %0d",result,expected); end
 else $display("PASS %0d*%0d+%0d*%0d=%0d",a,b,c,d,result);
 end endtask
 initial begin
 repeat(2) @(negedge clk); rst=0;
 test_case(1,5,2,7,19);
 test_case(3,6,4,8,50);
 test_case(15,15,15,15,450);
 test_case(0,15,0,15,0);
 if(errors==0) $display("ALL TESTS PASSED: accumulator_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
