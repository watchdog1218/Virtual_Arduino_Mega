function varargout = vam2_mod(action,varargin)
% Virtual Arduino Mega 2560 v2 - extra module library: catalog, parser, drawing and behaviour
varargout = {};
switch action
  case 'norm',     varargout{1} = vam2_norm(varargin{1});
  case 'parse',    varargout{1} = vam2_parse(varargin{1},varargin{2});
  case 'size',     [varargout{1},varargout{2}] = vam2_size(varargin{1});
  case 'title',    varargout{1} = vam2_title(varargin{1});
  case 'build',    varargout{1} = vam2_build(varargin{:});
  case 'draw',     vam2_draw(varargin{1},varargin{2});
  case 'step',     vam2_step(varargin{1},varargin{2},varargin{3});
  case 'finalize', vam2_finalize(varargin{1});
  case 'mouse',    vam2_mouse(varargin{:});
  case 'catalog',  varargout{1} = vam2_cat();
  case 'readme',   varargout{1} = vam2_readme();
end
end

% ======================================================================= catalog
% line format:  ID | aliases | family | title | pin roles (positional order) | spec
% families: old (handled by the v1 code), ain, gen, din, load, board, sp (special code)
function L = vam2_lines()
L = {
'LED|led5mm|old|LED|pin,color|';
'RGB|rgbled,ky016,ky009|old|RGB LED|r,g,b|';
'MOTOR|dcmotor|old|DC motor + H-bridge|pwm,in1,in2|';
'STEPPER|stepper4,unipolar|old|Stepper motor (4 coils)|pins*|';
'STEPPER28|28byj48,uln2003,28byj|old|28BYJ-48 stepper (ULN2003)|pins*|STEPPER steps=2048';
'BUZZER|piezo,speaker,passivebuzzer,activebuzzer,ky006,ky012,beeper|old|Buzzer / speaker|pin|';
'RELAY|relaymodule,ssr,solidstaterelay,ky019,relay1|old|Relay module|pin|';
'LCD|lcd1602,hd44780,lcd16x2|old|LCD 16x2 (HD44780)|rs,en,d4,d5,d6,d7|';
'LCD2004|lcd20x4|old|LCD 20x4 (HD44780)|rs,en,d4,d5,d6,d7|LCD rows=4 cols=20';
'FND|7segment,sevenseg,segment7,ledsegment|old|7-segment display||';
'MATRIX|ledmatrix,dotmatrix,matrix8x8,rowcol|old|LED dot matrix||';
'SR595|74hc595,shiftregister,hc595|old|74HC595 + LEDs|data,clk,latch|';
'POT|potentiometer,trimpot,slidepot,pot10k,rotarypot,knob|ain|Potentiometer|pin|Position,%,0,100,50,5*v/100';
'LDR|photoresistor,photocell,lightsensor,ky018,cds|ain|LDR light sensor|pin|Light,lux,0,1000,300,5*v/(v+200)';
'NTC|thermistor,ky013,ntc10k|ain|NTC thermistor 10k|pin|Temp,degC,-20,100,25,50000/(10000+10000*exp(3950*(1/(v+273.15)-1/298.15)))';
'LM35|lm35dz|ain|LM35 temperature sensor|pin|Temp,degC,0,150,25,0.01*v';
'TMP36|tmp35,tmp37|ain|TMP36 temperature sensor|pin|Temp,degC,-40,125,25,0.5+0.01*v';
'SOIL|soilmoisture,yl69,fc28,hygrometer|ain|Soil moisture sensor|pin|Moisture,%,0,100,40,5-3.5*v/100';
'CAPSOIL|capacitivesoil,soilv12|ain|Capacitive soil moisture|pin|Moisture,%,0,100,40,3-1.5*v/100';
'WATERLEVEL|waterdepth,waterlevelsensor|ain|Water level sensor|pin|Level,%,0,100,30,3.3*v/100';
'RAIN|raindrop,rainsensor,yl83|ain|Rain sensor|pin|Wetness,%,0,100,0,5-4*v/100';
'SOUND|microphone,mic,ky038,ky037,max4466,max9814,soundlevel|ain|Sound sensor / microphone|pin|Level,%,0,100,10,0.3+4.4*v/100';
'GAS|gassensor,mq|ain|Gas sensor (generic MQ)|pin|Gas,%,0,100,10,0.4+4.3*v/100';
'FLAMEA|flame,flamesensor,ky026,irflame|ain|Flame sensor (analog)|pin|Flame,%,0,100,0,5-4.5*v/100';
'FLEX|flexsensor|ain|Flex sensor|pin|Bend,deg,0,90,0,1.5+2*v/90';
'FSR|forcesensor,fsr402|ain|Force sensitive resistor|pin|Force,N,0,10,0,5*v/(v+1)';
'PRESSURE|mpx5700,pressuresensor,mpx|ain|Pressure sensor|pin|Pressure,kPa,0,700,100,0.2+4.5*v/700';
'HALLA|analoghall,ky024,49e,hallsensor|ain|Analog hall sensor|pin|Field,mT,-100,100,0,2.5+0.014*v';
'ACS712|currentsensor,acs711|ain|ACS712 current sensor|pin|Current,A,-5,5,0,2.5+0.185*v';
'VOLTSENSOR|fz0430,voltagesensor|ain|Voltage sensor 0-25V|pin|Input,V,0,25,12,v/5';
'TDS|tdsmeter|ain|TDS sensor|pin|TDS,ppm,0,1000,300,v/1000*2.3';
'PH|ph4502c,phsensor,phmeter|ain|pH sensor|pin|pH,pH,0,14,7,2.5-0.18*(v-7)';
'TURBIDITY|turbiditysensor|ain|Turbidity sensor|pin|Turbidity,NTU,0,3000,0,4.2-2*v/3000';
'UV|uvsensor,guva,guvas12sd,ml8511|ain|UV sensor|pin|UV index,idx,0,11,0,0.1*v';
'ADXL335|gy61,analogaccel,accel3|ain|ADXL335 3-axis accelerometer|x,y,z|X,g,-3,3,0,1.65+0.33*v#Y,g,-3,3,0,1.65+0.33*v#Z,g,-3,3,1,1.65+0.33*v';
'SIGGEN|signalgenerator,functiongenerator,wavegen,sinegenerator,generator|gen|Signal generator (sine)|pin|Freq,Hz,0.1,50,1#Amp,Vpp,0,5,4;2.5+c2/2*sin(2*pi*c1*t)';
'SQUAREGEN|squarewave,pulsegenerator|gen|Signal generator (square)|pin|Freq,Hz,0.1,50,1#Amp,Vpp,0,5,4;2.5+c2/2*sign(sin(2*pi*c1*t))';
'TRIGEN|trianglewave,sawtooth|gen|Signal generator (triangle)|pin|Freq,Hz,0.1,50,1#Amp,Vpp,0,5,4;2.5+c2*(abs(2*mod(c1*t,1)-1)-0.5)';
'PULSESENSOR|heartbeat,heartrate,pulse|gen|Pulse (heartbeat) sensor|pin|BPM,bpm,40,200,72;1.6+1.4*max(0,sin(2*pi*ph))^3';
'AD8232|ecg|gen|ECG sensor AD8232|pin|BPM,bpm,40,200,72;1.65+1.2*(0.12*exp(-((ph-0.15)/0.03)^2)+exp(-((ph-0.30)/0.012)^2)-0.15*exp(-((ph-0.28)/0.01)^2)-0.2*exp(-((ph-0.32)/0.01)^2)+0.25*exp(-((ph-0.55)/0.05)^2))';
'BUTTON|pushbutton,tact,pb,key,ky004,btn|din|Push button|pin|hold;pull;PRESSED;released;tact';
'SWITCH|toggle,slideswitch,rocker,latch|din|Toggle switch|pin|toggle;pull;ON;OFF;toggle';
'TILT|tiltswitch,ky020,sw520d|din|Tilt switch|pin|toggle;pull;TILTED;level;board';
'REED|reedswitch,ky025,ky021,magnetswitch|din|Reed switch|pin|toggle;pull;MAGNET;none;board';
'HALLD|hallswitch,ky003,a3144,hall|din|Hall switch|pin|toggle;1;MAGNET;none;board';
'PIR|hcsr501,motion,pirsensor|din|PIR motion sensor|pin|pulse;0;MOTION;idle;pir';
'IRPROX|fc51,irobstacle,obstacle,irsensor|din|IR obstacle sensor|pin|toggle;1;OBSTACLE;clear;board';
'LINE|linetracker,tcrt5000,linesensor,irline|din|Line tracking sensor|pin|toggle;0;BLACK;white;board';
'FLAMED|flamedigital,flamedo|din|Flame sensor (digital)|pin|toggle;1;FIRE;none;board';
'SOUNDD|clap,soundswitch,ky038do|din|Sound sensor (digital)|pin|pulse;0;SOUND;quiet;board';
'TOUCH|ttp223,touchsensor,captouch,ky036|din|Touch sensor|pin|hold;0;TOUCHED;idle;board';
'VIBRATION|sw420,shock,knock,ky002,vibe|din|Vibration sensor|pin|pulse;0;VIBRATION;still;board';
'LIMIT|limitswitch,microswitch,endstop|din|Limit switch|pin|hold;pull;HIT;open;tact';
'DOOR|doorsensor,magneticcontact|din|Door sensor|pin|toggle;pull;CLOSED;open;board';
'FLOAT|floatswitch|din|Float switch|pin|toggle;pull;FLOATING;low;board';
'RAINDIG|raindigital|din|Rain sensor (digital)|pin|toggle;1;WET;dry;board';
'SOILDIG|soildigital|din|Soil sensor (digital)|pin|toggle;1;WET;dry;board';
'SLOT|photointerrupter,lm393slot,speedsensor,ky010|din|Photo interrupter|pin|toggle;0;BLOCKED;clear;board';
'SMOKE|smokedigital|din|Smoke sensor (digital)|pin|toggle;1;SMOKE;clean;board';
'BUMPER|collision,crash|din|Bumper switch|pin|hold;pull;HIT;free;tact';
'FAN|coolingfan,fan5v,fan12v,dcfan|load|Fan|pin|fan;[0.5 0.8 1]';
'PUMP|waterpump,pump5v,peristaltic|load|Water pump|pin|pump;[0.3 0.6 1]';
'SOLENOID|solenoidvalve,electromagnet,doorlock,lock|load|Solenoid / lock|pin|solenoid;[0.9 0.8 0.3]';
'VIBMOTOR|vibrationmotor,haptic|load|Vibration motor|pin|vib;[0.9 0.5 0.9]';
'LASER|laserdiode,ky008|load|Laser diode|pin|laser;[1 0.1 0.1]';
'BULB|lamp,incandescent,lightbulb,spotlight|load|Lamp|pin|bulb;[1 0.85 0.4]';
'HEATER|heatpad,heatingelement,hotplate|load|Heater|pin|heater;[1 0.4 0.1]';
'SIREN|alarm,horn,hooter|load|Siren|pin|siren;[1 0.3 0.3]';
'LEDIR|irled,infrared|load|IR LED|pin|led;[0.8 0.3 1]';
'LEDUV|uvled|load|UV LED|pin|led;[0.6 0.3 1]';
'LEDPOWER|highpowerled,powerled,led1w,led3w|load|High-power LED|pin|led;[1 1 0.9]';
'JOYSTICK|joy,thumbstick,ky023,analogstick,ps2joystick,joystick5pin|sp|Joystick (KY-023, 5 pin)|x,y,sw|';
'ENCODER|rotaryencoder,ky040,knobencoder|sp|Rotary encoder (KY-040)|clk,dt,sw|';
'KEYPAD|keypad4x4,matrixkeypad,keypad3x4,membranekeypad,keyboard|sp|Matrix keypad|r1,r2,r3,r4,c1,c2,c3,c4|';
'DIP|dipswitch|sp|DIP switch|pins*|';
'LEDBAR|bargraph,ledbargraph,led10,barled|sp|LED bar graph|pins*|';
'TRAFFIC|trafficlight|sp|Traffic light|r,y,g|';
'MOTOR2|l298n,l293d,tb6612,drv8833,dualmotor,motordriver|sp|Dual DC motor driver|ena,in1,in2,enb,in3,in4|';
'A4988|drv8825,easydriver,stepstick,stepperdriver|sp|Stepper driver A4988 / DRV8825|step,dir,en|';
'TM1637|tm1637display,grove4digit,4digitdisplay|sp|TM1637 4-digit display|clk,dio|';
'MAX7219|max72xx,matrixspi,dotmatrixspi|sp|MAX7219 8x8 LED matrix|din,clk,cs|';
'IRREMOTE|remote,irreceiver,vs1838,tsop1838,irremotecontrol|sp|IR remote + receiver|out|';
'DHT11|dht22,dht21,dht,am2302,am2301|board|DHT11 / DHT22 temp + humidity|data|[0.2 0.5 0.8];DHT;Temp,degC,-20,60,25#Humidity,%RH,0,100,50';
'DS18B20|onewiretemp,ds18x20|board|DS18B20 temperature|data|[0.15 0.15 0.15];DS18B20;Temp,degC,-55,125,25';
'BMP280|bmp180,bmp085,bme280,bme680,bmp388,bmx280|board|BMP280 / BME280 pressure sensor|sda,scl|[0.5 0.2 0.6];BMP280;Temp,degC,-40,85,25#Pressure,hPa,300,1100,1013#Altitude,m,-500,9000,0';
'MPU6050|mpu6500,mpu9250,mpu9255,gy521,gy9250,lsm6ds3,icm20948,imu,gyro|board|MPU6050 IMU (accel + gyro)|sda,scl,int|[0.2 0.3 0.7];MPU6050;Ax,g,-2,2,0#Ay,g,-2,2,0#Az,g,-2,2,1#Gx,dps,-250,250,0#Gy,dps,-250,250,0#Gz,dps,-250,250,0';
'ADXL345|adxl,lis3dh,mma8452,accel|board|ADXL345 accelerometer (I2C)|sda,scl|[0.1 0.3 0.5];ADXL345;Ax,g,-4,4,0#Ay,g,-4,4,0#Az,g,-4,4,1';
'HMC5883|qmc5883,qmc5883l,magnetometer,compass,gy271|board|HMC5883L / QMC5883L compass|sda,scl|[0.2 0.5 0.3];HMC5883;Heading,deg,0,360,0';
'BH1750|tsl2561,lightlux,gy30,veml7700|board|BH1750 light sensor|sda,scl|[0.1 0.3 0.6];BH1750;Light,lux,0,65000,300';
'VL53L0X|vl53l1x,tof,laserdistance|board|VL53L0X time-of-flight|sda,scl,xshut|[0.1 0.5 0.4];VL53L0X;Distance,mm,30,2000,500';
'MLX90614|gy906,irthermometer|board|MLX90614 IR thermometer|sda,scl|[0.6 0.4 0.1];MLX90614;Object,degC,-70,380,36#Ambient,degC,-40,85,25';
'MAX30102|max30100,pulseoximeter,spo2|board|MAX30102 pulse oximeter|sda,scl,int|[0.7 0.1 0.2];MAX30102;HR,bpm,40,200,72#SpO2,%,70,100,98';
'SHT31|sht21,sht30,aht10,aht20,htu21d|board|SHT31 temp + humidity (I2C)|sda,scl|[0.1 0.5 0.5];SHT31;Temp,degC,-40,125,25#Humidity,%RH,0,100,50';
'INA219|ina226,powermonitor|board|INA219 current monitor|sda,scl|[0.1 0.3 0.7];INA219;Voltage,V,0,26,5#Current,mA,-3200,3200,100';
'ADS1115|ads1015,adc16|board|ADS1115 16-bit ADC|sda,scl,alert|[0.7 0.3 0.1];ADS1115;A0,V,0,5,2.5#A1,V,0,5,2.5#A2,V,0,5,2.5#A3,V,0,5,2.5';
'MAX6675|max31855,thermocouple,max31856|board|MAX6675 thermocouple|so,cs,sck|[0.3 0.3 0.7];MAX6675;Temp,degC,0,1024,25';
'HX711|loadcell,scale,weight|board|HX711 load cell amplifier|dt,sck|[0.1 0.4 0.2];HX711;Weight,g,0,5000,0';
'GPS|neo6m,neo7m,gps6mv2,gpsmodule|board|GPS NEO-6M|rxd,txd,pps|[0.2 0.2 0.5];NEO-6M;Latitude,deg,-90,90,37.5#Longitude,deg,-180,180,127';
'TCS34725|tcs3200,colorsensor,apds9960|board|TCS34725 color sensor|sda,scl|[0.5 0.5 0.1];TCS;Red,,0,255,128#Green,,0,255,128#Blue,,0,255,128';
'OLED|ssd1306,sh1106,oled128x64,oled096|board|OLED 128x64 (I2C / SPI)|sda,scl|[0.1 0.1 0.12];SSD1306';
'LCDI2C|lcd1602i2c,pcf8574lcd,i2clcd,lcd2004i2c|board|LCD with I2C backpack|sda,scl|[0.1 0.3 0.7];PCF8574';
'TFT|st7735,ili9341,st7789,tftdisplay,ili9488|board|TFT display (SPI)|cs,dc,rst,mosi,sck|[0.5 0.1 0.1];ILI9341';
'NOKIA5110|pcd8544|board|Nokia 5110 LCD|rst,ce,dc,din,clk|[0.6 0.1 0.1];PCD8544';
'EPAPER|eink,waveshareepd|board|E-paper display|busy,rst,dc,cs,clk,din|[0.9 0.9 0.9];EPD';
'HT16K33|alphanumeric,led14seg|board|HT16K33 LED driver|sda,scl|[0.1 0.2 0.5];HT16K33';
'WS2812|neopixel,ws2811,sk6812,ledstrip,ledring|board|WS2812 / NeoPixel|din|[0.1 0.1 0.1];WS2812';
'HC05|hc06,bluetooth,hm10,bluetoothmodule|board|HC-05 / HC-06 Bluetooth|txd,rxd,state,en|[0.1 0.2 0.6];HC-05';
'ESP01|esp8266,esp8266wifi,wifi|board|ESP8266 (ESP-01)|tx,rx,en,gpio0|[0.1 0.1 0.1];ESP8266';
'ESP32|esp32dev,nodemcu,wemos|board|ESP32 / NodeMCU|tx,rx,en|[0.1 0.1 0.1];ESP32';
'NRF24L01|nrf24,nrf24l01plus,rf24|board|NRF24L01 radio|ce,csn,sck,mosi,miso,irq|[0.1 0.1 0.1];NRF24L01';
'LORA|sx1278,ra02,rfm95,sx1276|board|LoRa SX1278|nss,rst,dio0,sck,mosi,miso|[0.1 0.1 0.4];SX1278';
'SIM800L|gsm,sim800,gprs,sim900|board|SIM800L GSM|tx,rx,rst|[0.5 0.1 0.1];SIM800L';
'ETHERNET|w5100,w5500,enc28j60,ethernetshield|board|Ethernet module|cs,sck,mosi,miso|[0.1 0.3 0.5];W5500';
'CAN|mcp2515,canbus|board|MCP2515 CAN bus|cs,sck,mosi,miso,int|[0.1 0.3 0.4];MCP2515';
'RS485|max485,rs485module|board|MAX485 RS-485|ro,re,de,di|[0.1 0.4 0.6];MAX485';
'USBSERIAL|ch340,ft232,cp2102,usbttl|board|USB-TTL serial|txd,rxd|[0.1 0.1 0.1];CH340';
'RF433|rf433tx,rf433rx,rfm,433mhz,rcswitch|board|433 MHz RF TX / RX|data|[0.2 0.2 0.2];433MHz';
'RFID|rc522,mfrc522,pn532,nfc|board|RC522 RFID / NFC reader|sda,sck,mosi,miso,rst|[0.1 0.2 0.5];RC522';
'FINGERPRINT|r307,as608,fingerprintsensor|board|Fingerprint sensor|tx,rx|[0.1 0.1 0.1];R307';
'DS3231|ds1307,rtc,pcf8523,clock|board|DS3231 real time clock|sda,scl,sqw|[0.1 0.3 0.7];DS3231';
'SDCARD|sdmodule,microsd,sd|board|SD card module|cs,sck,mosi,miso|[0.1 0.1 0.1];microSD';
'EEPROM|at24c32,at24c256,24c256|board|AT24C EEPROM|sda,scl|[0.1 0.5 0.2];AT24C';
'PCF8574|mcp23017,ioexpander,mcp23008|board|I/O expander|sda,scl|[0.1 0.5 0.2];PCF8574';
'PCA9685|servodriver,pwmdriver16|board|PCA9685 16-ch PWM driver|sda,scl,oe|[0.1 0.3 0.7];PCA9685';
'DAC|mcp4725,dac8571,mcp4921|board|MCP4725 DAC|sda,scl|[0.1 0.3 0.5];MCP4725';
'DFPLAYER|dfplayermini,mp3player,mp3module|board|DFPlayer Mini MP3|tx,rx,busy|[0.1 0.1 0.1];DFPlayer';
'ISD1820|voicerecorder,recorder|board|ISD1820 voice module|rec,play,playl|[0.1 0.5 0.2];ISD1820';
'CAMERA|ov7670,arducam,ov2640,esp32cam|board|Camera module|sda,scl,vsync,href,pclk|[0.1 0.1 0.1];OV7670';
'TTP229|touchkeypad,capkeypad|board|TTP229 touch keypad|sdo,scl|[0.1 0.3 0.5];TTP229';
'LCDGRAPHIC|st7920,lcd12864,graphiclcd|board|Graphic LCD 128x64|rs,rw,en,rst|[0.2 0.5 0.1];ST7920';
};
mq = {'2','LPG / smoke';'3','alcohol';'4','methane';'5','LPG';'6','LPG';'7','CO';'8','hydrogen';'9','CO / flammable';'135','air quality'};
for i = 1:size(mq,1)
  L{end+1,1} = sprintf('MQ%s|mq-%s|ain|MQ-%s gas sensor (%s)|pin|Gas,%%,0,100,10,0.4+4.3*v/100',mq{i,1},mq{i,1},mq{i,1},mq{i,2});
