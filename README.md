# VirtualArduinoMega v2

`VirtualArduinoMega_v2.slx` 안의 **Virtual Arduino Mega** 블록을 복사해서, Arduino 블록이 들어 있는 모델에 붙여넣기만 하면
가상 Arduino Mega 2560 보드 화면이 열립니다.

## 1. v2 에서 추가된 기능

| 기능 | 설명 |
|---|---|
| **Modules 호출 코드** | 블록으로 구현되어 있지 않은 Arduino 모듈(조이스틱, 로터리 엔코더, 키패드, 센서 보드, 모터 드라이버, 통신/디스플레이 모듈 ...)을 `Modules` 파라미터에 `이름=핀,핀,...` 으로 적으면 화면에 실물 모양으로 나타납니다. 예) `joystick=A8,A9` → 5핀 조이스틱이 나타나 마우스로 움직일 수 있습니다. |
| **Scope 인식** | 이 블록이 복사된 모델 안의 Scope 블록(서브시스템 안 포함)을 모두 찾아 Serial monitor 창에 개수를 표시하고, 목록에서 Scope 를 클릭하면 실제 Scope 블록처럼 **실시간 파형 + 수치** 창이 열립니다. |
| 호환성 | v1 의 `FND`, `LED`, `LCD`, `MATRIX`, `SR595` ... 문법과 자동 표시(서보, HC-SR04, 출력 핀 LED)는 그대로 동작합니다. |

## 2. 사용 방법

1. `VirtualArduinoMega_v2.slx` 를 열고 **Virtual Arduino Mega** 블록을 복사합니다.
2. 시뮬레이션할 모델(Arduino 블록이 있는 모델)에 붙여넣습니다. (Normal 모드, 실제 보드 빌드 때는 블록을 주석 처리)
3. 블록을 더블클릭해 **Modules** 에 모듈을 적습니다. 예: `joystick=A8,A9`
4. 시뮬레이션을 시작하면 가상 보드 창이 열립니다. 왼쪽 아래 **INPUT DEVICES** 영역의 오른쪽 캔버스에 입력 모듈이, 오른쪽 위 영역에 출력 모듈이 나타납니다.
5. 실행 중에도 창의 **Modules...** 버튼으로 모듈 목록을 바꿀 수 있습니다.

## 3. Modules 문법

```text
이름=핀,핀,... [옵션=값 ...] ; 이름=핀,... ; ...
```

- 모듈은 `;` 로 구분합니다. 이름은 대소문자, `-`, `_` 를 무시하고 별칭(alias)도 사용할 수 있습니다. (`ky-023` = `KY023` = `joystick`)
- 핀 순서는 아래 표의 **pin order** 열입니다. 핀 표기는 `A8`, `D22`, `22`, `~9`, `SDA`, `SCL`, `MOSI`, `MISO`, `SCK`, `SS`, `TX1`, `RX1` ... 모두 가능합니다. (A0~A15 = 핀 54~69)
- 연결하지 않는 핀은 `-` 로 건너뜁니다. 예) `l298n=5,6,7,-,8,9`
- 핀 이름을 직접 지정할 수도 있습니다. 예) `joystick=x:A8,y:A9,sw:22` 또는 `JOYSTICK x=A8 y=A9 sw=22`
- 옵션은 `이름=핀,핀 옵션=값` 으로 뒤에 붙입니다. 예) `joystick=A8,A9,22 invy=1`, `pot=A0 init=75`, `a4988=2,3 spr=200 micro=16`
- v1 문법(`LED pin=13`, `FND seg=... dig=...`, `MATRIX rows=... cols=...`)도 그대로 사용할 수 있습니다.
- 표에 없는 이름은 **일반 모듈**로 표시됩니다. (`mysensor=2,3,A0` → 이름표가 붙은 보드, 핀 LED, 입력 핀이면 토글/슬라이더)

### 호출 예시

