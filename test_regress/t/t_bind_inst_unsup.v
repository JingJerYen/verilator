// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface Bus;
endinterface

module Checker;
endmodule

module Leaf;
endmodule

module Recurse #(
    parameter int DEPTH = 0
);
  if (DEPTH > 0) begin : gen
    Recurse #(.DEPTH(DEPTH - 1)) u_r ();
  end
endmodule

module Block;  /*verilator hier_block*/
  Leaf u_x ();
endmodule

module t;
  Bus bus1 ();
  Bus bus2 ();
  Leaf u_arr[2] ();
  Recurse #(.DEPTH(2)) u_r ();
  Block u_block ();
  Checker u_checker ();

  bind bus1 Checker u_chk ();
  bind u_arr[1] Checker u_chk ();
  bind Leaf: u_arr[1] Checker u_chk ();
  bind u_r.gen.u_r Checker u_chk ();
  bind u_block.u_x Checker u_chk ();
endmodule
