// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;
  bit clk = 0;
  always #5 clk = !clk;

  int cyc = 0;
  bit [7:0] v;
  bit a, b;
  assign v = 8'(cyc);
  assign a = cyc[0];
  assign b = cyc[1];

  // verilator lint_off WIDTH
  // The expression types depend on the actual arguments of each instance
  property p_and(x, y, z);
    @(posedge clk) x & y |-> z;
  endproperty
  property p_add(x, k);
    @(posedge clk) (x + k) == 9'd300 |-> 0;
  endproperty
  property p_sel(x);
    @(posedge clk) x[1:0] == 2 |-> ~|x;
  endproperty
  property p_concat(x, y);
    @(posedge clk) {x, y} == 9'h103 |-> 0;
  endproperty
  sequence s_eq(x);
    x == 8'd200;
  endsequence
  property p_seq(x);
    @(posedge clk) s_eq(x) |-> 0;
  endproperty

  int bits = 0;
  int bytes = 0;
  int adds = 0;
  int sels = 0;
  int concats = 0;
  int seqs = 0;
  assert property (p_and(a, b, 1'b0)) else bits++;
  assert property (p_and(v, 8'h80, 1'b0)) else bytes++;
  assert property (p_add(v, 9'd45)) else adds++;
  assert property (p_sel(v)) else sels++;
  assert property (p_concat(1'b1, v)) else concats++;
  assert property (p_seq(v)) else seqs++;

  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (cyc == 256) begin
      `checkd(bits, 64);
      `checkd(bytes, 128);
      `checkd(adds, 1);
      `checkd(sels, 64);
      `checkd(concats, 1);
      `checkd(seqs, 1);
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
