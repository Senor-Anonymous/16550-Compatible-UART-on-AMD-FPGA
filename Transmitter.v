`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 20:19:57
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


module Transmitter(
    input clk,reset,start_bit,tim,
    input [7:0] write_data,
    output reg tx
 );
    reg [7:0] dat0;
    reg [1:0] state;
    reg [3:0] bitc;
    reg [4:0] sc;
    localparam idle=2'b00,start=2'b01,datab=2'b10,stop=2'b11;
    always @(posedge clk) begin
        if (reset) begin
          dat0<=0;
          state<=idle;
          bitc<=0;
          tx<=1'b1;
          sc<=0;
     end
     else if (tim) begin
            case(state)
                idle:if (start_bit) begin
                    dat0<=write_data;
                    bitc<=0;
                    state<=start;
                    tx<=1'b1;
                    sc<=0;
                end
                start: begin
                    tx<=0;
                    if (sc==5'b10000) begin
                    state<=datab;
                    sc<=0;
                    end
                    else sc<=sc+1'b1;
                end
                datab: begin
                    if (bitc==4'b1000) state<=stop;
                    else begin
                    tx<=dat0[bitc];
                    if (sc==5'b10000) begin
                    bitc<=bitc+1'b1;
                    sc<=0;
                    end
                    else sc<=sc+1'b1;
                    end
                end
                stop:begin
                    if (sc==5'b10000) begin
                    state<=idle;
                    tx<=1'b1;
                    sc<=0;
                    end
                    else sc<=sc+1'b1;
               end
           endcase
     end
     end
endmodule
 