```text
joystick=A8,A9                      % 조이스틱 X=A8, Y=A9
joystick=A8,A9,22 invy=1            % SW=D22, Y 반전
pot=A0 ; ldr=A1 ; lm35=A2           % 가변저항, 조도, 온도 센서 (슬라이더)
button=22 ; switch=23 ; pir=24      % 눌러서 입력 / 토글 / 움직임 감지
encoder=2,3,4                       % KY-040 로터리 엔코더 (CLK, DT, SW)
keypad=22,23,24,25,26,27,28,29      % 4x4 키패드 (행 4개, 열 4개)
l298n=5,6,7,10,8,9                  % 모터 드라이버: 모터 A(ENA,IN1,IN2), 모터 B(ENB,IN3,IN4)
tm1637=2,3 ; max7219=11,13,10       % 2선식 4-digit 디스플레이, 8x8 LED 매트릭스(DIN,CLK,CS)
fan=9 ; laser=10 ; bulb=11          % PWM/디지털 출력에 따라 움직이는 부하
dht11=7 ; mpu6050=SDA,SCL ; oled=SDA,SCL   % 센서/디스플레이 보드 (슬라이더로 값 조절)
```

## 4. Simulink 블록과 연결되는 방식

| 모듈 종류 | 연결 |
|---|---|
| 입력 모듈 (조이스틱, 가변저항, 센서, 버튼 ...) | 모듈이 쓰는 핀에 해당하는 **Analog Input / Digital Input 블록**의 출력 값을 화면 모듈이 대신 만들어 줍니다. (아날로그 0~1023, 디지털은 `Input Pullup` 설정을 따라 눌렀을 때 LOW) |
| 출력 모듈 (LED, 팬, 모터 드라이버, 디스플레이 ...) | **Digital Output / PWM 블록**이 쓰는 핀 값을 읽어 모양과 동작(회전, 점등, 숫자 표시)으로 보여줍니다. |
| 같은 핀의 블록이 있는 입력 모듈 | 기본 슬라이더 대신 모듈 모양으로 조작합니다. (`joystick=A8,A9` 이면 Analog Input A8, A9 의 슬라이더는 나타나지 않고 조이스틱이 나타납니다.) |
| I2C / SPI / 1-wire / UART 센서 보드 | 화면에 보드와 핀 활동 LED, 값 슬라이더가 나타납니다. 이 값은 Simulink 의 I2C/SPI 블록으로는 전달되지 않습니다. (TM1637, MAX7219 는 핀 신호를 해석해 표시합니다.) |

## 5. Scope 실시간 확인

- 실행하면 Serial monitor 창 위에 `SCOPES DETECTED IN MODEL: n` 과 Scope 목록이 나타나고, Serial monitor 첫 줄에도 개수가 기록됩니다.
- 목록의 Scope 를 클릭하면 별도 창이 열려 실제 Scope 블록처럼 입력 신호를 실시간으로 그리고 현재 수치(`이름 = 값`)를 표시합니다. (여러 포트/벡터 신호 지원)
- 창의 **Pause / Auto Y / Span / Clear** 로 일시정지, 자동 축, 시간 범위, 지우기를 할 수 있습니다. 시뮬레이션이 끝난 뒤에도 창과 데이터는 남아 있습니다.
- 오른쪽 아래 정보창에는 Scope 별 현재 값이 함께 표시됩니다.

## 6. 모듈 전체 목록

아래 표는 코드의 모듈 카탈로그에서 자동으로 만든 것입니다. `call example` 을 그대로 `Modules` 에 붙여넣으면 됩니다.

