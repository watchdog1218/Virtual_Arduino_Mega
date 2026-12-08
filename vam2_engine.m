function varargout = vam2_engine(action, varargin)
% VIRTUAL ARDUINO MEGA 2560 - simulator engine (self-contained, no script blocks needed in the user model)
varargout = {};
switch action
  case 'start', vam_start(varargin{1});
  case 'stop',  vam_stop(varargin{1});
  case 'get',   varargout{1} = getappdata(0,['VAM2_' varargin{1}]);
  case 'set',   vam_api_set(varargin{:});
  case 'selftest', varargout{1} = vam_selftest();
  case 'selftestgui', varargout{1} = vam_selftest_gui(varargin{1});
  case 'mouse',    vam_api_mouse(varargin{:});
  case 'scope',    varargout{1} = vam_api_scope(varargin{:});
end
end

function p = vam_getp(b,prm,def)
try, p = get_param(b,prm); catch, p = def; end
end

function vam_start(blk)
mdl = bdroot(blk);
old = getappdata(0,['VAM2_' mdl]);
if ~isempty(old) && isa(old,'vam2_S') && isvalid(old), vam_teardown(old); end
S = vam2_S;
S.blk = blk; S.mdl = mdl;
S.cfg = vam_getp(blk,'Modules','');
S.realtime = strcmp(vam_getp(blk,'RealTime','on'),'on');
sp = str2double(vam_getp(blk,'Speed','1')); if isnan(sp) || sp <= 0, sp = 1; end
S.speed = sp;
setappdata(0,['VAM2_' mdl],S);
if ~strcmpi(get_param(mdl,'SimulationMode'),'normal')
  warning('VAM:mode','Virtual Arduino works in Normal simulation mode only.'); return;
end
vam_discover(S);
vam2_scope('discover',S);
vam_parse_modules(S);
vam_build_gui(S);
S.wall0 = tic; S.alive = true;
for k = 1:S.nb
  S.lis{k} = add_exec_event_listener(S.bpath{k},'PostOutputs',@(r,e) vam_evt(S,k,r));
end
for k = 1:S.nsc
  try
    S.lis{end+1} = add_exec_event_listener(S.sc{k}.path,'PostOutputs',@(r,e) vam_scope_evt(S,k,r));
  catch ME
    warning('VAM:scope','cannot attach to scope %s: %s',S.sc{k}.name,ME.message);
  end
end
end

function vam_stop(blk)
S = getappdata(0,['VAM2_' bdroot(blk)]);
if isempty(S) || ~isa(S,'vam2_S') || ~isvalid(S), return; end
S.lis = {}; wasAlive = S.alive; S.alive = false;
if wasAlive && ishandle(S.fig)
  try, vam_refresh(S,true); set(S.fig,'Name',[get(S.fig,'Name') '   [STOPPED]']); catch, end
end
end

function vam_teardown(S)
try, S.alive = false; S.lis = {}; vam2_scope('closeall',S); catch, end
try, if ishandle(S.fig), delete(S.fig); end, catch, end
end

function p = vam_pin(b,prm)
p = NaN;
try, v = get_param(b,prm); catch, return; end
t = regexp(v,'\d+','match');
if ~isempty(t), p = str2double(t{end}); return; end
try, x = slResolve(v,b); if isnumeric(x), p = double(x(1)); end, catch, end
end

function vam_discover(S)
mdl = S.mdl;
try
  r = find_system(mdl,'LookUnderMasks','all','FollowLinks','on','MatchFilter',@Simulink.match.activeVariants,'RegExp','on','ReferenceBlock','^arduino(sensor)?lib/');
catch
  r = find_system(mdl,'LookUnderMasks','all','FollowLinks','on','RegExp','on','ReferenceBlock','^arduino(sensor)?lib/');
end
keep = true(size(r));
for i = 1:numel(r), for j = 1:numel(r), if i ~= j && strncmp(r{i},[r{j} '/'],numel(r{j})+1), keep(i) = false; end, end, end
r = r(keep);
S.nb = 0; S.bpath = {}; S.bkind = zeros(1,0); S.bpin = zeros(1,0); S.bpin2 = zeros(1,0); S.bval = zeros(1,0);
S.bout = zeros(1,0); S.bmeta = {}; S.bvec = {}; S.bprof = zeros(1,0); S.unsupported = {};
for i = 1:numel(r)
  b = r{i};
  if ~strcmp(vam_getp(b,'Commented','off'),'off'), continue; end
  ref = get_param(b,'ReferenceBlock');
  nm = strrep(regexprep(ref,'^arduino(sensor)?lib/',''),newline,' ');
  kind = 0; pin = NaN; pin2 = NaN; meta = struct('name',nm); val = 0;
  switch ref
    case 'arduinolib/Digital Output', kind = 1; pin = vam_pin(b,'pinNumber');
    case 'arduinolib/Digital Input', kind = 2; pin = vam_pin(b,'pinNumber'); meta.pull = strcmp(vam_getp(b,'mode','Default'),'Input Pullup'); val = double(meta.pull);
    case 'arduinolib/Analog Input', kind = 3; pin = vam_pin(b,'pinNumber'); if pin <= 15, pin = 54 + pin; end
    case 'arduinolib/PWM', kind = 4; pin = vam_pin(b,'pinNumber'); meta.freq = str2double(vam_getp(b,'desiredFrequency','490'));
    case 'arduinolib/Standard Servo Write', kind = 5; pin = vam_pin(b,'pinNumber');
    case 'arduinolib/Continuous Servo Write', kind = 6; pin = vam_pin(b,'pinNumber');
    case 'arduinolib/Serial Transmit', kind = 7; meta.port = vam_pin(b,'portNumber'); meta.mode = vam_getp(b,'sendmode','write'); meta.fmt = vam_getp(b,'sendformat','Decimal'); meta.label = vam_getp(b,'label',''); meta.prec = str2double(vam_getp(b,'floatprecision','2'));
    case 'arduinosensorlib/Ultrasonic Sensor', kind = 8; pin = vam_pin(b,'TrigPin'); pin2 = vam_pin(b,'EchoPin'); val = 30;
    otherwise
      ph = get_param(b,'PortHandles');
      if ~isempty(ph.Outport) && isempty(ph.Inport), kind = 9; else, S.unsupported{end+1} = nm; continue; end
  end
  if kind >= 1 && kind <= 8 && kind ~= 7 && (isnan(pin) || pin < 0 || pin > 69), S.unsupported{end+1} = nm; continue; end
  S.nb = S.nb + 1; n = S.nb;
  S.bpath{n} = b; S.bkind(n) = kind; S.bpin(n) = pin; S.bpin2(n) = pin2; S.bval(n) = val; S.bout(n) = 0; S.bmeta{n} = meta; S.bvec{n} = []; S.bprof(n) = 1;
  if kind == 1, S.mode(pin+1) = 1;
  elseif kind == 2, S.mode(pin+1) = 3;
  elseif kind == 3, S.mode(pin+1) = 4;
  elseif kind == 4, S.mode(pin+1) = 2; S.pwmF(pin+1) = meta.freq;
  elseif kind == 5 || kind == 6, S.mode(pin+1) = 5;
  elseif kind == 8, if pin2 <= 69, S.mode(pin+1) = 1; S.mode(pin2+1) = 3; end
  end
end
end

function vam_evt(S,k,r)
if ~S.alive, return; end
t = r.CurrentTime;
if t > S.tcur, vam_commit(S,t); end
p = S.bpin(k);
switch S.bkind(k)
  case 1
    S.lvl(p+1) = double(r.InputPort(1).Data(1) ~= 0);
  case 4
    S.lvl(p+1) = min(1,max(0,double(r.InputPort(1).Data(1))/255));
  case {5,6}
    S.bout(k) = double(r.InputPort(1).Data(1));
  case 7
    vam_serial(S,k,r);
  case 2
    v = S.bval(k) ~= 0; q = S.pin_in(p+1); if ~isnan(q), v = q ~= 0; end
    r.OutputPort(1).Data = v; S.lvl(p+1) = double(v);
  case 3
    c = S.bval(k); q = S.pin_in(p+1); if ~isnan(q), c = q; end
    r.OutputPort(1).Data = cast(round(c),r.OutputPort(1).Datatype); S.lvl(p+1) = c/1023;
  case 8
    cm = S.bval(k); if S.noise, cm = cm + 0.3*randn; end
    cm = min(max(cm,2),400); S.bout(k) = cm;
    r.OutputPort(1).Data = cast(cm/100,r.OutputPort(1).Datatype);
    S.flash(p+1) = t; if S.bpin2(k) <= 69, S.flash(S.bpin2(k)+1) = t; end
  case 9
    vam_gen(S,k,r);
