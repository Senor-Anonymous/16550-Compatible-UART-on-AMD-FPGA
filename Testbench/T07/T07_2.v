`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.12.2026 00:44:30
// Design Name: 
// Module Name: T07_2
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


module T07_2;
    reg rx,clk,reset,tim;
    reg [1:0] parity_bit;
    wire [7:0] out_data;
    wire PE,FE,done,BE;
    reg [7:0] counter;
    
    localparam divisor=54;
    Reciever DUT(
        .rx(rx),
        .clk(clk),
        .reset(reset),
        .tim(tim),
        .parity_bit(parity_bit),
        .out_data(out_data),
        .PE(PE),
        .FE(FE),
        .done(done),
        .BE(BE)
    );
   
    always #5 clk=~clk;
    always @(posedge clk) begin
    if (counter==divisor-1) begin
        tim<=1'b1;
        counter<=0;
    end  
    else begin
    counter<=counter+1;
    tim<=0;
    end end
    initial begin
    $monitor("clk=%b,reset=%b,tim=%b,rx=%b,count=%h,out_data=%h,PE=%b,FE=%b,BE=%b,done=%b",clk,reset,tim,rx,counter,out_data,PE,FE,BE,done);
    clk=0;reset=1'b1;tim=0;counter=0;rx=1'b1;parity_bit=2'b11;
    #15 reset=0;
     rx=1'b0;
    #8640 rx=1'b1; 
    #8640 rx=0;
    #8640 rx=1'b1;
    #17280 rx=0;
    #8640 rx=1'b1;
    #17280 rx=0;
    #17280 rx=1'b1;
    #8640;
    $display("End of file");
    if ((out_data==8'h6D)&&(done)&&(~PE)&&(~FE)&&~(BE))
    $display ("All tests passed.");
     else $display("Tests failed. See below to check for specific errors");
    if (out_data!=8'h6D) $display("Incorrect data bit sent");
    if (~done) $display("Line Status- Data Ready not set");
    if (PE) $display("Wrong parity sent");
    if (FE) $display("Framing error. Expecting 1 at stop bit");
    if (BE) $display ("Brake Interrupt asserted");
     $finish;
    end
endmodule
      
