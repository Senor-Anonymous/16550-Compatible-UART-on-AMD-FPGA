`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.12.2026 14:22:28
// Design Name: 
// Module Name: Test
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


module Test;
    reg rx,clk,reset,tim;
    reg [1:0] parity_bit;
    wire [7:0] out_data;
    wire PE,FE,done;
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
        .done(done)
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
    $monitor("clk=%b,reset=%b,tim=%b,rx=%b,count=%h,out_data=%h,PE=%b,FE=%b,done=%b",clk,reset,tim,rx,counter,out_data,PE,FE,done);
    clk=0;reset=1'b1;tim=0;counter=0;rx=1'b1;parity_bit=2'b00;
    #15 reset=0;
     rx=1'b0;
    #8640 rx=1'b1;
    #8640 rx=0;
    #8640 rx=1'b1;
    #8640 rx=0;
    #25920 rx=1'b1;
    #8640 rx=0;
    #8640 rx=1'b1;
    #8640 
    $display("End of file");
        if ((out_data==8'h45)&&(done)&&(~PE)&&(~FE))         //No Error Condition
            $display ("All tests passed.");                            //No Error Message
     else begin
         $display("Tests failed. See below to check for specific errors");
        if (out_data!=8'h45) $display("Incorrect data bit sent");            //Checking for corrupted data during recieving
        if (~done) $display("Line Status- Data Ready not set");              //Checking if Line Status bit(LSR[0])-Data Recieved has been set
         if (PE) $display("Wrong parity sent");                              //Checking for incorrect parity in the recieved signal, triggering LSR[2]
         if (FE) $display("Framing error. Expecting 1 at stop bit");         //Checking for framing error, triggering LSR[3]
     $finish;
    end
    end
endmodule
      
