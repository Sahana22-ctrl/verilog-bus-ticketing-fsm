# FPGA-Based Bus Pass and Ticketing System (Verilog HDL)

A modular RTL digital design and hardware implementation of an automated **Bus Pass & Ticketing System** written in **Verilog HDL**, deployed on a **RealDigital Boolean Board (Xilinx Spartan-7 XC7S50)** with a **4x4 Pmod matrix keypad** and **dual 4-digit 7-segment displays**.

## Publication
* **Paper Title:** *FPGA based Bus Pass and Ticketing System using Verilog HDL*
* **Conference:** International Conference on Intelligent Computing and Data Science (**ICICDS-2026**), jointly hosted by S.E.A. CET and Shinawatra University, Thailand.
* **Indexing:** Archived in the **IEEE Xplore Digital Library**.

## Hardware & RTL Architecture
```text
+---------------+     +--------------+     +--------------------------+     +--------------------------+

| 4x4 Matrix    | --> | keypad_4x4   | --> | bus_ticketing_fpga_board | --> | seven_seg_4digit_decimal |
| Keypad (Pmod) |     | (Scan/Sync)  |     | (5-State Control FSM)    |     | (DISP0 Info / DISP1 Cost)|
+---------------+     +--------------+     +--------------------------+     +--------------------------+
                                                       |
                                                       v
                                            +--------------------+

                                            | calculation_cost   |
                                            | (Fare & Discount)  |
                                            +--------------------+
```

## Module Breakdown (`rtl/`)
* **`bus_ticketing_fpga_board.v`:** Top-level wrapper integrating the 5-state control FSM (`S_ROUTE` -> `S_DEST` -> `S_TICKET` -> `S_CARD` -> `S_DONE`), keypad interface, fare engine, LEDs, and dual 7-segment displays.
* **`keypad_4x4.v`:** Scans active-low rows using a 20-bit clock divider, decodes `{row, col}` key presses, and generates a single-cycle `valid` pulse via a 2-FF synchronizer and rising-edge detector.
* **`bus_ticketing_system.v` & `calculation_cost.v`:** Computes total fare from route multipliers (Routes 1–5), destination offsets, ticket count, and smart-card discounts (20% for Card 1, 30% for Card 2).
* **`seven_seg_4digit_decimal.v`:** Converts 16-bit binary values to 4 BCD digits using the **Double Dabble (shift-and-add-3)** algorithm and time-multiplexes active-low 7-segment anodes.
* **`route_select.v`, `destination_select.v`, `ticket_select.v`:** Synchronous input registers with active-high reset.

## Hardware Constraints (`constraints/`)
* **`Bus_ticketing-system.xdc`:** Xilinx Vivado pin constraints mapping the 100 MHz system clock (`F14`), reset button (`J5`), PmodA keypad (`B13–C14` with internal pull-ups), 16 status LEDs, and dual 4-digit 7-segment displays (`DISP0` & `DISP1`).
* 
