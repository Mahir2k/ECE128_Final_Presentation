`timescale 1ns / 1ps
module matrix_core_tb;
    reg clk=0, rst=1, start=0, load_we=0;
    reg [2:0] load_addr=0;
    reg [3:0] load_data=0;
    reg [1:0] result_sel=0;
    wire [8:0] result;
    wire done, busy;
    integer errors=0, cycles, i;
    always #5 clk=~clk;
    matrix_core dut(.clk(clk), .rst(rst), .start(start), .load_we(load_we),
        .load_addr(load_addr), .load_data(load_data), .result_sel(result_sel),
        .result(result), .done(done), .busy(busy));
    task load_matrices;
        input [31:0] values;
        integer j;
        begin
            for (j=0; j<8; j=j+1) begin
                @(negedge clk);
                load_we=1; load_addr=j; load_data=values[31-4*j -: 4];
            end
            @(negedge clk); load_we=0;
            if (done !== 0 || busy !== 0) begin
                $display("FAIL load status"); errors=errors+1;
            end
        end
    endtask
    task check;
        input [1:0] addr;
        input [8:0] expected;
        begin
            result_sel=addr; #1;
            if (result !== expected) begin
                $display("FAIL addr=%0d actual=%0d expected=%0d",addr,result,expected);
                errors=errors+1;
            end else $display("PASS addr=%0d result=%0d",addr,result);
        end
    endtask
    task run_case;
        input [8:0] c11,c12,c21,c22;
        input try_busy_write;
        begin
            @(negedge clk); start=1;
            @(posedge clk); #1;
            if (busy !== 1 || done !== 0) begin
                $display("FAIL start status"); errors=errors+1;
            end
            @(negedge clk); start=0;
            cycles=0;
            if (try_busy_write) begin
                // A write and a second start during LOAD1 must be ignored.
                load_we=1; load_addr=0; load_data=15; start=1;
                @(posedge clk); #1; cycles=cycles+1;
                @(negedge clk); load_we=0; start=0;
            end
            while (done !== 1'b1 && cycles < 40) begin
                @(posedge clk); #1; cycles=cycles+1;
            end
            if (cycles != 28 || done !== 1 || busy !== 0) begin
                $display("FAIL completion: cycles=%0d",cycles); errors=errors+1;
            end else $display("PASS completion: %0d compute cycles",cycles);
            check(0,c11); check(1,c12); check(2,c21); check(3,c22);
        end
    endtask
    initial begin
        repeat (2) @(negedge clk); rst=0;
        // Standard matrices; also reject an attempted write while busy.
        load_matrices(32'h12345678); run_case(19,22,43,50,1);
        // Recompute from the same RAM without reset or reloading.
        run_case(19,22,43,50,0);
        // Overwrite the SAME RAM at runtime, not a new DUT instance.
        load_matrices(32'hFFFFFFFF); run_case(450,450,450,450,0);
        load_matrices(32'h00005678); run_case(0,0,0,0,0);
        load_matrices(32'h12341001); run_case(1,2,3,4,0);
        // Abort a computation with reset, which clears both memories.
        @(negedge clk); start=1;
        @(negedge clk); start=0;
        repeat (3) @(negedge clk); rst=1;
        @(posedge clk); #1;
        if (done !== 0 || busy !== 0) begin
            $display("FAIL reset status"); errors=errors+1;
        end
        for(i=0;i<4;i=i+1) check(i,0);
        @(negedge clk); rst=0;
        run_case(0,0,0,0,0);
        load_matrices(32'h12345678); run_case(19,22,43,50,0);
        if (errors==0) $display("ALL TESTS PASSED");
        else $display("FAIL: %0d errors",errors);
        $finish;
    end
endmodule
