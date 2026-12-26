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
  class Other;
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
  // The default parameterization of Ifc is only used by this type
  Holder #(virtual Ifc) holder;
  Other other;
  initial other = holder;  // <--- Bad: message names the interface
endmodule
