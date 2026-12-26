// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// Uses the import in t_package_import_unit_lib_sub.v, as both are in $unit
interface t_package_import_unit_lib_ifc (
    input [WIDTH-1:0] data
);
endinterface
