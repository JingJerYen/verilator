// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit [3:0] value;
  covergroup Cg(int m);
    cp: coverpoint value {bins lo = {[0 : m]};}  // <--- Bad: differs between instances
  endgroup
  Cg cg1 = new(4);
  Cg cg2 = new(5);
endmodule