### Special devices (own drawing, mouse operated)

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `joystick` | joy, thumbstick, ky023, analogstick, ps2joystick, joystick5pin | `joystick=A8,A9,22` | x, y, sw | drag the stick (spring return, hold=1 keeps it), SW pad = press; options invx=1 invy=1 hold=1 |
| `encoder` | rotaryencoder, ky040, knobencoder | `encoder=2,3,4` | clk, dt, sw | drag the knob or click < > for one detent, SW pad; options detent=18 edge=0.02 |
| `keypad` | keypad4x4, matrixkeypad, keypad3x4, membranekeypad, keyboard | `keypad=22,23,24,25,26,27,28,29` | r1, r2, r3, r4, c1, c2, c3, c4 | hold-click keys; rows driven LOW by Digital Output blocks are read back on the column inputs; option keys=... |
| `dip` | dipswitch | `dip=22,23,24,25` | pins* | click the switches (max 8) |
| `ledbar` | bargraph, ledbargraph, led10, barled | `ledbar=22,23,24,25,26,27,28,29,30,31` | pins* | up to 16 pins |
| `traffic` | trafficlight | `traffic=D2,D3,D4` | r, y, g | red / yellow / green lamps |
| `motor2` | l298n, l293d, tb6612, drv8833, dualmotor, motordriver | `l298n=5,6,7,10,8,9` | ena, in1, in2, enb, in3, in4 | speed = ena*(in1-in2), enable pins optional |
| `a4988` | drv8825, easydriver, stepstick, stepperdriver | `a4988=D2,D3,D4` | step, dir, en | counts STEP rising edges, DIR high = CW; options spr=200 micro=16 |
| `tm1637` | tm1637display, grove4digit, 4digitdisplay | `tm1637=D2,D3` | clk, dio | decodes the 2-wire protocol (clk, dio) |
| `max7219` | max72xx, matrixspi, dotmatrixspi | `max7219=D2,D3,D4` | din, clk, cs | decodes the 16-bit frames (din, clk, cs) |
| `irremote` | remote, irreceiver, vs1838, tsop1838, irremotecontrol | `irremote=11` | out | click a key: OUT goes LOW for 0.1 s |

### Analog sensors (slider -> Analog Input block)

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `pot` | potentiometer, trimpot, slidepot, pot10k, rotarypot, knob | `pot=A0` | pin | Position slider 0..100 % |
| `ldr` | photoresistor, photocell, lightsensor, ky018, cds | `ldr=A0` | pin | Light slider 0..1000 lux |
| `ntc` | thermistor, ky013, ntc10k | `ntc=A0` | pin | Temp slider -20..100 degC |
| `lm35` | lm35dz | `lm35=A0` | pin | Temp slider 0..150 degC |
| `tmp36` | tmp35, tmp37 | `tmp36=A0` | pin | Temp slider -40..125 degC |
| `soil` | soilmoisture, yl69, fc28, hygrometer | `soil=A0` | pin | Moisture slider 0..100 % |
| `capsoil` | capacitivesoil, soilv12 | `capsoil=A0` | pin | Moisture slider 0..100 % |
| `waterlevel` | waterdepth, waterlevelsensor | `waterlevel=A0` | pin | Level slider 0..100 % |
| `rain` | raindrop, rainsensor, yl83 | `rain=A0` | pin | Wetness slider 0..100 % |
| `sound` | microphone, mic, ky038, ky037, max4466, max9814, soundlevel | `sound=A0` | pin | Level slider 0..100 % |
| `gas` | gassensor, mq | `gas=A0` | pin | Gas slider 0..100 % |
| `flamea` | flame, flamesensor, ky026, irflame | `flamea=A0` | pin | Flame slider 0..100 % |
| `flex` | flexsensor | `flex=A0` | pin | Bend slider 0..90 deg |
| `fsr` | forcesensor, fsr402 | `fsr=A0` | pin | Force slider 0..10 N |
| `pressure` | mpx5700, pressuresensor, mpx | `pressure=A0` | pin | Pressure slider 0..700 kPa |
| `halla` | analoghall, ky024, 49e, hallsensor | `halla=A0` | pin | Field slider -100..100 mT |
| `acs712` | currentsensor, acs711 | `acs712=A0` | pin | Current slider -5..5 A |
| `voltsensor` | fz0430, voltagesensor | `voltsensor=A0` | pin | Input slider 0..25 V |
| `tds` | tdsmeter | `tds=A0` | pin | TDS slider 0..1000 ppm |
| `ph` | ph4502c, phsensor, phmeter | `ph=A0` | pin | pH slider 0..14 pH |
| `turbidity` | turbiditysensor | `turbidity=A0` | pin | Turbidity slider 0..3000 NTU |
| `uv` | uvsensor, guva, guvas12sd, ml8511 | `uv=A0` | pin | UV index slider 0..11 idx |
| `adxl335` | gy61, analogaccel, accel3 | `adxl335=A0,A1,A2` | x, y, z | X slider -3..3 g; Y slider -3..3 g; Z slider -3..3 g |
| `mq2` | mq-2 | `mq2=A0` | pin | Gas slider 0..100 % |
| `mq3` | mq-3 | `mq3=A0` | pin | Gas slider 0..100 % |
| `mq4` | mq-4 | `mq4=A0` | pin | Gas slider 0..100 % |
| `mq5` | mq-5 | `mq5=A0` | pin | Gas slider 0..100 % |
| `mq6` | mq-6 | `mq6=A0` | pin | Gas slider 0..100 % |
| `mq7` | mq-7 | `mq7=A0` | pin | Gas slider 0..100 % |
| `mq8` | mq-8 | `mq8=A0` | pin | Gas slider 0..100 % |
| `mq9` | mq-9 | `mq9=A0` | pin | Gas slider 0..100 % |
| `mq135` | mq-135 | `mq135=A0` | pin | Gas slider 0..100 % |

