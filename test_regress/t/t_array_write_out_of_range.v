// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module Ram;
  logic [7:0] mem[16];
endmodule

module t;
  Ram ram ();
  logic [7:0] image[64];
  initial begin
    for (int i = 0; i < 64; ++i) image[i] = 8'(i);
    // Writes past the end are ignored (IEEE 1800-2023 7.4.6), they do not wrap
    for (int i = 0; i < 64; ++i) ram.mem[i] = image[i];
    for (int i = 0; i < 16; ++i) `checkd(ram.mem[i], 8'(i));
    // verilator lint_off WIDTHTRUNC
    for (int i = 0; i < 64; ++i) ram.mem[i[7:0]] <= ~image[i];
    // verilator lint_on WIDTHTRUNC
    #1;
    for (int i = 0; i < 16; ++i) `checkd(ram.mem[i], ~8'(i));
    for (int i = -16; i < 0; ++i) ram.mem[i] = 0;
    for (int i = 0; i < 16; ++i) `checkd(ram.mem[i], ~8'(i));
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
