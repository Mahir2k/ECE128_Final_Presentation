`timescale 1ns / 1ps
module bin2bcd(input [8:0] binary, output reg [15:0] bcd);
    integer i, j;
    always @* begin
        bcd = 16'd0;
        // Double dabble: correct each decimal digit before shifting.
        for (i=8; i>=0; i=i-1) begin
            for (j=0; j<4; j=j+1)
                if (bcd[j*4 +: 4] >= 4'd5)
                    bcd[j*4 +: 4] = bcd[j*4 +: 4] + 4'd3;
            bcd = {bcd[14:0], binary[i]};
        end
    end
endmodule
