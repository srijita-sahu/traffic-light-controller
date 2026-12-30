# Two-Road Traffic Light Controller with Pedestrian Crossing (Moore FSM)

A SystemVerilog/Verilog implementation and verification project for a two-road junction **traffic light controller** built using a **Moore Finite State Machine (FSM)**. The design ensures glitch-free, conflict-free signal transitions and includes a synchronized, edge-detected, and latched pedestrian crossing request.

---

## Project Overview

This controller manages traffic flow across a **Main Road** and a **Side Road**, plus a **Pedestrian Walk** phase:
* **Architecture:** Moore FSM (outputs depend *only* on the current state, ensuring stable, glitch-free LEDs between clock edges).
* **Safety:** Both roads are forced to **Red** before the pedestrian walk signal (`ped_walk`) activates, and both roads can never show Green or Yellow simultaneously.
* **Simulation Tools:** `iverilog` (`-Wall -g2012`), `vvp`, and `EPWave` (VCD waveform viewer).

---

## FSM State Diagram

![State Diagram](./state_diagram.png)

*(Replace `./state_diagram.png` with the actual filename/path of your diagram image in the repository.)*

---

## States & Moore Output Table

| State | Main Light (R / Y / G) | Side Light (R / Y / G) | `ped_walk` | Duration |
| :--- | :---: | :---: | :---: | :---: |
| **`S_MAIN_GREEN`** *(Reset)* | `0 / 0 / 1` (Green) | `1 / 0 / 0` (Red) | `0` | 10 cycles |
| **`S_MAIN_YELLOW`** | `0 / 1 / 0` (Yellow) | `1 / 0 / 0` (Red) | `0` | 2 cycles |
| **`S_SIDE_GREEN`** | `1 / 0 / 0` (Red) | `0 / 0 / 1` (Green) | `0` | 10 cycles |
| **`S_SIDE_YELLOW`** | `1 / 0 / 0` (Red) | `0 / 1 / 0` (Yellow) | `0` | 2 cycles |
| **`S_PED_WALK`** | `1 / 0 / 0` (Red) | `1 / 0 / 0` (Red) | `1` | 6 cycles |

---

## Pedestrian Request Handling

To handle an asynchronous button press safely and reliably:
1. **2-Flip-Flop Synchronizer (`ped_sync1`, `ped_sync2`):** Prevents metastability when `ped_btn` changes between clock edges.
2. **Rising-Edge Detector (`ped_pulse`):** Generates a **1-cycle pulse** on the `0 -> 1` transition so holding the button down never triggers multiple walk phases.
3. **Request Latch (`ped_req`):** Holds the request high until the current road completes its Green and Yellow phases, then clears when `S_PED_WALK` finishes.

---

## Repository Structure

```text
.
├── design.sv          # Moore FSM, timer counter, and pedestrian button logic
├── testbench.sv       # Multi-scenario testbench with continuous safety checks
├── state_diagram.png  # FSM state transition diagram
├── waveform.png       # EPWave full-cycle simulation screenshot
└── README.md          # Project documentation

## Resource Utilization

=== traffic_light_controller ===

   Number of wires:                 38
   Number of wire bits:             53
   Number of public wires:          17
   Number of public wire bits:      22
   Number of memories:               0
   Number of memory bits:            0
   Number of processes:              0
   Number of cells:                 35
     $add                            1
     $adff                           4
     $adffe                          2
     $and                            1
     $eq                             5
     $logic_and                      1
     $logic_not                      1
     $mux                           12
     $ne                             3
     $not                            1
     $pmux                           2
     $reduce_and                     1
     $reduce_bool                    1
