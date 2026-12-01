`timescale 1ns / 1ps
module button_debounce #(parameter STABLE_CYCLES=1000000)(
    input clk, rst, raw,
    output reg pulse
);
    localparam CW=(STABLE_CYCLES<=1)?1:$clog2(STABLE_CYCLES);
    (* ASYNC_REG = "TRUE" *) reg sync1, sync2;
    reg clean;
    reg [CW-1:0] count;
    always @(posedge clk) begin
        if (rst) begin
            sync1<=0; sync2<=0; clean<=0; count<=0; pulse<=0;
        end else begin
            sync1<=raw; sync2<=sync1;
            pulse<=0;
            if (sync2==clean) count<=0;
            else if (count==STABLE_CYCLES-1) begin
                clean<=sync2; count<=0;
                pulse<=sync2; // exactly one cycle, only on a rising edge
            end else count<=count+1'b1;
        end
    end
endmodule
