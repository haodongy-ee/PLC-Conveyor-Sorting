# PLC Conveyor Sorting System

A CODESYS simulation project for automated high/low box sorting. V2 includes eight-box FIFO tracking, timed actuator feedback, an English native HMI and eleven alarm diagnoses. The original V1 ladder project is preserved for learning.

![V2 native HMI](images/hmi-v2.png)

## V2 upgrade

The upgraded controller is available in **[ConveyorSorting_V2.project](plc/ConveyorSorting_V2.project)**. Open **HMI_V2** to operate it.

![V2 architecture](images/v2-overview.svg)

- Eight-box FIFO tracking with a separate transit timer for every slot.
- Timed sorting strokes with automatic simulated feedback or a manual feedback input.
- Eleven first-cause alarm codes, recent alarm-code history, and recovery guidance.
- Separate admission, discharge, cancellation, and in-flight counts with accounting checks.
- English HMI with queue states, route outputs, timer adjustment, and input simulation.
- Readable ST source and an executable CODESYS simulation test script.

See the **[V2 operation and learning guide](docs/v2-guide.md)**, **[I/O list](docs/io-list.csv)**, **[project report](docs/project-report.md)**, and **[V2 test results](docs/v2-test-results.md)**. The sections below document the original V1 single-box ladder project, which is preserved for learning and comparison.

## V1: Single-box ladder project

![System overview](images/system-overview.svg)

## Features

- Start/stop seal-in circuit with stop and fault interlocks.
- Rising-edge entry detection and single-box admission control.
- Height classification captured when a box is accepted.
- Separate total, high-box, and low-box admission counters.
- High/low sorting outputs selected when the box reaches the sorting sensor.
- Exit confirmation clears the in-transit state.
- A 60-second transit timeout latches an alarm, stops the motor, and disables sorting outputs.
- Conditional fault reset followed by a deliberate restart.
- Native 2D HMI with operator controls, sensor simulation, counters, status indicators, and alarm messages.

## Operator Interface

![English operator interface](images/hmi-english.png)

The HMI labels, status messages, alarm guidance, and PLC variable comments are in English.

## Environment

| Item | Configuration |
|---|---|
| Development software | CODESYS V3.5 SP22 Patch 4 |
| Configured device | CODESYS Control Win V3 x64 |
| Validation environment | Built-in CODESYS simulation |
| PLC language | Ladder Diagram (LD) |
| Main program | `PLC_PRG` |
| Main visualization | `HMI_Main` |
| Project | [ConveyorSorting_HMI.project](plc/ConveyorSorting_HMI.project) |

## Getting started

1. Download and extract the repository ZIP, or clone the repository.
2. Open `plc/ConveyorSorting_HMI.project` in the CODESYS version listed above.
3. Enable **Simulation** in the **Online** menu, log in, and accept the application download prompt.
4. Start the application and open `HMI_Main` under Application.
5. Follow the [operation guide](docs/operation.md) to demonstrate high-box sorting, low-box sorting, and timeout recovery.

Operator buttons are momentary: press to assert, release to clear. Sensor simulation buttons toggle TRUE/FALSE with each click. Clearing simulated sensors does not mark a box as discharged.

## Control flow

```mermaid
flowchart TD
    A[Start motor] --> B{Entry rising edge and admission allowed?}
    B -->|Yes| C[Count box, store height class, set in-transit state]
    C --> D[Start 60-second transit timer]
    D --> E{Sorting sensor active?}
    E -->|Yes| F[Activate high or low sorting output]
    F --> G{Exit detected?}
    G -->|Yes| H[Clear in-transit state and reset timer]
    H --> B
    D -->|Timeout| I[Latch fault, stop motor, disable sorting]
    I --> J[Clear sensors and release Start]
    J --> K[Reset fault and in-transit state]
    K --> A
```

## Documentation

- [Variables and control logic](docs/control.md)
- [Operation and demonstration guide](docs/operation.md)
- [Simulation test results](docs/test-results.md)

## Scope and limitations

The current design allows **one box in transit at a time**. The height input is sampled in the same PLC scan in which entry is accepted. A physical installation with a separate measurement station would require additional position tracking.

Counters represent accepted boxes, including boxes that later time out; they are not successful-discharge counters. The transit timer continues during an ordinary motor stop, so a prolonged pause can trigger the alarm.

This repository demonstrates software simulation. It has not been commissioned on a physical PLC, conveyor, sensors, drives, or sorting actuators. Possible extensions include a multi-box queue, actuator timing, discharge counters, alarm history, and physical I/O mapping.

The `.project` file must be opened in CODESYS. Generated caches, simulation runtime files, and personal editor settings are excluded. Keep documentation and test records synchronized with future project changes.
