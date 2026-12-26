// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface Inner;
  logic [7:0] data;
endinterface

interface Outer (
    Inner ports[2]
);
endinterface

class Cls;
  virtual Outer vif;
  function logic [7:0] get();
    return vif.ports[1].data;
  endfunction
endclass

module t;
  Inner inner[2] ();
  Outer outer (.ports(inner));
  Cls c;
  initial begin
    c = new;
    c.vif = outer;
    $display("%x", c.get());
  end
endmodule
