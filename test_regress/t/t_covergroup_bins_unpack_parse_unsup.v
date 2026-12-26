// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Antmicro
// SPDX-License-Identifier: CC0-1.0

module t;
  covergroup cg_parse_unsup with function sample (bit [3:0] value, bit gate);
    defaults: coverpoint value {
      illegal_bins illegal_gated[2] = default iff (gate);
    }
  endgroup

  cg_parse_unsup parse_cov = new;
endmodule
