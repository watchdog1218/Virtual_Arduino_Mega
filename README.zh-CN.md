# VirtualArduinoMega v2 — 中文指南

[语言索引 / Language index](README.languages.md) · [原始 README 与完整模块目录](README.md)

从 `VirtualArduinoMega_v2.slx` 复制 **Virtual Arduino Mega** 模块，并将其粘贴到包含 Arduino 模块的 Simulink 模型中。开始仿真后将打开虚拟 Arduino Mega 2560 面板。

## 快速开始

1. 打开 `VirtualArduinoMega_v2.slx`，复制 **Virtual Arduino Mega** 模块。
2. 粘贴到要仿真的模型中。请使用 **Normal** 模式；为真实硬件生成程序时，请禁用或注释该模块。
3. 双击模块，在 **Modules** 中填写模块配置，例如 `joystick=A8,A9`。
4. 开始仿真。输入模块显示在 **INPUT DEVICES** 区域，输出模块显示在右上区域。
5. 仿真运行期间也可以通过 **Modules...** 按钮修改配置。

## 模块语法

多个模块用分号分隔：

```text
name=pin,pin,... [option=value ...] ; name=pin,...
```

可直接复制的示例：

```text
joystick=A8,A9
pot=A0 ; ldr=A1 ; lm35=A2
button=22 ; switch=23 ; pir=24
encoder=2,3,4
l298n=5,6,7,10,8,9
```

未连接的引脚可用 `-` 跳过。引脚可写为 `A8`、`D22`、`SDA`、`SCL` 等，也可以显式命名，例如 `joystick=x:A8,y:A9,sw:22`。不同模块支持的选项可能不同；请参阅 [`README.md`](README.md) 中的完整目录。

## 与 Simulink 的交互

- 输入模块模拟连接到相应引脚的 **Analog Input / Digital Input** 模块输出值。
- 输出模块读取 **Digital Output / PWM** 模块的引脚值，并以灯光、运动或显示读数的方式呈现。
- I2C、SPI、UART 或 1-wire 模块板会显示在面板中，但其滑块不会把协议数据传递给 Simulink 模块。
- Serial monitor 会显示检测到的 Scope 数量。点击列表中的 Scope，可实时查看信号和数值。

所有语言均使用相同的模块标识符、别名、引脚名称和调用示例。完整模块列表、引脚顺序及选项请参阅[原始目录](README.md)。