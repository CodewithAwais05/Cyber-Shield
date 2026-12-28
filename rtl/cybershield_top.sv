// CYBERSHIELD top level for the Digilent Nexys A7-100T.
// Port names match the official Digilent XDC.
module cybershield_top #(
  parameter int DEBOUNCE_CYCLES = 1_000_000,
  parameter int REFRESH_DIV     = 100_000,
  parameter int BLINK_DIV       = 25_000_000,
  parameter int MAX_COUNT       = 99          // must be <= 99 for the display
) (
  input  logic        CLK100MHZ,
  input  logic        CPU_RESETN,             // active low
  input  logic [7:0]  SW,
  input  logic        BTNC,                   // acknowledge
  input  logic        BTNU,                   // next display page
  output logic [15:0] LED,
  output logic        LED16_R, LED16_G, LED16_B,
  output logic        CA, CB, CC, CD, CE, CF, CG, DP,
  output logic [7:0]  AN
);
  import cybershield_pkg::*;
  localparam int COUNT_W = $clog2(MAX_COUNT + 1);

  // Reset: asserts immediately, releases in step with the clock.
  // The initial value also gives a clean power-on reset.
  (* ASYNC_REG = "TRUE" *) logic [1:0] rst_sr = 2'b11;
  logic rst;
  always_ff @(posedge CLK100MHZ or negedge CPU_RESETN) begin
    if (!CPU_RESETN) rst_sr <= 2'b11;
    else             rst_sr <= {rst_sr[0], 1'b0};
  end
  assign rst = rst_sr[1];

  // Input conditioning. Switches are debounced too: otherwise one flick
  // could be counted as several events.
  logic [9:0] in_sync, in_clean;
  input_sync #(.WIDTH(10)) u_sync (
    .clk(CLK100MHZ), .async_in({BTNU, BTNC, SW}), .sync_out(in_sync));
  button_debounce #(.WIDTH(10), .STABLE_CYCLES(DEBOUNCE_CYCLES)) u_db (
    .clk(CLK100MHZ), .noisy(in_sync), .clean(in_clean));

  logic [7:0] sw_clean;
  logic [1:0] btn, btn_prev, btn_pulse;       // [0]=BTNC, [1]=BTNU
  assign sw_clean  = in_clean[7:0];
  assign btn       = in_clean[9:8];
  assign btn_pulse = btn & ~btn_prev;
  always_ff @(posedge CLK100MHZ) btn_prev <= btn;

  // Decision path
  logic [2:0] code;
  logic       valid;
  sev_t       severity;
  state_t     state;
  logic       green, yellow, red, lockdown;

  priority_encoder_8to3 u_enc (.req(sw_clean), .code(code), .valid(valid));
  severity_mapper u_sev (.code(code), .valid(valid), .severity(severity));
  fsm_controller u_fsm (
    .clk(CLK100MHZ), .rst(rst), .severity(severity), .ack_pulse(btn_pulse[0]),
    .state(state), .led_green(green), .led_yellow(yellow), .led_red(red),
    .lockdown(lockdown));

  // Parallel branch: event counter
  logic [COUNT_W-1:0] count;
  event_counter #(.WIDTH(8), .MAX_COUNT(MAX_COUNT)) u_cnt (
    .clk(CLK100MHZ), .rst(rst), .inputs(sw_clean), .count(count));

  // Timing and outputs
  logic refresh_tick, blink, dim, flash;
  logic [6:0] seg;
  clock_enable_generator #(.REFRESH_DIV(REFRESH_DIV), .BLINK_DIV(BLINK_DIV)) u_ce (
    .clk(CLK100MHZ), .rst(rst), .refresh_tick(refresh_tick), .blink(blink), .dim(dim));
  sevenseg_driver u_seg (
    .clk(CLK100MHZ), .rst(rst), .refresh_tick(refresh_tick), .next_page(btn_pulse[1]),
    .count(7'(count)), .code(code), .valid(valid), .state(state), .an(AN), .seg(seg));

  assign {CG, CF, CE, CD, CC, CB, CA} = seg;
  assign DP = 1'b1;                            // decimal point off

  // Central LED map
  assign flash       = lockdown & blink;
  assign LED[0]      = green;
  assign LED[1]      = yellow;
  assign LED[2]      = red;
  assign LED[3]      = flash;
  assign LED[6:4]    = code;
  assign LED[7]      = valid;
  assign LED[15:8]   = sw_clean;
  assign LED16_R     = dim & (yellow | (red & (~lockdown | blink)));
  assign LED16_G     = dim & (green | yellow);
  assign LED16_B     = 1'b0;
endmodule
