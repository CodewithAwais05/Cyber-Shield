# System architecture and diagrams
All sequential blocks use CLK100MHZ. Diagrams are Mermaid (view on GitHub or any Mermaid viewer).

## 1. System block diagram
```mermaid
flowchart LR
  SW[SW7..SW0] --> S[input_sync] --> D[button_debounce]
  B[BTNC, BTNU] --> S
  D -->|sw_clean 8| E[priority_encoder_8to3]
  E -->|code 3, valid| M[severity_mapper] -->|severity 2| F[fsm_controller]
  D -->|sw_clean 8| C[event_counter]
  D -->|button pulses| F
  D -->|button pulses| V[sevenseg_driver]
  C -->|count 7| V
  E -->|code, valid| V
  F -->|state 2| V
  F --> L[LEDs and LD16]
  E --> L
  G[clock_enable_generator] -->|refresh_tick| V
  G -->|blink, dim| L
  R[CPU_RESETN] --> Q[reset synchronizer] -->|rst| F & C & V & G
```

## 2. Priority encoder
```mermaid
flowchart TD
  A{req7?} -->|yes| c7[111]
  A -->|no| B{req6?} -->|yes| c6[110]
  B -->|no| C{req5?} -->|yes| c5[101]
  C -->|no| D{"req4 ... req1, same pattern"} -->|none| c0[000]
  R[req7..req0] --> O[OR gate] --> V[valid]
```

## 3. FSM
```mermaid
stateDiagram-v2
  [*] --> NORMAL: reset
  NORMAL --> WARNING: sev=WARNING
  NORMAL --> CRITICAL: sev=CRITICAL
  NORMAL --> LOCKDOWN: sev=LOCKDOWN
  WARNING --> CRITICAL: sev=CRITICAL
  WARNING --> LOCKDOWN: sev=LOCKDOWN
  WARNING --> NORMAL: sev=NONE and ack
  CRITICAL --> LOCKDOWN: sev=LOCKDOWN
  CRITICAL --> NORMAL: sev=NONE and ack
```
Reset returns every state to NORMAL. All conditions not drawn are self-loops.

## 4. Event detection and counter
```mermaid
flowchart LR
  I[sw_clean] --> A[AND]
  I --> P[previous register, clk] -->|inverted| A
  A -->|new_events| N[population count] --> Add[adder] --> Sat[limit to 99] --> Reg[count register, clk, rst]
  Reg --> Add
```

## 5. Input synchronization and debounce
```mermaid
flowchart LR
  P[pin] --> F1[FF1 meta, clk] --> F2[FF2 stable, clk] --> X{differs from clean?}
  X -->|yes| T[count clocks] -->|10 ms reached| C[clean register, clk]
  X -->|no| Z[clear counter]
```

## 6. Seven-segment multiplexing
```mermaid
flowchart LR
  T[refresh_tick 1 kHz] --> D[3-bit digit counter] --> AN[one-cold anodes AN7..AN0]
  P[page register] --> M[8-character word]
  D --> S[select character] 
  M --> S --> Dec[segment decoder] --> Seg[CA..CG, active low]
```

## 7. Signal flow: switches to outputs
```mermaid
sequenceDiagram
  participant SW as Switch
  participant In as Sync + debounce
  participant Dec as Encoder + mapper
  participant Seq as FSM + counter
  participant Out as LEDs + display
  SW->>In: asynchronous change
  In->>Dec: clean level (about 10 ms later)
  Dec->>Seq: severity (combinational)
  Seq->>Out: state and count (next clock edge)
  Dec->>Out: code and valid (immediately)
```

## Output map
| Output | Meaning |
|---|---|
| LED0 / 1 / 2 | NORMAL / WARNING / red (CRITICAL or LOCKDOWN) |
| LED3 | LOCKDOWN, flashing 2 Hz |
| LED6..4 | selected code |
| LED7 | valid |
| LED15..8 | SW7..SW0 after debounce |
| LD16 RGB | green, yellow, red; flashing red in lockdown |
| Display page 0 / 1 / 2 | `Cnt 03` / `CodE 5` / `St  ALrt` (nor, ALrt, Crit, LOCd) |

The board's LED0-15 are not green/yellow/red by colour; LD16 provides the colours.
