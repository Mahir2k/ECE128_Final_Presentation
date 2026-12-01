`timescale 1ns / 1ps
module basys3_top #(
    parameter DEBOUNCE_CYCLES=1000000,
    parameter SCAN_CYCLES=25000
)(
    input clk, btnU, btnC, btnD,
    input [8:0] sw,
    output [1:0] led,
    output [6:0] seg,
    output [3:0] an,
    output dp
);
    // FPGA initialization provides a reset at power-up; btnD resets both RAMs.
    (* ASYNC_REG = "TRUE" *) reg reset_meta=1'b1, rst=1'b1;
    (* ASYNC_REG = "TRUE" *) reg [8:0] sw_meta=0, sw_sync=0;
    always @(posedge clk) begin
        reset_meta<=btnD; rst<=reset_meta;
        sw_meta<=sw; sw_sync<=sw_meta;
    end
    wire load_pulse, start_pulse, done, busy;
    wire [8:0] result;
    wire [15:0] bcd;
    button_debounce #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) load_btn(
        .clk(clk),.rst(rst),.raw(btnU),.pulse(load_pulse));
    button_debounce #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) start_btn(
        .clk(clk),.rst(rst),.raw(btnC),.pulse(start_pulse));
    matrix_core core(.clk(clk),.rst(rst),.start(start_pulse),
        .load_we(load_pulse),.load_addr(sw_sync[6:4]),
        .load_data(sw_sync[3:0]),.result_sel(sw_sync[8:7]),
        .result(result),.done(done),.busy(busy));
    bin2bcd converter(.binary(result),.bcd(bcd));
    seven_segment #(.SCAN_CYCLES(SCAN_CYCLES)) display_driver(
        .clk(clk),.rst(rst),.enable(done),.bcd(bcd),.seg(seg),.an(an),.dp(dp));
    assign led={busy,done};
endmodule
