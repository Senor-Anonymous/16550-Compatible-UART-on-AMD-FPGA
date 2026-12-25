`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.12.2026 12:31:02
// Design Name: 
// Module Name: Test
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


module Test;
    reg clk,start_bit,tim,reset;
    reg [7:0] write_data;
    reg [1:0] parity;
    wire tx;
    reg [15:0] counter;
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
    if (counter==divisor-1) begin
        tim<=1'b1;
        counter<=0;
    end
    else if (start_bit) counter<=0;
    else begin
    counter<=counter+1'b1;
    tim<=0;
    end
    end
    initial begin
    $monitor("clk=%b,start_bit=%b,reset=%b,write_data=%h,tim=%b,tx=%b",clk,start_bit,reset,write_data,tim,tx);
    clk=0;reset=1'b1;start_bit=0;parity=2'b00;
    tim=1'b0;counter=0;
    #10 reset=0;start_bit=1'b1;
    write_data=8'h45;
    #10 start_bit=0;
    #96000 $finish;
    end
endmodule
