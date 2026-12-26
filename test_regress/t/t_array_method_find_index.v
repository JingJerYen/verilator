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
  logic [7:0] fixed[4] = '{1, 2, 3, 2};
  logic [7:0] dyn[] = '{1, 2, 3, 2};
  logic [7:0] queue[$] = '{1, 2, 3, 2};
  int idx[$];
  initial begin
    // Returns a queue of int, not of the element type (IEEE 1800-2023 7.12.1)
    idx = fixed.find_index with (item == 2);
    `checkd(idx.size(), 2);
    `checkd(idx[0], 1);
    `checkd(idx[1], 3);
    idx = dyn.find_index with (item == 2);
    `checkd(idx.size(), 2);
    `checkd(idx[1], 3);
    idx = queue.find_index with (item == 2);
    `checkd(idx.size(), 2);
    `checkd(idx[1], 3);
    idx = fixed.find_index with (item == 9);
    `checkd(idx.size(), 0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
