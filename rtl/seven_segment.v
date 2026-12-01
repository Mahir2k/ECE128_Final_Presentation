`timescale 1ns / 1ps
module seven_segment #(parameter SCAN_CYCLES=25000)(
    input clk, rst, enable,
    input [15:0] bcd,
    output reg [6:0] seg,
    output reg [3:0] an,
    output dp
);
    // Active-low cathodes: seg[0]=a ... seg[6]=g.
    localparam CW = (SCAN_CYCLES <= 1) ? 1 : $clog2(SCAN_CYCLES);
    reg [CW-1:0] count;
    reg [1:0] digit_index;
    reg [3:0] digit;
    reg visible;
    assign dp = 1'b1;
    always @(posedge clk) begin
        if (rst) begin count <= 0; digit_index <= 0; end
        else if (count == SCAN_CYCLES-1) begin
            count <= 0; digit_index <= digit_index + 1'b1;
        end else count <= count + 1'b1;
    end
    always @* begin
        digit=0; visible=0; an=4'b1111; seg=7'b1111111;
        case (digit_index)
            2'd0: begin digit=bcd[3:0]; visible=1; end
            2'd1: begin digit=bcd[7:4]; visible=(bcd[15:4]!=0); end
            2'd2: begin digit=bcd[11:8]; visible=(bcd[15:8]!=0); end
            2'd3: begin digit=bcd[15:12]; visible=(bcd[15:12]!=0); end
        endcase
        if (enable && !rst && visible) begin
            an = ~(4'b0001 << digit_index);
            case(digit)
                0: seg=7'b1000000; 1: seg=7'b1111001;
                2: seg=7'b0100100; 3: seg=7'b0110000;
                4: seg=7'b0011001; 5: seg=7'b0010010;
                6: seg=7'b0000010; 7: seg=7'b1111000;
                8: seg=7'b0000000; 9: seg=7'b0010000;
                default: seg=7'b1111111;
            endcase
        end
    end
endmodule
