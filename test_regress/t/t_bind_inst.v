// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d (%m)\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define checks(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got='%s' exp='%s'\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

package Log;
  // Count of checker instances created, by tag
  int count[int];
  string path[int];
endpackage

module Checker #(
    parameter int TAG = 0
) (
    input logic clk,
    input int value
);
  int seen;
  initial begin
    Log::count[TAG]++;
    Log::path[TAG] = $sformatf("%m");
  end
  always @(posedge clk) seen <= value;
endmodule

interface Bus;
  int data;
endinterface

interface Probe (
    input int value
);
endinterface

module Leaf #(
    parameter int ID = 0
) (
    input logic clk
);
  typedef struct packed {logic [30:0] a;} leaf_t;
  class Counter #(
      int STEP = 1
  );
    int m_n;
    function int next();
      m_n += STEP;
      return m_n;
    endfunction
  endclass
  Counter #(2) ctr = new;
  leaf_t st;
  int value = ID;
  Bus bus ();
  always @(posedge clk) begin
    value <= value + 1;
    bus.data <= ctr.next();
    st.a <= 31'(value);
  end
endmodule

module Other (
    input logic clk
);
  int value = 1000;
endmodule

module Mid #(
    parameter int ID = 0
) (
    input logic clk
);
  Leaf #(.ID(ID + 1)) u_x (.clk);
  Leaf #(.ID(ID + 2)) u_y (.clk);

  if (ID < 200) begin : gen
    Leaf #(.ID(ID + 3)) u_g (.clk);
  end
  else if (ID < 300) begin : gen
    Other u_g (.clk);
  end
  else begin : gen_none
    Leaf #(.ID(ID + 4)) u_g (.clk);
  end

  case (ID)
    100: begin : gcase
      Leaf #(.ID(ID + 5)) u_c (.clk);
    end
    default: begin : gcase
      if (1) begin : inner
        Leaf #(.ID(ID + 6)) u_c (.clk);
      end
    end
  endcase

  // Relative to this module, so applies to every instance of it
  bind u_y Checker #(.TAG(1)) u_rel (.*);
endmodule

module Same (
    input logic clk
);
  int value = 7;
endmodule

// Path from top module
bind t.m1.u_x Checker #(.TAG(2)) u_abs (.*);

module BindBelow;
  // Upwards reference to the parent's instance
  bind m2.u_x Checker #(.TAG(3)) u_up (.*);
endmodule

module t (
    input logic clk
);
  int cyc;

  Mid #(.ID(100)) m1 (.clk);
  Mid #(.ID(200)) m2 (.clk);
  Mid #(.ID(300)) m3 (.clk);
  Same Same (.clk);
  Same same2 (.clk);
  BindBelow below ();

  // Same instance name in different instances of one module, with different parameters
  bind m1 Checker #(.TAG(10)) u_chk (.clk, .value(u_x.value));
  bind m2 Checker #(.TAG(11)) u_chk (.clk, .value(u_y.value));

  // Both alternatives of a generate, which are different modules
  bind m1.gen.u_g Checker #(.TAG(20)) u_chk (.*);
  bind m2.gen.u_g Checker #(.TAG(21)) u_chk (.*);

  // Generate case, and nested blocks
  bind m1.gcase.u_c Checker #(.TAG(30)) u_chk (.*);
  bind m2.gcase.inner.u_c Checker #(.TAG(31)) u_chk (.*);

  // Lists, relative and from top, with several instances
  bind Leaf: m1.u_x, t.m3.u_x, m3.gen_none.u_g Checker #(.TAG(40)) u_list (.*), u_list2 (.*);
  bind t: t Checker #(.TAG(41)) u_top (.clk, .value(cyc));
  // Only alternative that is a Leaf
  bind Leaf: m1.gen.u_g Checker #(.TAG(42)) u_leaf (.*);

  // Bound interface, used through a virtual interface
  bind m3.u_y Probe u_probe (.*);
  virtual Probe vif;

  // Name of both a module and an instance, so binds to all instances of the module
  bind Same Checker #(.TAG(50)) u_all (.*);
  // Same, with the module found in the library search path
  bind t_bind_inst_sub Checker #(.TAG(51)) u_all (.*);
  t_bind_inst_sub t_bind_inst_sub (.clk);
  t_bind_inst_sub sub2 (.clk);
  // Name of only an instance
  bind same2 Checker #(.TAG(52)) u_same2 (.*);

  initial vif = m3.u_y.u_probe;

  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (cyc == 3) begin
      `checkd(m1.u_chk.seen, 103);
      `checkd(m2.u_chk.seen, 204);
      `checkd(m1.u_x.u_abs.seen, 103);
      `checkd(m2.u_x.u_up.seen, 203);
      `checkd(m1.u_y.u_rel.seen, 104);
      `checkd(m2.u_y.u_rel.seen, 204);
      `checkd(m3.u_y.u_rel.seen, 304);
      `checkd(m1.gen.u_g.u_chk.seen, 105);
      `checkd(m2.gen.u_g.u_chk.seen, 1000);
      `checkd(m1.gcase.u_c.u_chk.seen, 107);
      `checkd(m2.gcase.inner.u_c.u_chk.seen, 208);
      `checkd(m1.u_x.u_list.seen, 103);
      `checkd(m3.u_x.u_list2.seen, 303);
      `checkd(m3.gen_none.u_g.u_list.seen, 306);
      `checkd(u_top.seen, 2);
      `checkd(m1.gen.u_g.u_leaf.seen, 105);
      `checkd(vif.value, 305);
      `checkd(m1.u_x.bus.data, 6);
      `checkd(m2.u_x.bus.data, 6);

      `checkd(Log::count[1], 3);
      `checkd(Log::count[2], 1);
      `checkd(Log::count[3], 1);
      `checkd(Log::count[10], 1);
      `checkd(Log::count[11], 1);
      `checkd(Log::count[20], 1);
      `checkd(Log::count[21], 1);
      `checkd(Log::count[30], 1);
      `checkd(Log::count[31], 1);
      `checkd(Log::count[40], 6);
      `checkd(Log::count[41], 1);
      `checkd(Log::count[42], 1);
      `checkd(Log::count[50], 2);
      `checkd(Log::count[51], 2);
      `checkd(Log::count[52], 1);
      `checks(Log::path[2], "top.t.m1.u_x.u_abs");
      `checks(Log::path[21], "top.t.m2.gen.u_g.u_chk");
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
