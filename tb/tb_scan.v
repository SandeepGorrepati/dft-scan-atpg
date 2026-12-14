`timescale 1ns/1ps
// Demonstrates the full-scan chain: shift a known vector IN, then read it OUT.
module tb_scan;
  reg clk=0, rstn=0, scan_en=0, scan_in=0; reg [1:0] a=0,b=0,op=0;
  wire [1:0] y; wire cout, scan_out;
  alu_dut_scan dut(.clk(clk),.rstn(rstn),.scan_en(scan_en),.scan_in(scan_in),
                   .a(a),.b(b),.op(op),.y(y),.cout(cout),.scan_out(scan_out));
  always #5 clk=~clk;
  integer i, pattern;
  reg [2:0] expected;
  initial begin
    #12;
    if ({cout,y} !== 3'b000) $fatal(1,"reset failed");
    rstn=1;
    for (pattern=0; pattern<64; pattern=pattern+1) begin
      {op,a,b}=pattern[5:0];
      case (op)
        0: expected={1'b0,a & b};
        1: expected={1'b0,a | b};
        2: expected={1'b0,a ^ b};
        3: expected={1'b0,a}+{1'b0,b};
      endcase
      @(posedge clk); #1;
      if ({cout,y} !== expected) $fatal(1,"capture mismatch op=%b a=%b b=%b",op,a,b);
    end
    scan_en=1;
    for (pattern=0; pattern<8; pattern=pattern+1) begin
      for (i=2;i>=0;i=i-1) begin
        scan_in=pattern[i]; @(posedge clk); #1;
      end
      if ({cout,y} !== pattern[2:0]) $fatal(1,"load mismatch pattern=%d",pattern);
      scan_in=0;
      for (i=2;i>=0;i=i-1) begin
        if (scan_out !== pattern[i]) $fatal(1,"scan mismatch pattern=%d bit=%d",pattern,i);
        @(posedge clk); #1;
      end
    end
    $display("SCAN TEST: PASS (64 captures, 8 scan patterns)");
    $finish;
  end
endmodule
