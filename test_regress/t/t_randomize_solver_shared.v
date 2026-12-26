// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define check_range(gotv,minv,maxv) do if ((gotv) < (minv) || (gotv) > (maxv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d-%0d\n", `__FILE__,`__LINE__, (gotv), (minv), (maxv)); `stop; end while(0);
// verilog_format: on

class Related;
  rand bit [14:0] x;
  rand bit [14:0] y;
  rand bit [6:0] z;
  constraint c {
    x < y;
    y < 5000;
    z != x[6:0];
    x + y > 100;
  }
endclass

class Softly;
  rand bit [30:0] p;
  rand bit [3:0] q;
  constraint c {
    p % 7 == 31'(q);
    soft p < 1000;
  }
endclass

class Ordered;
  rand bit [1:0] k;
  rand bit [6:0] v;
  rand bit [6:0] w;
  constraint c {
    k == 0 -> v < 4;
    k == 1 -> v == 9;
    k == 2 -> v > 50;
    k != 3;
    w > v;
    solve k before v;
    solve v before w;
  }
endclass

class OneHot;
  rand bit [6:0] h;
  constraint c {$onehot(h);}
endclass

class Never;
  rand bit [6:0] n;
  constraint c {
    n > 10;
    n < 5;
  }
endclass

module t;
  // A new object with the given seed always gets the same values (IEEE 1800-2023 18.14)
  function automatic bit [87:0] solve_seeded(int seed);
    automatic Related r = new;
    automatic Softly s = new;
    automatic Ordered o = new;
    automatic int rc;
    r.srandom(seed);
    s.srandom(seed);
    o.srandom(seed);
    rc = r.randomize();
    `checkd(rc, 1);
    rc = s.randomize();
    `checkd(rc, 1);
    rc = o.randomize();
    `checkd(rc, 1);
    `checkd(r.x < r.y && r.y < 5000 && r.z != r.x[6:0] && 16'(r.x) + 16'(r.y) > 100, 1);
    `checkd(s.p % 7 == 31'(s.q) && s.p < 1000, 1);
    `checkd(o.w > o.v, 1);
    return {r.x, r.y, r.z, s.p, s.q, o.k, o.v, o.w};
  endfunction

  initial begin
    automatic int rc;
    automatic int same = 0;
    automatic bit [87:0] last = 0;
    for (int seed = 1; seed <= 30; ++seed) begin
      automatic bit [87:0] first = solve_seeded(seed);
      // Unrelated solves in between, also ones that fail
      repeat (seed % 4 + 1) begin
        automatic Related r = new;
        automatic Softly s = new;
        automatic Never n = new;
        rc = r.randomize() with {x > 15'(seed);};
        `checkd(rc, 1);
        rc = s.randomize() with {p > 31'(seed);};
        `checkd(rc, 1);
        if (seed % 4 == 0) begin
          rc = n.randomize();
          `checkd(rc, 0);
        end
      end
      `checkd(solve_seeded(seed), first);
      if (first == last) ++same;
      last = first;
    end
    `check_range(same, 0, 1);
  end

  initial begin
    automatic int rc;
    automatic int hits[7] = '{default: 0};
    #1;
    repeat (1400) begin
      automatic OneHot o = new;
      rc = o.randomize();
      `checkd(rc, 1);
      `checkd($countones(o.h), 1);
      foreach (hits[i]) if (o.h[i]) ++hits[i];
    end
    foreach (hits[i]) `check_range(hits[i], 100, 300);
  end

  initial begin
    automatic int rc;
    automatic int hits[3] = '{default: 0};
    #2;
    repeat (900) begin
      automatic Ordered o = new;
      rc = o.randomize();
      `checkd(rc, 1);
      ++hits[o.k];
    end
    foreach (hits[i]) `check_range(hits[i], 150, 450);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
