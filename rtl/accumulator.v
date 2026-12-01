`timescale 1ns / 1ps
module accumulator(
    input clk, rst, mul_en, add_en,
    input [3:0] data1, data2, data3, data4,
    output reg [8:0] result
);
    wire [7:0] p1, p2;
    reg [7:0] product1, product2;
    multiplier m1(.a(data1), .b(data2), .product(p1));
    multiplier m2(.a(data3), .b(data4), .product(p2));
    always @(posedge clk) begin
        if (rst) begin
            product1 <= 8'd0;
            product2 <= 8'd0;
            result <= 9'd0;
        end else begin
            if (mul_en) begin
                product1 <= p1;
                product2 <= p2;
            end
            if (add_en) result <= {1'b0, product1} + {1'b0, product2};
        end
    end
endmodule