### Analog signal generators (time varying -> Analog Input block)

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `siggen` | signalgenerator, functiongenerator, wavegen, sinegenerator, generator | `siggen=A0` | pin | Freq slider 0.1..50 Hz; Amp slider 0..5 Vpp |
| `squaregen` | squarewave, pulsegenerator | `squaregen=A0` | pin | Freq slider 0.1..50 Hz; Amp slider 0..5 Vpp |
| `trigen` | trianglewave, sawtooth | `trigen=A0` | pin | Freq slider 0.1..50 Hz; Amp slider 0..5 Vpp |
| `pulsesensor` | heartbeat, heartrate, pulse | `pulsesensor=A0` | pin | BPM slider 40..200 bpm |
| `ad8232` | ecg | `ad8232=A0` | pin | BPM slider 40..200 bpm |

### Digital sensors and switches (-> Digital Input block)

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `button` | pushbutton, tact, pb, key, ky004, btn | `button=D2` | pin | PRESSED: hold the mouse button; idle level follows the Input Pullup setting |
| `switch` | toggle, slideswitch, rocker, latch | `switch=D2` | pin | ON: click toggles; idle level follows the Input Pullup setting |
| `tilt` | tiltswitch, ky020, sw520d | `tilt=D2` | pin | TILTED: click toggles; idle level follows the Input Pullup setting |
| `reed` | reedswitch, ky025, ky021, magnetswitch | `reed=D2` | pin | MAGNET: click toggles; idle level follows the Input Pullup setting |
| `halld` | hallswitch, ky003, a3144, hall | `halld=D2` | pin | MAGNET: click toggles; idle level 1 |
| `pir` | hcsr501, motion, pirsensor | `pir=D2` | pin | MOTION: click = pulse; idle level 0 |
| `irprox` | fc51, irobstacle, obstacle, irsensor | `irprox=D2` | pin | OBSTACLE: click toggles; idle level 1 |
| `line` | linetracker, tcrt5000, linesensor, irline | `line=D2` | pin | BLACK: click toggles; idle level 0 |
| `flamed` | flamedigital, flamedo | `flamed=D2` | pin | FIRE: click toggles; idle level 1 |
| `soundd` | clap, soundswitch, ky038do | `soundd=D2` | pin | SOUND: click = pulse; idle level 0 |
| `touch` | ttp223, touchsensor, captouch, ky036 | `touch=D2` | pin | TOUCHED: hold the mouse button; idle level 0 |
| `vibration` | sw420, shock, knock, ky002, vibe | `vibration=D2` | pin | VIBRATION: click = pulse; idle level 0 |
| `limit` | limitswitch, microswitch, endstop | `limit=D2` | pin | HIT: hold the mouse button; idle level follows the Input Pullup setting |
| `door` | doorsensor, magneticcontact | `door=D2` | pin | CLOSED: click toggles; idle level follows the Input Pullup setting |
| `float` | floatswitch | `float=D2` | pin | FLOATING: click toggles; idle level follows the Input Pullup setting |
| `raindig` | raindigital | `raindig=D2` | pin | WET: click toggles; idle level 1 |
| `soildig` | soildigital | `soildig=D2` | pin | WET: click toggles; idle level 1 |
| `slot` | photointerrupter, lm393slot, speedsensor, ky010 | `slot=D2` | pin | BLOCKED: click toggles; idle level 0 |
| `smoke` | smokedigital | `smoke=D2` | pin | SMOKE: click toggles; idle level 1 |
| `bumper` | collision, crash | `bumper=D2` | pin | HIT: hold the mouse button; idle level follows the Input Pullup setting |

