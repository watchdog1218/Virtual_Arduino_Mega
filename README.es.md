# VirtualArduinoMega v2 — Guía en español

[Índice de idiomas / Language index](README.languages.md) · [README original y catálogo completo de módulos](README.md)

Copia el bloque **Virtual Arduino Mega** de `VirtualArduinoMega_v2.slx` y pégalo en un modelo de Simulink que contenga bloques Arduino. Al iniciar la simulación se abre la ventana de la placa virtual Arduino Mega 2560.

## Inicio rápido

1. Abre `VirtualArduinoMega_v2.slx` y copia el bloque **Virtual Arduino Mega**.
2. Pégalo en el modelo que quieras simular. Usa el modo **Normal**; desactiva o comenta el bloque al generar el programa para una placa física.
3. Haz doble clic en el bloque y escribe la configuración en **Modules**, por ejemplo `joystick=A8,A9`.
4. Inicia la simulación. Los módulos de entrada aparecen en el área **INPUT DEVICES** y los de salida en la parte superior derecha.
5. También puedes cambiar la configuración durante la ejecución con el botón **Modules...**.

## Sintaxis de módulos

Separa varios módulos con punto y coma:

```text
name=pin,pin,... [option=value ...] ; name=pin,...
```

Ejemplos listos para copiar:

```text
joystick=A8,A9
pot=A0 ; ldr=A1 ; lm35=A2
button=22 ; switch=23 ; pir=24
encoder=2,3,4
l298n=5,6,7,10,8,9
```

Usa `-` para omitir un pin sin conexión. Puedes escribir los pines como `A8`, `D22`, `SDA` o `SCL`, o asignarles nombres explícitos, por ejemplo `joystick=x:A8,y:A9,sw:22`. Las opciones dependen del módulo; consulta el catálogo completo en [`README.md`](README.md).

## Interacción con Simulink

- Los módulos de entrada simulan los valores de los bloques **Analog Input / Digital Input** conectados a sus pines.
- Los módulos de salida leen los pines de los bloques **Digital Output / PWM** y los representan mediante luces, movimiento o lecturas.
- Las placas I2C, SPI, UART y 1-wire aparecen dibujadas, pero sus controles deslizantes no transmiten datos del protocolo a los bloques de Simulink.
- Serial monitor muestra cuántos bloques Scope se detectaron. Haz clic en un Scope de la lista para ver señales y valores en tiempo real.

Los identificadores y alias de módulos, nombres de pines, opciones y ejemplos de llamada son iguales en todos los idiomas. Consulta el [catálogo original](README.md) para ver todos los módulos, el orden de los pines y las opciones.