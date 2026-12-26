// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  covergroup cg with function sample (bit [2:0] value);
    cp: coverpoint value {
      bins array[] = default sequence;
      illegal_bins sized[2] = default sequence;
    }
  endgroup

  cg cg_inst = new;
endmodule
