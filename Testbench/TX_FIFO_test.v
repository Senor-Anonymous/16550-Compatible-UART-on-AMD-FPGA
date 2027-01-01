`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.12.2026 13:33:42
// Design Name: 
// Module Name: TX_FIFO_test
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


module TX_FIFO_test;
    reg clk,reset,wr,rd,prev_wr,prev_rd;
    reg [7:0] wr_data;
    wire [7:0] rd_data;
    wire full,empty,OE;
    reg [3:0] counter;
    reg [7:0] regbank [15:0];
    reg ord_err;
    TX_FIFO DUT(
        .clk(clk),
        .reset(reset),
        .wr_en(wr),
        .rd_en(rd),
        .OE(OE),
        .full(full),
        .empty(empty),
        .wr_data(wr_data),
        .rd_data(rd_data)
    );
    always #5 clk=~clk;
    always @(posedge clk) begin
        prev_wr<=wr;
        prev_rd<=rd;
        if ((wr && ~prev_wr)||(rd &&~prev_rd)) counter<=0;
        else counter<=counter+1'b1;
    end
    initial begin
    $monitor("clk=%b,reset=%b,wr=%b,rd=%b,full=%b,empty=%b,wr_data=%h,rd_data=%h,counter=%h,regbank[counter]=%h",clk,reset,wr,rd,full,empty,wr_data,rd_data,counter,regbank[counter]);
        clk=0;reset=1'b1;wr=0;rd=0;counter=0;ord_err=0;
        #10 reset=0;
        #8 wr=1'b1;
        
        repeat(17)begin
        @(negedge clk)
            wr_data<=$random;
            regbank[counter]<=wr_data;
        end
        #20 wr=0;
        #10 rd=1'b1;
      
        repeat(17) begin
            @(posedge clk)begin
            if ((~empty) && (~full)) begin
            if (rd_data!=regbank[counter])begin
            $display("Data out of order");
            ord_err<=1'b1;
            end end
        end end
        if (~ord_err) $display("All bytes stored in the correct order");
        if (empty) $display("FIFO emptied on reading all the bytes");
        else $display("Some bytes not read");
        if (OE) $display("Overrun error set on inserting 17th byte in a full FIFO");
        else $display("OE not set");
        if (OE && empty&&~ord_err) $display("All tests passed.");
        $finish;
    end
endmodule
