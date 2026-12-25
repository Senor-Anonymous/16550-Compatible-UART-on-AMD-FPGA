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
    localparam idle=3'b000,start=3'b001,datab=3'b010,stop=3'b100,parity=3'b011;
    function xorr(input [7:0] a);
        xorr= ^a;
    endfunction
    always @(posedge clk) begin
        if (reset) begin
            data<=0;
            sc<=0;
            bitc<=0;
            state<=idle;
            PE<=0;
            r1<=1'b1;
            r2<=1'b1;
            done<=0;
            FE<=0;
        end
        else begin
        r1<=rx;
        r2<=r1;    
            case(state)
                idle:begin
                bitc<=0;
                PE<=0;
                done<=0;
                FE<=0;
                sc<=0;
                if (r2==0) state<=start;
                end
                start:if (tim) begin
                    if (sc==4'b0111) begin
                        sc<=0;
                        data<=0;
                        if (r2==0) state<=datab;
                        else state<=idle;
                    end
                    else sc<=sc+1'b1;
                end
                datab:if (tim) begin
                    if (sc==4'b1111) begin
                    data[bitc]<=r2;
                    sc<=0;
                    bitc<=bitc+1'b1;
                    if (bitc==4'b0111)begin
                        if (parity_bit==2'b00) state<=stop;
                        else state<=parity;
                    end end
                    else sc<=sc+1'b1;
                end
                parity:if (tim) begin
                    if (sc==4'b1111) begin
                        state<=stop;
                        sc<=0;
                        if (parity_bit == 2'b01 && r2 != ~xorr(data))
                            PE <= 1'b1;
                        else if (parity_bit == 2'b11 && r2 != xorr(data))
                            PE <= 1'b1;
                    end
                    else sc<=sc+1'b1;
                end
                stop:if (tim) begin
                     if (sc==4'b1111) begin
                        done<=1'b1;
                        if (r2==1) done<=1'b1;
                        else FE<=1'b1;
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
