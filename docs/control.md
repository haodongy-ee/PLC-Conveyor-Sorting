# 变量与控制说明

## 输入与操作

| 变量 | 含义 |
|---|---|
| StartPB / StopPB | 启动 / 停止，TRUE 表示按下 |
| FaultResetPB | 故障复位按钮 |
| ResetCountPB | 三个接收计数器的清零按钮 |
| EntrySensor | 入口检测 |
| HeightSensor | TRUE 为高箱，FALSE 为低箱 |
| SortSensor | 箱子位于分拣位置 |
| ExitSensor | 出料检测 |

## 状态、计数与输出

| 变量 | 含义 |
|---|---|
| MotorRun | 电机运行指令 |
| EntryPulse | EntryEdge（R_TRIG）产生的一个扫描周期脉冲 |
| AcceptedEntry | 满足接收条件的入口脉冲 |
| BoxInTransit | 已接收且尚未出料的箱子 |
| CurrentBoxHigh | 入料时锁存的类别 |
| EntryCount / HighCount / LowCount | 总接收数 / 高箱数 / 低箱数，WORD |
| SortHigh / SortLow | 高箱 / 低箱分拣输出 |
| TransitElapsed | TON 计时值，界面显示分:秒 |
| TransitTimeout | TON 达到 T#60s |
| FaultActive | 锁存故障 |
| ResetReady | 满足复位条件 |

## 接收条件

`AcceptedEntry = MotorRun AND EntryPulse AND NOT BoxInTransit AND NOT FaultActive AND NOT FaultResetPB AND NOT SortSensor AND NOT ExitSensor`

入口 R_TRIG 持续执行，只有 FALSE→TRUE 产生脉冲。忙碌期间被拒收的入口不会排队；必须在空闲后重新产生入口上升沿。

`CurrentBoxHigh` 使用 S/R 线圈记录类别，普通线圈无法在入口脉冲消失后保持。

## 报警与复位

计时器输入为 BoxInTransit，PT 为 T#60s，普通停止不会暂停计时。超时置位 FaultActive；电机联锁在随后扫描生效，分拣输出也被故障联锁关闭。

`ResetReady = FaultResetPB AND NOT MotorRun AND NOT StartPB AND NOT EntrySensor AND NOT SortSensor AND NOT ExitSensor`

HeightSensor 不参与复位许可。ResetReady 清除 BoxInTransit 和 FaultActive；复位完成后的下一扫描，TON 输入为 FALSE，计时归零。复位期间电机不能启动。

HMI 顶部显示运行/故障状态，底部显示当前超时报警与处理提示；当前版本没有历史报警日志。