end
end

function C = vam2_cat()
L = vam2_lines();
C = struct('id',{},'alias',{},'key',{},'fam',{},'title',{},'roles',{},'spec',{});
for i = 1:numel(L)
  f = strsplit(L{i},'|','CollapseDelimiters',false);
  if numel(f) < 5, continue; end
  if numel(f) < 6, f{6} = ''; end
  al = {}; if ~isempty(f{2}), al = strsplit(f{2},','); end
  ro = {}; if ~isempty(f{5}), ro = strsplit(f{5},','); end
  ky = [{lower(f{1})} al];
  for j = 1:numel(ky), ky{j} = lower(regexprep(ky{j},'[-_ ]','')); end
  C(end+1) = struct('id',f{1},'alias',{al},'key',{ky},'fam',f{3},'title',f{4},'roles',{ro},'spec',f{6}); %#ok<AGROW>
end
end

function e = vam2_lookup(C,name)
e = []; k = lower(regexprep(name,'[-_ ]',''));
for i = 1:numel(C)
  if any(strcmp(k,C(i).key)), e = C(i); return; end
end
end

% ======================================================================= text normalisation / parsing
function out = vam2_norm(s)
% 'joystick=A8,A9 invy=1'  ->  'JOYSTICK x=62 y=63 invy=1'   (old syntax 'LED pin=13' is kept)
out = '';
s = strtrim(char(s)); if isempty(s), return; end
s = regexprep(s,'\s*=\s*','=');
s = regexprep(s,'\s*,\s*',',');
tok = strsplit(s);
first = tok{1}; rest = tok(2:end);
C = vam2_cat();
e = strfind(first,'=');
if ~isempty(e), nm = first(1:e(1)-1); plist = first(e(1)+1:end); else, nm = first; plist = ''; end
ent = vam2_lookup(C,nm);
extra = '';
if isempty(ent)
  id = upper(regexprep(nm,'[^A-Za-z0-9]','')); roles = {};
else
  id = ent.id; roles = ent.roles;
  if strcmp(ent.fam,'old')
    sp = strtrim(ent.spec);
    if ~isempty(sp), w = strsplit(sp); id = w{1}; extra = strjoin(w(2:end),' '); end
  end
end
if isempty(id), return; end
kvs = {};
if ~isempty(plist)
  vals = strsplit(plist,',','CollapseDelimiters',false);
  for i = 1:numel(vals)
    v = vals{i}; if isempty(v), continue; end
    c = strfind(v,':');
    if ~isempty(c) && c(1) > 1
      kvs{end+1} = [lower(v(1:c(1)-1)) '=' v(c(1)+1:end)]; %#ok<AGROW>
    elseif i <= numel(roles)
      rk = roles{i};
      if rk(end) == '*', kvs{end+1} = [rk(1:end-1) '=' strjoin(vals(i:end),',')]; break; end %#ok<AGROW>
      kvs{end+1} = [rk '=' v]; %#ok<AGROW>
    else
      kvs{end+1} = sprintf('p%d=%s',i,v); %#ok<AGROW>
    end
  end
end
parts = [{id} kvs]; if ~isempty(extra), parts{end+1} = extra; end
parts = [parts rest];
tk = strsplit(strjoin(parts,' '));
skip = {'keys','color','type','label','segpol','digpol','rowpol','colpol','active','wave','mode','name'};
for i = 2:numel(tk)
  q = strfind(tk{i},'='); if isempty(q), continue; end
  key = lower(tk{i}(1:q(1)-1)); val = tk{i}(q(1)+1:end);
  if any(strcmp(key,skip)), tk{i} = [key '=' val]; continue; end
  el = strsplit(val,',','CollapseDelimiters',false);
  for j = 1:numel(el)
    if any(strcmpi(el{j},{'-','nc','x'})), el{j} = 'NaN'; continue; end
    p = vam2_pinnum(el{j});
    if ~isnan(p) && isempty(regexp(el{j},'^\d+$','once')), el{j} = sprintf('%d',p); end
  end
  tk{i} = [key '=' strjoin(el,',')];
end
out = strjoin(tk,' ');
end

