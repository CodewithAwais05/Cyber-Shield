// Shared types. Every module that needs a severity or state uses these names.
package cybershield_pkg;
  typedef enum logic [1:0] {SEV_NONE = 2'd0, SEV_WARNING = 2'd1,
                            SEV_CRITICAL = 2'd2, SEV_LOCKDOWN = 2'd3} sev_t;
  typedef enum logic [1:0] {ST_NORMAL = 2'b00, ST_WARNING = 2'b01,
                            ST_CRITICAL = 2'b10, ST_LOCKDOWN = 2'b11} state_t;
endpackage