end
end

function vam_gen(S,k,r)
np = min(r.NumOutputPorts,3);
if isempty(S.bvec{k})
  v = cell(1,np);
  for j = 1:np
    try, v{j} = zeros(1,numel(r.OutputPort(j).Data)); catch, v{j} = 0; end
  end
  S.bvec{k} = v;
  try, vam_ctl_gen(S,k,r); catch, end
end
for j = 1:np
  try
    d = r.OutputPort(j).Data; cls = r.OutputPort(j).Datatype; v = S.bvec{k}{j};
    if strcmp(cls,'boolean'), x = logical(v); else, x = cast(v,cls); end
    r.OutputPort(j).Data = reshape(x,size(d));
  catch
  end
end
end

function vam_serial(S,k,r)
m = S.bmeta{k}; d = double(r.InputPort(1).Data(:))';
if strcmp(m.mode,'write')
  txt = char(mod(round(d),256));
else
  isint = all(d == round(d)); parts = cell(1,numel(d));
  for i = 1:numel(d)
    if ~isint, parts{i} = sprintf('%.*f',m.prec,d(i));
    else
      switch m.fmt
        case 'Hexadecimal', parts{i} = upper(dec2hex(abs(d(i))));
        case 'Binary', parts{i} = dec2bin(abs(d(i)));
        case 'Octal', parts{i} = dec2base(abs(d(i)),8);
        otherwise, parts{i} = sprintf('%d',d(i));
      end
    end
  end
  txt = strjoin(parts,' ');
  if strcmp(m.mode,'println'), txt = [txt newline]; end
end
if ~isempty(m.label), txt = [m.label txt]; end
S.ser = [S.ser txt];
if numel(S.ser) > 6000, S.ser = S.ser(end-5000:end); end
S.serDirty = true; S.txAct = S.tcur;
end

function vam_commit(S,t)
dt = t - S.tcur;
S.acc = S.acc + S.lvl*dt; S.accT = S.accT + dt;
for i = 1:numel(S.mods), vam_mod_step(S,i,dt); end
S.tcur = t;
w = toc(S.wall0);
if w >= S.nextDraw
  vam_refresh(S,false);
  if ~S.alive, return; end
  drawnow limitrate;
  w2 = toc(S.wall0); S.nextDraw = w2 + max(0.05,3*(w2 - w));
  if S.realtime
    lag = t/S.speed - w2;
    if lag > 0.003, pause(min(lag,0.2)); end
  end
end
end

function vam_api_set(mdl,key,varargin)
% vam2_engine('set',model,'US',cm) | ('AI',idx,counts) | ('DI',idx,level)
S = getappdata(0,['VAM2_' mdl]); if isempty(S) || ~isvalid(S), return; end
kmap = struct('US',8,'AI',3,'DI',2); kk = find(S.bkind == kmap.(upper(key)));
if isempty(kk), return; end
if numel(varargin) == 1, idx = 1; val = varargin{1}; else, idx = varargin{1}; val = varargin{2}; end
if idx > numel(kk), return; end
S.bval(kk(idx)) = val;
try, vam_ctl_sync(S,kk(idx)); catch, end
end


function v = vam_f(kv,key,def)
if isfield(kv,key) && isnumeric(kv.(key)), v = kv.(key); else, v = def; end
end

function v = vam_s(kv,key,def)
if isfield(kv,key), v = kv.(key); if isnumeric(v), v = num2str(v); end, else, v = def; end
end

function vam_parse_modules(S)
S.mods = {}; S.claimed = false(1,70);
specs = strtrim(strsplit(strrep(S.cfg,newline,';'),';'));
for i = 1:numel(specs)
  if isempty(specs{i}), continue; end
  m = vam_parse_one(specs{i});
  if ~isempty(m), S.mods{end+1} = m; end
end
for i = 1:numel(S.mods)
  pp = S.mods{i}.pins; pp = pp(~isnan(pp) & pp >= 0 & pp < 70); S.claimed(pp+1) = true;
end
for k = 1:S.nb
  if S.bkind(k) == 5 || S.bkind(k) == 6
    S.mods{end+1} = struct('type','SERVO','kv',struct(),'pins',S.bpin(k),'blk',k,'cont',S.bkind(k) == 6); S.claimed(S.bpin(k)+1) = true;
  elseif S.bkind(k) == 8
    pp = [S.bpin(k) S.bpin2(k)]; pp = pp(pp >= 0 & pp < 70);
    S.mods{end+1} = struct('type','HCSR04','kv',struct(),'pins',pp,'blk',k); S.claimed(pp+1) = true;
  end
end
nled = 0;
for p = find((S.mode == 1 | S.mode == 2) & ~S.claimed)
  if nled >= 20, break; end
  S.mods{end+1} = struct('type','LED','kv',struct(),'pins',p-1,'pin',p-1,'color','r'); nled = nled + 1;
end
vam2_mod('finalize',S);
end

function m = vam_parse_one(s)
s = vam2_mod('norm',s); if isempty(s), m = []; return; end
tok = strsplit(strtrim(s)); m = struct(); m.type = upper(tok{1}); kv = struct();
for i = 2:numel(tok)
  e = strfind(tok{i},'='); if isempty(e), continue; end
  key = lower(tok{i}(1:e(1)-1)); val = tok{i}(e(1)+1:end);
  if ~isvarname(key), continue; end
  num = str2double(strsplit(val,','));
  if all(~isnan(num)), kv.(key) = num; else, kv.(key) = val; end
end
m.kv = kv; m.pins = [];
switch m.type
  case 'FND'
    m.seg = vam_f(kv,'seg',[]); m.dig = vam_f(kv,'dig',[]);
    if isempty(m.seg), m = []; return; end
    m.seg = m.seg(1:min(8,numel(m.seg))); m.ns = numel(m.seg);
    t = lower(vam_s(kv,'type','cc')); sp = lower(vam_s(kv,'segpol','')); dp = lower(vam_s(kv,'digpol',''));
    if isempty(sp), if strcmp(t,'ca'), sp = 'low'; else, sp = 'high'; end, end
    if isempty(dp), if strcmp(t,'ca'), dp = 'high'; else, dp = 'low'; end, end
    m.segHigh = strcmp(sp,'high'); m.digHigh = strcmp(dp,'high');
    m.nd = max(1,numel(m.dig)); m.acc = zeros(m.nd,8); m.br = zeros(m.nd,8); m.T = 0; m.decoded = '';
    m.pins = [m.seg m.dig];
  case 'LED'
    m.pin = vam_f(kv,'pin',NaN); m.color = lower(vam_s(kv,'color','r')); m.pins = m.pin;
  case 'RGB'
    m.rgb = [vam_f(kv,'r',NaN) vam_f(kv,'g',NaN) vam_f(kv,'b',NaN)]; m.ca = strcmp(lower(vam_s(kv,'type','cc')),'ca'); m.pins = m.rgb;
  case 'MOTOR'
    m.pwm = vam_f(kv,'pwm',NaN); m.in1 = vam_f(kv,'in1',NaN); m.in2 = vam_f(kv,'in2',NaN); m.dirp = vam_f(kv,'dir',NaN);
    m.ang = 0; m.rps = 0; m.pins = [m.pwm m.in1 m.in2 m.dirp];
  case 'STEPPER'
    pp = vam_f(kv,'pins',[]); if numel(pp) < 4, m = []; return; end
    m.p4 = pp(1:4); m.spr = vam_f(kv,'steps',200); m.pos = 0; m.idx = 0; m.prev = [0 0 0 0]; m.pins = m.p4;
    m.tbl = [1 0 0 0;1 1 0 0;0 1 0 0;0 1 1 0;0 0 1 0;0 0 1 1;0 0 0 1;1 0 0 1];
  case 'BUZZER'
    m.pin = vam_f(kv,'pin',NaN); m.pins = m.pin; m.cnt = 0; m.T = 0; m.prev = false; m.freq = 0;
  case 'RELAY'
    m.pin = vam_f(kv,'pin',NaN); m.pins = m.pin; m.activeHigh = ~strcmp(lower(vam_s(kv,'active','high')),'low'); m.state = false;
  case 'LCD'
    m.rs = vam_f(kv,'rs',NaN); m.en = vam_f(kv,'en',NaN); m.d = [vam_f(kv,'d4',NaN) vam_f(kv,'d5',NaN) vam_f(kv,'d6',NaN) vam_f(kv,'d7',NaN)];
    m.rows = vam_f(kv,'rows',2); m.cols = vam_f(kv,'cols',16); m.pins = [m.rs m.en m.d];
    if any(isnan(m.pins)), m = []; return; end
    m.pen = false; m.mode8 = true; m.have = false; m.hi = 0; m.ddram = 32*ones(1,128); m.addr = 0; m.inc = true; m.on = true;
  case 'MATRIX'
    m.rows = vam_f(kv,'rows',[]); m.cols = vam_f(kv,'cols',[]);
    if isempty(m.rows) || isempty(m.cols), m = []; return; end
    m.rowHigh = ~strcmp(lower(vam_s(kv,'rowpol','high')),'low'); m.colHigh = strcmp(lower(vam_s(kv,'colpol','low')),'high');
    m.acc = zeros(numel(m.rows),numel(m.cols)); m.br = m.acc; m.T = 0; m.pins = [m.rows m.cols];
  case 'SR595'
    m.data = vam_f(kv,'data',NaN); m.clk = vam_f(kv,'clk',NaN); m.latch = vam_f(kv,'latch',NaN); m.n = vam_f(kv,'n',1);
    m.pins = [m.data m.clk m.latch]; if any(isnan(m.pins)), m = []; return; end
    m.sr = zeros(1,8*m.n); m.q = m.sr; m.pck = false; m.plt = false;
  otherwise
    m = vam2_mod('parse',m.type,kv);
