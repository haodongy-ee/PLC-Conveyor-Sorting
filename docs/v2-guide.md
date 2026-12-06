# V2: Multi-Box Conveyor Sorting

## Delivery and learning path

1. Open `plc/ConveyorSorting_V2.project` in CODESYS V3.5 SP22 Patch 4.
2. Enable built-in Simulation, log in, download, and start the application.
3. Open **HMI_V2**. MainTask executes **ConveyorV2**, which calls **FB_Conveyor**.
4. Learn the controller in this order: edge detection, admission counting, FIFO slots, sorting strokes, discharge validation, faults, reset, and accounting.
5. Run the normal and fault demonstrations below.
6. Inspect the executable test script and its recorded results in `tests/`.

The original single-box ladder project remains in `plc/ConveyorSorting_HMI.project`. Its guide and earlier tests remain available. In the V2 project the old PLC_PRG and HMI_Main are retained for reference, but MainTask calls ConveyorV2. Use HMI_V2 to operate the upgraded controller.

## Physical event model

The FIFO tracks up to eight boxes on a single ordered path: **Entry -> Sort -> Exit**. Boxes cannot overtake, disappear, merge, or take independent exits. Every box must produce a distinct rising edge at each station, and height must be valid at its entry edge. Boxes that share one continuous sensor blockage cannot be distinguished without additional sensing.

The next Sort event selects the oldest waiting box. Exit releases only the oldest tracked box, after its sorting stroke is complete. Each slot has its own wall-clock transit timer. A ninth admission causes an overflow alarm and is not counted. An oldest box may exit in the same scan that a new box enters; its timer is reset before slot reuse.

The HMI shows physical ring-buffer slots, not a moving picture of belt position. Labels show HIGH/LOW and WAIT/ACTIVE/SORTED. Slot numbers wrap after eight; FIFO order is maintained internally.

## Normal demonstration

1. With inputs clear, press Fault Reset and Reset Counts. Leave Auto Feedback enabled.
2. Press Start.
3. Set High Box on and pulse Entry (click on, then off).
4. Set High Box off and pulse Entry again. Two boxes are now tracked concurrently.
5. Pulse Sort. High Route activates for the configured stroke duration, then turns off.
6. Wait for Actuator Active to turn off and pulse Exit. Discharged increases by one.
7. Pulse Sort again, wait for the low-box stroke to finish, and pulse Exit.
8. Confirm Accepted = 2, High = 1, Low = 1, Discharged = 2, Aborted = 0, In Flight = 0.

Keep the sorting position clear before triggering another sort. A second rising edge during a stroke is a sequencing fault. Do not pulse Exit before the stroke has completed.

## Sorting and feedback

Each stroke lasts at least ActionDuration. With **Auto Feedback** enabled, its timer simulates successful actuator completion. With Auto Feedback disabled, pulse Feedback after the stroke starts. Feedback is retained until the minimum duration ends. If completion has not occurred before ActionLimit, E05 is raised. Feedback must be clear before starting a new stroke.

Stopping during an active stroke raises E09; reset is required rather than silently treating a partial stroke as complete. A normal stop outside a stroke preserves the queue, and transit timers continue.

## Timer parameters

| Setting | Default | Valid range |
|---|---|---|
| TransitLimit | 60 s | 1 to 300 s |
| JamLimit | 10 s | 0.2 to 60 s |
| ActionDuration | 0.5 s | 0.1 to 5 s |
| ActionLimit | 2 s | Greater than ActionDuration, at most 20 s |

The HMI +/- controls adjust parameters while stopped, empty and fault-free. The core validates the values on every scan. If an adjustment creates an invalid combination, E08 is latched. Use **Restore Defaults** while stopped and empty, then **Fault Reset**, to recover. Parameters are ordinary runtime variables; they return to their declared defaults after a cold initialization/download. This version does not include persistent recipe storage.

## Faults and recovery

| Code | First-cause diagnosis |
|---|---|
| E01 | Any tracked box exceeds its transit limit |
| E02 | Entry sensor stays TRUE too long |
| E03 | Sorting-position sensor stays TRUE too long |
| E04 | Exit sensor stays TRUE too long |
| E05 | Sorting actuator does not complete before its deadline |
| E06 | Sort event without a waiting box, during a stroke, or with feedback already active |
| E07 | Exit event without a sorted oldest box |
| E08 | Invalid timer parameters |
| E09 | Motor stop interrupts a sorting stroke |
| E10 | Sort/exit movement while stopped with a tracked box |
| E11 | Queue full; ninth box rejected |

Every fault stops the motor and disables both route outputs in the scan in which it is latched. Later faults do not replace the first cause. If several conditions arise in one scan, deterministic program order determines the first recorded cause. The eight most recent alarm codes and event numbers are kept in memory; HMI_V2 displays the latest four codes. This is not a timestamped, persistent historical alarm database.

To recover: clear Entry, Sort, Exit, and Feedback, release Start, then press Fault Reset. Height does not affect the permissive. Reset cancels all queued boxes and adds their number to Aborted. Motor restart requires a new Start rising edge. Verify the simulated/physical path is empty before this cancellation.

## Accounting

The controller checks two identities on every scan:

```text
Accepted = High + Low
Accepted = Discharged + Aborted + InFlight
```

Reset Counts is accepted only while stopped and empty. Fault reset does not clear counts or history. A repeated reset of an empty queue cannot count aborted boxes twice. Counts are UDINT and are not retained through a cold reset; long-term storage and overflow handling are outside this version.

## Commissioning boundary

V2 has been designed for software simulation. The I/O table is a proposed interface, not an installed wiring map. Real commissioning still requires physical sensor placement, box spacing, feedback wiring, actuator behavior, restart behavior, and machine safety engineering to be verified on the actual installation.
