// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// Test transition bins with ranges, repetitions, iff guards, and wildcards, arrays of them, and
// default sequence bins (IEEE 1800-2023 19.5.2)

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;

  // Each comment gives the samples, counting from 1, that complete the bin
  covergroup cg_repeat with function sample (bit [2:0] v);
    // Samples: 3 3 3 3  1 4 3 2 3 5  1 3 3 2 5  1 3 0 5
    cp_consec: coverpoint v {
      bins two = (3 [*2]);  // 2, 3, 4, 13
      bins twice = (3 => 3);  // The same
      bins two_to_three = (3 [*2 : 3]);  // The same, each once
      bins four = (3 [*4]);  // 4
      bins inner = (1 => 3 [*1 : 2] => 2, 0);  // 14, 18
      bins last = (1 => 3 [*1 : 2]);  // 12, 13, 17
    }
    cp_goto: coverpoint v {
      bins one = (1 => 3 [-> 1]);  // 7, 12, 17
      bins two = (1 => 3 [-> 2] => 5);  // 10
      bins two_last = (1 => 3 [-> 2]);  // 9, 13
      bins ranged = (1 => 3 [-> 1 : 2] => 5);  // 10
      bins first = (3 [-> 2] => 5);  // 10
      bins two_items = (4 [-> 1] => 3 [-> 2]);  // 9
    }
    cp_nonconsec: coverpoint v {
      bins one = (1 => 3 [= 1]);  // 7, 12, 17: complete with the 3
      bins two = (1 => 3 [= 2] => 5);  // 10, 15
      bins ranged = (1 => 3 [= 1 : 2] => 5);  // 10, 15, 19
      bins first = (3 [= 2] => 5);  // 10, 15, 19
    }
    cp_items: coverpoint v {
      bins ranges = ([1 : 2], 4 => [2 : 3], 5);  // 7, 9, 12, 15, 17
      bins open = ([4 : $] => [$ : 1], 3);  // 7, 11, 16
      bins values = ([2 : 4] [* 3]);  // 3, 4, 8, 9, 14
      bins ored = (3 [*4]), (1 => 3 [= 2] => 5), (5 => 1);  // 4, 10, 11, 15, 16
    }
  endgroup

  covergroup cg_array with function sample (bit signed [2:0] v, bit en, bit b);
    // Samples: 0 1 2  0 2 2  -1 -1 -1  2 1, all but the 8th with en, and the odd ones with b
    cp_array: coverpoint v {
      bins lists[] = (0, 1 => 1, 2);  // [0=>2] at 5, [0=>1] at 2, [1=>2] at 3
      bins counts[] = (-1 [* 2 : 3]);  // [-1=>-1] at 8, 9, and [-1=>-1=>-1] at 9
      bins mixed[] = (0 => [1 : 2] [* 1 : 2]), (2 => -1);  // 2, 3, 5, 6, 7
      bins gated[] = (-1 => -1), (2 => 1) iff (en);  // [-1=>-1] at 9, [2=>1] at 11
      bins outside[] = (2 => 2, 5);  // 6, as 5 is no 3-bit signed value, so has no bin
      bins none[] = (5 => 2);  // Leaves the report
      ignore_bins ignored[] = (1 => 2, 3);  // An ignored sequence excludes no value
    }
    cp_b: coverpoint b;
    // Samples of several bins of the same array cross each; binsof reads a bin's last value
    cx: cross cp_array, cp_b{
      bins ones = binsof (cp_array.lists) intersect {1};
      bins twos = binsof (cp_array.lists) intersect {2};
      ignore_bins rest = !binsof (cp_array.lists) && !binsof (cp_array.counts);
    }
  endgroup

  covergroup cg_guard with function sample (bit [2:0] v, bit en, bit cp_en);
    // Samples: 0 1  0 1  2 3 4  2 3 4  4 4, with en at only 2, 9, 10, 12
    cp_bin: coverpoint v {
      // Only the guard at the last sample matters
      bins pair = (0 => 1) iff (en);  // 2
      bins triple = (2 => 3 => 4) iff (en);  // 10
      ignore_bins ignored = (2 => 3) iff (en);  // 9
      illegal_bins illegal = (0 => 1) iff (!en && v == 2);  // None
    }
    // A sample the coverpoint's guard disables is no sample, so breaks no sequence
    cp_point: coverpoint v iff (cp_en) {
      bins skip = (0 => 1 => 1);  // 4, cp_en being clear at 3
      bins goto_skip = (1 => 4 [-> 2]);  // 10
      bins sequences = default sequence;  // 11, 12
    }
  endgroup

  covergroup cg_wild with function sample (bit [2:0] v);
    // Samples: 1 3 5 7 0 4 6
    cp_wild: coverpoint v {
      wildcard bins odds = (3'b??1 [*3]);  // 3, 4
      wildcard bins high = (3'b0?? => 3'b1??);  // 3, 6
      wildcard bins array[] = (3'b?11 => 3'b?0?);  // [3=>5] at 3, [7=>0] at 5, of 8
      wildcard bins gated = (3'b1?? => 3'b1??) iff (v != 7);  // 7
      wildcard ignore_bins ignored[] = (3'b1?0 => 3'b110);  // [4=>6] at 7
      wildcard illegal_bins illegal = (3'b11? => 3'b11?);  // None
    }
  endgroup

  // A default sequence bin counts the samples whose transition is of no transition bin, even in
  // part, which the first sample has none of
  covergroup cg_default with function sample (bit [2:0] v, bit en);
    // Samples: 0 1 2  0 1 3  5 5  4 4 4  6 7 6 7, with en at only 6 to 9
    cp_scalar: coverpoint v {
      bins triple = (0 => 1 => 2);  // Holds 2, 3, 5
      bins gated = (5 => 5) iff (!en);  // Disabled, still holds 8
      bins again = (4 [*2]);  // Holds 10, 11
      ignore_bins ignored = (6 => 7);  // Holds 13, 15
      bins value = {3};  // No transition bin
      bins other = default sequence;  // 4, 6, 7, 9, 12, 14
      bins value_other = default;
    }
    cp_array: coverpoint v {
      bins array[] = (0 => 1 => 2, 3), (5, 4 => 5, 4);  // Holds 2, 3, 5, 6, 8, 9, 10, 11
      bins gated = default sequence iff (en);  // 7
    }
    cp_goto: coverpoint v {
      bins to7 = (1 => 7 [-> 1]);  // From 2, holds 3 to 13
      bins again = (6 [= 1 : 2] => 0);  // From 12, holds 13 to 15
      bins other = default sequence;  // 2
    }
    cp_alone: coverpoint v {
      bins every = default sequence;  // All but the first
      illegal_bins illegal = default sequence iff (v == 0 && en);  // None
    }
  endgroup

  // Matching states of more than 64 bits, on a coverpoint of more than 64 bits
  covergroup cg_wide with function sample (bit [69:0] v);
    // Samples: 100 of 1, 5, 40 of (2, 0), 9
    cp_wide: coverpoint v {
      bins long = (1 [*90 : 100] => 5);
      bins longer = (1 [*101] => 5);  // None
      bins gaps = (5 => 2 [= 30 : 40] => 9);
      bins no_gaps = (5 => 2 [-> 40] => 9);  // None, as a 0 comes between
      bins top = (5 => [70'h1 : 70'h20_0000_0000_0000_0000]);
      bins array[] = ([0 : 1] => 5, 70'h20_0000_0000_0000_0000);
    }
  endgroup

  cg_repeat cg_repeat_inst = new;
  cg_array cg_array_inst = new;
  cg_guard cg_guard_inst = new;
  cg_wild cg_wild_inst = new;
  cg_default cg_default_inst = new;
  cg_wide cg_wide_inst = new;

  int repeats[19] = '{3, 3, 3, 3, 1, 4, 3, 2, 3, 5, 1, 3, 3, 2, 5, 1, 3, 0, 5};
  int arrays[11] = '{0, 1, 2, 0, 2, 2, -1, -1, -1, 2, 1};
  int guards[12] = '{0, 1, 0, 1, 2, 3, 4, 2, 3, 4, 4, 4};
  bit guard_ens[12] = '{0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1};
  bit point_ens[12] = '{1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1};
  int wilds[7] = '{1, 3, 5, 7, 0, 4, 6};
  int defaults[15] = '{0, 1, 2, 0, 1, 3, 5, 5, 4, 4, 4, 6, 7, 6, 7};

  initial begin
    foreach (repeats[i]) cg_repeat_inst.sample(3'(repeats[i]));
    `checkd($rtoi(cg_repeat_inst.get_inst_coverage()), 100);
    foreach (arrays[i]) cg_array_inst.sample(3'(arrays[i]), i != 7, 1'(~i));
    foreach (guards[i]) cg_guard_inst.sample(3'(guards[i]), guard_ens[i], point_ens[i]);
    foreach (wilds[i]) cg_wild_inst.sample(3'(wilds[i]));
    foreach (defaults[i]) cg_default_inst.sample(3'(defaults[i]), i >= 5 && i < 9);
    repeat (100) cg_wide_inst.sample(1);
    cg_wide_inst.sample(5);
    repeat (40) begin
      cg_wide_inst.sample(2);
      cg_wide_inst.sample(0);
    end
    cg_wide_inst.sample(9);
    cg_wide_inst.sample(1);
    cg_wide_inst.sample(70'h20_0000_0000_0000_0000);
    $write("*-* All Finished *-*\n");
    $finish;
  end

endmodule
