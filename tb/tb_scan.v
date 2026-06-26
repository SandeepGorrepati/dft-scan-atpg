`timescale 1ns/1ps
// Demonstrates the full-scan chain: shift a known vector IN, then read it OUT.
module tb_scan;
  reg clk=0, rstn=0, scan_en=0, scan_in=0; reg [1:0] a=0,b=0,op=0;
  wire [1:0] y; wire cout, scan_out;
  alu_dut_scan dut(.clk(clk),.rstn(rstn),.scan_en(scan_en),.scan_in(scan_in),
                   .a(a),.b(b),.op(op),.y(y),.cout(cout),.scan_out(scan_out));
  always #5 clk=~clk;
  integer i; reg [2:0] tin, tout;
  initial begin
    rstn=0; #12 rstn=1;
    // ---- functional mode: 2 + 3 = ADD -> y=01, cout=1 (2-bit) ----
    scan_en=0; a=2'b10; b=2'b01; op=2'b11; @(posedge clk); #1;
    $display("FUNCTIONAL  a=%b b=%b op=%b -> y=%b cout=%b", a,b,op,y,cout);
    // ---- scan mode: shift in 3-bit pattern 101, then shift it out ----
    tin=3'b101; scan_en=1; tout=0;
    for(i=0;i<3;i=i+1) begin scan_in=tin[i]; @(posedge clk); #1; end
    for(i=0;i<3;i=i+1) begin tout[i]=scan_out; @(posedge clk); #1; end
    $display("SCAN-CHAIN  shifted_in=%b  shifted_out=%b", tin, tout);
    if (tout===tin) $display("SCAN TEST: PASS (chain integrity OK)");
    else            $display("SCAN TEST: FAIL");
    $finish;
  end
endmodule
