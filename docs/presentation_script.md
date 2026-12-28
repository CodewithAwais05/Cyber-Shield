# Live demonstration (5–7 minutes)
Say "I expect" for anything you have not yet rehearsed on the board.

**0:00 Introduction (45 s).** "CYBERSHIELD is an FPGA emergency priority controller. The switches simulate eight sensors; it is a teaching prototype, not a certified safety system."

**0:45 Architecture (60 s).** "Inputs are synchronized and debounced, encoded by priority, mapped to a severity, and fed to a Moore FSM. A separate branch counts new activations."

**1:45 Step 1, all off (30 s).** Press reset. LED0 on, valid off, `Cnt 00`.

**2:15 Step 2, SW0 (45 s).** LED1 on, code 000, valid on, `Cnt 01`. "Code 000 with valid 1 means SW0."

**3:00 Step 3, add SW5 (60 s).** LED2 on, code 101, `Cnt 02`. "SW5 outranks SW0 in the encoder."

**4:00 Step 4, add SW7 (45 s).** Code 111, LED3 flashes, `Cnt 03`. "The FSM is now in LOCKDOWN."

**4:45 Step 5, all switches off (60 s).** Code and valid clear, LOCKDOWN stays. Press BTNC: no change. Press BTNU to show code, then state, then count. "The encoder is combinational and follows the switches; the FSM remembers."

**5:45 Step 6, reset (30 s).** LED0, `Cnt 00`.

**6:15 Close (30 s).** "The testbench ran 572 checks with no failures, including all 256 encoder inputs. Questions?"
