# FSM design
| Present | NONE, no ack | NONE, ack | WARNING | CRITICAL | LOCKDOWN |
|---|---|---|---|---|---|
| NORMAL 00 | NORMAL | NORMAL | WARNING | CRITICAL | LOCKDOWN |
| WARNING 01 | WARNING | NORMAL | WARNING | CRITICAL | LOCKDOWN |
| CRITICAL 10 | CRITICAL | NORMAL | CRITICAL | CRITICAL | LOCKDOWN |
| LOCKDOWN 11 | LOCKDOWN | LOCKDOWN | LOCKDOWN | LOCKDOWN | LOCKDOWN |

| State | green | yellow | red | lockdown |
|---|---|---|---|---|
| NORMAL | 1 | 0 | 0 | 0 |
| WARNING | 0 | 1 | 0 | 0 |
| CRITICAL | 0 | 0 | 1 | 0 |
| LOCKDOWN | 0 | 0 | 1 | 1 |

**Moore:** outputs depend only on the registered state. A Mealy output would also depend on inputs and could change between clock edges. The LOCKDOWN flash is the Moore lockdown signal gated by a free-running timer, not by any system input. LED4-7 show encoder signals directly; they are not FSM outputs.

**Design decisions**
- Acknowledge is a one-clock pulse on the press. Holding the button does not acknowledge later, and a press during an active alert is ignored.
- CRITICAL never steps down to WARNING. With only a low alert left it stays CRITICAL until all alerts clear and BTNC is pressed.
- Reset is highest priority. If SW7 is still on when reset is released, the FSM returns to LOCKDOWN.
