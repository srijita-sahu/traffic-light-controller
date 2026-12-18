# traffic-light-controller
## Project Overview
A Finite State Machine (FSM) designed to control a traffic junction.

## Design
- **Type:** Moore Machine (outputs depend only on the current state).
- **States:**
  - `S_MAIN_GREEN`: Main road Green, Side road Red.
  - `S_MAIN_YELLOW`: Main road Yellow, Side road Red.
  - `S_SIDE_GREEN`: Main road Red, Side road Green.
  - `S_SIDE_YELLOW`: Main road Red, Side road Yellow.

## State Diagram
<img width="911" height="617" alt="Screenshot 2026-12-18 200813" src="https://github.com/user-attachments/assets/2158dc86-9ac0-4f7a-bf12-5e4a61f251db" />


## Timer Configuration
- Main Green: 10 cycles
- Main Yellow: 3 cycles
- Side Green: 8 cycles
- Side Yellow: 3 cycles

