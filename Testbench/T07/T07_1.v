`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.12.2026 23:59:24
// Design Name: 
// Module Name: T07_1
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module T07_1;
    reg clk,start_bit,tim,reset;
    reg [7:0] write_data;
    reg [1:0] parity;
    wire tx;
    reg signed [3:0] alterc;
    reg [4:0] curb;
    reg [15:0] counter;
    reg prev_start;
    reg[10:0] rec_dat;
    wire par_b;
    function [0:0] xorr(input [7:0] a, input ctrl);
    reg f;
    begin
        f = ^a;
        xorr = ctrl ? f : ~f;
    end
endfunction
    assign par_b=xorr(write_data,parity[1]);
    localparam divisor=54;
    Transmitter DUT(
    .clk(clk),
    .start_bit(start_bit),
    .tim(tim),
    .reset(reset),
    .write_data(write_data),
    .tx(tx),
    .parity(parity)
    );
    always #5 clk=~clk;
    always @(posedge clk) begin
    prev_start<=start_bit;
    if (counter==divisor-1) begin
        tim<=1'b1;
        counter<=0;
    end
    else if (start_bit && !prev_start) counter<=0;
    else begin
    counter<=counter+1'b1;
    tim<=0;
    end
    end
    initial begin           //Driving the design
    $monitor("clk=%b,start_bit=%b,reset=%b,write_data=%h,tim=%b,tx=%b",clk,start_bit,reset,write_data,tim,tx);
    clk=0;reset=1'b1;start_bit=0;parity=2'b01;curb=0;rec_dat=10'b0;alterc=0;
    tim=1'b0;counter=0;
    #10 reset=0;start_bit=1'b1;
    $display("Reset Deasserted. Start bit asserted");
    write_data=8'hA9;
    #50 start_bit=0;
    #96000 
    $display("Reached Final Check");
    if (rec_dat=={1'b1,par_b,write_data,1'b0})begin 
    $display("No errors detected.Test passed");
    end
    else begin 
    $display("There are some errors");
    end
    $finish;
    end
    always @(posedge clk) begin                   //Verification block
    if (tim) begin
        if (alterc==4'b0111 && curb<5'b1011)begin
            rec_dat[curb]<=tx;
            curb<=curb+1'b1;
            alterc<=alterc+1'b1;
        end
        else if (start_bit && !prev_start) alterc<=0;  //Reset the counter once data transmission starts, in order to count 16 baud cycles for each bit
        else alterc<=alterc+1'b1;
    end 
    end
endmodule
