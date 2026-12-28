`timescale 1ns/1ps
// Self-checking testbench: unit tests, then full-system demonstration.
module cybershield_tb;
  import cybershield_pkg::*;
  logic clk = 0;
  always #5 clk = ~clk;

  int checks = 0, fails = 0, sec_checks = 0, sec_fails = 0;
  task automatic check(input logic ok, input string msg);
    checks++; sec_checks++;
    if (ok !== 1'b1) begin fails++; sec_fails++; $display("FAIL: %s (t=%0t)", msg, $time); end
  endtask
  task automatic section(input string name);
    $display("%s: %s (%0d checks, %0d failed)", sec_fails ? "FAIL" : "PASS", name, sec_checks, sec_fails);
    sec_checks = 0; sec_fails = 0;
  endtask
  task automatic tick(input int n); repeat (n) @(negedge clk); endtask

  // ---- units under test ----
  logic [7:0] req; logic [2:0] code; logic valid;
  priority_encoder_8to3 enc (.req(req), .code(code), .valid(valid));

  logic [2:0] m_code; logic m_valid; sev_t m_sev;
  severity_mapper map (.code(m_code), .valid(m_valid), .severity(m_sev));

  logic f_rst, f_ack, f_g, f_y, f_r, f_l; sev_t f_sev; state_t f_state;
  fsm_controller fsm (.clk(clk), .rst(f_rst), .severity(f_sev), .ack_pulse(f_ack),
    .state(f_state), .led_green(f_g), .led_yellow(f_y), .led_red(f_r), .lockdown(f_l));

  logic c_rst; logic [7:0] c_in; logic [6:0] c_count;
  event_counter cnt (.clk(clk), .rst(c_rst), .inputs(c_in), .count(c_count));

  logic d_in = 0, d_out;
  button_debounce #(.STABLE_CYCLES(8)) deb (.clk(clk), .noisy(d_in), .clean(d_out));

  logic rstn = 1, btnc = 0, btnu = 0; logic [7:0] sw = 0;
  logic [15:0] led; logic r, g, b, ca, cb, cc, cd, ce, cf, cg, dp; logic [7:0] an;
  cybershield_top #(.DEBOUNCE_CYCLES(4), .REFRESH_DIV(8), .BLINK_DIV(16)) top (
    .CLK100MHZ(clk), .CPU_RESETN(rstn), .SW(sw), .BTNC(btnc), .BTNU(btnu), .LED(led),
    .LED16_R(r), .LED16_G(g), .LED16_B(b), .CA(ca), .CB(cb), .CC(cc), .CD(cd),
    .CE(ce), .CF(cf), .CG(cg), .DP(dp), .AN(an));

  // ---- helpers ----
  task automatic fsm_to(input state_t target);
    f_rst = 1; f_ack = 0; f_sev = SEV_NONE; tick(1); f_rst = 0;
    case (target)
      ST_WARNING:  f_sev = SEV_WARNING;
      ST_CRITICAL: f_sev = SEV_CRITICAL;
      ST_LOCKDOWN: f_sev = SEV_LOCKDOWN;
      default:     f_sev = SEV_NONE;
    endcase
    tick(1);
  endtask
  task automatic step(input sev_t s, input logic a, input state_t exp, input string msg);
    f_sev = s; f_ack = a; tick(1); f_ack = 0;
    check(f_state == exp, msg);
    check({f_g, f_y, f_r, f_l} == {exp == ST_NORMAL, exp == ST_WARNING,
          exp == ST_CRITICAL || exp == ST_LOCKDOWN, exp == ST_LOCKDOWN}, {msg, " outputs"});
  endtask

  // Capture all eight display digits (active-high segment patterns).
  logic [6:0] shown [8];
  task automatic scan;
    repeat (80) begin
      tick(1);
      for (int i = 0; i < 8; i++)
        if (an == ~(8'd1 << i)) shown[i] = ~{cg, cf, ce, cd, cc, cb, ca};
    end
  endtask
  function automatic logic [6:0] digit7(input int d);
    case (d)
      0: return 7'h3F; 1: return 7'h06; 2: return 7'h5B; 3: return 7'h4F;
      default: return 7'h00;
    endcase
  endfunction
  task automatic expect_sys(input logic [3:0] st_led, input logic [2:0] ecode,
                            input logic ev, input int n, input string msg);
    tick(20);
    check(led[2:0] == st_led[2:0], {msg, ": state LEDs"});
    check(led[6:4] == ecode && led[7] == ev, {msg, ": code/valid"});
    check(led[15:8] == sw, {msg, ": switch mirror"});
    check(top.count == n, {msg, ": count"});
  endtask
  task automatic press_u; btnu = 1; tick(20); btnu = 0; tick(20); endtask
  task automatic press_c; btnc = 1; tick(20); btnc = 0; tick(20); endtask

  int exp_code, model;
  logic [7:0] prev;
  initial begin
    // 1. Encoder, all 256 inputs
    for (int v = 0; v < 256; v++) begin
      req = v; #1;
      exp_code = 0;
      for (int i = 0; i < 8; i++) if (req[i]) exp_code = i;
      check(valid == (v != 0) && code == exp_code, $sformatf("encoder %b", req));
    end
    req = 8'b0010_1001; #1; check(code == 3'b101 && valid, "SW5+SW3+SW0");
    req = 8'b1000_0001; #1; check(code == 3'b111 && valid, "SW7+SW0");
    req = 8'b1010_0000; #1; check(code == 3'b111 && valid, "SW7+SW5");
    section("priority encoder, 256 combinations");

    // 2. Severity, all 16 inputs
    for (int v = 0; v < 16; v++) begin
      {m_valid, m_code} = v; #1;
      check(m_sev == (!m_valid ? SEV_NONE : m_code == 7 ? SEV_LOCKDOWN :
                      m_code >= 4 ? SEV_CRITICAL : SEV_WARNING), "severity");
    end
    section("severity mapper");

    // 3. FSM
    @(negedge clk);
    fsm_to(ST_NORMAL);   step(SEV_NONE, 1, ST_NORMAL, "NORMAL idle");
    fsm_to(ST_NORMAL);   step(SEV_WARNING, 0, ST_WARNING, "N->W");
    fsm_to(ST_NORMAL);   step(SEV_CRITICAL, 0, ST_CRITICAL, "N->C");
    fsm_to(ST_NORMAL);   step(SEV_LOCKDOWN, 0, ST_LOCKDOWN, "N->L");
    fsm_to(ST_WARNING);  step(SEV_NONE, 0, ST_WARNING, "W holds without ack");
    step(SEV_WARNING, 1, ST_WARNING, "W ignores ack while active");
    step(SEV_CRITICAL, 0, ST_CRITICAL, "W->C");
    fsm_to(ST_WARNING);  step(SEV_LOCKDOWN, 0, ST_LOCKDOWN, "W->L");
    fsm_to(ST_WARNING);  step(SEV_NONE, 1, ST_NORMAL, "W->N on ack");
    fsm_to(ST_CRITICAL); step(SEV_WARNING, 1, ST_CRITICAL, "C never steps down to W");
    step(SEV_CRITICAL, 1, ST_CRITICAL, "C ignores ack while active");
    step(SEV_NONE, 0, ST_CRITICAL, "C holds without ack");
    step(SEV_NONE, 1, ST_NORMAL, "C->N on ack");
    fsm_to(ST_CRITICAL); step(SEV_LOCKDOWN, 0, ST_LOCKDOWN, "C->L");
    step(SEV_NONE, 1, ST_LOCKDOWN, "L ignores ack");
    step(SEV_WARNING, 1, ST_LOCKDOWN, "L ignores W");
    step(SEV_CRITICAL, 1, ST_LOCKDOWN, "L ignores C");
    f_rst = 1; step(SEV_NONE, 0, ST_NORMAL, "reset leaves L"); f_rst = 0;
    section("FSM transitions and Moore outputs");

    // 4. Counter
    c_rst = 1; c_in = 0; tick(2); c_rst = 0;
    check(c_count == 0, "reset");
    c_in = 8'h01; tick(1); check(c_count == 1, "rising edge");
    tick(10);              check(c_count == 1, "held");
    c_in = 8'h00; tick(1); check(c_count == 1, "falling edge");
    c_in = 8'h01; tick(1); check(c_count == 2, "second rise");
    c_in = 8'hAF; tick(1); check(c_count == 7, "five simultaneous rises");
    c_rst = 1; tick(1);    check(c_count == 0, "reset clears");
    c_rst = 0; tick(2);    check(c_count == 0, "held inputs not recounted");
    model = 0; prev = c_in;
    repeat (200) begin
      c_in = $urandom; 
      for (int i = 0; i < 8; i++) if (c_in[i] && !prev[i]) model++;
      if (model > 99) model = 99;
      prev = c_in; tick(1);
      check(c_count == model, "random vs model");
    end
    check(c_count == 99, "saturates at 99");
    c_in = 0; tick(1); c_in = 8'hFF; tick(1); check(c_count == 99, "stays at 99");
    section("event counter");

    // 5. Debouncer
    repeat (6) begin d_in = ~d_in; tick(3); check(d_out == 0, "press bounce rejected"); end
    d_in = 1; tick(7); check(d_out == 0, "not early");
    tick(1);           check(d_out == 1, "accepted after 8 clocks");
    d_in = 0; tick(5); d_in = 1; tick(10); check(d_out == 1, "release glitch rejected");
    d_in = 0; tick(8); check(d_out == 0, "release accepted");
    section("debouncer");

    // 6. Full system, demonstration sequence
    rstn = 0; tick(4); rstn = 1;
    expect_sys(4'b0001, 3'd0, 0, 0, "all off");
    sw = 8'h01; expect_sys(4'b0010, 3'd0, 1, 1, "SW0");
    sw = 8'h21; expect_sys(4'b0100, 3'd5, 1, 2, "SW0+SW5");
    sw = 8'hA1; expect_sys(4'b0100, 3'd7, 1, 3, "SW7");
    check(top.state == ST_LOCKDOWN, "lockdown state");
    sw = 8'h00; expect_sys(4'b0100, 3'd0, 0, 3, "all off, latched");
    press_c; check(top.state == ST_LOCKDOWN, "ack cannot clear lockdown");
    model = 0;
    repeat (100) begin tick(1); if (led[3]) model++; end
    check(model > 20 && model < 80, "lockdown LED flashes");
    scan;
    check(shown[7] == 7'h39 && shown[1] == digit7(0) && shown[0] == digit7(3), "page 0: Cnt 03");
    press_u; scan; check(shown[7] == 7'h39 && shown[0] == 7'h40, "page 1: code dash");
    press_u; scan; check(shown[7] == 7'h6D && shown[3] == 7'h38, "page 2: LOCd");
    press_u; scan; check(shown[0] == digit7(3), "page wraps to count");
    rstn = 0; tick(4); rstn = 1;
    expect_sys(4'b0001, 3'd0, 0, 0, "reset");
    sw = 8'h01; expect_sys(4'b0010, 3'd0, 1, 1, "SW0 again");
    sw = 8'h00; expect_sys(4'b0010, 3'd0, 0, 1, "warning held");
    press_c; check(top.state == ST_NORMAL, "acknowledge to NORMAL");
    sw = 8'h80; tick(20); rstn = 0; tick(4); rstn = 1; tick(20);
    check(top.state == ST_LOCKDOWN && top.count == 0, "reset with SW7 held relocks, count 0");
    section("integrated system");

    $display("TOTAL: %0d checks, %0d failed -> %s", checks, fails, fails ? "FAIL" : "ALL PASS");
    if (fails) $fatal(1);
    $finish;
  end
endmodule