function p = vam2_pinnum(el)
% Arduino Mega pin name -> pin number (A0..A15 = 54..69), NaN if it is not a pin name
p = NaN; el = lower(strtrim(el)); el = regexprep(el,'^~','');
if isempty(el), return; end
if all(isstrprop(el,'digit')), p = str2double(el); return; end
tk = regexp(el,'^a(\d+)$','tokens','once'); if ~isempty(tk), p = 54 + str2double(tk{1}); return; end
tk = regexp(el,'^(d|pin)(\d+)$','tokens','once'); if ~isempty(tk), p = str2double(tk{2}); return; end
nm = {'sda','scl','mosi','miso','sck','ss','led_builtin','rx0','tx0','rx1','tx1','rx2','tx2','rx3','tx3'};
nn = [20 21 51 50 52 53 13 0 1 19 18 17 16 15 14];
k = find(strcmp(el,nm),1); if ~isempty(k), p = nn(k); end
end

function s = vam2_pname(p)
if p >= 54, s = sprintf('A%d',p-54); else, s = sprintf('D%d',p); end
end

function v = vam2_kn(kv,key,def)
v = def;
if isfield(kv,key)
  x = kv.(key);
  if isnumeric(x), v = x; elseif ischar(x), v = str2double(strsplit(x,',')); end
end
end

function s = vam2_ks(kv,key,def)
s = def;
if isfield(kv,key), x = kv.(key); if isnumeric(x), s = num2str(x(1)); else, s = x; end, end
end

function c = vam2_lerp(a,b,t)
t = min(1,max(0,t)); c = a + (b - a)*t;
end

function onoff = vam2_vis(tf)
if tf, onoff = 'on'; else, onoff = 'off'; end
end

function v = vam2_lv(S,p,def)
if isnan(p), v = def; else, v = S.lvl(p+1); end
end

function pull = vam2_pullpin(S,p)
pull = true;
if isnan(p), return; end
k = find(S.bkind == 2 & S.bpin == p,1);
if ~isempty(k), pull = logical(S.bmeta{k}.pull); end
end

function m = vam2_parse(type,kv)
C = vam2_cat(); ent = vam2_lookup(C,type);
m = struct('type',upper(type),'fam','board','kv',kv,'title',type,'roles',{{}},'pm',struct(),'pins',[],'pord',[], ...
  'isin',false,'ins',struct('pin',{},'kind',{},'src',{}),'reg',{{}},'hg',[],'out',[],'ch',[],'cv',[],'bp',[],'x0',0,'y0',0, ...
  'col',[0.25 0.28 0.32],'chip','','icon','');
if isempty(ent)
  f = fieldnames(kv); roles = {};
  for j = 1:numel(f)
    x = vam2_kn(kv,f{j},[]);
    if ~isempty(x) && all(~isnan(x)) && all(x >= 0 & x < 70) && ~any(strcmp(f{j},{'init','n','dur','hold'})), roles{end+1} = f{j}; end %#ok<AGROW>
  end
  m.type = 'GENERIC'; m.title = [type ' (generic)']; m.chip = upper(type); m.roles = roles;
  m = vam2_getpins(m,kv,roles); m.bp = vam2_bplist(m);
  return;
end
m.type = ent.id; m.fam = ent.fam; m.title = ent.title; m.roles = ent.roles;
m = vam2_getpins(m,kv,ent.roles);
switch ent.fam
  case 'ain',   m = vam2_p_ain(m,ent,kv);
  case 'gen',   m = vam2_p_gen(m,ent,kv);
  case 'din',   m = vam2_p_din(m,ent,kv);
  case 'load',  m = vam2_p_load(m,ent,kv);
  case 'board', m = vam2_p_board(m,ent,kv);
  case 'sp',    m = vam2_p_sp(m,ent,kv);
  otherwise,    m = [];
end
end

function m = vam2_getpins(m,kv,roles)
pm = struct(); allp = [];
for j = 1:numel(roles)
  rk = roles{j};
  if rk(end) == '*'
    key = rk(1:end-1); x = vam2_kn(kv,key,[]); pm.(key) = x(:)'; allp = [allp x(:)']; %#ok<AGROW>
  else
    x = vam2_kn(kv,rk,NaN); if isempty(x), x = NaN; end
    pm.(rk) = x(1); allp = [allp x(1)]; %#ok<AGROW>
  end
end
allp = allp(~isnan(allp) & allp >= 0 & allp < 70 & allp == round(allp));
m.pm = pm; m.pord = allp; m.pins = unique(allp);
end

function p = vam2_rolepin(m,j)
p = NaN; if j > numel(m.roles), return; end
rk = m.roles{j}; if rk(end) == '*', rk = rk(1:end-1); end
v = m.pm.(rk); if isempty(v), return; end
p = v(1);
if isnan(p) || p < 0 || p > 69 || p ~= round(p), p = NaN; end
end

function bp = vam2_bplist(m)
bp = struct('role',{},'pin',{});
for j = 1:numel(m.roles)
  rk = m.roles{j}; star = rk(end) == '*'; if star, rk = rk(1:end-1); end
  v = m.pm.(rk);
  for q = 1:numel(v)
    if ~isnan(v(q)) && v(q) >= 0 && v(q) < 70 && v(q) == round(v(q))
      if star, nm = sprintf('%s%d',rk,q); else, nm = rk; end
      bp(end+1) = struct('role',nm,'pin',v(q)); %#ok<AGROW>
    end
  end
end
end

function ch = vam2_chlist(str,withfn)
% 'label,unit,lo,hi,def[,expr]#...'
ch = struct('label',{},'unit',{},'lo',{},'hi',{},'def',{},'fn',{});
chs = strsplit(str,'#');
for c = 1:numel(chs)
  if withfn
    tk = regexp(chs{c},'^([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),(.*)$','tokens','once');
    fn = str2func(['@(v) ' tk{6}]);
  else
    tk = regexp(chs{c},'^([^,]*),([^,]*),([^,]*),([^,]*),([^,]*)$','tokens','once');
    fn = [];
  end
  ch(c) = struct('label',tk{1},'unit',tk{2},'lo',str2double(tk{3}),'hi',str2double(tk{4}),'def',str2double(tk{5}),'fn',fn);
end
end

function m = vam2_initvals(m,kv)
ini = vam2_kn(kv,'init',[]);
for c = 1:min(numel(m.ch),numel(ini))
  if ~isnan(ini(c)), m.cv(c) = min(max(ini(c),m.ch(c).lo),m.ch(c).hi); end
end
end

function m = vam2_p_ain(m,ent,kv)
m.ch = vam2_chlist(ent.spec,true); m.cv = [m.ch.def];
m = vam2_initvals(m,kv);
m.out = vam2_ain_counts(m); m.isin = true;
for j = 1:numel(m.ch)
  p = vam2_rolepin(m,j);
  if ~isnan(p), m.ins(end+1) = struct('pin',p,'kind','a','src',j); end
end
end

function out = vam2_ain_counts(m)
out = zeros(1,numel(m.ch));
for c = 1:numel(m.ch)
  v = real(m.ch(c).fn(m.cv(c))); if ~isfinite(v), v = 0; end
  out(c) = round(min(5,max(0,v))/5*1023);
end
end

function m = vam2_p_gen(m,ent,kv)
q = strfind(ent.spec,';');
m.ch = vam2_chlist(ent.spec(1:q(1)-1),false); m.cv = [m.ch.def];
m.gfn = str2func(['@(t,c1,c2,ph) ' ent.spec(q(1)+1:end)]);
m = vam2_initvals(m,kv);
m.isin = true; m.tnow = 0;
[m.out,m.volt] = vam2_gen_eval(m,0);
p = vam2_rolepin(m,1);
if ~isnan(p), m.ins(end+1) = struct('pin',p,'kind','a','src',1); end
end

function [c,v] = vam2_gen_eval(m,t)
c1 = m.cv(1); c2 = 0; if numel(m.cv) > 1, c2 = m.cv(2); end
if strcmp(m.ch(1).unit,'Hz'), ph = mod(t*c1,1); else, ph = mod(t*c1/60,1); end
v = real(m.gfn(t,c1,c2,ph)); if ~isfinite(v), v = 0; end
v = min(5,max(0,v)); c = round(v/5*1023);
end

function m = vam2_p_din(m,ent,kv)
f = strsplit(ent.spec,';','CollapseDelimiters',false);
m.mode = f{1}; if strcmp(f{2},'pull'), m.idle = NaN; else, m.idle = str2double(f{2}); end
m.actlbl = f{3}; m.idlelbl = f{4}; m.icon = f{5};
md = lower(vam2_ks(kv,'mode','')); if any(strcmp(md,{'hold','toggle','pulse'})), m.mode = md; end
a = lower(vam2_ks(kv,'active','')); m.actO = NaN;
if any(strcmp(a,{'low','0'})), m.actO = 0; elseif any(strcmp(a,{'high','1'})), m.actO = 1; end
if strcmp(m.icon,'pir'), dd = 3; else, dd = 0.3; end
d = vam2_kn(kv,'dur',dd); m.dur = d(1); if isnan(m.dur) || m.dur <= 0, m.dur = dd; end
m.act = false; m.until = -1; m.out = 0; m.isin = true;
p = vam2_rolepin(m,1);
if ~isnan(p), m.ins(end+1) = struct('pin',p,'kind','d','src',1); end
end

function lv = vam2_din_level(S,m)
if isnan(m.idle), idle = double(vam2_pullpin(S,vam2_rolepin(m,1))); else, idle = m.idle; end
if ~isnan(m.actO), idle = 1 - m.actO; end
if m.act, lv = 1 - idle; else, lv = idle; end
end

function m = vam2_p_load(m,ent,kv) %#ok<INUSD>
f = strsplit(ent.spec,';');
m.icon = f{1}; m.col = sscanf(regexprep(f{2},'[\[\]]',''),'%f')';
m.ang = 0; m.pin = vam2_rolepin(m,1); m.cx = 0; m.cy = 0;
end

function m = vam2_p_board(m,ent,kv)
f = strsplit(ent.spec,';','CollapseDelimiters',false);
m.col = sscanf(regexprep(f{1},'[\[\]]',''),'%f')'; m.chip = f{2};
m.ch = struct('label',{},'unit',{},'lo',{},'hi',{},'def',{},'fn',{});
if numel(f) >= 3 && ~isempty(f{3}), m.ch = vam2_chlist(f{3},false); end
m.cv = [m.ch.def]; m = vam2_initvals(m,kv);
m.bp = vam2_bplist(m); m.isin = ~isempty(m.ch);
end

function v = vam2_k1(kv,key,def)
x = vam2_kn(kv,key,def); v = def; if ~isempty(x) && ~isnan(x(1)), v = x(1); end
end

function m = vam2_p_sp(m,ent,kv)
switch ent.id
  case 'JOYSTICK'
    m.invx = vam2_k1(kv,'invx',0) > 0; m.invy = vam2_k1(kv,'invy',0) > 0; m.hold = vam2_k1(kv,'hold',0) > 0;
    m.jx = 0; m.jy = 0; m.sw = false; m.isin = true; m.out = [512 512 1]; m.jc = [0 0 7];
    for j = 1:3
      p = vam2_rolepin(m,j);
      if ~isnan(p)
        if j < 3, kd = 'a'; else, kd = 'd'; end
        m.ins(end+1) = struct('pin',p,'kind',kd,'src',j);
      end
    end
  case 'ENCODER'
    m.edge = vam2_k1(kv,'edge',0.02); m.det = vam2_k1(kv,'detent',18);
    m.stt = [1 1]; m.q = zeros(0,2); m.tq = 0; m.cnt = 0; m.acc = 0; m.ang = 0; m.la = NaN; m.sw = false; m.isin = true; m.out = [1 1 1]; m.jc = [0 0];
    for j = 1:3
      p = vam2_rolepin(m,j);
      if ~isnan(p), m.ins(end+1) = struct('pin',p,'kind','d','src',j); end
    end
  case 'KEYPAD'
    nr = 0; nc = 0;
    for r = 1:4, if ~isnan(m.pm.(sprintf('r%d',r))), nr = nr + 1; end, end
    for c = 1:4, if ~isnan(m.pm.(sprintf('c%d',c))), nc = nc + 1; end, end
    if nr == 0, nr = 4; end
    if nc == 0, nc = 4; end
    m.nr = nr; m.nc = nc;
    if nc == 3, dk = '123456789*0#'; else, dk = '123A456B789C*0#D'; end
    ks = vam2_ks(kv,'keys',dk); n = nr*nc;
    if numel(ks) < n, ks = [ks repmat('?',1,n-numel(ks))]; end
    m.keys = reshape(ks(1:n),nc,nr)';
    m.kp = false(nr,nc); m.isin = true; m.out = ones(1,8);
  case 'DIP'
    pl = m.pm.pins; m.n = max(1,min(8,numel(pl))); m.on = false(1,m.n); m.isin = true; m.out = zeros(1,m.n);
    for j = 1:min(numel(pl),m.n)
      if pl(j) >= 0 && pl(j) < 70, m.ins(end+1) = struct('pin',pl(j),'kind','d','src',j); end
    end
  case 'LEDBAR'
    m.n = max(1,min(16,numel(m.pm.pins)));
  case 'TRAFFIC'
  case 'MOTOR2'
    m.angA = 0; m.angB = 0; m.rpsA = 0; m.rpsB = 0;
  case 'A4988'
    m.spr = vam2_k1(kv,'spr',200); m.micro = vam2_k1(kv,'micro',1); m.pos = 0; m.prev = false; m.dirn = 1;
  case 'TM1637'
    m.pclk = true; m.pdio = true; m.cnt = 0; m.cur = zeros(1,8); m.bytes = []; m.ack = false; m.inTx = false;
    m.seg = zeros(1,6); m.auto = true; m.on = true; m.br = 7;
  case 'MAX7219'
    m.rows = zeros(1,8); m.on = false; m.br = 8; m.test = false; m.sh = zeros(1,0); m.pclk = false; m.pcs = true;
  case 'IRREMOTE'
    m.isin = true; m.out = 1; m.until = -1; m.last = '-';
    p = vam2_rolepin(m,1);
    if ~isnan(p), m.ins(end+1) = struct('pin',p,'kind','d','src',1); end
