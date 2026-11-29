# PLC Conveyor Sorting System

基于 CODESYS PLC 的自动传送带高低箱分拣与故障监控系统。

A CODESYS ladder-logic learning project with high/low box classification, a native 2D HMI, and latched transit-timeout alarms.

![System overview](images/system-overview.svg)

## 已实现功能

- 启停自锁，停止与故障联锁。
- 入口上升沿检测；单箱在途控制，忙碌时不接受下一箱。
- 入料时记录高/低箱类别，分别统计接收总数、高箱数和低箱数。
- 分拣到位时根据记录的类别激活对应通道。
- 出料检测清除在途状态。
- 在途时间达到 60 秒后锁存故障、停止电机并关闭分拣输出。
- 传感器清空且启动按钮释放后，允许复位；复位后需要重新启动。
- 中文 2D 操作界面：启停、故障复位、计数清零、模拟传感器、状态与报警显示。

## 工程与运行环境

| 项目 | 内容 |
|---|---|
| 开发软件 | CODESYS V3.5 SP22 Patch 4 |
| 设备配置 | CODESYS Control Win V3 x64 |
| 验证方式 | CODESYS 内置仿真 |
| 编程语言 | LD 梯形图 |
| 主程序 | `PLC_PRG` |
| 操作界面 | `HMI_Main` |
| 工程文件 | [ConveyorSorting_HMI.project](plc/ConveyorSorting_HMI.project) |

1. 下载仓库 ZIP 并解压，或克隆仓库。
2. 使用上述版本 CODESYS 打开 `plc/ConveyorSorting_HMI.project`。
3. 在“在线”菜单启用“仿真”，登录并接受下载工程提示。
4. 运行应用程序，打开 Application 下的 `HMI_Main`。
5. 按照 [操作演示](docs/operation.md) 测试高箱、低箱和超时报警。

操作按钮按下有效、松开释放；模拟传感器按钮每次点击切换 TRUE/FALSE。“清除模拟传感器”只清除输入，不会模拟箱子完成出料。

## 控制流程

```mermaid
flowchart TD
    A[启动电机] --> B{入口上升沿且允许接收?}
    B -->|是| C[计数并记录高低类别 / 置在途状态]
    C --> D[开始 60 秒在途计时]
    D --> E{到达分拣传感器?}
    E -->|是| F[按记录类别激活高箱或低箱输出]
    F --> G{检测到出料?}
    G -->|是| H[清除在途状态 / 计时归零]
    H --> B
    D -->|超时| I[锁存报警 / 停止电机 / 关闭输出]
    I --> J[清空传感器并释放启动按钮]
    J --> K[故障复位 / 清除在途状态]
    K --> A
```

## 文档

- [变量与控制说明](docs/control.md)
- [操作演示](docs/operation.md)
- [仿真测试记录](docs/test-results.md)

## 当前范围

本项目按“一次只有一个箱子在途”设计。高低箱传感器在入口接受箱子的同一扫描周期采样；若真实设备的测高位置不同，需要增加位置跟踪逻辑。计数为接收数量，不代表成功出料数量。在途计时在普通停止时仍继续，因此暂停超过时限也会触发报警。

本仓库展示的是软件仿真成果，尚未接入实体 PLC、传感器、驱动器或执行机构。未来可扩展多箱队列、独立分拣执行时序、出料计数、报警历史和实体 I/O 映射。

`.project` 文件需要使用 CODESYS 查看。仓库排除编译缓存、模拟运行文件及个人界面设置。更新工程后请同步更新说明与测试记录。

