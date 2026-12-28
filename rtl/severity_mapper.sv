// Translates the selected emergency code into a severity class.
module severity_mapper (
  input  logic [2:0]             code,
  input  logic                   valid,
  output cybershield_pkg::sev_t  severity
);
  import cybershield_pkg::*;
  always_comb begin
    severity = SEV_NONE;
    if (valid) begin
      case (code)
        3'd0, 3'd1, 3'd2, 3'd3: severity = SEV_WARNING;
        3'd4, 3'd5, 3'd6:       severity = SEV_CRITICAL;
        3'd7:                   severity = SEV_LOCKDOWN;
        default:                severity = SEV_NONE;
      endcase
    end
  end
endmodule
