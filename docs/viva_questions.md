# Viva questions

**1. What is a priority encoder?**  
A circuit that outputs the binary index of the highest-priority active input.

**2. Why 8-to-3?**  
Eight inputs need three bits, since 2^3 = 8.

**3. Why a valid bit?**  
Code 000 is used for SW0; valid separates that from no request.

**4. Which input has highest priority?**  
SW7.

**5. Is the encoder clocked?**  
No. It is combinational.

**6. How are simultaneous emergencies handled?**  
The highest switch number sets the code and severity; all new ones are counted.

**7. What is combinational logic?**  
Outputs depend only on present inputs.

**8. What is sequential logic?**  
Outputs depend on stored state, updated on clock edges.

**9. How are latches avoided?**  
Every always_comb output gets a value on every path.

**10. What is a finite-state machine?**  
A circuit with a finite set of states and rules for moving between them.

**11. What is the state register?**  
The flip-flops that hold the current state.

**12. Why a Moore FSM?**  
Outputs follow the registered state, so they are stable and easy to verify.

**13. Moore versus Mealy?**  
Mealy outputs also depend on inputs; they may react sooner and need fewer states.

**14. How many flip-flops hold the state?**  
Two with binary encoding; Vivado may re-encode, for example one-hot.

**15. Why does LOCKDOWN stay latched?**  
Its next state is always itself; only reset overrides it.

**16. What does acknowledge do?**  
Returns WARNING or CRITICAL to NORMAL when no alert is active.

**17. Why can CRITICAL not fall to WARNING?**  
A severe event must be acknowledged before the state lowers.

**18. What happens during reset?**  
FSM goes to NORMAL, count clears, display page and timers restart.

**19. What if SW7 is on during reset release?**  
The FSM enters LOCKDOWN again; count stays 0.

**20. Why asynchronous assert, synchronous release?**  
Reset acts at once, and all registers leave reset safely.

**21. What is edge detection?**  
Comparing the current value with the previous one to find a change.

**22. Why count edges?**  
A held switch is one event, not one per clock.

**23. How are simultaneous edges counted?**  
By adding all bits of new_events.

**24. Why saturate?**  
So 99 never wraps to 00.

**25. Why two synchronizer flip-flops?**  
The first may go metastable; the second samples after it has had time to settle.

**26. What is metastability?**  
A flip-flop temporarily between valid 0 and 1 after a timing violation.

**27. Why debounce?**  
Contacts bounce and create false edges.

**28. How long is the debounce?**  
1,000,000 cycles at 100 MHz, 10 ms.

**29. Why debounce switches too?**  
The counter would otherwise count bounce.

**30. Why nonblocking assignments?**  
All registers update together, matching hardware and avoiding races.

**31. When are blocking assignments used?**  
In combinational blocks.

**32. What is a clock enable?**  
A pulse that lets logic act on some edges of the one main clock.

**33. Why not divide the clock in logic?**  
Derived fabric clocks add skew and crossing problems.

**34. How does multiplexing work?**  
One digit is enabled at a time, fast enough to look continuous.

**35. Why multiplex?**  
It saves pins: digits share segment lines.

**36. Are the anodes active high?**  
No. On this board anodes and segments are active low.

**37. How was the encoder verified?**  
All 256 inputs compared with a reference model.

**38. Simulation versus synthesis?**  
Simulation checks behaviour; synthesis turns RTL into FPGA primitives.

**39. What is implementation?**  
Placing and routing those primitives, then checking timing.

**40. What is a bitstream?**  
The file that configures the FPGA.

**41. Why constraints?**  
They map ports to pins, set I/O voltage and define the clock.

**42. Is this a real safety system?**  
No. Switches simulate sensors and it is not certified.
