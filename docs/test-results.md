# Simulation Test Results

Test date: 2026-11-29. Environment: built-in simulation in CODESYS V3.5 SP22 Patch 4. These observations were recorded during online variable testing and HMI operation. They are not physical commissioning results or automated CI results.

| Scenario | Observed behavior | Result |
|---|---|---|
| Start and stop | Motor indication follows commands; seal-in works | Pass |
| Entry input held TRUE | No repeated counting after the rising edge | Pass |
| High-box admission | Total and high counts increase; classification is retained | Pass |
| Low-box admission | Total and low counts increase | Pass |
| High-box sorting | Only the high route activates at the sorting position | Pass |
| Low-box sorting | Only the low route activates at the sorting position | Pass |
| Exit confirmation | In-transit state clears and elapsed time resets | Pass |
| Count reset | All three counters reset together | Pass |
| Clear simulated inputs | All four simulated sensors return to FALSE | Pass |
| No exit within 60 seconds | Fault latches, motor stops, sorting outputs turn off | Pass |
| Start during fault | Motor remains stopped | Pass |
| Reset with entry input active | Fault remains active | Pass |
| Reset after clearing inputs | Fault and tracking clear; motor remains stopped | Pass |
| One-minute display boundary | Time reads 01:00 instead of wrapping to 00 seconds | Pass |

Final test state: motor stopped, simulated sensors FALSE, alarm cleared, and all three counts zero.

Not yet validated: physical I/O, motor and actuator response, simultaneous boxes, real sensor delays and bounce, counter overflow, and long-duration operation.

## English localization verification

- All HMI labels and alarm guidance translated to English; runtime layout checked.
- PLC variable comments translated without changing declarations.
- Exported ladder implementation compared with the previous version: unchanged.
- English project compiled and loaded in simulation with zero errors and zero warnings.
- Start and Stop controls checked again after localization: pass.
- The functional test results above remain the baseline; the complete timeout sequence was not repeated for this text-only change.