end
end

function vam_mod_step(S,i,dt)
m = S.mods{i}; L = S.lvl;
switch m.type
  case 'FND'
    on = (L(m.seg+1) > 0.5) == m.segHigh;
    if isempty(m.dig), en = true; else, en = (L(m.dig+1) > 0.5) == m.digHigh; end
    m.acc(:,1:m.ns) = m.acc(:,1:m.ns) + (double(en(:))*double(on(:))')*dt; m.T = m.T + dt;
  case 'MOTOR'
    duty = 1; if ~isnan(m.pwm), duty = L(m.pwm+1); end
    if ~isnan(m.dirp), dr = 2*double(L(m.dirp+1) > 0.5) - 1;
    else
      d1 = 0; d2 = 0; if ~isnan(m.in1), d1 = L(m.in1+1) > 0.5; end, if ~isnan(m.in2), d2 = L(m.in2+1) > 0.5; end
      dr = double(d1) - double(d2);
    end
    m.rps = duty*dr*10; m.ang = mod(m.ang + m.rps*360*dt,360);
  case 'STEPPER'
    pat = double(L(m.p4+1) > 0.5);
    if any(pat ~= m.prev)
      m.prev = pat; idx = find(all(m.tbl == pat,2),1);
      if ~isempty(idx)
        if m.idx > 0, m.pos = m.pos + mod(idx - m.idx + 4,8) - 4; end
        m.idx = idx;
      end
    end
  case 'BUZZER'
    on = L(m.pin+1) > 0.5;
    if S.mode(m.pin+1) == 2, m.cnt = m.cnt + double(L(m.pin+1) > 0)*S.pwmF(m.pin+1)*dt;
    elseif on && ~m.prev, m.cnt = m.cnt + 1; end
    m.prev = on; m.T = m.T + dt;
  case 'RELAY'
    m.state = (L(m.pin+1) > 0.5) == m.activeHigh;
  case 'LCD'
    en = L(m.en+1) > 0.5;
    if m.pen && ~en
      nib = sum(double(L(m.d+1) > 0.5).*[1 2 4 8]);
      m = vam_lcd_nib(m,nib,L(m.rs+1) > 0.5);
    end
    m.pen = en;
  case 'MATRIX'
    ro = (L(m.rows+1) > 0.5) == m.rowHigh; co = (L(m.cols+1) > 0.5) == m.colHigh;
    m.acc = m.acc + (double(ro(:))*double(co(:))')*dt; m.T = m.T + dt;
  case 'SR595'
    ck = L(m.clk+1) > 0.5; lt = L(m.latch+1) > 0.5;
    if ck && ~m.pck, m.sr = [double(L(m.data+1) > 0.5) m.sr(1:end-1)]; end
    if lt && ~m.plt, m.q = m.sr; end
    m.pck = ck; m.plt = lt;
  otherwise
    vam2_mod('step',S,i,dt); return;
end
S.mods{i} = m;
end

function m = vam_lcd_nib(m,nib,rs)
if m.mode8
  if rs
    m.mode8 = false;
  else
    if nib == 2, m.mode8 = false; end
    return;
  end
end
if ~m.have, m.hi = nib; m.have = true; return; end
b = m.hi*16 + nib; m.have = false;
m = vam_lcd_byte(m,b,rs);
end

function m = vam_lcd_byte(m,b,rs)
if rs
  m.ddram(mod(m.addr,128)+1) = b;
  if m.inc, m.addr = mod(m.addr+1,128); else, m.addr = mod(m.addr-1,128); end
else
  if b == 1, m.ddram(:) = 32; m.addr = 0; m.inc = true;
  elseif b == 2, m.addr = 0;
  elseif bitand(b,252) == 4, m.inc = bitand(b,2) > 0;
  elseif bitand(b,248) == 8, m.on = bitand(b,4) > 0;
  elseif b >= 128, m.addr = bitand(b,127);
  end
end
end

function rows = vam_lcd_text(m)
if m.rows >= 4, st = [0 64 m.cols 64+m.cols]; else, st = [0 64]; end
rows = cell(1,m.rows);
for r = 1:m.rows
  if r <= numel(st) && m.on
    x = m.ddram(st(r)+(1:m.cols)); x(x < 32 | x > 126) = 63; rows{r} = char(x);
  else
    rows{r} = repmat(' ',1,m.cols);
  end
end
end


function c = vam_lerp(a,b,t)
t = min(1,max(0,t)); c = a + (b-a)*t;
end

function vam_build_gui(S)
bg = [0.10 0.11 0.13]; fg = [0.92 0.92 0.92]; pbg = [0.14 0.15 0.18];
tag = ['VAM2_FIG_' S.mdl];
delete(findall(0,'Type','figure','Tag',tag));
f = figure('Name',['Virtual Arduino Mega 2560  -  ' S.mdl],'NumberTitle','off','MenuBar','none','ToolBar','none','Color',bg,'Tag',tag,'Position',[30 40 1500 880],'CloseRequestFcn',@(~,~) vam_teardown(S));
S.fig = f;
set(f,'WindowButtonDownFcn',@(~,~) vam2_mod('mouse',S,'down'),'WindowButtonMotionFcn',@(~,~) vam2_mod('mouse',S,'move'),'WindowButtonUpFcn',@(~,~) vam2_mod('mouse',S,'up'));
S.ax = axes('Parent',f,'Units','normalized','Position',[0.005 0.47 0.60 0.525],'Color',bg,'XColor','none','YColor','none');
hold(S.ax,'on'); axis(S.ax,'equal'); set(S.ax,'XLim',[-14 108],'YLim',[-10 62]);
S.axm = axes('Parent',f,'Units','normalized','Position',[0.61 0.47 0.385 0.525],'Color',pbg,'XColor','none','YColor','none');
hold(S.axm,'on'); axis(S.axm,'equal');
S.pnl = uipanel(f,'Units','normalized','Position',[0.005 0.005 0.60 0.455],'Title','INPUT DEVICES  (feed the Arduino input blocks)','BackgroundColor',pbg,'ForegroundColor',fg,'SizeChangedFcn',@(~,~) vam_ctl_layout(S));
S.txtSer = uicontrol(f,'Style','edit','Units','normalized','Position',[0.61 0.20 0.385 0.26-0.11*(S.nsc>0)],'Max',100,'Min',0,'Enable','inactive','HorizontalAlignment','left','FontName','Consolas','FontSize',9,'BackgroundColor',[0.02 0.05 0.03],'ForegroundColor',[0.3 1 0.4],'String',{'[ Serial monitor ]'});
S.txtInfo = uicontrol(f,'Style','text','Units','normalized','Position',[0.61 0.005 0.30 0.19],'HorizontalAlignment','left','FontName','Consolas','FontSize',9,'BackgroundColor',bg,'ForegroundColor',fg,'String','');
S.btn = uicontrol(f,'Style','pushbutton','Units','normalized','Position',[0.915 0.12 0.08 0.07],'String','Modules...','Callback',@(~,~) vam_edit_modules(S));
uicontrol(f,'Style','togglebutton','Units','normalized','Position',[0.915 0.04 0.08 0.07],'String','Real-time','Value',double(S.realtime),'Callback',@(h,~) vam_set_rt(S,h.Value));
vam2_scope('gui',S);
vam_draw_board(S); vam_build_modules(S); vam_build_controls(S);
drawnow;
end

function vam_set_rt(S,v)
S.realtime = v > 0;
end

function vam_edit_modules(S)
a = inputdlg({'Modules (separate with ;)   e.g.  joystick=A8,A9 ; led=13 ; pot=A0 ; button=22 ; FND seg=... dig=...   (all names: README.md)'},'Virtual Arduino - modules',[7 110],{S.cfg});
if isempty(a), return; end
S.cfg = strjoin(strtrim(cellstr(a{1})'),' ');
vam_parse_modules(S); vam_build_modules(S); vam_build_controls(S);
try, set_param(S.blk,'Modules',S.cfg); catch, end
end

function vam_draw_board(S)
ax = S.ax; cla(ax); H = struct(); p = 2.54;
rectangle(ax,'Position',[0 0 101.6 53.3],'Curvature',[0.03 0.05],'FaceColor',[0 0.50 0.54],'EdgeColor',[0 0.28 0.31],'LineWidth',2);
rectangle(ax,'Position',[-8 35 18 14],'FaceColor',[0.80 0.80 0.82],'EdgeColor',[0.35 0.35 0.38],'LineWidth',1.5);
text(ax,-3,42,'USB','Color',[0.2 0.2 0.25],'FontSize',8,'FontWeight','bold');
rectangle(ax,'Position',[-6 3 16 12],'FaceColor',[0.07 0.07 0.08],'EdgeColor',[0.3 0.3 0.3]);
text(ax,-3,9,'DC IN','Color',[0.8 0.8 0.8],'FontSize',7);
rectangle(ax,'Position',[34 17 17 17],'FaceColor',[0.07 0.07 0.09],'EdgeColor',[0.3 0.3 0.33]);
text(ax,35.3,25.5,{'ATmega','2560'},'Color',[0.85 0.85 0.85],'FontSize',7,'FontWeight','bold');
rectangle(ax,'Position',[17 25 8 8],'FaceColor',[0.07 0.07 0.09]); text(ax,17.6,29,'16U2','Color',[0.85 0.85 0.85],'FontSize',6);
rectangle(ax,'Position',[26 11 8 3.2],'Curvature',[1 1],'FaceColor',[0.75 0.75 0.78]);
rectangle(ax,'Position',[8 22 5 5],'Curvature',[1 1],'FaceColor',[0.75 0.1 0.1]); text(ax,6.2,19.5,'RESET','Color','w','FontSize',6);
text(ax,62,37,'ARDUINO MEGA 2560','Color',[1 1 1],'FontSize',12,'FontWeight','bold','HorizontalAlignment','center');
text(ax,62,32.5,'VIRTUAL BOARD  (Simulink simulation)','Color',[0.85 1 1],'FontSize',8,'HorizontalAlignment','center');
hd = @(x0,y0,n) rectangle(ax,'Position',[x0-1.4 y0-1.4 (n-1)*p+2.8 2.8],'FaceColor',[0.05 0.05 0.05],'EdgeColor',[0.2 0.2 0.2]);
hd(28.0,50.5,10); hd(54.2,50.5,8); hd(75.2,50.5,8); hd(30.3,2.5,8); hd(51.9,2.5,8); hd(73.5,2.5,8);
rectangle(ax,'Position',[95.4 2.3 5.34 46.1],'FaceColor',[0.05 0.05 0.05],'EdgeColor',[0.2 0.2 0.2]);
px = zeros(1,70); py = zeros(1,70); sd = zeros(1,70);
for d = 0:7, px(d+1) = 54.2 + p*(7-d); py(d+1) = 50.5; sd(d+1) = 1; end
for d = 8:13, px(d+1) = 28.0 + p*(17-d); py(d+1) = 50.5; sd(d+1) = 1; end
for d = 14:21, px(d+1) = 75.2 + p*(d-14); py(d+1) = 50.5; sd(d+1) = 1; end
for d = 22:53, r = floor((d-22)/2); c = mod(d-22,2); px(d+1) = 96.8 + p*c; py(d+1) = 44.4 - p*r; sd(d+1) = 2 + c; end
for a = 0:7, px(55+a) = 51.9 + p*a; py(55+a) = 2.5; sd(55+a) = -1; end
for a = 8:15, px(55+a) = 73.5 + p*(a-8); py(55+a) = 2.5; sd(55+a) = -1; end
pwm = [2:13 44:46]; lc = [0.93 0.93 0.93];
for q = 1:70
  if q <= 54, lab = num2str(q-1); if any(pwm == q-1), lab = ['~' lab]; end, else, lab = ['A' num2str(q-55)]; end
  switch sd(q)
    case 1, text(ax,px(q),52.6,lab,'Rotation',90,'FontSize',5.5,'Color',lc,'HorizontalAlignment','left','VerticalAlignment','middle');
    case -1, text(ax,px(q),0.4,lab,'Rotation',90,'FontSize',5.5,'Color',lc,'HorizontalAlignment','right','VerticalAlignment','middle');
    case 2, text(ax,px(q)-1.9,py(q),lab,'FontSize',5.5,'Color',lc,'HorizontalAlignment','right');
    case 3, text(ax,px(q)+1.9,py(q),lab,'FontSize',5.5,'Color',lc,'HorizontalAlignment','left');
  end
end
sl = {'SCL','SDA','AREF','GND'}; sx = 28.0 + p*(0:3);
for i = 1:4, text(ax,sx(i),52.6,sl{i},'Rotation',90,'FontSize',5.5,'Color',[0.7 0.9 0.9],'HorizontalAlignment','left','VerticalAlignment','middle'); end
pl = {'NC','IOREF','RST','3V3','5V','GND','GND','VIN'}; pxx = 30.3 + p*(0:7);
for i = 1:8, text(ax,pxx(i),0.4,pl{i},'Rotation',90,'FontSize',5.5,'Color',[0.7 0.9 0.9],'HorizontalAlignment','right','VerticalAlignment','middle'); end
scatter(ax,[sx pxx 96.8 99.34 96.8 99.34],[50.5*ones(1,4) 2.5*ones(1,8) 47 47 3.7 3.7],26,[0.55 0.55 0.5],'filled');
text(ax,94.8,47,'5V','FontSize',5.5,'Color',[0.7 0.9 0.9],'HorizontalAlignment','right'); text(ax,94.8,3.7,'GND','FontSize',5.5,'Color',[0.7 0.9 0.9],'HorizontalAlignment','right');
H.sc = scatter(ax,px,py,44,repmat([0.80 0.72 0.35],70,1),'filled','MarkerEdgeColor',[0.15 0.15 0.15],'LineWidth',0.6);
lx = [17 21 25 29]; ln = {'TX','RX','L','ON'}; H.led = gobjects(1,4);
for i = 1:4
  H.led(i) = rectangle(ax,'Position',[lx(i)-1 45.2 2 2],'Curvature',[1 1],'FaceColor',[0.25 0.2 0.05],'EdgeColor',[0.8 0.8 0.8],'LineWidth',0.5);
  text(ax,lx(i),43.6,ln{i},'FontSize',5.5,'Color',[1 1 1],'HorizontalAlignment','center');
end
set(H.led(4),'FaceColor',[0.2 1 0.3]);
H.title = text(ax,-12,59,'','Color',[1 1 1],'FontSize',9);
S.h = H;
end

function C = vam_pin_colors(S)
a = S.avg; md = S.mode; C = repmat([0.80 0.72 0.35],70,1);
for q = find(md > 0)
  v = a(q);
  switch md(q)
    case 1, c = vam_lerp([0.40 0.08 0.08],[1 0.20 0.15],v);
    case 2, c = vam_lerp([0.30 0.20 0.04],[1 0.80 0.10],v);
    case 3, c = vam_lerp([0.05 0.15 0.40],[0.20 0.90 1],v);
    case 4, c = vam_lerp([0.06 0.12 0.35],[0.30 0.80 1],v);
    otherwise, c = [0.55 0.25 0.80];
  end
  C(q,:) = c;
end
fl = find(S.flash > 0 & S.flash > S.tcur - 0.06);
for q = fl, C(q,:) = [1 0.6 0.1]; end
end

function vam_refresh(S,force)
if ~ishandle(S.fig), S.alive = false; return; end
if S.accT >= 0.02 || (force && S.accT > 0)
  S.avg = S.acc/S.accT; S.acc(:) = 0; S.accT = 0; S.newWin = true;
else
  S.newWin = false;
end
if S.newWin || force
  set(S.h.sc,'CData',vam_pin_colors(S));
  set(S.h.led(3),'FaceColor',vam_lerp([0.30 0.20 0.04],[1 0.8 0.1],S.avg(14)));
  tx = S.txAct > 0 && S.txAct > S.tcur - 0.05;
  set(S.h.led(1),'FaceColor',vam_lerp([0.25 0.2 0.05],[1 0.8 0.1],double(tx)));
  for i = 1:numel(S.mods), vam_mod_draw(S,i); end
end
vam2_scope('refresh',S);
if S.serDirty
  ln = splitlines(S.ser); set(S.txtSer,'String',ln(max(1,end-29):end)); S.serDirty = false;
end
if toc(S.wall0) >= S.nextInfo || force
  S.nextInfo = toc(S.wall0) + 0.5; vam_info(S);
end
end

function vam_info(S)
hi = find(S.mode == 1 & S.avg > 0.5) - 1; pw = find(S.mode == 2) - 1;
L = {''};
if S.realtime, L{1} = sprintf('SIM TIME %9.3f s   [real-time x%g]',S.tcur,S.speed); else, L{1} = sprintf('SIM TIME %9.3f s   [fast]',S.tcur); end
L{end+1} = ['OUT HIGH : ' vam_pinlist(hi)];
s = ''; for q = pw, s = [s sprintf('D%d=%d%% ',q,round(100*S.avg(q+1)))]; end
L{end+1} = ['PWM      : ' s];
ins = find(S.mode == 3 | S.mode == 4) - 1; s = ''; for q = ins, if q >= 54, s = [s sprintf('A%d=%d ',q-54,round(1023*S.avg(q+1)))]; else, s = [s sprintf('D%d=%d ',q,S.avg(q+1) > 0.5)]; end, end
L{end+1} = ['INPUT    : ' s];
L{end+1} = sprintf('Arduino blocks tracked: %d',S.nb);
L = vam2_scope('info',S,L);
if ~isempty(S.unsupported), L{end+1} = ['not simulated: ' strjoin(unique(S.unsupported),', ')]; end
set(S.txtInfo,'String',L);
end

function s = vam_pinlist(v)
s = ''; for q = v, if q >= 54, s = [s sprintf('A%d ',q-54)]; else, s = [s sprintf('D%d ',q)]; end, end
end


function [w,h] = vam_mod_size(m)
switch m.type
  case 'FND', w = 5 + 14*m.nd; h = 29;
  case 'LED', w = 11; h = 13;
  case 'RGB', w = 13; h = 13;
  case 'SERVO', w = 28; h = 21;
  case 'HCSR04', w = 46; h = 19;
  case 'MOTOR', w = 22; h = 23;
  case 'STEPPER', w = 22; h = 23;
  case 'BUZZER', w = 20; h = 17;
  case 'RELAY', w = 22; h = 15;
  case 'LCD', w = max(30,m.cols*3.4 + 6); h = m.rows*7 + 9;
  case 'MATRIX', w = max(24,numel(m.cols)*3.4 + 6); h = numel(m.rows)*3.4 + 10;
  case 'SR595', w = 8*3.6 + 6; h = m.n*5 + 10;
  otherwise, [w,h] = vam2_mod('size',m);
end
end

function t = vam_mod_title(m)
switch m.type
  case 'FND', t = sprintf('%d-digit 7-segment',m.nd);
  case 'LED', t = sprintf('LED D%d',m.pin);
  case 'RGB', t = 'RGB LED';
  case 'SERVO', t = 'Servo'; if isfield(m,'cont') && m.cont, t = 'Servo (cont.)'; end
  case 'HCSR04', t = 'HC-SR04 ultrasonic';
  case 'MOTOR', t = 'DC motor';
  case 'STEPPER', t = 'Stepper';
  case 'BUZZER', t = sprintf('Buzzer D%d',m.pin);
  case 'RELAY', t = sprintf('Relay D%d',m.pin);
  case 'LCD', t = sprintf('LCD %dx%d (HD44780)',m.cols,m.rows);
  case 'MATRIX', t = 'LED matrix';
  case 'SR595', t = '74HC595 + LEDs';
  otherwise, t = vam2_mod('title',m);
end
end

function P = vam_segpolys()
hs = @(cx,cy,L,t) [cx + [-L/2 -L/2+t/2 L/2-t/2 L/2 L/2-t/2 -L/2+t/2]; cy + [0 t/2 t/2 0 -t/2 -t/2]];
vs = @(cx,cy,L,t) [cx + [0 t/2 t/2 0 -t/2 -t/2]; cy + [L/2 L/2-t/2 -L/2+t/2 -L/2 -L/2+t/2 L/2-t/2]];
P = {hs(5,16,6.4,1.6), vs(8.7,12.2,6.4,1.6), vs(8.7,4.8,6.4,1.6), hs(5,1,6.4,1.6), vs(1.3,4.8,6.4,1.6), vs(1.3,12.2,6.4,1.6), hs(5,8.5,6.4,1.6)};
end

function vam_build_modules_old(S)
ax = S.axm; cla(ax); hold(ax,'on'); W = 100; x = 0; y = 0; rowH = 0;
for i = 1:numel(S.mods)
  m = S.mods{i}; [w,h] = vam_mod_size(m);
  if x + w > W && x > 0, x = 0; y = y - rowH - 3; rowH = 0; end
  S.mods{i} = vam_mod_build(S,ax,m,x,y,w,h);
  x = x + w + 3; rowH = max(rowH,h);
end
if isempty(S.mods), text(ax,2,-5,'(no output modules yet)','Color',[0.7 0.7 0.7]); rowH = 12; end
set(ax,'XLim',[-1 W+1],'YLim',[y - rowH - 2, 3]);
end

function m = vam_mod_build(S,ax,m,x,y,w,h)
tc = [0.9 0.9 0.9];
rectangle(ax,'Position',[x y-h w h],'Curvature',[0.04 0.04],'FaceColor',[0.19 0.20 0.24],'EdgeColor',[0.38 0.40 0.46]);
text(ax,x+1.2,y-2.3,vam_mod_title(m),'Color',tc,'FontSize',7.5,'FontWeight','bold','Interpreter','none');
off = [0.16 0.08 0.08];
switch m.type
  case 'FND'
    P = vam_segpolys(); hg = gobjects(m.nd,8);
    for d = 1:m.nd
      ox = x + 3 + (d-1)*14; oy = y - h + 6;
      for s = 1:7, hg(d,s) = patch(ax,P{s}(1,:)+ox,P{s}(2,:)+oy,off,'EdgeColor','none'); end
      hg(d,8) = rectangle(ax,'Position',[ox+10.3 oy+0.2 1.7 1.7],'Curvature',[1 1],'FaceColor',off,'EdgeColor','none');
    end
    m.hg = hg; m.ht = text(ax,x+3,y-h+2.2,'','Color',[0.6 0.9 0.6],'FontName','Consolas','FontSize',7,'Interpreter','none');
  case 'LED'
    m.hg = rectangle(ax,'Position',[x+2.5 y-11 6 6],'Curvature',[1 1],'FaceColor',[0.25 0.05 0.05],'EdgeColor',[0.7 0.7 0.7],'LineWidth',1);
  case 'RGB'
    m.hg = rectangle(ax,'Position',[x+3 y-11 7 7],'Curvature',[1 1],'FaceColor',[0.1 0.1 0.1],'EdgeColor',[0.7 0.7 0.7],'LineWidth',1);
  case 'SERVO'
    cx = x + w/2; cy = y - h + 5; t = 0:5:180;
    plot(ax,cx + 11*cosd(t),cy + 11*sind(t),'Color',[0.6 0.6 0.7]);
    rectangle(ax,'Position',[cx-6 cy-4.5 12 4.5],'FaceColor',[0.15 0.15 0.5],'EdgeColor',[0.5 0.5 0.8]);
    m.hg = plot(ax,[cx cx],[cy cy+10],'Color',[1 0.8 0.2],'LineWidth',2.5); m.cx = cx; m.cy = cy;
    m.ht = text(ax,cx,cy-6.2,'','Color',tc,'FontSize',7,'HorizontalAlignment','center','Interpreter','none');
  case 'HCSR04'
    rectangle(ax,'Position',[x+2 y-14 9 7],'FaceColor',[0.1 0.3 0.6],'EdgeColor',[0.6 0.7 0.9]);
    rectangle(ax,'Position',[x+3 y-12.8 3 3],'Curvature',[1 1],'FaceColor',[0.75 0.75 0.78]); rectangle(ax,'Position',[x+7 y-12.8 3 3],'Curvature',[1 1],'FaceColor',[0.75 0.75 0.78]);
    plot(ax,[x+13 x+w-3],[y-10.5 y-10.5],':','Color',[0.5 0.5 0.55]);
    m.hg = rectangle(ax,'Position',[x+30 y-14 2 7],'FaceColor',[0.9 0.6 0.2],'EdgeColor','none'); m.x0 = x;
    m.ht = text(ax,x+13,y-16.4,'','Color',[0.6 0.95 1],'FontName','Consolas','FontSize',7.5,'Interpreter','none');
  case 'MOTOR'
    cx = x + w/2; cy = y - h/2 - 1; t = 0:10:360;
    plot(ax,cx + 8*cosd(t),cy + 8*sind(t),'Color',[0.7 0.7 0.75],'LineWidth',1.5);
    m.hg = gobjects(1,3); for j = 1:3, m.hg(j) = plot(ax,[cx cx+7],[cy cy],'Color',[1 0.8 0.2],'LineWidth',2); end
    m.cx = cx; m.cy = cy; m.ht = text(ax,cx,y-h+1.8,'','Color',tc,'FontSize',7,'HorizontalAlignment','center','Interpreter','none');
  case 'STEPPER'
    cx = x + w/2; cy = y - h/2 - 1; t = 0:10:360;
    plot(ax,cx + 8*cosd(t),cy + 8*sind(t),'Color',[0.7 0.7 0.75],'LineWidth',1.5);
    m.hg = plot(ax,[cx cx+7.5],[cy cy],'Color',[0.3 1 0.5],'LineWidth',2.5); m.cx = cx; m.cy = cy;
    m.ht = text(ax,cx,y-h+1.8,'','Color',tc,'FontSize',7,'HorizontalAlignment','center','Interpreter','none');
  case 'BUZZER'
    cx = x + 7; cy = y - h/2 - 1;
    rectangle(ax,'Position',[cx-3.5 cy-3.5 7 7],'Curvature',[1 1],'FaceColor',[0.1 0.1 0.1],'EdgeColor',[0.6 0.6 0.6]);
    m.hg = gobjects(1,3); for j = 1:3, tt = -40:5:40; m.hg(j) = plot(ax,cx + (5+2.2*j)*cosd(tt),cy + (5+2.2*j)*sind(tt),'Color',[0.2 0.2 0.2],'LineWidth',1.5); end
    m.ht = text(ax,x+1.5,y-h+1.8,'','Color',tc,'FontSize',7,'Interpreter','none');
  case 'RELAY'
    m.hg = rectangle(ax,'Position',[x+2 y-11 4 4],'Curvature',[1 1],'FaceColor',[0.25 0.2 0.05],'EdgeColor',[0.7 0.7 0.7]);
    m.hl = plot(ax,[x+11 x+19],[y-12 y-9],'Color',[0.9 0.9 0.9],'LineWidth',2); m.ly = y;
    plot(ax,[x+11 x+11],[y-12 y-12],'o','Color',[0.9 0.9 0.9]); plot(ax,[x+19 x+19],[y-9 y-9],'o','Color',[0.9 0.9 0.9]);
    m.ht = text(ax,x+1.5,y-h+1.8,'','Color',tc,'FontSize',7,'Interpreter','none');
  case 'LCD'
    rectangle(ax,'Position',[x+2 y-h+2 w-4 h-8],'FaceColor',[0.35 0.55 0.15],'EdgeColor',[0.1 0.2 0.05]);
    m.hg = gobjects(1,m.rows);
    for r = 1:m.rows, m.hg(r) = text(ax,x+4,y-7-(r-1)*7+0.5,repmat(' ',1,m.cols),'FontName','Consolas','FontSize',7.5,'Color',[0.05 0.12 0.02],'FontWeight','bold','Interpreter','none'); end
  case 'MATRIX'
    nr = numel(m.rows); nc = numel(m.cols); hg = gobjects(nr,nc);
    for r = 1:nr, for c = 1:nc, hg(r,c) = rectangle(ax,'Position',[x+3+(c-1)*3.4 y-6-(r-1)*3.4-3 2.8 2.8],'Curvature',[1 1],'FaceColor',off,'EdgeColor','none'); end, end
    m.hg = hg;
  case 'SR595'
    hg = gobjects(m.n,8);
    for r = 1:m.n, for c = 1:8, hg(r,c) = rectangle(ax,'Position',[x+3+(c-1)*3.6 y-8-(r-1)*5-3 3 3],'Curvature',[1 1],'FaceColor',off,'EdgeColor','none'); end, end
    m.hg = hg;
  otherwise
    m = vam2_mod('build',S,ax,m,x,y,w,h);
end
end

function vam_mod_draw(S,i)
m = S.mods{i}; if ~isfield(m,'hg'), return; end
off = [0.16 0.08 0.08]; on = [1 0.15 0.10];
switch m.type
  case 'FND'
    if m.T > 0, m.br = m.acc/m.T; m.acc(:) = 0; m.T = 0; end
    b = min(1,m.br*m.nd); tb = [63 6 91 79 102 109 125 7 127 111]; str = '';
    for d = 1:m.nd
      for s = 1:8, set(m.hg(d,s),'FaceColor',vam_lerp(off,on,b(d,s))); end
      v = sum(double(b(d,1:7) > 0.5).*2.^(0:6)); k = find(tb == v,1);
      if ~isempty(k), ch = char('0' + k - 1); elseif v == 0, ch = '_'; elseif v == 64, ch = '-'; else, ch = '?'; end
      if b(d,8) > 0.5, ch = [ch '.']; end
      str = [str ch];
    end
    m.decoded = str; set(m.ht,'String',['reads: ' str]); S.mods{i} = m;
  case 'LED'
    v = S.avg(m.pin+1); cc = struct('r',[1 0.15 0.1],'g',[0.2 1 0.3],'b',[0.25 0.45 1],'y',[1 0.9 0.1],'w',[1 1 1]);
    c = cc.r; if isfield(cc,m.color), c = cc.(m.color); end
    set(m.hg,'FaceColor',vam_lerp(c*0.18,c,v));
  case 'RGB'
    v = S.avg(m.rgb+1); if m.ca, v = 1 - v; end
    set(m.hg,'FaceColor',0.08 + 0.92*min(1,max(0,v)));
  case 'SERVO'
    v = S.bout(m.blk);
    if m.cont, if abs(v) > 1, v = v/100; end, a = 90 + 90*max(-1,min(1,v)); lab = sprintf('speed %.2f',v);
    else, a = max(0,min(180,v)); lab = sprintf('%d deg',round(v)); end
    set(m.hg,'XData',[m.cx m.cx + 10*cosd(180-a)],'YData',[m.cy m.cy + 10*sind(180-a)]); set(m.ht,'String',lab);
  case 'HCSR04'
    cm = S.bval(m.blk); xo = m.x0 + 13 + (cm/400)*(46-13-6);
    set(m.hg,'Position',[xo get(m.hg,'Position')*[0;1;0;0] 2 7]); set(m.ht,'String',sprintf('distance %6.1f cm',cm));
  case 'MOTOR'
    for j = 1:3, a = m.ang + (j-1)*120; set(m.hg(j),'XData',[m.cx m.cx + 7*cosd(a)],'YData',[m.cy m.cy + 7*sind(a)]); end
    set(m.ht,'String',sprintf('%+.0f rpm',m.rps*60));
  case 'STEPPER'
    a = 90 - m.pos*360/(2*m.spr); set(m.hg,'XData',[m.cx m.cx + 7.5*cosd(a)],'YData',[m.cy m.cy + 7.5*sind(a)]);
    set(m.ht,'String',sprintf('%d half-steps',m.pos));
  case 'BUZZER'
    if m.T >= 0.02, m.freq = m.cnt/m.T; m.cnt = 0; m.T = 0; end
    for j = 1:3, set(m.hg(j),'Color',vam_lerp([0.2 0.2 0.2],[1 0.85 0.2],double(m.freq > 20))); end
    set(m.ht,'String',sprintf('%.0f Hz',m.freq)); S.mods{i} = m;
  case 'RELAY'
    if m.state, set(m.hg,'FaceColor',[1 0.7 0.1]); set(m.hl,'YData',[m.ly-12 m.ly-14.5]); else, set(m.hg,'FaceColor',[0.25 0.2 0.05]); set(m.hl,'YData',[m.ly-12 m.ly-9]); end
  case 'LCD'
    tx = vam_lcd_text(m); for r = 1:m.rows, set(m.hg(r),'String',tx{r}); end
  case 'MATRIX'
    if m.T > 0, m.br = m.acc/m.T; m.acc(:) = 0; m.T = 0; end
    b = min(1,m.br*numel(m.rows));
    for r = 1:size(b,1), for c = 1:size(b,2), set(m.hg(r,c),'FaceColor',vam_lerp(off,on,b(r,c))); end, end
    S.mods{i} = m;
  case 'SR595'
    q = reshape(m.q,8,m.n)'; for r = 1:m.n, for c = 1:8, set(m.hg(r,c),'FaceColor',vam_lerp(off,on,q(r,c))); end, end
  otherwise
    vam2_mod('draw',S,i);
end
end


function g = vam_ui(S,style,x,y,w,h,varargin)
pbg = [0.14 0.15 0.18]; fg = [0.92 0.92 0.92];
u = uicontrol(S.pnl,'Style',style,'Units','pixels','Position',[1 1 w h],'BackgroundColor',pbg,'ForegroundColor',fg,varargin{:});
if any(strcmp(style,{'slider','edit','popupmenu','pushbutton','togglebutton'})), set(u,'BackgroundColor',[0.30 0.32 0.38]); if strcmp(style,'edit') || strcmp(style,'popupmenu'), set(u,'ForegroundColor',[1 1 1]); end, end
g = struct('u',u,'x',x,'y',y,'w',w,'h',h);
end

function vam_build_controls(S)
delete(findall(S.pnl,'Type','uicontrol')); S.ctl = {};
for k = 1:S.nb
  if any(S.bkind(k) == [2 3]) && S.pin_own(S.bpin(k)+1) > 0, continue; end
  switch S.bkind(k)
    case 8, vam_ctl_us(S,k);
    case 3, vam_ctl_ai(S,k);
    case 2, vam_ctl_di(S,k);
  end
end
if isempty(S.ctl), vam_ui(S,'text',0,0,300,18,'String',vam_nomsg(S),'HorizontalAlignment','left'); end
vam_ctl_layout(S);
end

function vam_ctl_layout(S)
if isempty(S.pnl) || ~ishandle(S.pnl), return; end
pp = getpixelposition(S.pnl); W = pp(3)*(1 - 0.5*double(S.hasIn)) - 10; x = 8; y = pp(4) - 28; rowH = 0;
for i = 1:numel(S.ctl)
  g = S.ctl{i}; if x + g.w > W && x > 8, x = 8; y = y - rowH - 8; rowH = 0; end
  for j = 1:numel(g.it), q = g.it(j); set(q.u,'Position',[x + q.x, y - g.h + q.y, q.w, q.h]); end
  x = x + g.w + 10; rowH = max(rowH,g.h);
end
end

function vam_ctl_us(S,k)
it = [vam_ui(S,'text',0,60,260,16,'String',sprintf('HC-SR04   Trig D%d / Echo D%d   -> distance (cm)',S.bpin(k),S.bpin2(k)),'HorizontalAlignment','left','FontWeight','bold')];
sl = vam_ui(S,'slider',0,38,196,18,'Min',2,'Max',400,'Value',S.bval(k),'SliderStep',[0.0025 0.05],'Callback',@(h,~) vam_set_val(S,k,h.Value));
ed = vam_ui(S,'edit',204,36,56,22,'String',sprintf('%.1f',S.bval(k)),'Callback',@(h,~) vam_set_val(S,k,str2double(h.String)));
nz = vam_ui(S,'checkbox',0,10,200,18,'String','sensor noise (+-0.3 cm)','Value',double(S.noise),'Callback',@(h,~) vam_set_noise(S,h.Value));
S.ctl{end+1} = struct('it',[it sl ed nz],'w',264,'h',82,'k',k,'sl',sl.u,'ed',ed.u,'kind',8);
end

function vam_set_noise(S,v)
S.noise = v > 0;
end

function vam_set_val(S,k,v)
if isnan(v), vam_ctl_sync(S,k); return; end
if S.bkind(k) == 8, v = min(400,max(2,v)); end
S.bval(k) = v; vam_ctl_sync(S,k);
end

function vam_ctl_sync(S,k)
for i = 1:numel(S.ctl)
  g = S.ctl{i}; if g.k ~= k || ~isfield(g,'kind'), continue; end
  if g.kind == 8
    set(g.sl,'Value',min(400,max(2,S.bval(k)))); set(g.ed,'String',sprintf('%.1f',S.bval(k)));
  end
end
end

function vam_ctl_di(S,k)
pull = S.bmeta{k}.pull; kk = k;
b = vam_ui(S,'togglebutton',0,8,176,28,'String',sprintf('D%d  button  [released]',S.bpin(k)),'Callback',@(h,~) vam_di_cb(S,kk,h));
S.ctl{end+1} = struct('it',b,'w',180,'h',44,'k',k,'kind',2,'pull',pull);
end

function vam_di_cb(S,k,h)
pressed = h.Value > 0; pull = S.bmeta{k}.pull;
S.bval(k) = double(xor(pressed,pull));
if pressed, set(h,'String',sprintf('D%d  button  [PRESSED]',S.bpin(k))); else, set(h,'String',sprintf('D%d  button  [released]',S.bpin(k))); end
end

function vam_ctl_ai(S,k)
it = vam_ui(S,'text',0,76,260,16,'String',sprintf('Analog A%d (pin %d)  -> ADC counts',S.bpin(k)-54,S.bpin(k)),'HorizontalAlignment','left','FontWeight','bold');
pop = vam_ui(S,'popupmenu',0,52,170,22,'String',{'Potentiometer (0-5 V)','Raw ADC (0-1023)','LM35 (deg C)','TMP36 (deg C)','Light (%)'},'Callback',@(h,~) vam_ai_prof(S,k,h.Value));
sl = vam_ui(S,'slider',0,30,196,18,'Min',0,'Max',5,'Value',2.5,'Callback',@(h,~) vam_ai_val(S,k,h.Value));
tx = vam_ui(S,'text',0,8,260,18,'String','','HorizontalAlignment','left','FontName','Consolas');
S.ctl{end+1} = struct('it',[it pop sl tx],'w',264,'h',96,'k',k,'kind',3,'pop',pop.u,'sl',sl.u,'tx',tx.u);
S.bprof(k) = 1; vam_ai_val(S,k,2.5);
end

function g = vam_ctl_find(S,k)
g = []; for i = 1:numel(S.ctl), if S.ctl{i}.k == k, g = S.ctl{i}; return; end, end
end

function vam_ai_prof(S,k,p)
rg = [0 5 2.5; 0 1023 512; 0 150 25; -40 125 25; 0 100 50]; g = vam_ctl_find(S,k);
S.bprof(k) = p; set(g.sl,'Min',rg(p,1),'Max',rg(p,2),'Value',rg(p,3)); vam_ai_val(S,k,rg(p,3));
end

function vam_ai_val(S,k,v)
p = S.bprof(k);
switch p
  case 1, volts = v; u = sprintf('%.2f V',v);
  case 2, volts = v/1023*5; u = sprintf('%d cnt',round(v));
  case 3, volts = 0.01*v; u = sprintf('%.1f C',v);
  case 4, volts = 0.5 + 0.01*v; u = sprintf('%.1f C',v);
  otherwise, volts = v/100*5; u = sprintf('%.0f %%',v);
end
c = min(1023,max(0,round(volts/5*1023))); S.bval(k) = c;
g = vam_ctl_find(S,k); if ~isempty(g), set(g.tx,'String',sprintf('%s   ->   ADC %d  (%.2f V)',u,c,volts)); end
end

function vam_ctl_gen(S,k,r)
np = numel(S.bvec{k}); it = vam_ui(S,'text',0,0,250,16,'String','','HorizontalAlignment','left','FontWeight','bold'); items = {}; rows = 0;
for j = 1:np
  n = min(numel(S.bvec{k}{j}),9); cls = r.OutputPort(j).Datatype;
  if any(strcmp(cls,{'double','single'})), lo = -20; hi = 20; elseif strcmp(cls,'boolean'), lo = 0; hi = 1; else, lo = 0; hi = 100; end
  for e = 1:n
    rows = rows + 1; items{end+1} = struct('j',j,'e',e,'lo',lo,'hi',hi);
  end
end
hh = 24 + 20*rows; its = it; yy = hh - 18;
for q = 1:numel(items)
  s = items{q}; yy = hh - 20 - 20*q;
  lb = vam_ui(S,'text',0,yy,64,16,'String',sprintf('out%d(%d)',s.j,s.e),'HorizontalAlignment','left');
  sl = vam_ui(S,'slider',66,yy,130,16,'Min',s.lo,'Max',s.hi,'Value',0,'Callback',@(h,~) vam_gen_cb(S,k,s.j,s.e,h));
  vt = vam_ui(S,'text',200,yy,56,16,'String','0','HorizontalAlignment','left','FontName','Consolas');
  set(sl.u,'UserData',vt.u); its = [its lb sl vt];
end
nm = S.bmeta{k}.name; set(it.u,'String',nm);
it.y = hh - 18; its(1).y = hh - 18;
S.ctl{end+1} = struct('it',its,'w',262,'h',hh,'k',k,'kind',9);
vam_ctl_layout(S);
end

function vam_gen_cb(S,k,j,e,h)
S.bvec{k}{j}(e) = h.Value; set(get(h,'UserData'),'String',sprintf('%.2f',h.Value));
end


function res = vam_selftest()
% offline self test of module logic (no Simulink run needed)
res = struct(); S = vam2_S; S.wall0 = tic;
try
  S.mods = {vam_parse_one('FND seg=1,2,3,4,5,6,7 dig=8,9 digpol=high')}; S.lvl(:) = 0; S.lvl([1 2 4 5 7]+1) = 1; S.lvl(9) = 1;
  vam_mod_step(S,1,0.001); m = S.mods{1};
  res.fnd = isequal(m.acc(1,1:7) > 0,logical([1 1 0 1 1 0 1])) && all(m.acc(2,:) == 0);
catch e, res.fnd = e.message; end
try
  S.mods = {vam_parse_one('LCD rs=1 en=2 d4=3 d5=4 d6=5 d7=6')}; S.lvl(:) = 0;
  seq = {[3 0],[3 0],[3 0],[2 0]}; for b = [40 12 1 6], seq{end+1} = [floor(b/16) 0]; seq{end+1} = [mod(b,16) 0]; end
  for b = double('Hi'), seq{end+1} = [floor(b/16) 1]; seq{end+1} = [mod(b,16) 1]; end
  for q = 1:numel(seq), vam_selftest_lcd(S,seq{q}(1),seq{q}(2)); end
  tx = vam_lcd_text(S.mods{1}); res.lcd = strcmp(strtrim(tx{1}),'Hi');
catch e, res.lcd = e.message; end
try
  S.mods = {vam_parse_one('SR595 data=1 clk=2 latch=3')}; S.lvl(:) = 0; bits = [1 0 1 1 0 0 1 0];
  for b = bits, S.lvl(2) = b; S.lvl(3) = 1; vam_mod_step(S,1,0.001); S.lvl(3) = 0; vam_mod_step(S,1,0.001); end
  S.lvl(4) = 1; vam_mod_step(S,1,0.001); res.sr595 = isequal(S.mods{1}.q,fliplr(bits));
catch e, res.sr595 = e.message; end
try
  S.mods = {vam_parse_one('STEPPER pins=1,2,3,4')}; S.lvl(:) = 0; tb = S.mods{1}.tbl;
  for r = [1:8 1], S.lvl(2:5) = tb(r,:); vam_mod_step(S,1,0.001); end
  p1 = S.mods{1}.pos; for r = [8 7 6 5], S.lvl(2:5) = tb(r,:); vam_mod_step(S,1,0.001); end
  res.stepper = (p1 == 8) && (S.mods{1}.pos == 4);
catch e, res.stepper = e.message; end
try
  S.mods = {vam_parse_one('MATRIX rows=1,2 cols=3,4')}; S.lvl(:) = 0; S.lvl(2) = 1; S.lvl(4) = 0; S.lvl(5) = 1;
  vam_mod_step(S,1,0.001); a = S.mods{1}.acc; res.matrix = a(1,1) > 0 && a(1,2) == 0 && all(a(2,:) == 0);
catch e, res.matrix = e.message; end
try
  S.mods = {vam_parse_one('MOTOR pwm=1 in1=2 in2=3')}; S.lvl(:) = 0; S.lvl(2) = 0.5; S.lvl(3) = 1;
  vam_mod_step(S,1,0.001); res.motor = abs(S.mods{1}.rps - 5) < 1e-9;
catch e, res.motor = e.message; end
try
  S.mods = {vam_parse_one('BUZZER pin=1')}; S.lvl(:) = 0; S.mode(:) = 1;
  for q = 1:10, S.lvl(2) = mod(q,2); vam_mod_step(S,1,0.001); end
  res.buzzer = S.mods{1}.cnt == 5;
catch e, res.buzzer = e.message; end
end

function vam_selftest_lcd(S,nib,rs)
S.lvl(2) = rs; S.lvl([3 4 5 6]+1) = bitget(nib,1:4);
S.lvl(3) = 1; vam_mod_step(S,1,0.001); S.lvl(3) = 0; vam_mod_step(S,1,0.001);
end

function res = vam_selftest_gui(cfg)
% builds the full GUI for every module type (use with figure visibility off for tests)
res = false; T = vam2_S; T.mdl = 'selftest'; T.cfg = cfg; T.wall0 = tic; T.realtime = false;
vam_parse_modules(T); vam_build_gui(T);
T.acc = rand(1,70)*0.05; T.accT = 0.05; T.avg = rand(1,70);
for q = 1:numel(T.mods), m = T.mods{q}; if isfield(m,'acc'), m.acc = rand(size(m.acc)); m.T = 1; end, T.mods{q} = m; end
vam_refresh(T,true); res = numel(T.mods); vam_teardown(T);
end


% ======================================================================= v2 additions
function vam_scope_evt(S,k,r)
% a Scope block of the host model produced a sample: record it (live scope window) and advance the engine
if ~S.alive, return; end
t = r.CurrentTime;
if t > S.tcur, vam_commit(S,t); end
vam2_scope('add',S,k,r);
end

function vam_api_mouse(mdl,act,x,y)
% vam2_engine('mouse',model,'down'|'move'|'up',x,y): inject a mouse event (axes coordinates of the input-module canvas)
S = getappdata(0,['VAM2_' mdl]); if isempty(S) || ~isvalid(S), return; end
vam2_mod('mouse',S,act,[x y]);
end

function r = vam_api_scope(mdl,act,k)
% vam2_engine('scope',model,'count'|'open'|'click'|'data',k)
r = []; S = getappdata(0,['VAM2_' mdl]); if isempty(S) || ~isvalid(S), return; end
switch act
  case 'count', r = S.nsc;
  case 'open', vam2_scope('open',S,k);
  case 'click'
    set(S.lstSc,'Value',k); cb = get(S.lstSc,'Callback'); cb(S.lstSc,[]);
  case 'data'
    o = S.sc{k}; r = struct('t',o.t(1:o.n),'y',o.Y(:,1:o.n),'name',o.name,'w',o.w,'fig',o.fig);
end
end

function vam_build_modules(S)
nin = false(1,numel(S.mods));
for i = 1:numel(S.mods), nin(i) = isfield(S.mods{i},'isin') && S.mods{i}.isin; end
S.hasIn = any(nin);
vam_axi_setup(S);
vam_flow(S,S.axm,find(~nin),'(no output modules yet)');
if S.hasIn, vam_flow(S,S.axi,find(nin),''); end
end

function vam_flow(S,ax,idx,emptymsg)
cla(ax); hold(ax,'on'); W = 100; x = 0; y = 0; rowH = 0;
for q = 1:numel(idx)
  i = idx(q); m = S.mods{i}; [w,h] = vam_mod_size(m);
  if x + w > W && x > 0, x = 0; y = y - rowH - 3; rowH = 0; end
  S.mods{i} = vam_mod_build(S,ax,m,x,y,w,h);
  x = x + w + 3; rowH = max(rowH,h);
end
if isempty(idx) && ~isempty(emptymsg), text(ax,2,-5,emptymsg,'Color',[0.7 0.7 0.7]); rowH = 12; end
set(ax,'XLim',[-1 W+1],'YLim',[y - rowH - 2, 3]);
end

function vam_axi_setup(S)
% canvas for the mouse operated input modules (joystick, sliders, keypad ...) inside the INPUT DEVICES panel
if S.hasIn
  if isempty(S.axi) || ~ishandle(S.axi)
    S.axi = axes('Parent',S.pnl,'Units','normalized','Position',[0.505 0.02 0.49 0.90],'Color',[0.10 0.11 0.13],'XColor','none','YColor','none');
    hold(S.axi,'on'); axis(S.axi,'equal');
  end
elseif ~isempty(S.axi) && ishandle(S.axi)
  delete(S.axi); S.axi = [];
end
end

function s = vam_nomsg(S)
if S.hasIn, s = '(inputs: use the modules on the right >>)'; else, s = '(no input blocks - add modules, e.g. pot=A0)'; end
end
