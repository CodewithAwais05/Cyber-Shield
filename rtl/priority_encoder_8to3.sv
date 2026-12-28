// Combinational 8-to-3 priority encoder. Bit 7 has the highest priority.
module priority_encoder_8to3 (
  input  logic [7:0] req,
  output logic [2:0] code,
  output logic       valid
);
  always_comb begin
    code  = 3'd0;                      // default: prevents latches
    valid = |req;                      // OR of all eight requests
    if      (req[7]) code = 3'd7;      // tested first, so it always wins
    else if (req[6]) code = 3'd6;
    else if (req[5]) code = 3'd5;
    else if (req[4]) code = 3'd4;
    else if (req[3]) code = 3'd3;
    else if (req[2]) code = 3'd2;
    else if (req[1]) code = 3'd1;
    else             code = 3'd0;      // SW0 or nothing: 'valid' tells which
  end
endmodule