### Actuators and loads (Digital Output / PWM block -> animation)

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `fan` | coolingfan, fan5v, fan12v, dcfan | `fan=D2` | pin | animation: fan |
| `pump` | waterpump, pump5v, peristaltic | `pump=D2` | pin | animation: pump |
| `solenoid` | solenoidvalve, electromagnet, doorlock, lock | `solenoid=D2` | pin | animation: solenoid |
| `vibmotor` | vibrationmotor, haptic | `vibmotor=D2` | pin | animation: vib |
| `laser` | laserdiode, ky008 | `laser=D2` | pin | animation: laser |
| `bulb` | lamp, incandescent, lightbulb, spotlight | `bulb=D2` | pin | animation: bulb |
| `heater` | heatpad, heatingelement, hotplate | `heater=D2` | pin | animation: heater |
| `siren` | alarm, horn, hooter | `siren=D2` | pin | animation: siren |
| `ledir` | irled, infrared | `ledir=D2` | pin | animation: led |
| `leduv` | uvled | `leduv=D2` | pin | animation: led |
| `ledpower` | highpowerled, powerled, led1w, led3w | `ledpower=D2` | pin | animation: led |

### Sensor boards, displays and communication modules

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `dht11` | dht22, dht21, dht, am2302, am2301 | `dht11=D2` | data | Temp slider -20..60 degC; Humidity slider 0..100 %RH |
| `ds18b20` | onewiretemp, ds18x20 | `ds18b20=D2` | data | Temp slider -55..125 degC |
| `bmp280` | bmp180, bmp085, bme280, bme680, bmp388, bmx280 | `bmp280=D2,D3` | sda, scl | Temp slider -40..85 degC; Pressure slider 300..1100 hPa; Altitude slider -500..9000 m |
| `mpu6050` | mpu6500, mpu9250, mpu9255, gy521, gy9250, lsm6ds3, icm20948, imu, gyro | `mpu6050=D2,D3,D4` | sda, scl, int | Ax slider -2..2 g; Ay slider -2..2 g; Az slider -2..2 g; Gx slider -250..250 dps; Gy slider -250..250 dps; Gz slider -250..250 dps |
| `adxl345` | adxl, lis3dh, mma8452, accel | `adxl345=D2,D3` | sda, scl | Ax slider -4..4 g; Ay slider -4..4 g; Az slider -4..4 g |
| `hmc5883` | qmc5883, qmc5883l, magnetometer, compass, gy271 | `hmc5883=D2,D3` | sda, scl | Heading slider 0..360 deg |
| `bh1750` | tsl2561, lightlux, gy30, veml7700 | `bh1750=D2,D3` | sda, scl | Light slider 0..65000 lux |
| `vl53l0x` | vl53l1x, tof, laserdistance | `vl53l0x=D2,D3,D4` | sda, scl, xshut | Distance slider 30..2000 mm |
| `mlx90614` | gy906, irthermometer | `mlx90614=D2,D3` | sda, scl | Object slider -70..380 degC; Ambient slider -40..85 degC |
| `max30102` | max30100, pulseoximeter, spo2 | `max30102=D2,D3,D4` | sda, scl, int | HR slider 40..200 bpm; SpO2 slider 70..100 % |
| `sht31` | sht21, sht30, aht10, aht20, htu21d | `sht31=D2,D3` | sda, scl | Temp slider -40..125 degC; Humidity slider 0..100 %RH |
| `ina219` | ina226, powermonitor | `ina219=D2,D3` | sda, scl | Voltage slider 0..26 V; Current slider -3200..3200 mA |
| `ads1115` | ads1015, adc16 | `ads1115=D2,D3,D4` | sda, scl, alert | A0 slider 0..5 V; A1 slider 0..5 V; A2 slider 0..5 V; A3 slider 0..5 V |
| `max6675` | max31855, thermocouple, max31856 | `max6675=D2,D3,D4` | so, cs, sck | Temp slider 0..1024 degC |
| `hx711` | loadcell, scale, weight | `hx711=D2,D3` | dt, sck | Weight slider 0..5000 g |
| `gps` | neo6m, neo7m, gps6mv2, gpsmodule | `gps=D2,D3,D4` | rxd, txd, pps | Latitude slider -90..90 deg; Longitude slider -180..180 deg |
| `tcs34725` | tcs3200, colorsensor, apds9960 | `tcs34725=D2,D3` | sda, scl | Red slider 0..255 ; Green slider 0..255 ; Blue slider 0..255  |
| `oled` | ssd1306, sh1106, oled128x64, oled096 | `oled=D2,D3` | sda, scl | drawn as a board, pin activity LEDs |
| `lcdi2c` | lcd1602i2c, pcf8574lcd, i2clcd, lcd2004i2c | `lcdi2c=D2,D3` | sda, scl | drawn as a board, pin activity LEDs |
| `tft` | st7735, ili9341, st7789, tftdisplay, ili9488 | `tft=D2,D3,D4,D5,D6` | cs, dc, rst, mosi, sck | drawn as a board, pin activity LEDs |
| `nokia5110` | pcd8544 | `nokia5110=D2,D3,D4,D5,D6` | rst, ce, dc, din, clk | drawn as a board, pin activity LEDs |
| `epaper` | eink, waveshareepd | `epaper=D2,D3,D4,D5,D6,D7` | busy, rst, dc, cs, clk, din | drawn as a board, pin activity LEDs |
| `ht16k33` | alphanumeric, led14seg | `ht16k33=D2,D3` | sda, scl | drawn as a board, pin activity LEDs |
| `ws2812` | neopixel, ws2811, sk6812, ledstrip, ledring | `ws2812=D2` | din | drawn as a board, pin activity LEDs |
| `hc05` | hc06, bluetooth, hm10, bluetoothmodule | `hc05=D2,D3,D4,D5` | txd, rxd, state, en | drawn as a board, pin activity LEDs |
| `esp01` | esp8266, esp8266wifi, wifi | `esp01=D2,D3,D4,D5` | tx, rx, en, gpio0 | drawn as a board, pin activity LEDs |
| `esp32` | esp32dev, nodemcu, wemos | `esp32=D2,D3,D4` | tx, rx, en | drawn as a board, pin activity LEDs |
| `nrf24l01` | nrf24, nrf24l01plus, rf24 | `nrf24l01=D2,D3,D4,D5,D6,D7` | ce, csn, sck, mosi, miso, irq | drawn as a board, pin activity LEDs |
| `lora` | sx1278, ra02, rfm95, sx1276 | `lora=D2,D3,D4,D5,D6,D7` | nss, rst, dio0, sck, mosi, miso | drawn as a board, pin activity LEDs |
| `sim800l` | gsm, sim800, gprs, sim900 | `sim800l=D2,D3,D4` | tx, rx, rst | drawn as a board, pin activity LEDs |
| `ethernet` | w5100, w5500, enc28j60, ethernetshield | `ethernet=D2,D3,D4,D5` | cs, sck, mosi, miso | drawn as a board, pin activity LEDs |
| `can` | mcp2515, canbus | `can=D2,D3,D4,D5,D6` | cs, sck, mosi, miso, int | drawn as a board, pin activity LEDs |
| `rs485` | max485, rs485module | `rs485=D2,D3,D4,D5` | ro, re, de, di | drawn as a board, pin activity LEDs |
| `usbserial` | ch340, ft232, cp2102, usbttl | `usbserial=D2,D3` | txd, rxd | drawn as a board, pin activity LEDs |
| `rf433` | rf433tx, rf433rx, rfm, 433mhz, rcswitch | `rf433=D2` | data | drawn as a board, pin activity LEDs |
| `rfid` | rc522, mfrc522, pn532, nfc | `rfid=D2,D3,D4,D5,D6` | sda, sck, mosi, miso, rst | drawn as a board, pin activity LEDs |
| `fingerprint` | r307, as608, fingerprintsensor | `fingerprint=D2,D3` | tx, rx | drawn as a board, pin activity LEDs |
| `ds3231` | ds1307, rtc, pcf8523, clock | `ds3231=D2,D3,D4` | sda, scl, sqw | drawn as a board, pin activity LEDs |
| `sdcard` | sdmodule, microsd, sd | `sdcard=D2,D3,D4,D5` | cs, sck, mosi, miso | drawn as a board, pin activity LEDs |
| `eeprom` | at24c32, at24c256, 24c256 | `eeprom=D2,D3` | sda, scl | drawn as a board, pin activity LEDs |
| `pcf8574` | mcp23017, ioexpander, mcp23008 | `pcf8574=D2,D3` | sda, scl | drawn as a board, pin activity LEDs |
| `pca9685` | servodriver, pwmdriver16 | `pca9685=D2,D3,D4` | sda, scl, oe | drawn as a board, pin activity LEDs |
| `dac` | mcp4725, dac8571, mcp4921 | `dac=D2,D3` | sda, scl | drawn as a board, pin activity LEDs |
| `dfplayer` | dfplayermini, mp3player, mp3module | `dfplayer=D2,D3,D4` | tx, rx, busy | drawn as a board, pin activity LEDs |
| `isd1820` | voicerecorder, recorder | `isd1820=D2,D3,D4` | rec, play, playl | drawn as a board, pin activity LEDs |
| `camera` | ov7670, arducam, ov2640, esp32cam | `camera=D2,D3,D4,D5,D6` | sda, scl, vsync, href, pclk | drawn as a board, pin activity LEDs |
| `ttp229` | touchkeypad, capkeypad | `ttp229=D2,D3` | sdo, scl | drawn as a board, pin activity LEDs |
| `lcdgraphic` | st7920, lcd12864, graphiclcd | `lcdgraphic=D2,D3,D4,D5` | rs, rw, en, rst | drawn as a board, pin activity LEDs |

