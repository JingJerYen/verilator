// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module Checker;
endmodule

module Leaf;
endmodule

module Other;
endmodule

module Mid;
  Leaf u_x ();
  Leaf u_arr[2] ();
  if (1) begin : gen
    Leaf u_g ();
  end
  if (1) begin
    Leaf u_unnamed ();
  end
endmodule

module t;
  Mid m1 ();
  Mid m2 ();
  Other other ();

  bind m1.u_nonexist Checker u_chk ();  // No such instance
  bind m1.u_x.u_nonexist Checker u_chk ();  // No such instance, deeper
  bind m1.gen Checker u_chk ();  // Is a generate block
  bind nonexist.u_x Checker u_chk ();  // No such scope
  bind Mid.u_x Checker u_chk ();  // Module is neither the top nor enclosing
  bind m1.u_arr Checker u_chk ();  // Array without index
  bind m1.u_unnamed Checker u_chk ();  // Needs block name
  bind Other: m1.u_x Checker u_chk ();  // Is a different module
  bind Leaf: m1.u_x, m2.u_nonexist Checker u_chk ();  // One is ok
endmodule
