# V2 Simulation Test Results

Test date: December 5, 2026. Environment: CODESYS V3.5 SP22 Patch 4, built-in PLC simulation.

**Result: 79 of 79 checks passed.** Inputs were written through the CODESYS online API; outputs were not forced. Timer settings were shortened for fault tests, then restored. These are software simulation results; physical equipment has not been commissioned.

## Automated checks

| # | Check | Result |
|---|---|---|
| 1 | Initial state stopped, empty and balanced | PASS |
| 2 | Start seal-in | PASS |
| 3 | Stop command | PASS |
| 4 | Held entry counts only once | PASS |
| 5 | Correct route selected: high | PASS |
| 6 | Stroke ends and outputs turn off | PASS |
| 7 | Successful discharge accounting | PASS |
| 8 | Correct route selected: low | PASS |
| 9 | Stroke ends and outputs turn off | PASS |
| 10 | Low-box count and total | PASS |
| 11 | Three boxes tracked concurrently | PASS |
| 12 | Count reset blocked while running/nonempty | PASS |
| 13 | Correct route selected: high | PASS |
| 14 | Stroke ends and outputs turn off | PASS |
| 15 | Correct route selected: low | PASS |
| 16 | Stroke ends and outputs turn off | PASS |
| 17 | Correct route selected: high | PASS |
| 18 | Stroke ends and outputs turn off | PASS |
| 19 | Mixed FIFO discharge preserves category and balance | PASS |
| 20 | Correct route selected: high | PASS |
| 21 | Stroke ends and outputs turn off | PASS |
| 22 | Correct route selected: low | PASS |
| 23 | Stroke ends and outputs turn off | PASS |
| 24 | Correct route selected: high | PASS |
| 25 | Stroke ends and outputs turn off | PASS |
| 26 | Correct route selected: low | PASS |
| 27 | Stroke ends and outputs turn off | PASS |
| 28 | Correct route selected: high | PASS |
| 29 | Stroke ends and outputs turn off | PASS |
| 30 | Correct route selected: low | PASS |
| 31 | Stroke ends and outputs turn off | PASS |
| 32 | Correct route selected: high | PASS |
| 33 | Stroke ends and outputs turn off | PASS |
| 34 | Correct route selected: low | PASS |
| 35 | Stroke ends and outputs turn off | PASS |
| 36 | Correct route selected: high | PASS |
| 37 | Stroke ends and outputs turn off | PASS |
| 38 | Correct route selected: low | PASS |
| 39 | Stroke ends and outputs turn off | PASS |
| 40 | Ring buffer wraparound | PASS |
| 41 | Eight-box capacity | PASS |
| 42 | Ninth box rejected with queue-full alarm | PASS |
| 43 | Fault stops motor and both routes | PASS |
| 44 | Overflow does not change admission count | PASS |
| 45 | Start blocked by latched fault | PASS |
| 46 | Reset blocked with active entry sensor | PASS |
| 47 | Reset aborts queued boxes exactly once | PASS |
| 48 | Repeated reset cannot double count aborts | PASS |
| 49 | Reset does not restart motor | PASS |
| 50 | Unsolicited exit alarm | PASS |
| 51 | Fault stops motor and both routes | PASS |
| 52 | Exit before sorting alarm | PASS |
| 53 | Fault stops motor and both routes | PASS |
| 54 | Unsolicited sort alarm | PASS |
| 55 | Fault stops motor and both routes | PASS |
| 56 | Second sort event during active stroke | PASS |
| 57 | Fault stops motor and both routes | PASS |
| 58 | Missing actuator feedback timeout | PASS |
| 59 | Fault stops motor and both routes | PASS |
| 60 | Manual feedback completion | PASS |
| 61 | Stuck feedback prevents a new stroke | PASS |
| 62 | Fault stops motor and both routes | PASS |
| 63 | EntrySensor sustained blockage | PASS |
| 64 | Fault stops motor and both routes | PASS |
| 65 | SortSensor sustained blockage | PASS |
| 66 | Fault stops motor and both routes | PASS |
| 67 | ExitSensor sustained blockage | PASS |
| 68 | Fault stops motor and both routes | PASS |
| 69 | Transit timer continues while motor is stopped | PASS |
| 70 | Fault stops motor and both routes | PASS |
| 71 | First cause retained despite later blockage | PASS |
| 72 | Alarm history records first cause | PASS |
| 73 | Stop during stroke requires recovery | PASS |
| 74 | Fault stops motor and both routes | PASS |
| 75 | Sensor movement while stopped | PASS |
| 76 | Fault stops motor and both routes | PASS |
| 77 | Invalid parameter combination alarm | PASS |
| 78 | Fault stops motor and both routes | PASS |
| 79 | Final state safe and empty | PASS |

## Native HMI checks

Start and Stop changed the motor command. Transit + changed 01:00.000 to 01:05.000; Restore Defaults returned it to 01:00.000. Time parameters use minutes:seconds.milliseconds. The online display showed queue slots, counts, balance, recovery text and recent alarm codes.

## Reproduction

Open `plc/ConveyorSorting_V2.project`, enable Simulation, then use Tools > Scripting > Execute Script File to run `tests/run_codesys_simulation.py`. The script operates the active project and replaces the result JSON; use a simulation copy with no physical controller connected. See [V2 guide](v2-guide.md) for manual operation and system assumptions.

Additional HMI check: holding Entry for 10 seconds displayed red E02 with recovery instructions. Clear Inputs then Fault Reset cleared the alarm; the motor remained stopped.
