`timescale 1ns / 1ps
module matrix_core(
    input clk, rst, start,
    input load_we,
    input [2:0] load_addr,
    input [3:0] load_data,
    input [1:0] result_sel,
    output [8:0] result,
    output done, busy
);
    wire [2:0] input_addr;
    wire [1:0] da, ram_addr;
    wire [3:0] input_data, d1, d2, d3, d4;
    wire reg_we, mul_en, add_en, ram_we;
    wire [8:0] acc_result;
    // Reject writes while a computation is active.
    input_ram in_ram(.clk(clk), .rst(rst), .we(load_we && !busy),
        .write_addr(load_addr), .read_addr(input_addr),
        .din(load_data), .dout(input_data));
    register_file rf_inst(.clk(clk), .rst(rst), .we(reg_we), .da(da), .din(input_data),
        .sa1(2'd0), .sa2(2'd1), .sa3(2'd2), .sa4(2'd3),
        .data1(d1), .data2(d2), .data3(d3), .data4(d4));
    accumulator acc_inst(.clk(clk), .rst(rst), .mul_en(mul_en), .add_en(add_en),
        .data1(d1), .data2(d2), .data3(d3), .data4(d4), .result(acc_result));
    output_ram ram_inst(.clk(clk), .rst(rst), .we(ram_we), .write_addr(ram_addr),
        .read_addr(result_sel), .din(acc_result), .dout(result));
    control_unit ctrl_inst(.clk(clk), .rst(rst), .start(start), .load_we(load_we),
        .input_addr(input_addr), .da(da), .reg_we(reg_we), .mul_en(mul_en),
        .add_en(add_en), .ram_we(ram_we), .ram_addr(ram_addr), .done(done), .busy(busy));
endmodule
