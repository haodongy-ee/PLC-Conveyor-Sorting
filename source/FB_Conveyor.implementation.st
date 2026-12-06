// All edges and timers execute on every PLC scan.
StartEdge(CLK := StartPB);
EntryEdge(CLK := EntrySensor);
SortEdge(CLK := SortSensor);
ExitEdge(CLK := ExitSensor);
ResetEdge(CLK := FaultResetPB);
CountEdge(CLK := ResetCountPB);
AcceptedEntry := FALSE;
AcceptedExit := FALSE;
NewFault := 0;
ConfigValid := (TransitLimit >= T#1s) AND (TransitLimit <= T#300s)
    AND (JamLimit >= T#200ms) AND (JamLimit <= T#60s)
    AND (ActionDuration >= T#100ms) AND (ActionDuration <= T#5s)
    AND (ActionLimit > ActionDuration) AND (ActionLimit <= T#20s);

// A fault reset deliberately cancels every tracked box, preserving accounting.
ResetReady := NOT MotorRun AND NOT StartPB AND NOT EntrySensor
    AND NOT SortSensor AND NOT ExitSensor AND NOT ActuatorDone;
IF ResetEdge.Q AND ResetReady THEN
    AbortedCount := AbortedCount + INT_TO_UDINT(InFlight);
    FOR i := 1 TO 8 DO
        BoxUsed[i] := FALSE;
        BoxStage[i] := 0;
        TransitTimers[i](IN := FALSE, PT := TransitLimit);
    END_FOR;
    InFlight := 0;
    Head := 1;
    Tail := 1;
    ActionActive := FALSE;
    DoneLatched := FALSE;
    FaultCode := 0;
END_IF;

// Clear statistics only while stopped and empty, to keep the balance meaningful.
CountResetAllowed := NOT MotorRun AND (InFlight = 0) AND NOT FaultResetPB;
IF CountEdge.Q AND CountResetAllowed THEN
    EntryCount := 0; HighCount := 0; LowCount := 0;
    ExitCount := 0; AbortedCount := 0;
END_IF;

IF NOT ConfigValid THEN NewFault := 8; END_IF;
IF StopPB OR FaultResetPB OR (FaultCode <> 0) OR (NewFault <> 0) THEN
    MotorRun := FALSE;
ELSIF StartEdge.Q THEN
    MotorRun := TRUE;
END_IF;

// An interrupted physical sorting stroke needs deliberate recovery.
IF ActionActive AND NOT MotorRun AND (FaultCode = 0) AND (NewFault = 0) THEN
    NewFault := 9;
END_IF;

EntryJam(IN := EntrySensor, PT := JamLimit);
SortJam(IN := SortSensor, PT := JamLimit);
ExitJam(IN := ExitSensor, PT := JamLimit);
IF NewFault = 0 THEN
    IF EntryJam.Q THEN NewFault := 2;
    ELSIF SortJam.Q THEN NewFault := 3;
    ELSIF ExitJam.Q THEN NewFault := 4;
    END_IF;
END_IF;

// Keep wall-clock transit protection active even during an ordinary stop.
TransitElapsed := T#0s;
FOR i := 1 TO 8 DO
    TransitTimers[i](IN := BoxUsed[i], PT := TransitLimit);
    IF BoxUsed[i] AND (TransitTimers[i].ET > TransitElapsed) THEN
        TransitElapsed := TransitTimers[i].ET;
    END_IF;
    IF BoxUsed[i] AND TransitTimers[i].Q AND (NewFault = 0) THEN NewFault := 1; END_IF;
END_FOR;

IF (InFlight > 0) AND NOT MotorRun AND NOT FaultResetPB AND (FaultCode = 0)
    AND (SortEdge.Q OR ExitEdge.Q) AND (NewFault = 0) THEN
    NewFault := 10;
END_IF;

// Feedback may arrive before minimum pulse time; retain it for this stroke.
IF ActionActive AND ActuatorDone THEN DoneLatched := TRUE; END_IF;
ActionTimer(IN := ActionActive AND MotorRun, PT := ActionDuration);
ActionWatchdog(IN := ActionActive AND MotorRun, PT := ActionLimit);
ActionElapsed := ActionTimer.ET;
IF ActionActive AND ActionWatchdog.Q AND (NewFault = 0) THEN NewFault := 5; END_IF;
IF ActionActive AND MotorRun AND ActionTimer.Q AND (SimulateActuator OR DoneLatched)
    AND (FaultCode = 0) AND (NewFault = 0) THEN
    BoxStage[ActionSlot] := 2;
    ActionActive := FALSE;
    DoneLatched := FALSE;
END_IF;

// Process exit before entry, so simultaneous discharge/admission can reuse space.
// Only a sorted oldest box can leave; unsolicited exits are sequence faults.
IF MotorRun AND (FaultCode = 0) AND (NewFault = 0) AND ExitEdge.Q THEN
    IF InFlight = 0 THEN
        NewFault := 7;
    ELSIF BoxStage[Head] <> 2 THEN
        NewFault := 7;
    ELSE
        BoxUsed[Head] := FALSE;
        BoxStage[Head] := 0;
        TransitTimers[Head](IN := FALSE, PT := TransitLimit);
        Head := (Head MOD 8) + 1;
        InFlight := InFlight - 1;
        ExitCount := ExitCount + 1;
        AcceptedExit := TRUE;
    END_IF;
END_IF;

// Search from the oldest box for the next unsorted item.
IF MotorRun AND (FaultCode = 0) AND (NewFault = 0) AND SortEdge.Q THEN
    Slot := 0;
    FOR j := 0 TO 7 DO
        i := ((Head - 1 + j) MOD 8) + 1;
        IF BoxUsed[i] AND (BoxStage[i] = 0) AND (Slot = 0) THEN Slot := i; END_IF;
    END_FOR;
    IF ActionActive OR (Slot = 0) OR ActuatorDone THEN
        NewFault := 6;
    ELSE
        ActionSlot := Slot;
        BoxStage[Slot] := 1;
        ActionActive := TRUE;
        DoneLatched := FALSE;
        ActionTimer(IN := FALSE, PT := ActionDuration);
        ActionWatchdog(IN := FALSE, PT := ActionLimit);
    END_IF;
END_IF;

IF MotorRun AND (FaultCode = 0) AND (NewFault = 0) AND EntryEdge.Q THEN
    IF InFlight >= 8 THEN
        NewFault := 11;
    ELSE
        TransitTimers[Tail](IN := FALSE, PT := TransitLimit);
        BoxUsed[Tail] := TRUE;
        BoxHigh[Tail] := HeightSensor;
        BoxStage[Tail] := 0;
        Tail := (Tail MOD 8) + 1;
        InFlight := InFlight + 1;
        EntryCount := EntryCount + 1;
        IF HeightSensor THEN HighCount := HighCount + 1;
        ELSE LowCount := LowCount + 1; END_IF;
        AcceptedEntry := TRUE;
    END_IF;
END_IF;

// First-cause latch: later symptoms cannot overwrite the original diagnosis.
IF (FaultCode = 0) AND (NewFault <> 0) THEN
    FaultCode := NewFault;
    AlarmEvents := AlarmEvents + 1;
    FOR i := 8 TO 2 BY -1 DO
        HistoryCode[i] := HistoryCode[i-1];
        HistoryEvent[i] := HistoryEvent[i-1];
    END_FOR;
    HistoryCode[1] := FaultCode;
    HistoryEvent[1] := AlarmEvents;
END_IF;
FaultActive := FaultCode <> 0;
IF FaultActive THEN MotorRun := FALSE; END_IF;
SortHigh := FALSE; SortLow := FALSE;
IF ActionActive AND MotorRun AND NOT FaultActive THEN
    SortHigh := BoxHigh[ActionSlot];
    SortLow := NOT BoxHigh[ActionSlot];
END_IF;

WaitingSort := 0; CompletedSort := 0;
FOR i := 1 TO 8 DO
    IF NOT BoxUsed[i] THEN BoxLabel[i] := 'EMPTY';
    ELSE
        IF BoxHigh[i] THEN BoxLabel[i] := 'HIGH'; ELSE BoxLabel[i] := 'LOW'; END_IF;
        CASE BoxStage[i] OF
            0: BoxLabel[i] := CONCAT(BoxLabel[i], ' / WAIT'); WaitingSort := WaitingSort + 1;
            1: BoxLabel[i] := CONCAT(BoxLabel[i], ' / ACTIVE');
            2: BoxLabel[i] := CONCAT(BoxLabel[i], ' / SORTED'); CompletedSort := CompletedSort + 1;
        END_CASE;
    END_IF;
END_FOR;
BalanceOK := (EntryCount = ExitCount + AbortedCount + INT_TO_UDINT(InFlight))
    AND (EntryCount = HighCount + LowCount);
CASE FaultCode OF
    0: AlarmText := 'No active fault';
    1: AlarmText := 'E01 - Transit timeout';
    2: AlarmText := 'E02 - Entry sensor blocked too long';
    3: AlarmText := 'E03 - Sorting sensor blocked too long';
    4: AlarmText := 'E04 - Exit sensor blocked too long';
    5: AlarmText := 'E05 - Sorting actuator feedback timeout';
    6: AlarmText := 'E06 - Unexpected sort event / actuator busy or feedback stuck';
    7: AlarmText := 'E07 - Exit detected without a sorted oldest box';
    8: AlarmText := 'E08 - Invalid timer parameters';
    9: AlarmText := 'E09 - Stop interrupted a sorting stroke';
    10: AlarmText := 'E10 - Box movement detected while stopped';
    11: AlarmText := 'E11 - Queue full: ninth box rejected';
END_CASE;
IF FaultActive THEN
    RecoveryText := 'Clear sensors and feedback, release Start, reset; queued boxes are aborted. Restart deliberately.';
ELSIF MotorRun THEN
    RecoveryText := 'FIFO tracking: pulse Entry, pulse Sort, wait for stroke completion, then pulse Exit.';
ELSE
    RecoveryText := 'Stopped. Reset can cancel queued boxes. Reset Counts is allowed only when stopped and empty.';
END_IF;
