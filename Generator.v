`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.12.2026 21:26:52
// Design Name: 
// Module Name: Generator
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


module Generator(
    input clk,reset,
    input [7:0] DLL,DLM,
    output reg tim
);
reg [15:0] divisor;
always @(*)
	if ((DLM==8'b0)&&(DLL==8'b0))
	divisor=16'b1;
	else divisor={DLM,DLL};

reg[15:0] counter;
always @(posedge clk) begin
    if (reset) begin
    tim<=1'b0;
	counter<=0;
    end
    else if (counter==divisor-1)begin
      tim<=~tim;
      counter<=0;
    end
    else counter<=counter+1'b1;
end
endmodule