end
end

% ======================================================================= size / title
function [w,h] = vam2_size(m)
if ~isfield(m,'fam'), w = 20; h = 14; return; end
tw = 1.2*numel(m.title) + 6;
switch m.fam
  case 'ain',   w = max(46,tw); h = 9 + 10*numel(m.ch);
  case 'gen',   w = max(46,tw); h = 22 + 10*numel(m.ch);
  case 'din',   w = max(32,tw); h = 33;
  case 'load',  w = max(28,tw); h = 28;
  case 'board', w = max(48,tw); h = 9 + max(4.4*numel(m.bp),16) + 2 + 8*numel(m.ch);
  case 'sp'
    switch m.type
      case 'JOYSTICK', w = max(40,tw); h = 36;
      case 'ENCODER',  w = max(38,tw); h = 38;
      case 'KEYPAD',   w = max(4 + 10*m.nc,tw); h = 14 + 8.5*m.nr;
      case 'DIP',      w = max([32 6+7*m.n tw]); h = 28;
      case 'LEDBAR',   w = max([34 6+3.5*m.n tw]); h = 16;
      case 'TRAFFIC',  w = max(26,tw); h = 40;
      case 'MOTOR2',   w = max(46,tw); h = 28;
      case 'A4988',    w = max(34,tw); h = 28;
      case 'TM1637',   w = max(50,tw); h = 24;
      case 'MAX7219',  w = max(36,tw); h = 40;
      case 'IRREMOTE', w = max(36,tw); h = 44;
      otherwise,       w = 30; h = 20;
    end
  otherwise, w = 30; h = 20;
end
w = min(w,98);
end

function t = vam2_title(m)
if ~isfield(m,'fam'), t = m.type; return; end
t = m.title;
end

function s = vam2_pinstr(m)
s = '';
if ~isfield(m,'pord') || isempty(m.pord), return; end
nm = cell(1,numel(m.pord));
for j = 1:numel(m.pord), nm{j} = vam2_pname(m.pord(j)); end
s = strjoin(nm,',');
if numel(s) > 16, s = [s(1:14) '..']; end
end

% ======================================================================= drawing (build)
function m = vam2_build(S,ax,m,x,y,w,h)
if ~isfield(m,'fam'), return; end
m.x0 = x; m.y0 = y; m.reg = {}; hg = struct();
ps = vam2_pinstr(m);
if ~isempty(ps), text(ax,x+w-1.2,y-2.3,ps,'Color',[0.55 0.8 1],'FontSize',6.5,'HorizontalAlignment','right','Interpreter','none'); end
switch m.fam
  case {'ain','gen'}, [m,hg] = vam2_b_ain(ax,m,x,y,w,h);
  case 'din',         [m,hg] = vam2_b_din(ax,m,x,y,w,h);
  case 'load',        [m,hg] = vam2_b_load(ax,m,x,y,w,h);
  case 'board',       [m,hg] = vam2_b_board(ax,m,x,y,w,h);
  case 'sp',          [m,hg] = vam2_b_sp(ax,m,x,y,w,h);
end
m.hg = hg; m.w = w; m.h = h;
vam2_build_done(S,m);
end

function vam2_build_done(S,m) %#ok<INUSD>
end

function [m,hg] = vam2_b_ain(ax,m,x,y,w,h)
nch = numel(m.ch); hg = struct(); t = 0:15:360;
cx = x + 8; cy = y - 5 - 5*nch;
plot(ax,cx+6*cosd(t),cy+6*sind(t),'Color',[0.6 0.6 0.7],'LineWidth',1);
hg.needle = plot(ax,[cx cx],[cy cy+5],'Color',[1 0.8 0.2],'LineWidth',2);
m.gcx = cx; m.gcy = cy;
x0 = x + 17; x1 = x + w - 4;
hg.lab = gobjects(1,nch); hg.thumb = gobjects(1,nch); m.slx = zeros(nch,2);
for c = 1:nch
  yy = y - 7 - (c-1)*10;
  hg.lab(c) = text(ax,x0,yy,'','Color',[0.9 0.9 0.9],'FontSize',7,'Interpreter','none');
  plot(ax,[x0 x1],[yy-4 yy-4],'Color',[0.45 0.47 0.55],'LineWidth',3);
  hg.thumb(c) = rectangle(ax,'Position',[x0-1 yy-5.8 2 3.6],'FaceColor',[1 0.8 0.2],'EdgeColor',[0.15 0.15 0.15]);
  m.slx(c,:) = [x0 x1];
  m.reg{end+1} = struct('t','slider','b',[x0-2 yy-7.5 x1+2 yy-0.5],'ch',c,'x0',x0,'x1',x1);
