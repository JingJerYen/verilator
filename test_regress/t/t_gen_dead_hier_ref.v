// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module Chip;
  logic present = 1'b1;
endmodule

module t #(
    parameter int N = 1
);
  Chip chip ();
  int count;
  generate
    for (genvar i = 0; i < N; ++i) begin : gen_loop
      if (i != 0) begin : gen_other
        // Not elaborated, so need not resolve
        wire a = t.chip.missing[i];
        initial force t.chip.missing2[i] = a;
      end
      else begin : gen_first
        wire a = t.chip.present;
        always_comb count = 32'(a);
      end
    end
  endgenerate
  initial begin
    #1;
    if (count != 1) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
