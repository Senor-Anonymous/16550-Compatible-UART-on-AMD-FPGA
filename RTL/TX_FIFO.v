`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.12.2026 11:53:41
// Design Name: 
// Module Name: TX_FIFO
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


module TX_FIFO(
    input clk,reset,wr_en,rd_en,
    input [7:0] wr_data,
    output reg [7:0] rd_data,
    output full,empty,
    output reg OE
    );
    reg [7:0] FIFO [15:0];
    reg [3:0] wr_ptr,rd_ptr;
    reg fl,emp;
    reg [4:0] occ_ctr;
   assign full  = (occ_ctr == 5'd16);
   assign empty = (occ_ctr == 5'd0);
    always @(posedge clk) begin
        if (reset)begin
        wr_ptr<=0;
        fl<=0;
        rd_ptr<=0;
        emp<=1'b1;
        occ_ctr<=0;
        OE<=0;
        end
        else begin
        if (wr_en) begin
        if (~full) begin
            FIFO[wr_ptr]<=wr_data;
            wr_ptr<=wr_ptr+1'b1;
            if (~rd_en||empty)
            occ_ctr<=occ_ctr+1'b1;
        end
        else OE<=1'b1;
        end
        if (rd_en && ~empty) begin
            rd_data<=FIFO[rd_ptr];
            rd_ptr<=rd_ptr+1'b1;
            if (~wr_en || full)
            occ_ctr<=occ_ctr-1'b1;
        end
        end
    end
endmodule
// 15 and 1- 16th byte not read and 15th byte gets elongated 
//15 and 0- 16th byte is read as undefined
//16 and 1- 16th byte appears at the start
// 16 and 0- Empty triggered late, and two bytes from the start appear