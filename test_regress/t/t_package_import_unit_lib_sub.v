// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

import Pkg::*;

module t_package_import_unit_lib_sub;
  t_package_import_unit_lib_ifc ifc (.data('1));
  initial begin
    if ($bits(ifc.data) != 8) $stop;
    if (Cls::three() != 3) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
