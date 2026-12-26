#!/usr/bin/env python3
# DESCRIPTION: Verilator: Verilog Test driver/expect definition
#
# This program is free software; you can redistribute it and/or modify it
# under the terms of either the GNU Lesser General Public License Version 3
# or the Perl Artistic License Version 2.0.
# SPDX-FileCopyrightText: 2026 Wilson Snyder
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0

import vltest_bootstrap

test.scenarios('vlt')

test.compile(verilator_flags2=['--binary', '--coverage'])

# Each bin's sequence completes at one sample, and is illegal only if enabled there
test.execute(all_run_flags=['+enable=3', '+verilator+coverage+file+' + test.coverage_filename])
for enable, name in ((1, 'bad_array'), (4, 'bad_repeat'), (5, 'bad_default')):
    logfile = test.obj_dir + "/" + name + ".log"
    test.execute(all_run_flags=['+enable=' + str(enable)],
                 fails=True,
                 check_finished=False,
                 logfile=logfile)
    test.file_grep(logfile, r"Illegal .*bin '" + name + "' hit in coverpoint")

test.passes()
