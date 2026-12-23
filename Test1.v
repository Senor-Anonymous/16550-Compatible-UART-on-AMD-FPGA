`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.12.2026 22:53:40
// Design Name: 
// Module Name: Test1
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


module Test1;
reg clk,reset,wr,rd;
reg [2:0] addr;
reg [7:0] wdata;
wire [7:0] rdata;
 
regbank DUT(
    .clk(clk),
    .reset(reset),
    .wr(wr),
    .rd(rd),
    .addr(addr),
    .wr_data(wdata),
    .rd_data(rdata)
 );
 
 always #5 clk=~clk;
 initial begin
 $monitor("clk=%b,reset=%b,wr=%b,rd=%b,addr=%b,wdata=%h,rdata=%h",clk,reset,wr,rd,addr,wdata,rdata);
 clk=0;reset=1'b1;
 wr=0;rd=0;addr=0;wdata=0;
 #10 reset=0;
 wr=1'b1;  // Writing to various registers
 addr=3'b000;wdata=8'h12; //THR
 #10 addr=3'b001;wdata=8'h13; //IER
 #10 addr=3'b011;wdata=8'hFA; //Writing to LCR to toggle DLAB
 #10 addr=3'b000;wdata=8'h42; //DLL
 #10 addr=3'b001;wdata=8'h86; //DLM
 #10 addr=3'b010;wdata=8'hBC; //FCR
 #10 addr=3'b111;wdata=8'h56; //SCR
 #15 wr=0;

 #10 rd=1'b1;addr=3'b011; //Reading LCR 
 #10 addr=3'b000; //DLL
 #10 addr=3'b001; //DLM
 #10 addr=3'b010; //IIR
 #10 addr=3'b111; //SCR
 #10 addr=3'b101; //LSR
 #10 addr=3'b011;wr=1'b1;wdata=8'h05;rd=0; //Clear DLAB to access IER,RBR
 #10 wr=0;rd=1'b1; addr=3'b001; //IER
 #10 addr=3'b000; //RBR
 #20 $finish;
 end
endmodule
