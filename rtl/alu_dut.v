`timescale 1ns/1ps
module alu_dut(input clk, input rstn, input [1:0] a, input [1:0] b, input [1:0] op,
               output reg [1:0] y, output reg cout);
  wire [1:0] yc; wire coutc;
  alu_core u(.a(a),.b(b),.op(op),.y(yc),.cout(coutc));
  always @(posedge clk or negedge rstn)
    if(!rstn) {cout,y} <= 3'b0; else {cout,y} <= {coutc,yc};
endmodule
