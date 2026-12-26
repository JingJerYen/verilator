// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface Inner;
  logic [7:0] data;
endinterface

interface Outer (
    Inner port
);
endinterface

class Cls;
  virtual Outer vif;
  virtual Inner inner;
  function void check(logic [7:0] exp, logic [7:0] next);
    if (vif.port.data !== exp) $stop;
    inner = vif.port;
    if (inner.data !== exp) $stop;
    inner.data = next;
  endfunction
endclass

module t;
  Inner inner1 ();
  Inner inner2 ();
  Outer outer1 (.port(inner1));
  Outer outer2 (.port(inner2));
  Cls c;
  initial begin
    c = new;
    inner1.data = 8'h11;
    inner2.data = 8'h22;
    c.vif = outer1;
    c.check(8'h11, 8'h33);
    c.vif = outer2;
    c.check(8'h22, 8'h44);
    #1;
    if (inner1.data !== 8'h33) $stop;
    if (inner2.data !== 8'h44) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
