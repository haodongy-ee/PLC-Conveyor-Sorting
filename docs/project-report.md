# Project Report

## Objective

Build and validate a PLC conveyor sorting simulation that accepts boxes, records their height class, drives a timed sorting action, verifies discharge, and diagnoses abnormal conditions through an English operator interface.

## Development process

1. V1 established the ladder-logic start/stop circuit, rising-edge counting, single-box classification retention, timeout protection, and a native HMI.
2. V2 separates the controller into FB_Conveyor and a ConveyorV2 program. V1 is preserved as an independent working project.
3. An eight-slot ring buffer tracks height and processing stage. Per-slot timers protect the entire path.
4. A sorting stroke has a minimum duration and a feedback deadline. Automatic feedback provides a software-only demonstration; manual feedback allows failure injection.
5. First-cause faults disable outputs, record a recent event, and require conditional reset. Queued-box cancellation is recorded separately from successful discharge.
6. CODESYS simulation tests exercise normal flow, queue capacity and wraparound, feedback behavior, fault latching, recovery, and the accounting invariants.

## Architecture

- MainTask: ConveyorV2.
- Control function block: FB_Conveyor.
- Visualization: HMI_V2.
- Legacy reference objects: PLC_PRG and HMI_Main, not the V2 control path.
- Source: four `.st` files in `source/`, split into declarations and implementations.
- Validation: `tests/run_codesys_simulation.py` executes inside CODESYS against the simulated application; results are recorded in JSON and summarized in the test document.

## Design decisions

FIFO is appropriate only when station order is preserved and boxes do not overtake. A common Exit event releases the sorted head box. The model does not infer exact belt position from elapsed time. One actuator serves all sorted boxes, so a new sort edge while busy is treated as a sequence fault.

Transit timing continues while stopped. A reset cancels all queued boxes; it never silently reports them as discharged. Count reset is restricted to a stopped, empty system. Alarms retain the first diagnosis until reset.

## Deliverables

- V1 and V2 CODESYS projects.
- English HMI and system diagrams.
- Readable source, operation guide, alarm reference, and proposed I/O list.
- Executable simulation checks and recorded results.

## Limitations and next commissioning work

No physical machine has been commissioned. Sensor placement, physical spacing, actuator mechanics, common-exit topology, feedback timing, electrical design and machine safety remain hardware-specific work. Counts, parameters and history are volatile. The alarm history records codes and event numbers without timestamps. Counter overflow and prolonged endurance testing are not included.

For a hardware phase: select the PLC and I/O modules, map the proposed I/O list, verify wiring and feedback with the motor disabled, validate station pulses and spacing, tune timing, then repeat acceptance tests on the actual installation.
