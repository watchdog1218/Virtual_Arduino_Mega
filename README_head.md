# VirtualArduinoMega v2

`VirtualArduinoMega_v2.slx` 안의 **Virtual Arduino Mega** 블록을 복사해서, Arduino 블록이 들어 있는 모델에 붙여넣기만 하면
가상 Arduino Mega 2560 보드 화면이 열립니다. (원본 `VirtualArduinoMega.slx` 는 그대로 보존되어 있습니다.)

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

