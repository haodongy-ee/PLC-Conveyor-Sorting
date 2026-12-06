PROGRAM ConveyorV2
VAR
    StartPB, StopPB, FaultResetPB, ResetCountPB : BOOL;
    EntrySensor, HeightSensor, SortSensor, ExitSensor, ActuatorDone : BOOL;
    SimulateActuator : BOOL := TRUE;
    TransitLimit : TIME := T#60s;
    JamLimit : TIME := T#10s;
    ActionDuration : TIME := T#500ms;
    ActionLimit : TIME := T#2s;
    Core : FB_Conveyor;
END_VAR
