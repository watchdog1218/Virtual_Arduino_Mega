# VirtualArduinoMega v2 — English guide

[Language index](README.languages.md) · [Original README and complete module catalog](README.md)

Copy the **Virtual Arduino Mega** block from `VirtualArduinoMega_v2.slx` and paste it into a Simulink model that contains Arduino blocks. Starting the simulation opens the virtual Arduino Mega 2560 board window.

## Quick start

1. Open `VirtualArduinoMega_v2.slx` and copy the **Virtual Arduino Mega** block.
2. Paste it into the model you want to simulate. Use **Normal** mode; disable or comment out the block when building for a physical board.
3. Double-click the block and enter the module configuration in **Modules**, for example `joystick=A8,A9`.
4. Start the simulation. Input modules appear in the **INPUT DEVICES** area; output modules appear in the upper-right area.
5. You can change the configuration while running with the **Modules...** button.

## Module syntax

Separate multiple modules with semicolons:

```text
name=pin,pin,... [option=value ...] ; name=pin,...
```

Copyable examples:

```text
joystick=A8,A9
pot=A0 ; ldr=A1 ; lm35=A2
button=22 ; switch=23 ; pir=24
encoder=2,3,4
l298n=5,6,7,10,8,9
```

Use `-` to skip an unconnected pin. Pin names can be written as `A8`, `D22`, `SDA`, or `SCL`; pins can also be named explicitly, for example `joystick=x:A8,y:A9,sw:22`. Options vary by module; see the full catalog in [`README.md`](README.md).

## Simulink interaction

- Input modules simulate values for **Analog Input / Digital Input** blocks connected to their pins.
- Output modules read pin values from **Digital Output / PWM** blocks and display them as lights, motion, or readings.
- I2C, SPI, UART, and 1-wire boards are drawn in the window, but their sliders do not pass protocol data to Simulink blocks.
- The Serial monitor shows the number of detected Scope blocks. Click a Scope in the list to view live signals and values.

Module identifiers, aliases, pin names, options, and call examples stay the same in every language. For the complete module list, pin order, and options, see the [original catalog](README.md).