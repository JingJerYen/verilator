// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

package Pkg;
  parameter int WIDTH = 8;
  class Cls;
    static function int three();
      return 3;
    endfunction
  endclass
endpackage

module t;
  // Read from the library directory, after $unit was already linked
  t_package_import_unit_lib_sub sub ();
endmodule
