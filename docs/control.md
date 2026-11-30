# Variables and Control Logic

## Inputs and operator controls

| Variable | Meaning |
|---|---|
| StartPB / StopPB | Start / stop buttons; TRUE means pressed |
| FaultResetPB | Fault reset button |
| ResetCountPB | Reset all three admission counters |
| EntrySensor | Box detected at entry |
| HeightSensor | TRUE: high box; FALSE: low box |
| SortSensor | Box at the sorting position |
| ExitSensor | Discharge confirmation |

## States, counters, and outputs

| Variable | Meaning |
|---|---|
| MotorRun | Motor run command |
| EntryPulse | One-scan pulse from EntryEdge (R_TRIG) |
| AcceptedEntry | Entry pulse that satisfies the admission conditions |
| BoxInTransit | A box has been accepted and has not yet exited |
| CurrentBoxHigh | Height class captured at admission |
| EntryCount / HighCount / LowCount | Total / high / low admission counts; WORD |
| SortHigh / SortLow | High / low sorting output |
| TransitElapsed | TON elapsed time; displayed as minutes:seconds |
| TransitTimeout | TON has reached T#60s |
| FaultActive | Latched fault state |
| ResetReady | Fault reset conditions are satisfied |

## Admission logic

`AcceptedEntry = MotorRun AND EntryPulse AND NOT BoxInTransit AND NOT FaultActive AND NOT FaultResetPB AND NOT SortSensor AND NOT ExitSensor`

The entry R_TRIG executes continuously. Only a FALSE-to-TRUE transition produces an entry pulse. Entry events rejected while busy are not queued; a new rising edge is required once the system is ready.

Set/reset coils retain CurrentBoxHigh after the admission pulse ends. An ordinary coil would not retain this classification.

## Alarm and recovery

The transit timer input is BoxInTransit, with PT set to T#60s. An ordinary motor stop does not pause the timer. A timeout sets FaultActive; the motor interlock takes effect on the following scan, and fault interlocks disable the sorting outputs.

`ResetReady = FaultResetPB AND NOT MotorRun AND NOT StartPB AND NOT EntrySensor AND NOT SortSensor AND NOT ExitSensor`

HeightSensor does not participate in the reset permissive. ResetReady clears BoxInTransit and FaultActive. On the next scan, the TON input is FALSE and elapsed time resets. The motor cannot start while the reset button is held.

The HMI shows motor/fault status at the top and the current timeout alarm with recovery guidance at the bottom. This version does not include a historical alarm log.
