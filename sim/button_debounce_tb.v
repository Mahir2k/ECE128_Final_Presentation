`timescale 1ns / 1ps
module button_debounce_tb;
 reg clk=0,rst=1,raw=0;
 wire pulse;
 integer pulses=0;
 always #5 clk=~clk;
 always @(posedge clk) if(pulse) pulses=pulses+1;
 button_debounce #(.STABLE_CYCLES(3)) dut(.clk(clk),.rst(rst),.raw(raw),.pulse(pulse));
 integer errors=0;

 initial begin
 repeat(2) @(negedge clk); rst=0;
 @(negedge clk); raw=1;
 @(negedge clk); raw=0;
 repeat(8) @(negedge clk);
 if(pulses!=0) errors=errors+1;
 raw=1; repeat(12) @(negedge clk);
 if(pulses!=1) errors=errors+1;
 raw=0; repeat(8) @(negedge clk);
 raw=1; repeat(12) @(negedge clk);
 if(pulses!=2) errors=errors+1;
 raw=0; repeat(8) @(negedge clk);
 if(pulses!=2) errors=errors+1;
 if(errors==0) $display("ALL TESTS PASSED: button_debounce_tb");
 else $display("FAIL: %0d errors",errors);
 $finish;
 end
endmodule
