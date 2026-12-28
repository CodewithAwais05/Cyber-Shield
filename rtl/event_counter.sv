// Counts 0->1 transitions on each input; saturates at MAX_COUNT.
module event_counter #(
  parameter int WIDTH = 8,
  parameter int MAX_COUNT = 99,
  parameter int COUNT_W = $clog2(MAX_COUNT + 1)
) (
  input  logic               clk,
  input  logic               rst,
  input  logic [WIDTH-1:0]   inputs,
  output logic [COUNT_W-1:0] count
);
  localparam int SUM_W = COUNT_W + $clog2(WIDTH + 1);   // cannot overflow
  logic [WIDTH-1:0] previous = '0;
  logic [WIDTH-1:0] new_events;
  logic [SUM_W-1:0] sum;

  assign new_events = inputs & ~previous;

  always_comb begin                        // population count + current total
    sum = SUM_W'(count);
    for (int i = 0; i < WIDTH; i++) sum = sum + SUM_W'(new_events[i]);
  end

  // 'previous' is updated even during reset, so a switch that is held ON
  // through a reset is not counted again afterwards.
  always_ff @(posedge clk) begin
    previous <= inputs;
    if (rst)                          count <= '0;
    else if (sum > SUM_W'(MAX_COUNT)) count <= COUNT_W'(MAX_COUNT);
    else                              count <= COUNT_W'(sum);
  end
endmodule
