`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.12.2026 12:26:56
// Design Name: 
// Module Name: Reciever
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


module Reciever(
    input rx,clk,tim,reset,
    output [7:0] out_data,
    input [1:0] parity_bit,
    output reg PE,FE,done
    );
    reg [2:0] state;
    reg [3:0] bitc;
    reg r1,r2;
    reg [3:0] sc;
    reg [7:0] data;
    assign out_data=data;
    parameter idle=3'b000,start=3'b001,datab=3'b010,stop=3'b100,parity=3'b011;
    always @(posedge clk) begin
        r1 <= rx;
        r2 <= r1;
    end
    function [0:0] xorr(input [7:0] a);
        xorr= ^a;
    endfunction
    always @(posedge clk) begin
        if (reset) begin
            data<=0;
            sc<=0;
            bitc<=0;
            state<=idle;
            PE<=0;
            r1<=0;
            r2<=0;
            done<=0;
            FE<=0;
        end
        else if(tim) begin
            case(state)
                idle:if (r2==0) begin
                state<=start;
                bitc<=0;
                PE<=0;
                done<=0;
                FE<=0;
                sc<=0;
                end
                else begin
                    data<=0;
                    sc<=0;
                    bitc<=0;
                    PE<=0;
                    done<=0;
                    FE<=0;
                 end
                start:begin
                    if (sc==4'b0111) begin
                        sc<=0;
                        if (r2==0)begin
                         state<=datab;
                         data<=0;
                         end
                        else state<=idle;
                    end
                    else sc<=sc+1'b1;
                end
                datab:begin
                    if (sc==4'b1111) begin
                    data[bitc]<=r2;
                    sc<=0;
                    bitc<=bitc+1'b1;
                    if (bitc==4'b0111)begin
                    if (parity_bit==00) state<=stop;
                    else state<=parity;
                    end
                    end
                    else sc<=sc+1'b1;
                end
                parity:begin
                    if (sc==4'b1111) begin
                        state<=stop;
                        sc<=0;
                        if (parity_bit == 2'b01 && r2 != ~xorr(data))
                            PE <= 1'b1;
                        if (parity_bit == 2'b11 && r2 != xorr(data))
                            PE <= 1'b1;
                    end
                    else sc<=sc+1'b1;
                end
                stop: begin
                     if (sc==4'b1111) begin
                        if (r2==1) done<=1'b1;
                        else begin
                            done<=1'b1;
                            FE<=1'b1;
                        end
                        state<=idle;
                        sc<=0;
                     end
                     else sc<=sc+1'b1;
                 end
                 default:state<=idle;
            endcase
            end
        end
endmodule
