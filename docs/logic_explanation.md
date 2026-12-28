# Logic explanation

## Module by module
| Module | Purpose | In → Out | Clock / reset | Why this way / connects to |
|---|---|---|---|---|
| input_sync | Bring pins into the clock domain | async_in → sync_out | 2 flip-flops; no reset | Keeps tracking pins during reset. Feeds debouncer |
| button_debounce | Reject bounce | noisy → clean | per-bit counter; no reset | Output changes only after 10 ms of stability. Feeds encoder, counter, button pulses |
| priority_encoder_8to3 | Choose highest request | req → code, valid | combinational | if/else order is the priority. Feeds mapper, LEDs, display |
| severity_mapper | Classify code | code, valid → severity | combinational | One place to change the policy. Feeds FSM |
| fsm_controller | Hold system response | severity, ack → state, lamps | state register; sync reset | Three separate parts (register, next state, output) |
| event_counter | Count new activations | inputs → count | registers; sync reset of count | Parallel to decision path. Feeds display |
| clock_enable_generator | Timing | → refresh_tick, blink, dim | counters; sync reset | Enables, not derived clocks: one clock domain |
| sevenseg_driver | Show information | count, code, state → an, seg | page and digit registers; sync reset | Display only; cannot affect control |
| cybershield_top | Wiring, reset, button edges, LED map | board pins | async-assert, sync-release reset | All mapping in one place |
| cybershield_pkg | Shared enum types | none | none | No unexplained state numbers |

## Priority encoder, line by line
1. `code = 3'd0;` gives the output a value on every path, so no latch is inferred.
2. `valid = |req;` ORs all eight bits: req7 + req6 + ... + req0.
3. `if (req[7]) code = 3'd7;` is tested first, so it overrides everything.
4. Each `else if` is reached only when all higher bits are 0.
5. The final `else` covers SW0 alone and no request; `valid` separates them.

Boolean form: code2 = r7+r6+r5+r4. code1 = r7+r6+~r5~r4(r3+r2). code0 = r7+~r6(r5+~r4(r3+~r2 r1)).

## Truth table (x = don't care)
| SW7..SW0 | code | valid | severity |
|---|---|---|---|
| 00000000 | 000 | 0 | NONE |
| 00000001 | 000 | 1 | WARNING |
| 0000001x | 001 | 1 | WARNING |
| 000001xx | 010 | 1 | WARNING |
| 00001xxx | 011 | 1 | WARNING |
| 0001xxxx | 100 | 1 | CRITICAL |
| 001xxxxx | 101 | 1 | CRITICAL |
| 01xxxxxx | 110 | 1 | CRITICAL |
| 1xxxxxxx | 111 | 1 | LOCKDOWN |

Example: 00101001 → SW5 is the highest set bit → code 101, valid 1, CRITICAL.

## Event counting trace (SW0)
| Edge | current | previous | new = cur & ~prev | count after |
|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 0 |
| 2 | 1 | 0 | 1 | 1 |
| 3 | 1 | 1 | 0 | 1 |
| 4 | 0 | 1 | 0 | 1 |
| 5 | 1 | 0 | 1 | 2 |

Adding the raw level would add 100 million per second while a switch is held. Simultaneous rises are counted by summing the bits of new_events. Saturation at 99 stops the two-digit display wrapping to 00. MAX_COUNT can be lowered; above 99 needs a wider display design.

## Timing
Registers update on the rising edge, every 10 ns. A switch change takes 2 clocks to synchronize plus 10 ms to debounce. The encoder and mapper then respond within the same cycle, and FSM and counter update on the next edge. Nonblocking assignments let all registers sample old values together.

## Synchronization, debounce and why switches are debounced
An asynchronous signal can change inside a flip-flop's setup/hold window and leave it metastable. The second flip-flop gives it a full period to resolve; this lowers the failure probability but cannot make it zero. Synchronizing alone is not enough for switches here: bounce would create several rising edges and over-count. So all eight switches and both buttons are debounced. CPU_RESETN is not debounced because repeated reset is harmless.

## Display
The eight digits share segment wires, so only one anode is enabled at a time. A 1 kHz step refreshes each digit 125 times a second, which the eye sees as steady. The board is common anode with transistor drivers, so both AN and CA..CG are active low: a 0 selects a digit or lights a segment.
