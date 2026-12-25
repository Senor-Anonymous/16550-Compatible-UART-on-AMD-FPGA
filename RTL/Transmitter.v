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
    input [1:0] parity,
    output reg tx
 );
    reg [7:0] dat0;
    reg [1:0] state;
    reg [3:0] bitc;
    reg [3:0] sc;
    localparam idle=2'b00,start=2'b01,datab=2'b10,stop=2'b11;
     function xorr(input [7:0] a);
        xorr= ^a;
    endfunction
    always @(posedge clk) begin
        if (reset) begin
          dat0<=0;
          state<=idle;
          bitc<=0;
          tx<=1'b1;
          sc<=0;
     end
     else begin
            case(state)
                idle:begin
                bitc<=0;
                sc<=0;
                tx<=1'b1;
                if (start_bit) begin
                    dat0<=write_data;
                    state<=start;
                    tx<=0;
                    sc<=1'b1;
                end end
                start:if (tim) begin
                    if (sc==4'b1111) begin
                    state<=datab;
                    sc<=1'b0;
                    end
                    else sc<=sc+1'b1;
                end 
                datab: if (tim) begin
                    tx<=dat0[bitc];
                    if (bitc==4'b1000) begin
                    if (parity==2'b00) begin state<=stop;
                    tx<=1'b1;end
                    else begin
                    state<=parity;
                    sc<=1'b1;
                    if (parity==2'b01 && xorr(dat0)) tx<=0;
                    else if (parity==2'b01 && ~xorr(dat0)) tx<=1'b1;
                    else if (parity==2'b11 && xorr(dat0)) tx<=1'b1;
                    else if (parity==2'b11 && ~xorr(dat0)) tx<=0;
                    end
                    end
                    else begin
                    if (sc==4'b1111) begin
                    bitc<=bitc+1'b1;
                    sc<=0;
                    end
                    else sc<=sc+1'b1;
                    end
                end
                parity:if (tim) begin
                    if (sc==4'b1111)begin
                     state<=stop;
                     sc<=1'b1;
                     tx<=1'b1;
                    end
                    else sc<=sc+1'b1;
                end
                stop:if (tim) begin
                    if (sc==4'b1111) begin
                    state<=idle;
                    sc<=0;
                    end
                    else sc<=sc+1'b1;
               end
           endcase
     end
     end
endmodule
 
