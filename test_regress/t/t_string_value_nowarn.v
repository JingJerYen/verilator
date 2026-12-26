// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  string s = "ab";
  int i;
  function automatic void check(int value);
    if (value != 32'h6162) $stop;
  endfunction
  initial begin
    i = s;
    check(i);
    check(s);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