end
hg.adc = text(ax,x+1.5,y-h+2.2,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',7,'Interpreter','none');
if strcmp(m.fam,'gen')
  m.trb = [x+3 y-h+5 w-6 9];
  rectangle(ax,'Position',m.trb,'FaceColor',[0.04 0.07 0.05],'EdgeColor',[0.3 0.4 0.35]);
  hg.trace = plot(ax,NaN,NaN,'Color',[0.3 1 0.5],'LineWidth',1);
end
end

function [m,hg] = vam2_b_din(ax,m,x,y,w,h)
hg = struct(); cx = x + w/2; cy = y - 9.5;
switch m.icon
  case 'tact'
    rectangle(ax,'Position',[cx-5 cy-5 10 10],'FaceColor',[0.12 0.12 0.14],'EdgeColor',[0.6 0.6 0.6]);
    hg.cap = rectangle(ax,'Position',[cx-3 cy-3 6 6],'Curvature',[1 1],'FaceColor',[0.8 0.1 0.1],'EdgeColor',[0.3 0.05 0.05]);
  case 'toggle'
    rectangle(ax,'Position',[cx-6 cy-4 12 8],'FaceColor',[0.15 0.15 0.18],'EdgeColor',[0.6 0.6 0.6]);
    hg.lever = plot(ax,[cx cx-3],[cy cy-3],'Color',[0.85 0.85 0.9],'LineWidth',3);
    m.lc = [cx cy];
  case 'pir'
    rectangle(ax,'Position',[cx-8 cy-5 16 10],'FaceColor',[0.1 0.4 0.15],'EdgeColor',[0.6 0.6 0.6]);
    hg.cap = rectangle(ax,'Position',[cx-5 cy-5 10 10],'Curvature',[1 1],'FaceColor',[0.9 0.9 0.9],'EdgeColor',[0.5 0.5 0.5]);
  otherwise
    rectangle(ax,'Position',[cx-8 cy-5 16 10],'FaceColor',[0.10 0.35 0.45],'EdgeColor',[0.6 0.6 0.6]);
    hg.cap = rectangle(ax,'Position',[cx+3 cy-1.5 3 3],'Curvature',[1 1],'FaceColor',[0.2 0.05 0.05],'EdgeColor','none');
end
px = x + 3; pw = w - 6; py = y - h + 6; ph = 12;
hg.pad = rectangle(ax,'Position',[px py pw ph],'Curvature',[0.2 0.2],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.7 0.7 0.75],'LineWidth',1.2);
hg.pt = text(ax,px+pw/2,py+ph/2,'','Color',[1 1 1],'FontSize',8,'FontWeight','bold','HorizontalAlignment','center','Interpreter','none');
hg.lv = text(ax,x+1.5,y-h+2.5,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',7,'Interpreter','none');
m.reg{end+1} = struct('t','pad','b',[px py px+pw py+ph]);
end

function [m,hg] = vam2_b_load(ax,m,x,y,w,h)
hg = struct(); cx = x + w/2; cy = y - 14; c = m.col; t = 0:15:360; m.cx = cx; m.cy = cy;
switch m.icon
  case 'fan'
    plot(ax,cx+8*cosd(t),cy+8*sind(t),'Color',[0.6 0.6 0.65],'LineWidth',1.2);
    hg.bl = gobjects(1,3);
    for j = 1:3, hg.bl(j) = plot(ax,[cx cx+7],[cy cy],'Color',c,'LineWidth',3); end
  case 'pump'
    rectangle(ax,'Position',[cx-7 cy-6 14 12],'Curvature',[0.3 0.3],'FaceColor',[0.15 0.18 0.25],'EdgeColor',[0.6 0.6 0.65]);
    hg.bl = gobjects(1,2);
    for j = 1:2, hg.bl(j) = plot(ax,[cx cx+4],[cy cy],'Color',c,'LineWidth',2.5); end
    hg.drop = plot(ax,cx+[8 10 12],[cy cy cy],'o','MarkerSize',3,'Color',c,'MarkerFaceColor',c,'Visible','off');
  case 'solenoid'
    rectangle(ax,'Position',[cx-9 cy-4 9 8],'FaceColor',[0.55 0.35 0.15],'EdgeColor',[0.8 0.6 0.3]);
    hg.rod = rectangle(ax,'Position',[cx-1 cy-1.5 8 3],'FaceColor',[0.8 0.8 0.85],'EdgeColor',[0.4 0.4 0.4]);
  case 'vib'
    hg.body = rectangle(ax,'Position',[cx-6 cy-6 12 12],'Curvature',[1 1],'FaceColor',[0.25 0.25 0.3],'EdgeColor',c,'LineWidth',2);
    hg.dot = plot(ax,cx+3,cy,'o','MarkerSize',5,'Color',c,'MarkerFaceColor',c);
  case 'laser'
    rectangle(ax,'Position',[cx-9 cy-3 8 6],'FaceColor',[0.2 0.2 0.25],'EdgeColor',[0.6 0.6 0.65]);
    hg.beam = plot(ax,[cx-1 cx+10],[cy cy],'Color',c,'LineWidth',2,'Visible','off');
    hg.dot = plot(ax,cx+10,cy,'o','MarkerSize',5,'Color',c,'MarkerFaceColor',c,'Visible','off');
  case 'bulb'
    hg.glass = rectangle(ax,'Position',[cx-6 cy-4 12 12],'Curvature',[1 1],'FaceColor',c*0.2,'EdgeColor',[0.7 0.7 0.7]);
    rectangle(ax,'Position',[cx-3 cy-9 6 4],'FaceColor',[0.5 0.5 0.55],'EdgeColor',[0.3 0.3 0.3]);
  case 'heater'
    hg.plate = rectangle(ax,'Position',[cx-8 cy-5 16 6],'FaceColor',c*0.2,'EdgeColor',[0.7 0.7 0.7]);
    hg.wav = gobjects(1,3);
    for j = 1:3, hg.wav(j) = plot(ax,cx-5+5*(j-1)+[0 1 -1 0],cy+2+[0 1.5 3 4.5],'Color',c,'LineWidth',1.5,'Visible','off'); end
  case 'siren'
    rectangle(ax,'Position',[cx-8 cy-4 6 8],'FaceColor',[0.2 0.2 0.25],'EdgeColor',[0.6 0.6 0.65]);
    hg.arc = gobjects(1,3); tt = -40:5:40;
    for j = 1:3, hg.arc(j) = plot(ax,cx-2+(2+3*j)*cosd(tt),cy+(2+3*j)*sind(tt),'Color',[0.25 0.25 0.25],'LineWidth',1.6); end
  otherwise
    hg.glass = rectangle(ax,'Position',[cx-5 cy-5 10 10],'Curvature',[1 1],'FaceColor',c*0.2,'EdgeColor',[0.7 0.7 0.7],'LineWidth',1);
end
hg.txt = text(ax,x+w/2,y-h+3,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',7,'HorizontalAlignment','center','Interpreter','none');
end

function [m,hg] = vam2_b_board(ax,m,x,y,w,h) %#ok<INUSD>
hg = struct(); np = numel(m.bp); nm = numel(m.ch);
ph = max(4.4*np,16) + 2;
rectangle(ax,'Position',[x+2 y-6-ph w-4 ph],'Curvature',[0.03 0.03],'FaceColor',m.col,'EdgeColor',[0.8 0.8 0.8]);
chx = x + w - 17;
rectangle(ax,'Position',[chx y-6-ph/2-4 13 8],'FaceColor',[0.05 0.05 0.07],'EdgeColor',[0.4 0.4 0.4]);
text(ax,chx+6.5,y-6-ph/2,m.chip,'Color',[0.85 0.85 0.85],'FontSize',6,'FontWeight','bold','HorizontalAlignment','center','Interpreter','none');
hg.pv = gobjects(1,np); m.psx = zeros(np,2);
if ~isfield(m,'bk') || numel(m.bk) ~= np, m.bk = repmat({'led'},1,np); end
for r = 1:np
  yy = y - 8.5 - (r-1)*4.4;
  rectangle(ax,'Position',[x+3 yy-1 2 2],'FaceColor',[0.85 0.7 0.2],'EdgeColor','none');
  text(ax,x+6.5,yy,sprintf('%s %s',m.bp(r).role,vam2_pname(m.bp(r).pin)),'Color',[1 1 1],'FontSize',6,'Interpreter','none');
  switch m.bk{r}
    case 'tog'
      hg.pv(r) = rectangle(ax,'Position',[x+21 yy-1.5 4 3],'FaceColor',[0.3 0.3 0.35],'EdgeColor',[0.8 0.8 0.8]);
      m.reg{end+1} = struct('t','ptog','b',[x+20 yy-2.2 x+26 yy+2.2],'r',r);
    case 'sld'
      plot(ax,[x+20 x+29],[yy yy],'Color',[0.45 0.47 0.55],'LineWidth',2);
      hg.pv(r) = rectangle(ax,'Position',[x+20 yy-1.5 1.4 3],'FaceColor',[1 0.8 0.2],'EdgeColor',[0.2 0.2 0.2]);
      m.psx(r,:) = [x+20 x+29];
      m.reg{end+1} = struct('t','psld','b',[x+19 yy-2.2 x+30 yy+2.2],'r',r,'x0',x+20,'x1',x+29);
    otherwise
      hg.pv(r) = rectangle(ax,'Position',[x+22 yy-1.2 2.4 2.4],'Curvature',[1 1],'FaceColor',[0.2 0.08 0.08],'EdgeColor',[0.8 0.8 0.8]);
  end
end
hg.mlab = gobjects(1,nm); hg.thumb = gobjects(1,nm); m.slx = zeros(nm,2);
for c = 1:nm
  yy = y - 6 - ph - 3 - (c-1)*8;
  x0 = x + 3; x1 = x + w - 4;
  hg.mlab(c) = text(ax,x0,yy,'','Color',[0.9 0.9 0.9],'FontSize',6.5,'Interpreter','none');
  plot(ax,[x0 x1],[yy-3.6 yy-3.6],'Color',[0.45 0.47 0.55],'LineWidth',2.5);
  hg.thumb(c) = rectangle(ax,'Position',[x0-1 yy-5.2 2 3.2],'FaceColor',[1 0.8 0.2],'EdgeColor',[0.15 0.15 0.15]);
  m.slx(c,:) = [x0 x1];
  m.reg{end+1} = struct('t','slider','b',[x0-1.5 yy-6 x1+1.5 yy-1.5],'ch',c,'x0',x0,'x1',x1);
end
end

function [m,hg] = vam2_b_sp(ax,m,x,y,w,h)
hg = struct();
switch m.type
  case 'JOYSTICK', [m,hg] = vam2_b_joy(ax,m,x,y,w,h);
  case 'ENCODER',  [m,hg] = vam2_b_enc(ax,m,x,y,w,h);
  case 'KEYPAD',   [m,hg] = vam2_b_kp(ax,m,x,y,w,h);
  case 'DIP',      [m,hg] = vam2_b_dip(ax,m,x,y,w,h);
  case 'LEDBAR',   [m,hg] = vam2_b_bar(ax,m,x,y,w,h);
  case 'TRAFFIC',  [m,hg] = vam2_b_tl(ax,m,x,y,w,h);
  case 'MOTOR2',   [m,hg] = vam2_b_m2(ax,m,x,y,w,h);
  case 'A4988',    [m,hg] = vam2_b_a49(ax,m,x,y,w,h);
  case 'TM1637',   [m,hg] = vam2_b_tm(ax,m,x,y,w,h);
  case 'MAX7219',  [m,hg] = vam2_b_mx(ax,m,x,y,w,h);
  case 'IRREMOTE', [m,hg] = vam2_b_ir(ax,m,x,y,w,h);
end
end

function [m,hg] = vam2_b_joy(ax,m,x,y,w,h)
hg = struct(); cx = x + 14; cy = y - 16; R = 7; t = 0:15:360;
rectangle(ax,'Position',[x+2 y-h+8 w-4 h-14],'Curvature',[0.03 0.03],'FaceColor',[0.10 0.25 0.45],'EdgeColor',[0.7 0.7 0.75]);
rectangle(ax,'Position',[cx-9.5 cy-9.5 19 19],'FaceColor',[0.07 0.07 0.09],'EdgeColor',[0.5 0.5 0.55]);
plot(ax,cx+R*cosd(t),cy+R*sind(t),'Color',[0.35 0.35 0.4],'LineStyle',':');
plot(ax,[cx-R cx+R],[cy cy],'Color',[0.25 0.25 0.3]); plot(ax,[cx cx],[cy-R cy+R],'Color',[0.25 0.25 0.3]);
hg.cap = rectangle(ax,'Position',[cx-4 cy-4 8 8],'Curvature',[1 1],'FaceColor',[0.15 0.15 0.18],'EdgeColor',[0.9 0.15 0.15],'LineWidth',2);
hg.dot = plot(ax,cx,cy,'.','Color',[0.9 0.9 0.9],'MarkerSize',8);
hg.sw = rectangle(ax,'Position',[x+25 y-14 12 6],'Curvature',[0.3 0.3],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.8 0.8 0.85]);
text(ax,x+31,y-11,'SW','Color',[1 1 1],'FontSize',7,'FontWeight','bold','HorizontalAlignment','center');
hg.vt = text(ax,x+25,y-17,'','Color',[0.8 0.95 1],'FontName','Consolas','FontSize',7,'VerticalAlignment','top','Interpreter','none');
names = {'GND','5V','VRx','VRy','SW'};
for q = 1:5
  rectangle(ax,'Position',[x+3.5+(q-1)*4 y-h+6 1.6 1.6],'FaceColor',[0.85 0.7 0.2],'EdgeColor','none');
  text(ax,x+4.3+(q-1)*4,y-h+3.6,names{q},'Color',[0.9 0.9 0.9],'FontSize',5,'HorizontalAlignment','center');
end
m.jc = [cx cy R];
m.reg{end+1} = struct('t','joy','b',[cx-10 cy-10 cx+10 cy+10],'cx',cx,'cy',cy,'R',R);
m.reg{end+1} = struct('t','jsw','b',[x+25 y-14 x+37 y-8]);
end

function [m,hg] = vam2_b_enc(ax,m,x,y,w,h)
hg = struct(); cx = x + 13; cy = y - 18; t = 0:15:360; m.jc = [cx cy];
rectangle(ax,'Position',[x+2 y-h+8 w-4 h-14],'Curvature',[0.03 0.03],'FaceColor',[0.10 0.30 0.20],'EdgeColor',[0.7 0.7 0.75]);
plot(ax,cx+9*cosd(t),cy+9*sind(t),'Color',[0.35 0.4 0.4],'LineStyle',':');
hg.kn = rectangle(ax,'Position',[cx-7 cy-7 14 14],'Curvature',[1 1],'FaceColor',[0.18 0.18 0.2],'EdgeColor',[0.8 0.8 0.85],'LineWidth',1.5);
hg.ptr = plot(ax,[cx cx],[cy cy+6],'Color',[1 0.8 0.2],'LineWidth',2.5);
hg.sw = rectangle(ax,'Position',[x+24 y-12 10 6],'Curvature',[0.3 0.3],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.8 0.8 0.85]);
text(ax,x+29,y-9,'SW','Color',[1 1 1],'FontSize',7,'FontWeight','bold','HorizontalAlignment','center');
rectangle(ax,'Position',[x+24 y-19.5 4.6 5],'Curvature',[0.2 0.2],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.8 0.8 0.85]);
rectangle(ax,'Position',[x+29.4 y-19.5 4.6 5],'Curvature',[0.2 0.2],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.8 0.8 0.85]);
text(ax,x+26.3,y-17,'<','Color',[1 1 1],'FontSize',8,'FontWeight','bold','HorizontalAlignment','center');
text(ax,x+31.7,y-17,'>','Color',[1 1 1],'FontSize',8,'FontWeight','bold','HorizontalAlignment','center');
hg.vt = text(ax,x+24,y-22,'','Color',[0.8 0.95 1],'FontName','Consolas','FontSize',6.5,'VerticalAlignment','top','Interpreter','none');
names = {'CLK','DT','SW','+','GND'};
for q = 1:5
  rectangle(ax,'Position',[x+3.5+(q-1)*4 y-h+6 1.6 1.6],'FaceColor',[0.85 0.7 0.2],'EdgeColor','none');
  text(ax,x+4.3+(q-1)*4,y-h+3.6,names{q},'Color',[0.9 0.9 0.9],'FontSize',5,'HorizontalAlignment','center');
end
m.reg{end+1} = struct('t','enc','b',[cx-9 cy-9 cx+9 cy+9],'cx',cx,'cy',cy);
m.reg{end+1} = struct('t','esw','b',[x+24 y-12 x+34 y-6]);
m.reg{end+1} = struct('t','estep','b',[x+24 y-19.5 x+28.6 y-14.5],'dir',-1);
m.reg{end+1} = struct('t','estep','b',[x+29.4 y-19.5 x+34 y-14.5],'dir',1);
end

function [m,hg] = vam2_b_kp(ax,m,x,y,w,h)
hg = struct(); nr = m.nr; nc = m.nc; kw = 8.5; kh = 7;
hg.key = gobjects(nr,nc);
for r = 1:nr
  for c = 1:nc
    kx = x + 3 + (c-1)*10; ky = y - 6 - (r-1)*8.5 - kh;
    hg.key(r,c) = rectangle(ax,'Position',[kx ky kw kh],'Curvature',[0.15 0.15],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.7 0.7 0.75]);
    text(ax,kx+kw/2,ky+kh/2,m.keys(r,c),'Color',[1 1 1],'FontSize',8,'FontWeight','bold','HorizontalAlignment','center','Interpreter','none');
    m.reg{end+1} = struct('t','key','b',[kx ky kx+kw ky+kh],'r',r,'c',c);
  end
