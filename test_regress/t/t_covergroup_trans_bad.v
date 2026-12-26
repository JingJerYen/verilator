// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  int count;

  covergroup cg with function sample (bit [2:0] value);
    cp_count: coverpoint value {
      bins variable = (1 [* count]);  // Not constant
      bins variable_most = (1 [* 2 : count]);
      bins negative = (1 => 2 [* -1]);
      bins unknown = (1 => 2 [-> 1'bx]);
      bins reversed = (1 => 2 [= 3 : 2]);
    }
    cp_short: coverpoint value {
      bins consec = (1 [* 1 : 3]);  // Might be of one sample
      bins goto_one = (1 [-> 1]);
      bins array[] = (1 => 2), (3, 4);
    }
    // Unbounded sequences where not allowed
    cp_unbounded: coverpoint value {
      bins array[] = (1 => 2 [-> 1]);
      ignore_bins ignored = (1 => 2 [= 1]);
      illegal_bins illegal = (1 => 2 [-> 1 : 2]);
    }
    cp_value: coverpoint value {
      bins variable[] = (1 => count);
      bins variable_range = (1 => [2 : count]);
    }
  endgroup

  cg cg_inst = new;
endmodule
