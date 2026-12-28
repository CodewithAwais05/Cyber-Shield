# Test plan and simulation report

## Results (Icarus Verilog; full output in simulation_log.txt)
| Group | Coverage | Checks | Result |
|---|---|---|---|
| Priority encoder | all 256 inputs + named cases | 259 | PASS |
| Severity mapper | all 16 code/valid inputs | 16 | PASS |
| FSM | required transitions, holds, latch, reset, outputs | 36 | PASS |
| Event counter | edges, hold, simultaneous, reset, 200 random vectors, saturation | 210 | PASS |
| Debouncer | press and release bounce | 10 | PASS |
| Integration | demo sequence, LEDs, display pages, acknowledge, reset | 41 | PASS |
| **Total** | | **572** | **0 failures** |

Integration tests use shortened timing parameters. Verilator `-Wall` lint of the design: no warnings.

Generic synthesis check: Yosys 0.33, on a temporary copy with package types rewritten as plain logic (this Yosys version cannot parse them). No latches inferred and no `check` problems. This is not Vivado synthesis.

## Not yet run
Vivado simulation, synthesis, implementation, timing analysis, bitstream and all board tests.

## Board checklist
| Test | Expected | Result |
|---|---|---|
| Reset, all off | LED0, `Cnt 00` | |
| Each switch alone (reset between, or BTNC/reset as needed) | code, severity, LED15..8 match | |
| SW0 then SW5 then SW7 | WARNING, CRITICAL, LOCKDOWN; count 1,2,3 | |
| All off | LED2 on, LED3 flashing | |
| BTNC in LOCKDOWN | no change | |
| BTNC in WARNING/CRITICAL, all off | NORMAL | |
| BTNU three times | count, code, state, count | |
| Display | digits readable, no ghosting or mirrored order | |
