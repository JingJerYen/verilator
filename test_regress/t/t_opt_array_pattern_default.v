// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define checks(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got='%s' exp='%s'\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define checkr(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got=%f exp=%f\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t (
    input clk
);

  int cyc = 0;

  // Test: default alone
  bit [31:0] alone[1024];
  always @(posedge clk) begin
    alone = '{default: cyc + 7};
    `checkh(alone[0], cyc + 7);
    `checkh(alone[511], cyc + 7);
    `checkh(alone[1023], cyc + 7);
  end

  // Test: default with members, on a descending range
  logic [32:0] desc[1300:3];
  always @(posedge clk) begin
    desc = '{5: {1'b1, cyc}, 1299: 33'd9, default: {1'b0, cyc}};
    `checkh(desc[3], {1'b0, cyc});
    `checkh(desc[4], {1'b0, cyc});
    `checkh(desc[5], {1'b1, cyc});
    `checkh(desc[6], {1'b0, cyc});
    `checkh(desc[1298], {1'b0, cyc});
    `checkh(desc[1299], 33'd9);
    `checkh(desc[1300], {1'b0, cyc});
  end

  // Test: default with members, on an ascending range
  logic [6:0] asc[2:1001];
  always @(posedge clk) begin
    asc = '{2: 7'd1, 1001: cyc[6:0], default: ~cyc[6:0]};
    `checkh(asc[2], 7'd1);
    `checkh(asc[3], ~cyc[6:0]);
    `checkh(asc[1000], ~cyc[6:0]);
    `checkh(asc[1001], cyc[6:0]);
  end

  // Test: constant default and members
  int consts[600];
  always @(posedge clk) begin
    consts = '{0: 10, 1: 11, 2: 12, 3: 13, 4: 14, 5: 15, 6: 16, 7: 17, 599: 18, default: 19};
    `checkh(consts[0], 10);
    `checkh(consts[7], 17);
    `checkh(consts[8], 19);
    `checkh(consts[598], 19);
    `checkh(consts[599], 18);
    consts = '{default: 20};
    `checkh(consts[0], 20);
    `checkh(consts[599], 20);
  end

  // Test: wide elements
  logic [94:0] wide[300];
  always @(posedge clk) begin
    wide = '{17: 95'd3, default: {63'h1234_5678_9abc_def0, cyc}};
    `checkh(wide[0], {63'h1234_5678_9abc_def0, cyc});
    `checkh(wide[17], 95'd3);
    `checkh(wide[299], {63'h1234_5678_9abc_def0, cyc});
  end

  // Test: default of each dimension
  int dims[3:1][400];
  always @(posedge clk) begin
    dims = '{default: cyc};
    `checkh(dims[1][0], cyc);
    `checkh(dims[3][399], cyc);
    dims = '{2: '{7: cyc, default: 2}, default: '{default: cyc + 3}};
    `checkh(dims[1][7], cyc + 3);
    `checkh(dims[2][6], 2);
    `checkh(dims[2][7], cyc);
    `checkh(dims[3][399], cyc + 3);
  end

  // Test: array elements
  int rows[300][3];
  always @(posedge clk) begin
    rows = '{5: '{1, 2, 3}, default: '{0: cyc, default: 9}};
    `checkh(rows[4][0], cyc);
    `checkh(rows[4][2], 9);
    `checkh(rows[5][0], 1);
    `checkh(rows[5][2], 3);
    `checkh(rows[299][0], cyc);
  end

  // Test: class handle elements
  class Cls;
    int value;
  endclass
  Cls objs[300];
  always @(posedge clk) begin
    automatic Cls obj = new;
    obj.value = cyc;
    objs = '{2: null, default: obj};
    `checkh(objs[1].value, cyc);
    `checkh(objs[2] == null, 1'b1);
    `checkh(objs[299] == obj, 1'b1);
    objs = '{default: null};
    `checkh(objs[1] == null, 1'b1);
  end

  // Test: string elements
  string strs[300];
  always @(posedge clk) begin
    strs = '{299: "last", default: $sformatf("c%0d", cyc)};
    `checks(strs[0], $sformatf("c%0d", cyc));
    `checks(strs[298], $sformatf("c%0d", cyc));
    `checks(strs[299], "last");
  end

  // Test: real elements
  real reals[300];
  always @(posedge clk) begin
    reals = '{1: 1.5, default: 0.25 * cyc};
    `checkr(reals[0], 0.25 * cyc);
    `checkr(reals[1], 1.5);
    `checkr(reals[299], 0.25 * cyc);
  end

  // Test: unpacked struct elements
  typedef struct {
    int num;
    string str;
  } pair_t;
  pair_t pairs[300];
  always @(posedge clk) begin
    pairs = '{3: '{num: 4, str: "four"}, default: '{num: cyc, str: "dflt"}};
    `checkh(pairs[2].num, cyc);
    `checks(pairs[2].str, "dflt");
    `checkh(pairs[3].num, 4);
    `checks(pairs[3].str, "four");
    `checkh(pairs[299].num, cyc);
  end

  // Test: nonblocking assignment
  int nba[300];
  always @(posedge clk) begin
    nba <= '{1: 5, default: cyc};
    if (cyc > 0) begin
      `checkh(nba[0], cyc - 1);
      `checkh(nba[1], 5);
      `checkh(nba[299], cyc - 1);
    end
  end

  // Test: function argument and result
  typedef int ints_t[300];
  function automatic int sum(ints_t values);
    sum = 0;
    foreach (values[i]) sum += values[i];
  endfunction
  function automatic ints_t gen(int value);
    return '{0: 1000, default: value};
  endfunction
  ints_t result;
  always @(posedge clk) begin
    `checkh(sum('{default: cyc}), 300 * cyc);
    `checkh(sum('{0: 9, 299: 1, default: cyc}), 298 * cyc + 10);
    result = gen(cyc);
    `checkh(sum(result), 299 * cyc + 1000);
  end

  // Test: comparison
  int cmp[300];
  always @(posedge clk) begin
    cmp = '{4: 1, default: cyc + 2};
    `checkh(cmp == '{4: 1, default: cyc + 2}, 1'b1);
    `checkh(cmp == '{default: cyc + 2}, 1'b0);
  end

  // Test: initial value
  int inits[300] = '{2: 6, default: 5};
  localparam int PARAMS[300] = '{2: 8, default: 7};
  always @(posedge clk) begin
    `checkh(inits[0], 5);
    `checkh(inits[2], 6);
    `checkh(inits[299], 5);
    `checkh(PARAMS[cyc], 7 + (cyc == 2 ? 1 : 0));
  end

  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (cyc == 9) begin
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end

endmodule
