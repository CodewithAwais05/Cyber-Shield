// Counter-based debouncer. An input bit must differ from the clean output for
// STABLE_CYCLES consecutive clocks before the output changes.
module button_debounce #(
  parameter int WIDTH = 1,
  parameter int STABLE_CYCLES = 1_000_000          // 10 ms at 100 MHz
) (
  input  logic             clk,
  input  logic [WIDTH-1:0] noisy,                  // already synchronized
  output logic [WIDTH-1:0] clean
);
  localparam int CW = (STABLE_CYCLES > 1) ? $clog2(STABLE_CYCLES) : 1;

  for (genvar i = 0; i < WIDTH; i++) begin : g_bit
    logic [CW-1:0] count = '0;
    logic          state = 1'b0;

    always_ff @(posedge clk) begin
      if (noisy[i] == state)                 count <= '0;      // bounce restarts timer
      else if (count == CW'(STABLE_CYCLES-1)) begin
        state <= noisy[i];
        count <= '0;
      end else                               count <= count + 1'b1;
    end
    assign clean[i] = state;
  end
endmodule
