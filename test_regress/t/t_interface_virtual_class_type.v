// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

package Pkg;
  class Store #(type T = int);
    static T s_value;
    static function T get();
      return s_value;
    endfunction
  endclass
  class Holder #(type T = int);
    T m_value;
    function new();
      m_value = Store#(T)::get();
    endfunction
  endclass
endpackage

interface Ifc #(
    parameter int N = 2
);
  logic [N-1:0] data;
endinterface

module t;
  import Pkg::*;
  Ifc #(3) ifc ();
  Holder #(virtual Ifc) holder;
  Holder #(virtual Ifc #(3)) holder3;
  initial begin
    holder = new;
    if (holder.m_value != null) $stop;
    Store#(virtual Ifc #(3))::s_value = ifc;
    holder3 = new;
    holder3.m_value.data = 3'd5;
    if (ifc.data != 3'd5) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
