// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

interface Ifc #(
    parameter int A = 0
);
  function automatic int geta();
    return A;
  endfunction
endinterface

class Registry #(type T = int);
  static function T create();
    T obj = new;
    return obj;
  endfunction
endclass

class Value #(parameter int N = 1);
  static function int get();
    return N;
  endfunction
endclass

// Default of a type parameter that depends on a value parameter
class ClsRange #(parameter int A = 1, type T = logic [A-1:0]);
  typedef Registry#(ClsRange#(A, T)) type_id;
  static function int bits();
    return $bits(T);
  endfunction
endclass
class ClsChain #(parameter int A = 1, parameter int B = A + 1, type T = logic [B-1:0]);
  typedef Registry#(ClsChain#(A, B, T)) type_id;
  static function int bits();
    return $bits(T);
  endfunction
endclass
class ClsClass #(parameter int A = 1, type T = Value#(A));
  typedef Registry#(ClsClass#(A, T)) type_id;
  static function int get();
    return T::get();
  endfunction
endclass
// verilator lint_off WIDTHTRUNC
class ClsSized #(parameter bit [1:0] A = 1, type T = logic [A:0]);
  static function int bits();
    return $bits(T);
  endfunction
endclass
// verilator lint_on WIDTHTRUNC
class ClsType #(type T = int, type U = T, type W = logic [$bits(U)-1:0]);
  static function int bits();
    return $bits(W);
  endfunction
endclass
class ClsIfc #(parameter int A = 0, type I = virtual Ifc #(.A(A)));
  typedef Registry#(ClsIfc#(A, I)) type_id;
  I vif;
endclass
class ClsIfcDefault #(parameter int A = 0, type I = virtual Ifc);
  typedef Registry#(ClsIfcDefault#(A, I)) type_id;
  I vif;
endclass

module t;
  Ifc #(4) ifc4 ();

  ClsRange #(8) range;
  ClsChain #(8) chain;
  ClsClass #(8) cls;
  ClsIfc #(4) ifc;
  ClsIfcDefault #(4) ifcDefault;

  initial begin
    `checkd(ClsRange#()::bits(), 1);
    `checkd(ClsRange#(8)::bits(), 8);
    `checkd(ClsRange#(8, byte)::bits(), 8);
    `checkd(ClsChain#(8)::bits(), 9);
    `checkd(ClsChain#(8, 3)::bits(), 3);
    `checkd(ClsClass#(8)::get(), 8);
    // verilator lint_off WIDTHTRUNC
    `checkd(ClsSized#(7)::bits(), 4);  // Truncated to the parameter's type
    // verilator lint_on WIDTHTRUNC
    `checkd(ClsType#(byte)::bits(), 8);
    // The same class whether defaults are used or given
    range = ClsRange#(8)::type_id::create();
    chain = ClsChain#(8)::type_id::create();
    cls = ClsClass#(8)::type_id::create();
    ifc = ClsIfc#(4)::type_id::create();
    ifcDefault = ClsIfcDefault#(4)::type_id::create();
    ifc.vif = ifc4;
    `checkd(ifc.vif.geta(), 4);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
