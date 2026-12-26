// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk = 0;
  always #5 clk = !clk;

  int cyc = 0;
  logic req, ack, ack2;
  logic [1:0] req_id, ack_id, ack2_id;

  // Each attempt has its own copy of 'id', of the sampled value (IEEE 1800-2023 16.10)
  property p_done(done, done_id);
    logic [1:0] id;
    @(posedge clk) (req, id = req_id) |-> s_eventually (done & (done_id == id));
  endproperty

  // All attempts complete, out of order
  assert property (p_done(ack, ack_id));
  // The first attempt never completes, though a later one does
  assert property (p_done(ack2, ack2_id))
  else $display("Expected failure");

  always @(posedge clk) begin
    cyc <= cyc + 1;
    req <= cyc inside {[2 : 4]};
    req_id <= 2'(cyc - 1);
    ack <= cyc inside {[6 : 8]};
    ack_id <= cyc == 6 ? 2'd2 : cyc == 7 ? 2'd3 : 2'd1;
    ack2 <= cyc inside {[6 : 7]};
    ack2_id <= cyc == 6 ? 2'd2 : 2'd3;
    if (cyc == 12) begin
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
