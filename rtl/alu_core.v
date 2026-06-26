`timescale 1ns/1ps
// 2-bit ALU combinational core (the logic ATPG targets).
// op: 00 AND, 01 OR, 10 XOR, 11 ADD(2-bit, with carry-out)
module alu_core(input [1:0] a, input [1:0] b, input [1:0] op,
                output [1:0] y, output cout);
  wire [1:0] and_r = a & b;
  wire [1:0] or_r  = a | b;
  wire [1:0] xor_r = a ^ b;
  wire [2:0] add_r = a + b;
  assign y    = (op==2'b00)?and_r : (op==2'b01)?or_r : (op==2'b10)?xor_r : add_r[1:0];
  assign cout = (op==2'b11) ? add_r[2] : 1'b0;
endmodule
