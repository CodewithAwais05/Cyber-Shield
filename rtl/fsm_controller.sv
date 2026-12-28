// Four-state Moore FSM. Reset is synchronous and active high.
module fsm_controller (
  input  logic                    clk,
  input  logic                    rst,
  input  cybershield_pkg::sev_t   severity,
  input  logic                    ack_pulse,     // one clock wide
  output cybershield_pkg::state_t state,
  output logic                    led_green,
  output logic                    led_yellow,
  output logic                    led_red,
  output logic                    lockdown
);
  import cybershield_pkg::*;
  state_t current, next;

  // 1. State register
  always_ff @(posedge clk) begin
    if (rst) current <= ST_NORMAL;
    else     current <= next;
  end

  // 2. Next-state logic. The state never steps down except through ack or reset.
  always_comb begin
    next = current;
    case (current)
      ST_NORMAL: begin
        if      (severity == SEV_LOCKDOWN) next = ST_LOCKDOWN;
        else if (severity == SEV_CRITICAL) next = ST_CRITICAL;
        else if (severity == SEV_WARNING)  next = ST_WARNING;
      end
      ST_WARNING: begin
        if      (severity == SEV_LOCKDOWN)          next = ST_LOCKDOWN;
        else if (severity == SEV_CRITICAL)          next = ST_CRITICAL;
        else if (severity == SEV_NONE && ack_pulse) next = ST_NORMAL;
      end
      ST_CRITICAL: begin
        if      (severity == SEV_LOCKDOWN)          next = ST_LOCKDOWN;
        else if (severity == SEV_NONE && ack_pulse) next = ST_NORMAL;
      end
      ST_LOCKDOWN: next = ST_LOCKDOWN;            // only reset leaves
      default:     next = ST_NORMAL;
    endcase
  end

  // 3. Moore outputs: a function of the registered state only
  assign state      = current;
  assign led_green  = (current == ST_NORMAL);
  assign led_yellow = (current == ST_WARNING);
  assign led_red    = (current == ST_CRITICAL) || (current == ST_LOCKDOWN);
  assign lockdown   = (current == ST_LOCKDOWN);
endmodule
