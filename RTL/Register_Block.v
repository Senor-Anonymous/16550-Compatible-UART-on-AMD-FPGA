`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.12.2026 15:56:34
// Design Name: 
// Module Name: Reset_block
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


module regbank(
input clk,reset,wr,rd,
input [7:0] wr_data, 
input [2:0] addr,
output reg [7:0] rd_data);
reg [7:0] regbank [9:0];
always @(posedge clk) begin
    if (reset) begin
        regbank[2]<=8'h01; //DLL
        regbank[3]<=0; //DLM
        regbank[4]<=0; //IER
        regbank[5]<=8'h01;//IIR
        regbank[6]<=0;  //FCR
        regbank[7]<=0;  //LCR
        regbank[8]<=8'h60;  //LSR
        regbank[9]<=0;  //SCR
    end 
    else if (wr) begin  
        case ({regbank[7][7],addr})
            4'h0: regbank[1]<=wr_data; //THR
            4'h8: regbank[2]<=wr_data;  //DLL
            4'h9: regbank[3]<=wr_data;  //DLM
            4'h1: regbank[4]<=wr_data;  //IER
            4'h2: regbank[6]<=wr_data;  //FCR
            4'hA: regbank[6]<=wr_data;  //FCR
            4'h3: regbank[7]<=wr_data;  //LCR
            4'hB: regbank[7]<=wr_data;  //LCR
            4'h7: regbank[9]<=wr_data;  //SCR
            4'hF: regbank[9]<=wr_data;  //SCR
        endcase
   end 
   else if (rd) begin
        case ({regbank[7][7],addr})
            4'h0: rd_data<=regbank[0]; //RBR
            4'h8: rd_data<=regbank[2]; //DLL
            4'h9: rd_data<=regbank[3]; //DLM
            4'h2: rd_data<=regbank[5]; //IIR
            4'hA: rd_data<=regbank[5]; //IIR
            4'h1: rd_data<=regbank[4]; //IER
            4'h3: rd_data<=regbank[7]; //LCR
            4'hB: rd_data<=regbank[7]; //LCR
            4'h5: begin
            rd_data<=regbank[8]; //LSR
            regbank[8][4:1]<=0;
            end
            4'hD:begin
            rd_data<=regbank[8]; //LSR
            regbank[8][4:1]<=0;
            end
            4'h7: rd_data<=regbank[9]; //SCR
            4'hF: rd_data<=regbank[9]; //SCR
        endcase
     end
  end 
endmodule
    
