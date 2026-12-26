// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface Ifc (
    input en,
    input clk
);
  // Drives the net, in addition to the port connection (IEEE 1800-2023 14.3)
  clocking cb @(posedge clk);
    output en;
  endclocking
endinterface

module t;
  bit clk = 0;
  always #5 clk = !clk;

  logic en = 0;
  wire en2;
  Ifc undriven (.en(en), .clk);
  Ifc driven (.en(en2), .clk);

  initial begin
    repeat (2) @(posedge clk);
    #1;
    if (undriven.en !== 0) $stop;
    en = 1;
    #1;
    if (undriven.en !== 1) $stop;

    @(driven.cb);
    driven.cb.en <= 1;
    @(driven.cb);
    #1;
    if (en2 !== 1) $stop;
    driven.cb.en <= 0;
    @(driven.cb);
    #1;
    if (en2 !== 0) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
