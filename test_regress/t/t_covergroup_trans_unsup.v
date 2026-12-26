// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  covergroup cg with function sample (bit [31:0] value);
    cp: coverpoint value {
      bins kept = (1 => 2);
      bins zero = (1 => 2 [* 0]);
      bins zero_least = (1 => 2 [= 0 : 1] => 3);
      bins deep = (1 [* 70000]);
      // Arrays of more than --coverage-max-bins bins: of transitions, of values of one item, of
      // several transition sets, and of repetition counts
      bins many[] = ([1 : 5] => [1 : 5]);
      bins values[] = ([0 : 32'hffff_ffff] => 1);
      bins sets[] = ([1 : 4] => [1 : 4]), ([1 : 5] => 6);
      bins counts[] = (1 [* 2 : 30]);
      ignore_bins ignored[] = ([1 : 5] => [1 : 5]);
    }
  endgroup

  cg cg_inst = new;
endmodule
