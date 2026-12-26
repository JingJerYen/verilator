// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// Test illegal transition bins of an array, a repetition, and a default sequence

module t;
  covergroup cg with function sample (bit [2:0] v, bit en);
    cp_array: coverpoint v {
      illegal_bins bad_array[] = (1 => [2 : 3]) iff (en);
    }
    cp_repeat: coverpoint v {
      wildcard illegal_bins bad_repeat = (3'b10? [* 3]) iff (en);
    }
    cp_default: coverpoint v {
      bins good = ([0 : 5] => [0 : 5]);
      illegal_bins bad_default = default sequence iff (en);
    }
  endgroup

  cg inst = new;
  int enable;  // Which sample illegal bins are enabled at
  int samples[7] = '{1, 3, 5, 4, 5, 6, 0};

  initial begin
    if (!$value$plusargs("enable=%d", enable)) $stop;
    foreach (samples[i]) inst.sample(3'(samples[i]), i == enable);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
