// Eight-digit multiplexed display. Common anode board: AN and CA..CG active low.
// Pages: 0 = event count, 1 = emergency code, 2 = system state.
module sevenseg_driver (
  input  logic                    clk,
  input  logic                    rst,
  input  logic                    refresh_tick,
  input  logic                    next_page,
  input  logic [6:0]              count,      // 0..99
  input  logic [2:0]              code,
  input  logic                    valid,
  input  cybershield_pkg::state_t state,
  output logic [7:0]              an,         // active low
  output logic [6:0]              seg         // {g,f,e,d,c,b,a}, active low
);
  import cybershield_pkg::*;
  // Character codes 0..9 are the digits themselves.
  localparam logic [4:0] CH_C=5'd10, CH_n=5'd11, CH_t=5'd12, CH_o=5'd13, CH_d=5'd14,
                         CH_S=5'd15, CH_A=5'd16, CH_L=5'd17, CH_r=5'd18, CH_i=5'd19,
                         CH_E=5'd20, CH_DASH=5'd21, CH_BL=5'd22;
  logic [1:0]  page;
  logic [2:0]  digit;
  logic [4:0]  tens, ones, ch;
  logic [19:0] name;
  logic [39:0] text;                           // leftmost character in the top bits
  logic [6:0]  lit;                            // active high

  always_ff @(posedge clk) begin
    if (rst) begin
      page  <= 2'd0;
      digit <= 3'd0;
    end else begin
      if (next_page)    page  <= (page == 2'd2) ? 2'd0 : page + 2'd1;
      if (refresh_tick) digit <= digit + 3'd1;
    end
  end

  assign tens = 5'(count / 7'd10);             // constant divisor, synthesizable
  assign ones = 5'(count % 7'd10);

  always_comb begin
    case (state)
      ST_NORMAL:   name = {CH_n, CH_o, CH_r, CH_BL};
      ST_WARNING:  name = {CH_A, CH_L, CH_r, CH_t};
      ST_CRITICAL: name = {CH_C, CH_r, CH_i, CH_t};
      default:     name = {CH_L, 5'd0, CH_C, CH_d};
    endcase
    case (page)
      2'd0:    text = {CH_C, CH_n, CH_t, CH_BL, CH_BL, CH_BL, tens, ones};
      2'd1:    text = {CH_C, CH_o, CH_d, CH_E, CH_BL, CH_BL, CH_BL,
                       valid ? {2'b00, code} : CH_DASH};
      default: text = {CH_S, CH_t, CH_BL, CH_BL, name};
    endcase
  end

  assign ch = text[digit*5 +: 5];

  always_comb begin
    case (ch)
      5'd0: lit = 7'h3F;  5'd1: lit = 7'h06;  5'd2: lit = 7'h5B;  5'd3: lit = 7'h4F;
      5'd4: lit = 7'h66;  5'd5: lit = 7'h6D;  5'd6: lit = 7'h7D;  5'd7: lit = 7'h07;
      5'd8: lit = 7'h7F;  5'd9: lit = 7'h6F;
      CH_C: lit = 7'h39;  CH_n: lit = 7'h54;  CH_t: lit = 7'h78;  CH_o: lit = 7'h5C;
      CH_d: lit = 7'h5E;  CH_S: lit = 7'h6D;  CH_A: lit = 7'h77;  CH_L: lit = 7'h38;
      CH_r: lit = 7'h50;  CH_i: lit = 7'h10;  CH_E: lit = 7'h79;  CH_DASH: lit = 7'h40;
      default: lit = 7'h00;
    endcase
  end

  assign seg = ~lit;
  assign an  = ~(8'b0000_0001 << digit);
endmodule
