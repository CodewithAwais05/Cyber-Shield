// Timing signals made from the 100 MHz clock. None of them is used as a clock.
module clock_enable_generator #(
  parameter int REFRESH_DIV = 100_000,      // 1 kHz digit step, 125 Hz per digit
  parameter int BLINK_DIV   = 25_000_000    // toggle every 250 ms (2 Hz flash)
) (
  input  logic clk,
  input  logic rst,
  output logic refresh_tick,                // one-clock enable pulse
  output logic blink,                       // slow level for flashing
  output logic dim                          // 1/8 duty, for the bright RGB LED
);
  localparam int RW = $clog2(REFRESH_DIV);
  localparam int BW = $clog2(BLINK_DIV);
  logic [RW-1:0] r_cnt;
  logic [BW-1:0] b_cnt;

  assign refresh_tick = (r_cnt == RW'(REFRESH_DIV - 1));
  assign dim          = (r_cnt[2:0] == 3'd0);

  always_ff @(posedge clk) begin
    if (rst) begin
      r_cnt <= '0;
      b_cnt <= '0;
      blink <= 1'b1;
    end else begin
      r_cnt <= refresh_tick ? '0 : r_cnt + 1'b1;
      if (b_cnt == BW'(BLINK_DIV - 1)) begin
        b_cnt <= '0;
        blink <= ~blink;
      end else b_cnt <= b_cnt + 1'b1;
    end
  end
endmodule
