# Operation and Demonstration Guide

## Initial preparation

With the application running, clear all simulated sensors, press Stop, then press Fault Reset and Reset Counts. The motor should be stopped, all counts should be zero, and elapsed transit time should read 00:00.

The instructions below refer to the control functions. Operator buttons are momentary; simulated sensor buttons toggle their inputs.

## High-box sorting

1. Press Start. The motor running indicator turns green.
2. Enable the high-box sensor so HeightSensor is TRUE.
3. Enable the entry sensor to generate a rising edge. Total and high-box counts each increase by one, and the in-transit indicator activates.
4. Clear simulated sensors. The stored high-box classification remains unchanged.
5. Enable the sorting-position sensor. Only the high-box route activates.
6. Disable the sorting-position sensor, then enable the exit sensor. The in-transit state clears and elapsed time returns to zero.
7. Clear simulated sensors before admitting the next box.

## Low-box sorting

Keep HeightSensor FALSE and repeat the entry, sorting, and exit sequence above. Total and low-box counts each increase by one. Only the low-box route activates at the sorting position.

## Transit timeout

1. Start the motor, trigger one entry event, and clear simulated sensors.
2. Do not trigger the exit sensor. Wait until elapsed transit time reaches 01:00.
3. Confirm that the fault indicator and alarm banner activate, the motor stops, and sorting outputs are disabled.
4. Press Start. The fault must prevent the motor from restarting.
5. Enable the entry sensor and press Fault Reset. The fault must remain active.
6. Clear simulated sensors and press Fault Reset again. The fault and in-transit state clear, while the motor remains stopped.
7. Press Start to resume operation.

## Additional checks

- Holding EntrySensor TRUE increments the counters only once.
- A second entry pulse is rejected while a box is already in transit.
- Reset Counts clears the total, high-box, and low-box counters together.
- Clearing simulated sensors does not cancel tracking. Use exit confirmation or a permitted reset to clear the in-transit state.