### Basic modules (same as VirtualArduinoMega v1)

| module | aliases | call example | pin order | note |
|---|---|---|---|---|
| `led` | led5mm | `led=13` | pin, color | v1 module |
| `rgb` | rgbled, ky016, ky009 | `rgb=9,10,11` | r, g, b | v1 module |
| `motor` | dcmotor | `motor=5,6,7` | pwm, in1, in2 | v1 module |
| `stepper` | stepper4, unipolar | `stepper=8,9,10,11` | pins* | v1 module |
| `stepper28` | 28byj48, uln2003, 28byj | `uln2003=8,9,10,11` | pins* | v1 module |
| `buzzer` | piezo, speaker, passivebuzzer, activebuzzer, ky006, ky012, beeper | `buzzer=8` | pin | v1 module |
| `relay` | relaymodule, ssr, solidstaterelay, ky019, relay1 | `relay=7` | pin | v1 module |
| `lcd` | lcd1602, hd44780, lcd16x2 | `lcd=12,11,5,4,3,2` | rs, en, d4, d5, d6, d7 | v1 module |
| `lcd2004` | lcd20x4 | `lcd2004=12,11,5,4,3,2` | rs, en, d4, d5, d6, d7 | v1 module |
| `fnd` | 7segment, sevenseg, segment7, ledsegment | `FND seg=22,23,24,25,26,27,28 dig=30,31,32,33` |  | v1 module |
| `matrix` | ledmatrix, dotmatrix, matrix8x8, rowcol | `MATRIX rows=22,23,24,25,26,27,28,29 cols=30,31,32,33,34,35,36,37` |  | v1 module |
| `sr595` | 74hc595, shiftregister, hc595 | `sr595=2,3,4` | data, clk, latch | v1 module |


---
Generated by src_v2/build_v2.m (sources: src_v2/vam2_*.m)
