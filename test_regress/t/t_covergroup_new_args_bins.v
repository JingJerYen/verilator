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
  bit [3:0] value;

  covergroup Cg(int m, int k = 2);
    cp: coverpoint value {
      bins lo = {[0 : m]};
      bins hi[] = {[m + 1 : m + k]};
    }
  endgroup

  class Cls;
    bit [1:0] x;
    covergroup cg(int n);
      cp: coverpoint x {bins a[] = (0 => 1 [* 1 : n] => 3);}
    endgroup
    function new();
      cg = new(3);
    endfunction
    function void sample(bit [1:0] next);
      x = next;
      cg.sample();
    endfunction
  endclass

  Cg cg1 = new(4);
  Cg cg2 = new(.m(4));
  Cls c;

  initial begin
    value = 4;
    cg1.sample();
    `checkd($rtoi(cg1.get_inst_coverage()), 33);
    value = 6;
    cg1.sample();
    `checkd($rtoi(cg1.get_inst_coverage()), 66);

    c = new;
    c.sample(0);
    c.sample(1);
    c.sample(1);
    c.sample(3);
    `checkd($rtoi(c.cg.get_inst_coverage()), 33);
    c.sample(0);
    c.sample(1);
    c.sample(3);
    `checkd($rtoi(c.cg.get_inst_coverage()), 66);
    c.sample(0);
    repeat (4) c.sample(1);
    c.sample(3);
    `checkd($rtoi(c.cg.get_inst_coverage()), 66);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
