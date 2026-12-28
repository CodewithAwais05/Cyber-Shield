// Two flip-flop synchronizer for asynchronous board inputs.
// No reset on purpose: it keeps following the pins while the system is in reset.
module input_sync #(parameter int WIDTH = 1) (
  input  logic             clk,
  input  logic [WIDTH-1:0] async_in,
  output logic [WIDTH-1:0] sync_out
);
  // ASYNC_REG keeps both stages close together and stops them being optimized away.
  (* ASYNC_REG = "TRUE" *) logic [WIDTH-1:0] meta = '0;   // FPGA power-up value
  (* ASYNC_REG = "TRUE" *) logic [WIDTH-1:0] stable = '0;

  always_ff @(posedge clk) begin
    meta   <= async_in;   // may go metastable
    stable <= meta;       // has had one full clock period to settle
  end
  assign sync_out = stable;
endmodule
