FUNCTION_BLOCK FB_Conveyor
VAR_INPUT
    StartPB, StopPB, FaultResetPB, ResetCountPB : BOOL;
    EntrySensor, HeightSensor, SortSensor, ExitSensor : BOOL;
    ActuatorDone : BOOL;
    SimulateActuator : BOOL := TRUE;
    TransitLimit : TIME := T#60s;
    JamLimit : TIME := T#10s;
    ActionDuration : TIME := T#500ms;
    ActionLimit : TIME := T#2s;
END_VAR
VAR_OUTPUT
    MotorRun, SortHigh, SortLow, FaultActive : BOOL;
    AcceptedEntry, AcceptedExit, ResetReady, ActionActive : BOOL;
    ConfigValid, CountResetAllowed : BOOL;
    EntryCount, HighCount, LowCount, ExitCount, AbortedCount : UDINT;
    InFlight, WaitingSort, CompletedSort : INT;
    FaultCode : UINT;
    AlarmText : STRING(150) := 'No active fault';
    RecoveryText : STRING(150) := 'Start the motor to admit boxes.';
    TransitElapsed, ActionElapsed : TIME;
    BoxUsed : ARRAY[1..8] OF BOOL;
    BoxHigh : ARRAY[1..8] OF BOOL;
    BoxStage : ARRAY[1..8] OF INT; // 0=waiting sort, 1=actuating, 2=ready for exit
    BoxLabel : ARRAY[1..8] OF STRING(28);
    HistoryCode : ARRAY[1..8] OF UINT;
    HistoryEvent : ARRAY[1..8] OF UDINT;
    AlarmEvents : UDINT;
    BalanceOK : BOOL;
END_VAR
VAR
    StartEdge, EntryEdge, SortEdge, ExitEdge, ResetEdge, CountEdge : R_TRIG;
    EntryJam, SortJam, ExitJam, ActionTimer, ActionWatchdog : TON;
    TransitTimers : ARRAY[1..8] OF TON;
    Head : INT := 1;
    Tail : INT := 1;
    ActionSlot : INT;
    i, j, Slot : INT;
    NewFault : UINT;
    DoneLatched : BOOL;
END_VAR
