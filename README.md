# Multi-Mode Digital Clock System

**An FPGA-Based Time Management System Using Verilog HDL**

**Indian Institute of Technology Bhubaneswar**  
Department of Electronics and Communication Engineering

## Project Information

| Detail | Description |
|---|---|
| Project | Multi-Mode Digital Clock System |
| Developer | Jayishnu Sarma |
| Roll Number | 25EC01008 |
| Course | Digital Electronic Circuit (EC2L103) |
| Platform | Digilent Basys 3 |
| FPGA | Artix-7 |
| Clock Frequency | 100 MHz |
| HDL | Verilog |
| Development Tool | Xilinx Vivado 2026.1 |

## Overview

A multi-functional digital timekeeping system implemented using Verilog HDL on the Digilent Basys 3 FPGA board.

The system integrates four operating modes that run independently in parallel, with a top-level controller managing mode selection, button inputs, and display multiplexing.

### Operating Modes

| Mode | Selection (`SW[15:14]`) | Function |
|---|---|---|
| Digital Clock & Calendar | `00` | 24-hour clock with calendar and manual time/date configuration |
| Alarm Clock | `01` | Configurable alarm with remaining-time display and five-minute snooze |
| Stopwatch | `10` | Elapsed-time measurement with centisecond precision and lap recording |
| Countdown Timer | `11` | User-configurable countdown with start, pause, and preset restoration |

## Hardware Controls

| Input | Function |
|---|---|
| BTNU | Up |
| BTNR | Right |
| BTND | Down |
| BTNL | Left |
| BTNC | Confirms operating mode |
| SW[15:14] | Selects operating mode |
| SW[15:0] | Mode-dependent data entry and display configuration |

The selected mode is confirmed using BTNC. Directional push buttons are routed to the active mode.

## Key Features

- Four independent operating modes.
- 24-hour digital clock and automatic calendar progression.
- Leap-year and month-length handling.
- Alarm configuration with automatic five-minute snooze.
- Stopwatch with centisecond resolution and lap functionality.
- Countdown timer with preset restoration.
- Four-digit seven-segment display with multiplexing.
- Button debouncing and single-pulse generation.
- Shared 16-LED flashing alert for alarm and countdown completion.
- Parallel operation of all four functional modes.

## Repository Structure

```text
Multi Mode Digital Clock/
│
├── README.md
├── Bitstream/
│   └── multiModeSystem.bit
├── Constraints/
│   └── Basys-3-Master.xdc
├── Documentation/
│   └── DEC Project Report.pdf
└── Verilog/
    ├── alarmClock.v
    ├── alarmController.v
    ├── alert.v
    ├── buttonPulse.v
    ├── countdownCounter.v
    ├── dateCounter.v
    ├── digitalClock.v
    ├── lapRegister.v
    ├── sevenSegmentDisplay.v
    ├── stopwatch.v
    ├── stopwatchTimer.v
    ├── timeCounter.v
    ├── timer.v
    └── topModule.v
```

## FPGA Programming

A pre-generated bitstream is provided in the `Bitstream` directory.

To program the Basys 3:

1. Connect the FPGA board to your computer.
2. Open Vivado Hardware Manager.
3. Connect to the target board.
4. Select `Bitstream/multiModeSystem.bit`.
5. Program the FPGA.

The Verilog source files and Basys 3 constraints are also provided for further development and rebuilding the design in Vivado.

## Documentation

Refer to `DEC Project Report.pdf` for the detailed project description, system architecture, operating modes, button configurations, and implementation details.

## Tools & Technologies

- Verilog HDL
- Xilinx Vivado 2026.1
- Digilent Basys 3
- Artix-7 FPGA

---

**Developed by Jayishnu Sarma**  
Roll No. 25EC01008  
Electronics and Communication Engineering  
Indian Institute of Technology Bhubaneswar