end
hg.info = text(ax,x+1.5,y-h+2.5,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',6.5,'Interpreter','none');
end

function [m,hg] = vam2_b_dip(ax,m,x,y,w,h)
hg = struct(); n = m.n; hg.lv = gobjects(1,n); m.dipx = x + 4 + (0:n-1)*7;
rectangle(ax,'Position',[x+2 y-h+9 w-4 13],'FaceColor',[0.1 0.3 0.7],'EdgeColor',[0.7 0.7 0.7]);
for j = 1:n
  sx = m.dipx(j);
  rectangle(ax,'Position',[sx y-h+10 5 11],'FaceColor',[0.9 0.9 0.9],'EdgeColor',[0.3 0.3 0.3]);
  hg.lv(j) = rectangle(ax,'Position',[sx+0.8 y-h+10.8 3.4 5],'FaceColor',[0.15 0.15 0.15],'EdgeColor','none');
  text(ax,sx+2.5,y-h+7,num2str(j),'FontSize',6,'Color',[1 1 1],'HorizontalAlignment','center');
  m.reg{end+1} = struct('t','dip','b',[sx y-h+10 sx+5 y-h+21],'j',j);
end
m.dipy = y - h + 10;
hg.info = text(ax,x+1.5,y-h+2.2,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',6.5,'Interpreter','none');
end

function [m,hg] = vam2_b_bar(ax,m,x,y,w,h) %#ok<INUSD>
hg = struct(); n = m.n; hg.seg = gobjects(1,n);
for j = 1:n
  hg.seg(j) = rectangle(ax,'Position',[x+3+(j-1)*3.5 y-h+4 3 7],'FaceColor',[0.12 0.15 0.12],'EdgeColor','none');
end
end

function [m,hg] = vam2_b_tl(ax,m,x,y,w,h)
hg = struct(); cx = x + w/2; hg.lamp = gobjects(1,3);
rectangle(ax,'Position',[cx-6 y-h+3 12 h-8],'Curvature',[0.2 0.1],'FaceColor',[0.08 0.08 0.1],'EdgeColor',[0.5 0.5 0.55]);
for j = 1:3
  cy = y - 9 - (j-1)*10.5;
  hg.lamp(j) = rectangle(ax,'Position',[cx-4 cy-4 8 8],'Curvature',[1 1],'FaceColor',[0.15 0.15 0.15],'EdgeColor',[0.4 0.4 0.4]);
end
end

function [m,hg] = vam2_b_m2(ax,m,x,y,w,h) %#ok<INUSD>
hg = struct(); hg.bl = gobjects(2,3); hg.tx = gobjects(1,2); m.mc = zeros(2,2);
for k = 1:2
  cx = x + 12 + (k-1)*22; cy = y - 14; m.mc(k,:) = [cx cy];
  rectangle(ax,'Position',[cx-9 cy-9 18 18],'Curvature',[1 1],'FaceColor',[0.15 0.17 0.22],'EdgeColor',[0.6 0.6 0.65]);
  for j = 1:3, hg.bl(k,j) = plot(ax,[cx cx+7],[cy cy],'Color',[0.4 0.9 0.5],'LineWidth',3); end
  text(ax,cx,cy+11.5,char('A'+k-1),'Color',[0.8 0.8 0.85],'FontSize',6,'HorizontalAlignment','center');
  hg.tx(k) = text(ax,cx,y-h+3,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',7,'HorizontalAlignment','center','Interpreter','none');
end
end

function [m,hg] = vam2_b_a49(ax,m,x,y,w,h) %#ok<INUSD>
hg = struct(); cx = x + 11; cy = y - 15; m.jc = [cx cy];
rectangle(ax,'Position',[cx-8 cy-8 16 16],'Curvature',[1 1],'FaceColor',[0.15 0.17 0.22],'EdgeColor',[0.6 0.6 0.65]);
hg.ptr = plot(ax,[cx cx],[cy cy+7],'Color',[1 0.8 0.2],'LineWidth',2.5);
hg.tx = text(ax,x+21,y-8,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',7,'VerticalAlignment','top','Interpreter','none');
end

function [m,hg] = vam2_b_tm(ax,m,x,y,w,h)
hg = struct(); hg.sp = gobjects(4,7); hg.dp = gobjects(1,4);
rectangle(ax,'Position',[x+2 y-h+1.5 w-4 h-8],'FaceColor',[0.03 0.03 0.04],'EdgeColor',[0.5 0.5 0.55]);
for dg = 1:4
  ox = x + 4 + (dg-1)*11; oy = y - h + 3.5;
  P = vam2_segpolys(ox,oy);
  for s = 1:7, hg.sp(dg,s) = patch(ax,'XData',P{s}(:,1),'YData',P{s}(:,2),'FaceColor',[0.2 0.05 0.05],'EdgeColor','none'); end
  hg.dp(dg) = rectangle(ax,'Position',[ox+8.4 oy-0.2 1.6 1.6],'Curvature',[1 1],'FaceColor',[0.2 0.05 0.05],'EdgeColor','none');
end
end

function P = vam2_segpolys(ox,oy)
% polygons of the 7 segments a..g of one digit (width 8, height 13)
t = 1.2; hh = 13; mid = hh/2; w = 8; P = cell(1,7);
hz = @(yc) [ox+1.4 yc; ox+2.4 yc+t/2; ox+w-2.4 yc+t/2; ox+w-1.4 yc; ox+w-2.4 yc-t/2; ox+2.4 yc-t/2];
vt = @(xc,y1,y2) [xc y1; xc+t/2 y1+1; xc+t/2 y2-1; xc y2; xc-t/2 y2-1; xc-t/2 y1+1];
P{1} = hz(oy+hh-0.8); P{2} = vt(ox+w-0.8,oy+mid+0.5,oy+hh-1.6); P{3} = vt(ox+w-0.8,oy+1.6,oy+mid-0.5);
P{4} = hz(oy+0.8);    P{5} = vt(ox+0.8,oy+1.6,oy+mid-0.5);      P{6} = vt(ox+0.8,oy+mid+0.5,oy+hh-1.6);
P{7} = hz(oy+mid);
end

function [m,hg] = vam2_b_mx(ax,m,x,y,w,h)
hg = struct(); hg.dot = gobjects(8,8);
rectangle(ax,'Position',[x+2 y-h+4 w-4 h-9],'FaceColor',[0.08 0.12 0.08],'EdgeColor',[0.5 0.55 0.5]);
for r = 1:8
  for c = 1:8
    cx = x + 5 + (c-1)*3.8; cy = y - 8 - (r-1)*3.8;
    hg.dot(r,c) = rectangle(ax,'Position',[cx-1.4 cy-1.4 2.8 2.8],'Curvature',[1 1],'FaceColor',[0.2 0.05 0.05],'EdgeColor','none');
  end
end
hg.info = text(ax,x+1.5,y-h+1.8,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',6.5,'Interpreter','none');
end

function [m,hg] = vam2_b_ir(ax,m,x,y,w,h)
hg = struct(); ky_ = '123456789*0#'; hg.key = gobjects(1,12);
rectangle(ax,'Position',[x+3 y-h+3 18 h-8],'Curvature',[0.1 0.05],'FaceColor',[0.12 0.12 0.14],'EdgeColor',[0.6 0.6 0.65]);
for q = 1:12
  r = ceil(q/3); c = mod(q-1,3) + 1;
  kx = x + 4.4 + (c-1)*5.6; ky = y - 9 - (r-1)*7.5 - 5.5;
  hg.key(q) = rectangle(ax,'Position',[kx ky 4.6 5.5],'Curvature',[0.2 0.2],'FaceColor',[0.30 0.32 0.38],'EdgeColor',[0.7 0.7 0.75]);
  text(ax,kx+2.3,ky+2.75,ky_(q),'Color',[1 1 1],'FontSize',7,'FontWeight','bold','HorizontalAlignment','center');
  m.reg{end+1} = struct('t','irk','b',[kx ky kx+4.6 ky+5.5],'q',q);
end
rectangle(ax,'Position',[x+25 y-20 8 10],'FaceColor',[0.08 0.08 0.1],'EdgeColor',[0.6 0.6 0.65]);
hg.led = rectangle(ax,'Position',[x+27.8 y-25.2 2.4 2.4],'Curvature',[1 1],'FaceColor',[0.2 0.05 0.05],'EdgeColor','none');
hg.info = text(ax,x+23,y-30,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',6.5,'VerticalAlignment','top','Interpreter','none');
end

% ======================================================================= drawing (update)
function vam2_draw(S,i)
m = S.mods{i};
if ~isfield(m,'fam') || ~isfield(m,'hg') || isempty(m.hg) || ~isstruct(m.hg), return; end
switch m.fam
  case {'ain','gen'}, vam2_d_ain(m);
  case 'din',         vam2_d_din(m);
  case 'load',        vam2_d_load(S,m);
  case 'board',       vam2_d_board(S,m);
  case 'sp',          vam2_d_sp(S,m);
end
end

function vam2_d_ain(m)
hg = m.hg; nch = numel(m.ch);
for c = 1:nch
  ch = m.ch(c); fr = min(1,max(0,(m.cv(c)-ch.lo)/(ch.hi-ch.lo)));
  xt = m.slx(c,1) + fr*(m.slx(c,2) - m.slx(c,1));
  pos = get(hg.thumb(c),'Position'); set(hg.thumb(c),'Position',[xt-1 pos(2) 2 pos(4)]);
  set(hg.lab(c),'String',sprintf('%s = %.4g %s',ch.label,m.cv(c),ch.unit));
end
if strcmp(m.fam,'gen')
  fr = m.volt/5;
else
  ch = m.ch(1); fr = min(1,max(0,(m.cv(1)-ch.lo)/(ch.hi-ch.lo)));
end
a = 225 - 270*fr; set(hg.needle,'XData',[m.gcx m.gcx+5*cosd(a)],'YData',[m.gcy m.gcy+5*sind(a)]);
s = '';
for j = 1:numel(m.ins), s = [s sprintf('%s=%d ',vam2_pname(m.ins(j).pin),round(m.out(m.ins(j).src)))]; end %#ok<AGROW>
if isempty(s)
  s = '(no pin assigned)';
else
  s = ['ADC ' s sprintf('(%.2f V)',m.out(m.ins(1).src)/1023*5)];
end
set(hg.adc,'String',s);
if strcmp(m.fam,'gen') && isfield(hg,'trace')
  if strcmp(m.ch(1).unit,'Hz'), per = 1/max(m.cv(1),1e-3); else, per = 60/max(m.cv(1),1); end
  n = 48; tt = m.tnow - 2*per + (0:n-1)*(2*per/(n-1)); v = zeros(1,n);
  for q = 1:n, [~,v(q)] = vam2_gen_eval(m,tt(q)); end
  xx = linspace(m.trb(1)+0.5,m.trb(1)+m.trb(3)-0.5,n); yy = m.trb(2) + 0.5 + (m.trb(4)-1)*v/5;
  set(hg.trace,'XData',xx,'YData',yy);
end
end

function vam2_d_din(m)
hg = m.hg;
if m.act, set(hg.pad,'FaceColor',[0.12 0.55 0.25]); set(hg.pt,'String',m.actlbl);
else, set(hg.pad,'FaceColor',[0.30 0.32 0.38]); set(hg.pt,'String',m.idlelbl); end
if isfield(hg,'cap')
  switch m.icon
    case 'tact',  if m.act, set(hg.cap,'FaceColor',[0.4 0.02 0.02]); else, set(hg.cap,'FaceColor',[0.8 0.1 0.1]); end
    case 'pir',   if m.act, set(hg.cap,'FaceColor',[1 0.9 0.2]); else, set(hg.cap,'FaceColor',[0.9 0.9 0.9]); end
    otherwise,    if m.act, set(hg.cap,'FaceColor',[0.2 1 0.3]); else, set(hg.cap,'FaceColor',[0.2 0.05 0.05]); end
  end
end
if isfield(hg,'lever')
  if m.act, set(hg.lever,'XData',[m.lc(1) m.lc(1)+3],'YData',[m.lc(2) m.lc(2)+7]);
  else, set(hg.lever,'XData',[m.lc(1) m.lc(1)-3],'YData',[m.lc(2) m.lc(2)-3]); end
end
p = vam2_rolepin(m,1);
if isnan(p), s = '(no pin)'; else
  if m.out(1) > 0.5, lv = 'HIGH'; else, lv = 'LOW'; end
  s = sprintf('%s = %s',vam2_pname(p),lv);
end
set(hg.lv,'String',s);
end

function vam2_d_load(S,m)
hg = m.hg; d = 0; if ~isnan(m.pin), d = S.avg(m.pin+1); end
c = m.col; on = d > 0.02; cx = m.cx; cy = m.cy;
switch m.icon
  case 'fan'
    for j = 1:3, a = m.ang + (j-1)*120; set(hg.bl(j),'XData',[cx cx+7*cosd(a)],'YData',[cy cy+7*sind(a)]); end
  case 'pump'
    for j = 1:2, a = m.ang + (j-1)*180; set(hg.bl(j),'XData',[cx cx+4*cosd(a)],'YData',[cy cy+4*sind(a)]); end
    set(hg.drop,'Visible',vam2_vis(on));
  case 'solenoid'
    sh = 0; if d > 0.5, sh = -4; end
    set(hg.rod,'Position',[cx-1+sh cy-1.5 8 3]);
  case 'vib'
    off = 0; if on, off = 0.7*sin(m.ang*pi/45); end
    set(hg.body,'Position',[cx-6+off cy-6 12 12]);
    set(hg.dot,'XData',cx+off+3*cosd(m.ang),'YData',cy+3*sind(m.ang));
  case 'laser'
    set(hg.beam,'Visible',vam2_vis(on)); set(hg.dot,'Visible',vam2_vis(on));
  case 'bulb'
    set(hg.glass,'FaceColor',vam2_lerp(c*0.2,c,d));
  case 'heater'
    set(hg.plate,'FaceColor',vam2_lerp(c*0.2,c,d));
    for j = 1:3, set(hg.wav(j),'Visible',vam2_vis(on)); end
  case 'siren'
    for j = 1:3
      if on && mod(floor(m.ang/60) + j,3) == 0, set(hg.arc(j),'Color',c); else, set(hg.arc(j),'Color',[0.25 0.25 0.25]); end
    end
  otherwise
    set(hg.glass,'FaceColor',vam2_lerp(c*0.2,c,d));
end
if isnan(m.pin), s = '(no pin)'; else
  if on, st = 'ON '; else, st = 'OFF'; end
  s = sprintf('%s  %s %3.0f%%',vam2_pname(m.pin),st,d*100);
end
set(hg.txt,'String',s);
end

function vam2_d_board(S,m)
hg = m.hg; np = numel(m.bp);
for r = 1:np
  switch m.bk{r}
    case 'tog'
      if m.pv(r) ~= 0, set(hg.pv(r),'FaceColor',[0.2 1 0.3]); else, set(hg.pv(r),'FaceColor',[0.3 0.3 0.35]); end
    case 'sld'
      fr = m.pv(r)/1023; pos = get(hg.pv(r),'Position');
      set(hg.pv(r),'Position',[m.psx(r,1) + fr*(m.psx(r,2)-m.psx(r,1)) - 0.7 pos(2) 1.4 pos(4)]);
    otherwise
      set(hg.pv(r),'FaceColor',vam2_lerp([0.2 0.08 0.08],[1 0.2 0.15],S.avg(m.bp(r).pin+1)));
  end
end
for c = 1:numel(m.ch)
  ch = m.ch(c); fr = min(1,max(0,(m.cv(c)-ch.lo)/(ch.hi-ch.lo)));
  xt = m.slx(c,1) + fr*(m.slx(c,2) - m.slx(c,1));
  pos = get(hg.thumb(c),'Position'); set(hg.thumb(c),'Position',[xt-1 pos(2) 2 pos(4)]);
  set(hg.mlab(c),'String',sprintf('%s = %.4g %s',ch.label,m.cv(c),ch.unit));
end
end

function vam2_d_sp(S,m)
hg = m.hg;
switch m.type
  case 'JOYSTICK'
    cx = m.jc(1); cy = m.jc(2); R = m.jc(3);
    set(hg.cap,'Position',[cx+m.jx*R-4 cy+m.jy*R-4 8 8]); set(hg.dot,'XData',cx+m.jx*R,'YData',cy+m.jy*R);
    if m.sw, set(hg.sw,'FaceColor',[0.12 0.55 0.25]); else, set(hg.sw,'FaceColor',[0.30 0.32 0.38]); end
    set(hg.vt,'String',{sprintf('X %4d',m.out(1)); sprintf('Y %4d',m.out(2)); sprintf('SW %d',m.out(3))});
  case 'ENCODER'
    cx = m.jc(1); cy = m.jc(2); a = 90 - m.ang;
    set(hg.ptr,'XData',[cx cx+6*cosd(a)],'YData',[cy cy+6*sind(a)]);
    if m.sw, set(hg.sw,'FaceColor',[0.12 0.55 0.25]); else, set(hg.sw,'FaceColor',[0.30 0.32 0.38]); end
    set(hg.vt,'String',{sprintf('CLK %d DT %d',m.out(1),m.out(2)); sprintf('SW %d  N %d',m.out(3),m.cnt)});
  case 'KEYPAD'
    for r = 1:m.nr
      for c = 1:m.nc
        if m.kp(r,c), set(hg.key(r,c),'FaceColor',[0.12 0.55 0.25]); else, set(hg.key(r,c),'FaceColor',[0.30 0.32 0.38]); end
      end
    end
    set(hg.info,'String',vam2_kpinfo(m));
  case 'DIP'
    for j = 1:m.n
      if m.on(j), set(hg.lv(j),'Position',[m.dipx(j)+0.8 m.dipy+5.8 3.4 5],'FaceColor',[0.2 0.8 0.3]);
      else, set(hg.lv(j),'Position',[m.dipx(j)+0.8 m.dipy+0.8 3.4 5],'FaceColor',[0.15 0.15 0.15]); end
    end
    set(hg.info,'String',['ON: ' sprintf('%d',double(m.on))]);
  case 'LEDBAR'
    pl = m.pm.pins;
    for j = 1:m.n
      v = 0; if j <= numel(pl) && pl(j) >= 0 && pl(j) < 70, v = S.avg(pl(j)+1); end
      fr = j/m.n; if fr <= 0.6, c = [0.2 1 0.3]; elseif fr <= 0.85, c = [1 0.85 0.1]; else, c = [1 0.2 0.15]; end
      set(hg.seg(j),'FaceColor',vam2_lerp(c*0.15,c,v));
    end
  case 'TRAFFIC'
    ps = [m.pm.r m.pm.y m.pm.g]; cl = [1 0.15 0.1; 1 0.85 0.1; 0.2 1 0.3];
    for j = 1:3
      v = 0; if ~isnan(ps(j)), v = S.avg(ps(j)+1); end
      set(hg.lamp(j),'FaceColor',vam2_lerp(cl(j,:)*0.15,cl(j,:),v));
    end
  case 'MOTOR2'
    for k = 1:2
      if k == 1, ang = m.angA; rps = m.rpsA; else, ang = m.angB; rps = m.rpsB; end
      cx = m.mc(k,1); cy = m.mc(k,2);
      for j = 1:3, a = ang + (j-1)*120; set(hg.bl(k,j),'XData',[cx cx+7*cosd(a)],'YData',[cy cy+7*sind(a)]); end
      set(hg.tx(k),'String',sprintf('%+.1f rps',rps));
    end
  case 'A4988'
    cx = m.jc(1); cy = m.jc(2); ang = m.pos*360/(m.spr*m.micro); a = 90 - ang;
    set(hg.ptr,'XData',[cx cx+7*cosd(a)],'YData',[cy cy+7*sind(a)]);
    if m.dirn > 0, dn = 'CW'; else, dn = 'CCW'; end
    set(hg.tx,'String',{sprintf('pos %d',m.pos); sprintf('%.1f deg',ang); dn});
  case 'TM1637'
    inten = 0.4 + 0.6*m.br/7;
    for dg = 1:4
      b = m.seg(dg);
      for s = 1:7
        if m.on && bitand(b,2^(s-1)) > 0, set(hg.sp(dg,s),'FaceColor',[1 0.15 0.1]*inten); else, set(hg.sp(dg,s),'FaceColor',[0.2 0.05 0.05]); end
      end
      if m.on && bitand(b,128) > 0, set(hg.dp(dg),'FaceColor',[1 0.15 0.1]*inten); else, set(hg.dp(dg),'FaceColor',[0.2 0.05 0.05]); end
    end
  case 'MAX7219'
    for r = 1:8
      for c = 1:8
        on = m.on && bitand(m.rows(r),2^(8-c)) > 0;
        if m.test, on = true; end
        if on, set(hg.dot(r,c),'FaceColor',[1 0.15 0.1]); else, set(hg.dot(r,c),'FaceColor',[0.2 0.05 0.05]); end
      end
    end
    set(hg.info,'String',sprintf('on=%d  intensity=%d',m.on,m.br));
  case 'IRREMOTE'
    if m.out(1) == 0, set(hg.led,'FaceColor',[1 0.2 0.1]); else, set(hg.led,'FaceColor',[0.2 0.05 0.05]); end
    set(hg.info,'String',{['last: ' m.last]; sprintf('OUT=%d',m.out(1))});
end
end

function s = vam2_kpinfo(m)
r = []; c = [];
for q = 1:m.nr, p = m.pm.(sprintf('r%d',q)); if ~isnan(p), r(end+1) = p; end, end %#ok<AGROW>
for q = 1:m.nc, p = m.pm.(sprintf('c%d',q)); if ~isnan(p), c(end+1) = p; end, end %#ok<AGROW>
rn = arrayfun(@vam2_pname,r,'UniformOutput',false); cn = arrayfun(@vam2_pname,c,'UniformOutput',false);
s = ['R:' strjoin(rn,',') '  C:' strjoin(cn,',')];
end

% ======================================================================= behaviour (simulation time)
function vam2_step(S,i,dt)
m = S.mods{i}; if ~isfield(m,'fam'), return; end
t = S.tcur + dt;
switch m.fam
  case 'gen'
    [c,v] = vam2_gen_eval(m,t); m.out(1) = c; m.volt = v; m.tnow = t;
    S.mods{i} = m; vam2_publish(S,i);
  case 'din'
    if m.act && strcmp(m.mode,'pulse') && t >= m.until
      m.act = false; S.mods{i} = m; vam2_apply(S,i,false);
    end
  case 'load'
    d = 0; if ~isnan(m.pin), d = S.lvl(m.pin+1); end
    switch m.icon
      case 'fan', rps = 8;
      case 'pump', rps = 6;
      case 'vib', rps = 12;
      case 'siren', rps = 1;
      otherwise, return;
    end
    m.ang = mod(m.ang + 360*rps*d*dt,360); S.mods{i} = m;
  case 'sp'
    switch m.type
      case 'ENCODER'
        if m.tq > 0, m.tq = m.tq - dt; end
        if m.tq <= 0
          if ~isempty(m.q), m.stt = m.q(1,:); m.q(1,:) = []; m.tq = m.edge; else, m.stt = [1 1]; end
        end
        m.out(1:2) = m.stt; S.mods{i} = m; vam2_publish(S,i);
      case 'KEYPAD'
        m = vam2_kp_eval(S,m); S.mods{i} = m; vam2_publish(S,i);
      case 'MOTOR2'
        dA = vam2_lv(S,m.pm.ena,1)*(vam2_lv(S,m.pm.in1,0) - vam2_lv(S,m.pm.in2,0));
        dB = vam2_lv(S,m.pm.enb,1)*(vam2_lv(S,m.pm.in3,0) - vam2_lv(S,m.pm.in4,0));
        m.rpsA = 10*dA; m.rpsB = 10*dB;
        m.angA = mod(m.angA + 360*m.rpsA*dt,360); m.angB = mod(m.angB + 360*m.rpsB*dt,360); S.mods{i} = m;
      case 'A4988'
        st = vam2_lv(S,m.pm.step,0) > 0.5; dr = vam2_lv(S,m.pm.dir,0) > 0.5;
        dis = ~isnan(m.pm.en) && vam2_lv(S,m.pm.en,0) > 0.5;
        if dr, m.dirn = 1; else, m.dirn = -1; end
        if st && ~m.prev && ~dis, m.pos = m.pos + m.dirn; end
        m.prev = st; S.mods{i} = m;
      case 'TM1637'
        m = vam2_tm_step(S,m); S.mods{i} = m;
      case 'MAX7219'
        m = vam2_mx_step(S,m); S.mods{i} = m;
      case 'IRREMOTE'
        if m.out(1) == 0 && t >= m.until, m.out = 1; S.mods{i} = m; vam2_publish(S,i); end
    end
end
end

function tf = vam2_isdrvlow(S,p)
tf = ~isnan(p) && S.mode(p+1) == 1 && S.lvl(p+1) < 0.5;
end

function m = vam2_kp_eval(S,m)
out = ones(1,8);
for r = 1:m.nr
  pr = m.pm.(sprintf('r%d',r));
  if isnan(pr) || S.mode(pr+1) ~= 3, continue; end
  for c = 1:m.nc
    if m.kp(r,c) && vam2_isdrvlow(S,m.pm.(sprintf('c%d',c))), out(r) = 0; end
  end
end
for c = 1:m.nc
  pc = m.pm.(sprintf('c%d',c));
  if isnan(pc) || S.mode(pc+1) ~= 3, continue; end
  for r = 1:m.nr
    if m.kp(r,c) && vam2_isdrvlow(S,m.pm.(sprintf('r%d',r))), out(4+c) = 0; end
  end
end
m.out = out;
end

function m = vam2_tm_step(S,m)
clk = vam2_lv(S,m.pm.clk,1) > 0.5; dio = vam2_lv(S,m.pm.dio,1) > 0.5;
if clk && m.pclk
  if m.pdio && ~dio
    m.inTx = true; m.cnt = 0; m.cur = zeros(1,8); m.bytes = []; m.ack = false;
  elseif ~m.pdio && dio && m.inTx
    m = vam2_tm_cmd(m); m.inTx = false; m.bytes = [];
  end
elseif clk && ~m.pclk && m.inTx
  if m.ack
    m.ack = false;
  else
    m.cnt = m.cnt + 1; m.cur(m.cnt) = dio;
    if m.cnt == 8, m.bytes(end+1) = sum(m.cur.*2.^(0:7)); m.cnt = 0; m.ack = true; end
  end
end
m.pclk = clk; m.pdio = dio;
end

function m = vam2_tm_cmd(m)
b = m.bytes; if isempty(b), return; end
c = b(1); t = bitand(c,192);
if t == 64
  m.auto = bitand(c,4) == 0;
elseif t == 192
  a = bitand(c,7); dd = b(2:end);
  if m.auto
    for k = 1:numel(dd), if a+k <= 6, m.seg(a+k) = dd(k); end, end
  elseif ~isempty(dd) && a+1 <= 6
    m.seg(a+1) = dd(1);
  end
elseif t == 128
  m.on = bitand(c,8) > 0; m.br = bitand(c,7);
end
end

function m = vam2_mx_step(S,m)
clk = vam2_lv(S,m.pm.clk,0) > 0.5; din = vam2_lv(S,m.pm.din,0) > 0.5; cs = vam2_lv(S,m.pm.cs,1) > 0.5;
nocs = isnan(m.pm.cs);
if (nocs || ~cs) && clk && ~m.pclk
  m.sh(end+1) = din; if numel(m.sh) > 16, m.sh = m.sh(end-15:end); end
end
latch = false;
if nocs, latch = numel(m.sh) >= 16; elseif cs && ~m.pcs, latch = numel(m.sh) >= 16; end
if latch
  a = sum(m.sh(5:8).*[8 4 2 1]); dd = sum(m.sh(9:16).*2.^(7:-1:0));
  if a >= 1 && a <= 8, m.rows(a) = dd;
  elseif a == 10, m.br = dd; elseif a == 12, m.on = dd > 0; elseif a == 15, m.test = dd > 0; end
end
if latch || (~nocs && cs && ~m.pcs), m.sh = zeros(1,0); end
m.pclk = clk; m.pcs = cs;
end

function m = vam2_calc(S,m)
% recompute the values the module puts on the Arduino input pins
switch m.fam
  case 'ain', m.out = vam2_ain_counts(m);
  case 'din', m.out = vam2_din_level(S,m);
  case 'board'
    if isfield(m,'pv'), m.out = m.pv; end
  case 'sp'
    switch m.type
      case 'JOYSTICK'
        x = m.jx; if m.invx, x = -x; end
        yv = m.jy; if m.invy, yv = -yv; end
        idle = double(vam2_pullpin(S,vam2_rolepin(m,3))); sw = idle; if m.sw, sw = 1 - idle; end
        m.out = [round(min(1023,max(0,511.5+511.5*x))) round(min(1023,max(0,511.5+511.5*yv))) sw];
      case 'ENCODER'
        idle = double(vam2_pullpin(S,vam2_rolepin(m,3))); sw = idle; if m.sw, sw = 1 - idle; end
        m.out = [m.stt sw];
      case 'DIP'
        pl = m.pm.pins;
        for j = 1:m.n
          p = NaN; if j <= numel(pl), p = pl(j); end
          idle = double(vam2_pullpin(S,p)); if m.on(j), m.out(j) = 1 - idle; else, m.out(j) = idle; end
        end
      case 'KEYPAD', m = vam2_kp_eval(S,m);
      case 'IRREMOTE', m.out = double(~(m.until > S.tcur));
    end
end
end

function vam2_publish(S,i)
m = S.mods{i};
for j = 1:numel(m.ins)
  p = m.ins(j).pin; v = m.out(m.ins(j).src);
  S.pin_in(p+1) = v;
  if m.ins(j).kind == 'a', S.lvl(p+1) = v/1023; else, S.lvl(p+1) = v; end
end
end

function vam2_apply(S,i,redraw)
m = S.mods{i}; m = vam2_calc(S,m); S.mods{i} = m; vam2_publish(S,i);
if redraw, vam2_draw(S,i); end
end

function vam2_finalize(S)
if ~isempty(S.modpins), S.mode(S.modpins) = 0; end
S.modpins = zeros(1,0); S.pin_in(:) = NaN; S.pin_own(:) = 0;
for i = 1:numel(S.mods)
  m = S.mods{i}; if ~isfield(m,'fam'), continue; end
  switch m.fam
    case 'board'
      np = numel(m.bp); m.bk = repmat({'led'},1,np); m.pv = zeros(1,np);
      for r = 1:np
        p = m.bp(r).pin; md = S.mode(p+1);
        if md == 3
          m.bk{r} = 'tog'; m.pv(r) = double(vam2_pullpin(S,p)); m.ins(end+1) = struct('pin',p,'kind','d','src',r);
        elseif md == 4
          m.bk{r} = 'sld'; m.pv(r) = 512; m.ins(end+1) = struct('pin',p,'kind','a','src',r);
        end
      end
      m.isin = ~isempty(m.ch) || ~isempty(m.ins);
    case 'sp'
      if strcmp(m.type,'KEYPAD')
        for r = 1:m.nr
          p = m.pm.(sprintf('r%d',r));
          if ~isnan(p) && S.mode(p+1) == 3, m.ins(end+1) = struct('pin',p,'kind','d','src',r); end
        end
        for c = 1:m.nc
          p = m.pm.(sprintf('c%d',c));
          if ~isnan(p) && S.mode(p+1) == 3, m.ins(end+1) = struct('pin',p,'kind','d','src',4+c); end
        end
      end
  end
  m = vam2_calc(S,m);
  S.mods{i} = m;
end
anyin = false;
for i = 1:numel(S.mods)
  m = S.mods{i};
  if isfield(m,'isin') && m.isin, anyin = true; end
  if ~isfield(m,'ins') || isempty(m.ins), continue; end
  for j = 1:numel(m.ins)
    p = m.ins(j).pin; S.pin_own(p+1) = i;
    if S.mode(p+1) == 0
      if m.ins(j).kind == 'a', S.mode(p+1) = 4; else, S.mode(p+1) = 3; end
      S.modpins(end+1) = p+1;
    end
  end
  vam2_publish(S,i);
end
S.hasIn = anyin;
end

% ======================================================================= mouse
function vam2_mouse(S,act,xy)
if isempty(S.axi) || ~ishandle(S.axi), return; end
if nargin >= 3 && ~isempty(xy)
  inside = true; x = xy(1); y = xy(2);
else
  fp = get(S.fig,'CurrentPoint'); ap = getpixelposition(S.axi,true);
  inside = fp(1) >= ap(1) && fp(1) <= ap(1)+ap(3) && fp(2) >= ap(2) && fp(2) <= ap(2)+ap(4);
  cp = get(S.axi,'CurrentPoint'); x = cp(1,1); y = cp(1,2);
end
switch act
  case 'down'
    if ~inside, return; end
    for i = 1:numel(S.mods)
      m = S.mods{i};
      if ~isfield(m,'reg') || ~isfield(m,'isin') || ~m.isin, continue; end
      for r = 1:numel(m.reg)
        b = m.reg{r}.b;
        if x >= b(1) && x <= b(3) && y >= b(2) && y <= b(4)
          S.drag = [i r]; vam2_reg_act(S,i,r,x,y,'down'); return;
        end
      end
    end
  case 'move'
    if ~isempty(S.drag), vam2_reg_act(S,S.drag(1),S.drag(2),x,y,'move'); end
  case 'up'
    if ~isempty(S.drag), dg = S.drag; S.drag = []; vam2_reg_act(S,dg(1),dg(2),x,y,'up'); end
end
end

function m = vam2_enc_push(m,dir)
if dir > 0, sq = [0 1; 0 0; 1 0; 1 1]; else, sq = [1 0; 0 0; 0 1; 1 1]; end
m.q = [m.q; sq]; m.cnt = m.cnt + dir;
end

function vam2_reg_act(S,i,r,x,y,ev)
m = S.mods{i}; g = m.reg{r};
switch g.t
  case 'slider'
    if strcmp(ev,'up'), return; end
    fr = min(1,max(0,(x - g.x0)/(g.x1 - g.x0))); ch = m.ch(g.ch);
    m.cv(g.ch) = ch.lo + fr*(ch.hi - ch.lo);
  case 'pad'
    switch m.mode
      case 'hold',   if strcmp(ev,'down'), m.act = true; elseif strcmp(ev,'up'), m.act = false; end
      case 'toggle', if strcmp(ev,'down'), m.act = ~m.act; end
      case 'pulse',  if strcmp(ev,'down'), m.act = true; m.until = S.tcur + m.dur; end
    end
  case 'joy'
    if strcmp(ev,'up')
      if ~m.hold, m.jx = 0; m.jy = 0; end
    else
      jx = (x - g.cx)/g.R; jy = (y - g.cy)/g.R; n = hypot(jx,jy);
      if n > 1, jx = jx/n; jy = jy/n; end
      m.jx = jx; m.jy = jy;
    end
  case {'jsw','esw'}
    m.sw = ~strcmp(ev,'up');
  case 'enc'
    a = atan2d(y - g.cy,x - g.cx);
    if strcmp(ev,'down')
      m.la = a; m.acc = 0;
    elseif strcmp(ev,'move') && ~isnan(m.la)
      dd = mod(a - m.la + 180,360) - 180; m.la = a; m.ang = m.ang - dd; m.acc = m.acc - dd;
      while m.acc >= m.det, m.acc = m.acc - m.det; m = vam2_enc_push(m,1); end
      while m.acc <= -m.det, m.acc = m.acc + m.det; m = vam2_enc_push(m,-1); end
    else
      m.la = NaN; m.acc = 0;
    end
  case 'estep'
    if strcmp(ev,'down'), m = vam2_enc_push(m,g.dir); m.ang = m.ang + g.dir*m.det; end
  case 'key'
    if strcmp(ev,'down'), m.kp(g.r,g.c) = true; elseif strcmp(ev,'up'), m.kp(g.r,g.c) = false; end
  case 'dip'
    if strcmp(ev,'down'), m.on(g.j) = ~m.on(g.j); end
  case 'ptog'
    if strcmp(ev,'down'), m.pv(g.r) = 1 - m.pv(g.r); end
  case 'psld'
    if strcmp(ev,'up'), return; end
    fr = min(1,max(0,(x - g.x0)/(g.x1 - g.x0))); m.pv(g.r) = round(fr*1023);
  case 'irk'
    if strcmp(ev,'down'), kk = '123456789*0#'; m.last = kk(g.q); m.until = S.tcur + 0.1; end
end
S.mods{i} = m; vam2_apply(S,i,true);
end

% ======================================================================= README tables (generated from the catalog)
function L = vam2_readme()
C = vam2_cat(); L = {};
fams = {'sp','Special devices (own drawing, mouse operated)'; 'ain','Analog sensors (slider -> Analog Input block)'; 'gen','Analog signal generators (time varying -> Analog Input block)'; ...
  'din','Digital sensors and switches (-> Digital Input block)'; 'load','Actuators and loads (Digital Output / PWM block -> animation)'; ...
  'board','Sensor boards, displays and communication modules'; 'old','Basic modules (same as VirtualArduinoMega v1)'};
for f = 1:size(fams,1)
  L{end+1} = ['### ' fams{f,2}]; L{end+1} = ''; %#ok<AGROW>
  L{end+1} = '| module | aliases | call example | pin order | note |'; L{end+1} = '|---|---|---|---|---|'; %#ok<AGROW>
  for i = 1:numel(C)
    e = C(i); if ~strcmp(e.fam,fams{f,1}), continue; end
    L{end+1} = sprintf('| `%s` | %s | `%s` | %s | %s |',lower(e.id),strjoin(e.alias,', '),vam2_example(e),strjoin(e.roles,', '),vam2_note(e)); %#ok<AGROW>
  end
  L{end+1} = ''; %#ok<AGROW>
end
end

function s = vam2_example(e)
nm = lower(e.id); r = e.roles; n = numel(r);
ov = struct('LED','led=13','RGB','rgb=9,10,11','MOTOR','motor=5,6,7','STEPPER','stepper=8,9,10,11','STEPPER28','uln2003=8,9,10,11', ...
  'BUZZER','buzzer=8','RELAY','relay=7','LCD','lcd=12,11,5,4,3,2','LCD2004','lcd2004=12,11,5,4,3,2','SR595','sr595=2,3,4', ...
  'FND','FND seg=22,23,24,25,26,27,28 dig=30,31,32,33','MATRIX','MATRIX rows=22,23,24,25,26,27,28,29 cols=30,31,32,33,34,35,36,37', ...
  'JOYSTICK','joystick=A8,A9,22','ENCODER','encoder=2,3,4','KEYPAD','keypad=22,23,24,25,26,27,28,29','DIP','dip=22,23,24,25', ...
  'LEDBAR','ledbar=22,23,24,25,26,27,28,29,30,31','MOTOR2','l298n=5,6,7,10,8,9','IRREMOTE','irremote=11');
if isfield(ov,e.id), s = ov.(e.id); return; end
pins = cell(1,n);
for j = 1:n
  if any(strcmp(e.fam,{'ain','gen'})), pins{j} = sprintf('A%d',j-1); else, pins{j} = sprintf('D%d',j+1); end
end
if n > 0 && r{n}(end) == '*', pins = [pins(1:n-1) {sprintf('D%d',n+1) sprintf('D%d',n+2) sprintf('D%d',n+3)}]; end
s = sprintf('%s=%s',nm,strjoin(pins,','));
end

function s = vam2_note(e)
s = '';
switch e.fam
  case 'ain'
    ch = vam2_chlist(e.spec,true);
    for c = 1:numel(ch), s = [s sprintf('%s slider %g..%g %s; ',ch(c).label,ch(c).lo,ch(c).hi,ch(c).unit)]; end %#ok<AGROW>
  case 'gen'
    q = strfind(e.spec,';'); ch = vam2_chlist(e.spec(1:q(1)-1),false);
    for c = 1:numel(ch), s = [s sprintf('%s slider %g..%g %s; ',ch(c).label,ch(c).lo,ch(c).hi,ch(c).unit)]; end %#ok<AGROW>
  case 'din'
    f = strsplit(e.spec,';','CollapseDelimiters',false);
    md = struct('hold','hold the mouse button','toggle','click toggles','pulse','click = pulse');
    if strcmp(f{2},'pull'), lv = 'idle level follows the Input Pullup setting'; else, lv = sprintf('idle level %s',f{2}); end
    s = sprintf('%s: %s; %s',f{3},md.(f{1}),lv);
  case 'load'
    f = strsplit(e.spec,';'); s = ['animation: ' f{1}];
  case 'board'
    f = strsplit(e.spec,';','CollapseDelimiters',false);
    if numel(f) >= 3 && ~isempty(f{3})
      ch = vam2_chlist(f{3},false);
      for c = 1:numel(ch), s = [s sprintf('%s slider %g..%g %s; ',ch(c).label,ch(c).lo,ch(c).hi,ch(c).unit)]; end %#ok<AGROW>
    else
      s = 'drawn as a board, pin activity LEDs';
    end
  case 'sp'
    nt = struct('JOYSTICK','drag the stick (spring return, hold=1 keeps it), SW pad = press; options invx=1 invy=1 hold=1', ...
      'ENCODER','drag the knob or click < > for one detent, SW pad; options detent=18 edge=0.02', ...
      'KEYPAD','hold-click keys; rows driven LOW by Digital Output blocks are read back on the column inputs; option keys=...', ...
      'DIP','click the switches (max 8)', 'LEDBAR','up to 16 pins', 'TRAFFIC','red / yellow / green lamps', ...
      'MOTOR2','speed = ena*(in1-in2), enable pins optional', 'A4988','counts STEP rising edges, DIR high = CW; options spr=200 micro=16', ...
      'TM1637','decodes the 2-wire protocol (clk, dio)','MAX7219','decodes the 16-bit frames (din, clk, cs)', ...
      'IRREMOTE','click a key: OUT goes LOW for 0.1 s');
    if isfield(nt,e.id), s = nt.(e.id); end
  case 'old'
    s = 'v1 module';
end
s = regexprep(strtrim(s),';$','');
end
