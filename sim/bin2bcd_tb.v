`timescale 1ns / 1ps
module bin2bcd_tb;
 reg [8:0] binary=0;
 wire [15:0] bcd;
 reg [15:0] expected;
 integer i;
 bin2bcd dut(.binary(binary),.bcd(bcd));
 integer errors=0;

 initial begin
 for(i=0;i<512;i=i+1) begin
   binary=i;
   expected[15:12]=0; expected[11:8]=i/100;
   expected[7:4]=(i/10)%10; expected[3:0]=i%10;
   #10;
   if(bcd!==expected) begin errors=errors+1; $display("FAIL %0d => %h expected %h",i,bcd,expected); end
 end
 $display("Checked all 512 input values");
 if(errors==0) $display("ALL TESTS PASSED: bin2bcd_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
