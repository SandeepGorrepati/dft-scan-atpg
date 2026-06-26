`timescale 1ns/1ps
// Full-scan DUT: the 3 state FFs (y[1:0],cout) form a scan chain.
// scan_en=1 -> shift scan_in -> [y0]->[y1]->[cout]-> scan_out
module alu_dut_scan(input clk, input rstn, input scan_en, input scan_in,
                    input [1:0] a, input [1:0] b, input [1:0] op,
                    output reg [1:0] y, output reg cout, output scan_out);
  wire [1:0] yc; wire coutc;
  alu_core u(.a(a),.b(b),.op(op),.y(yc),.cout(coutc));
  // scan flops: mux between functional data and scan-shift data
  always @(posedge clk or negedge rstn) begin
    if(!rstn) {cout,y} <= 3'b0;
    else if(scan_en) begin           // shift: scan_in -> y0 -> y1 -> cout
      y[0]  <= scan_in;
      y[1]  <= y[0];
      cout  <= y[1];
    end else {cout,y} <= {coutc,yc}; // functional capture
  end
  assign scan_out = cout;
endmodule
