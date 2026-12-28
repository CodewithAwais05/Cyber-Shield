# Project overview

## Problem
Several emergency conditions can be active at once. A controller must pick the most serious one, respond consistently, and not forget a severe event just because the signal disappeared.

## Solution
CYBERSHIELD is an FPGA controller for eight simulated zones. It uses a priority encoder, a severity mapper, a four-state Moore FSM and an edge-based event counter, with LED and seven-segment feedback.

## Objectives
1. Arbitrate eight simultaneous requests by fixed priority.
2. Latch severity until acknowledged (LOCKDOWN until reset).
3. Count new activations, not held levels.
4. Demonstrate synchronous design practice and self-checking verification.

## Requirements
- Hardware: Digilent Nexys A7-100T (xc7a100tcsg324-1), USB cable, PC. Nothing external.
- Software: Vivado. Optional: Icarus Verilog for quick simulation.

## Assumptions
- Board is the A7-100T, speed grade -1. Check the chip marking and box; do not use these constraints on an A7-50T without switching to its official XDC and part.
- BTNC = acknowledge, BTNU = next display page, CPU_RESETN = reset (active low).

## Limitations
- Switches stand in for sensors. This is an educational prototype, not a certified fire or security system.
- Priorities are fixed in RTL. No event history, timestamps or storage after power-off.
- Only the highest-priority active zone is shown as a code.
