function varargout = vam2_scope(action,varargin)
% Virtual Arduino Mega v2 - finds the Scope blocks of the host model and shows each one as a live scope window
varargout = {};
switch action
  case 'discover', sc_discover(varargin{1});
  case 'gui',      sc_gui(varargin{1});
  case 'add',      sc_add(varargin{1},varargin{2},varargin{3});
  case 'refresh',  sc_refresh(varargin{1});
  case 'open',     sc_open(varargin{1},varargin{2});
  case 'closeall', sc_closeall(varargin{1});
  case 'info',     varargout{1} = sc_info(varargin{1},varargin{2});
end
end

function sc_discover(S)
S.sc = {}; S.nsc = 0;
mdl = S.mdl; r = {};
try
  r = find_system(mdl,'LookUnderMasks','all','FollowLinks','on','MatchFilter',@Simulink.match.activeVariants,'BlockType','Scope');
catch
  try, r = find_system(mdl,'LookUnderMasks','all','FollowLinks','on','BlockType','Scope'); catch, r = {}; end
end
for i = 1:numel(r)
  b = r{i};
  if strncmp(b,[S.blk '/'],numel(S.blk)+1), continue; end
  try, if ~strcmp(get_param(b,'Commented'),'off'), continue; end, catch, end
  nin = 0; ph = [];
  try, ph = get_param(b,'PortHandles'); nin = numel(ph.Inport); catch, end
  if nin < 1, continue; end
  o = vam2_Sc; o.path = b; o.nin = nin;
  nm = b; if strncmp(b,[mdl '/'],numel(mdl)+1), nm = b(numel(mdl)+2:end); end
  o.name = strrep(strrep(nm,newline,' '),char(13),' ');
  o.sname = cell(1,nin);
  for p = 1:nin
    s = sprintf('in%d',p);
    try
      ln = get_param(ph.Inport(p),'Line');
      if ln > 0
        q = strtrim(get_param(ln,'Name'));
        if isempty(q)
          sb = get_param(ln,'SrcBlockHandle');
          if sb > 0, q = sprintf('%s/%d',strrep(get_param(sb,'Name'),newline,' '),get_param(get_param(ln,'SrcPortHandle'),'PortNumber')); end
        end
        if ~isempty(q), s = q; end
      end
    catch
    end
    o.sname{p} = s;
  end
  S.nsc = S.nsc + 1; S.sc{S.nsc} = o;
end
end

function sc_gui(S)
S.lstSc = []; S.txtSc = [];
if S.nsc < 1, return; end
names = cell(S.nsc,1); nm = cell(1,S.nsc);
for k = 1:S.nsc
  o = S.sc{k}; nm{k} = o.name;
  if o.nin == 1, pl = ''; else, pl = 's'; end
  names{k} = sprintf('[%d]  %s   (%d input%s)   <- click to open the live scope',k,o.name,o.nin,pl);
end
S.txtSc = uicontrol(S.fig,'Style','text','Units','normalized','Position',[0.61 0.432 0.385 0.028],'HorizontalAlignment','left','FontName','Consolas','FontSize',9,'FontWeight','bold','BackgroundColor',[0.05 0.10 0.12],'ForegroundColor',[1 0.85 0.3],'String',sprintf('  SCOPES DETECTED IN MODEL: %d   (click a scope below)',S.nsc));
S.lstSc = uicontrol(S.fig,'Style','listbox','Units','normalized','Position',[0.61 0.355 0.385 0.075],'Min',0,'Max',2,'Value',[],'String',names,'FontName','Consolas','FontSize',9,'BackgroundColor',[0.04 0.08 0.10],'ForegroundColor',[0.4 0.9 1],'Callback',@(h,~) sc_click(S,h));
S.ser = [S.ser sprintf('[VAM] %d scope(s) detected in model %s: %s\n[VAM] click a scope in the SCOPES list above to open its real-time display\n',S.nsc,S.mdl,strjoin(nm,', '))];
S.serDirty = true;
try, ln = splitlines(S.ser); set(S.txtSer,'String',ln(max(1,end-29):end)); catch, end
end

function sc_click(S,h)
v = get(h,'Value');
if isempty(v), return; end
for q = v(:)', sc_open(S,q); end
set(h,'Value',[]);
end

function sc_add(S,k,r)
o = S.sc{k}; nin = o.nin;
if ~o.init
  w = ones(1,nin);
  for p = 1:nin
    try, w(p) = min(8,max(1,numel(r.InputPort(p).Data))); catch, w(p) = 1; end
  end
  o.w = w; o.off = [0 cumsum(w(1:end-1))]; o.Wt = sum(w);
  o.Y = nan(o.Wt,o.cap); o.t = zeros(1,o.cap); o.n = 0; o.init = true;
end
v = zeros(o.Wt,1);
for p = 1:nin
  try, d = real(double(r.InputPort(p).Data(:))); catch, d = 0; end
  m = min(o.w(p),numel(d)); v(o.off(p) + (1:m)) = d(1:m);
end
t = r.CurrentTime;
if o.n >= 1 && t <= o.t(o.n)
  o.Y(:,o.n) = v; o.t(o.n) = t;
else
  if o.n >= o.cap
    hc = floor(o.cap/2); keep = o.cap - hc;
    o.t(1:keep) = o.t(hc+1:o.cap); o.Y(:,1:keep) = o.Y(:,hc+1:o.cap); o.n = keep;
  end
  o.n = o.n + 1; o.t(o.n) = t; o.Y(:,o.n) = v;
end
o.cur = v;
end

function sc_open(S,k)
if k < 1 || k > S.nsc, return; end
o = S.sc{k};
if ~isempty(o.fig) && ishandle(o.fig), figure(o.fig); return; end
bg = [0.06 0.06 0.07]; fg = [0.92 0.92 0.92]; kk = mod(k-1,6);
f = figure('Name',sprintf('Scope %d/%d : %s   [%s]',k,S.nsc,o.name,S.mdl),'NumberTitle','off','MenuBar','none','ToolBar','none','Color',bg,'Tag',sprintf('VAM2_SCOPE_%s_%d',S.mdl,k),'Position',[90+40*kk 140+25*kk 780 540]);
nin = o.nin; hh = 0.80/nin;
h = struct('ax',gobjects(1,nin),'ttl',gobjects(1,nin),'ln',{cell(1,nin)},'tx',{cell(1,nin)},'stat',[]);
for p = 1:nin
  ax = axes('Parent',f,'Units','normalized','Position',[0.075 0.13+(nin-p)*hh+0.03 0.90 hh-0.07],'Color',[0 0 0],'XColor',[0.75 0.75 0.75],'YColor',[0.75 0.75 0.75],'GridColor',[0.45 0.45 0.45],'FontSize',8);
  hold(ax,'on'); grid(ax,'on'); box(ax,'on');
  h.ttl(p) = title(ax,sprintf('input %d : %s',p,o.sname{p}),'Color',fg,'FontSize',9,'Interpreter','none');
  h.ax(p) = ax; h.ln{p} = gobjects(1,0); h.tx{p} = gobjects(1,0);
end
o.fig = f; o.h = h;
uicontrol(f,'Style','togglebutton','String','Pause','Units','normalized','Position',[0.01 0.012 0.09 0.055],'Callback',@(hh_,~) sc_ctl(S,k,'pause',hh_));
uicontrol(f,'Style','checkbox','String','Auto Y','Value',double(o.auto),'Units','normalized','Position',[0.11 0.012 0.09 0.055],'BackgroundColor',bg,'ForegroundColor',fg,'Callback',@(hh_,~) sc_ctl(S,k,'auto',hh_));
uicontrol(f,'Style','text','String','Span [s]:','Units','normalized','Position',[0.21 0.012 0.09 0.045],'BackgroundColor',bg,'ForegroundColor',fg,'HorizontalAlignment','right');
uicontrol(f,'Style','edit','String',num2str(o.span),'Units','normalized','Position',[0.305 0.015 0.07 0.05],'Callback',@(hh_,~) sc_ctl(S,k,'span',hh_));
uicontrol(f,'Style','pushbutton','String','Clear','Units','normalized','Position',[0.385 0.012 0.08 0.055],'Callback',@(hh_,~) sc_ctl(S,k,'clear',hh_));
o.h.stat = uicontrol(f,'Style','text','String','','Units','normalized','Position',[0.48 0.012 0.51 0.045],'BackgroundColor',bg,'ForegroundColor',[0.5 1 0.7],'HorizontalAlignment','right','FontName','Consolas','FontSize',9);
sc_draw(S,k);
end

function sc_lines(o)
cmap = [1 0.9 0.2; 0.3 0.9 1; 1 0.4 0.9; 0.4 1 0.4; 1 0.6 0.2; 0.7 0.6 1; 1 1 1; 1 0.4 0.4];
h = o.h;
for p = 1:o.nin
  nw = 1; if o.init && p <= numel(o.w), nw = o.w(p); end
  for e = numel(h.ln{p})+1:nw
    c = cmap(mod(e-1,8)+1,:);
    h.ln{p}(e) = plot(h.ax(p),NaN,NaN,'Color',c,'LineWidth',1.4);
    h.tx{p}(e) = text(h.ax(p),0.012,0.94-0.105*(e-1),'','Units','normalized','Color',c,'FontName','Consolas','FontSize',9,'FontWeight','bold','Interpreter','none','VerticalAlignment','top');
  end
end
o.h = h;
end

function sc_ctl(S,k,what,hc)
o = S.sc{k};
switch what
  case 'pause', o.paused = logical(get(hc,'Value'));
  case 'auto',  o.auto = logical(get(hc,'Value'));
  case 'span'
    v = str2double(get(hc,'String'));
    if isfinite(v) && v > 0, o.span = v; else, set(hc,'String',num2str(o.span)); end
  case 'clear'
    o.n = 0;
    for p = 1:o.nin, for e = 1:numel(o.h.ln{p}), set(o.h.ln{p}(e),'XData',NaN,'YData',NaN); end, end
end
sc_draw(S,k);
end

function sc_refresh(S)
for k = 1:S.nsc
  o = S.sc{k};
  if isempty(o.fig) || ~ishandle(o.fig), continue; end
  sc_draw(S,k);
end
end

function sc_draw(S,k)
o = S.sc{k};
if isempty(o.fig) || ~ishandle(o.fig), return; end
h = o.h;
if ~o.init || o.n < 1
  set(h.stat,'String','waiting for data ...'); return;
end
n = o.n; tn = o.t(n);
if S.alive, st = 'RUNNING'; else, st = 'STOPPED'; end
set(h.stat,'String',sprintf('%s   t = %.4f s   samples = %d',st,tn,n));
if o.paused, return; end
sc_lines(o); h = o.h;
i0 = find(o.t(1:n) >= tn - o.span,1); if isempty(i0), i0 = 1; end
idx = i0:n;
if numel(idx) > 3000, idx = idx(1:ceil(numel(idx)/3000):end); if idx(end) ~= n, idx(end+1) = n; end, end
tt = o.t(idx);
if tn <= o.span, xl = [0 o.span]; else, xl = [tn - o.span tn]; end
for p = 1:o.nin
  lo = inf; hi = -inf;
  for e = 1:min(numel(h.ln{p}),o.w(p))
    row = o.off(p) + e; yy = o.Y(row,idx);
    set(h.ln{p}(e),'XData',tt,'YData',yy);
    lo = min(lo,min(yy)); hi = max(hi,max(yy));
    if o.w(p) == 1, nm = o.sname{p}; else, nm = sprintf('%s(%d)',o.sname{p},e); end
    set(h.tx{p}(e),'String',sprintf('%s = %.6g',nm,o.Y(row,n)));
  end
  set(h.ax(p),'XLim',xl);
  if o.auto && isfinite(lo) && isfinite(hi)
    if hi - lo < 1e-9, pd = max(0.5,abs(hi)*0.1); else, pd = 0.1*(hi - lo); end
    set(h.ax(p),'YLim',[lo - pd, hi + pd]);
  end
end
end

function L = sc_info(S,L)
if S.nsc < 1, return; end
L{end+1} = sprintf('Scopes detected: %d  (click one in the SCOPES list)',S.nsc);
for k = 1:min(3,S.nsc)
  o = S.sc{k}; s = '-';
  if o.init && o.n > 0
    v = o.cur(1:min(3,numel(o.cur)))';
    s = strjoin(arrayfun(@(a) sprintf('%.4g',a),v,'UniformOutput',false),', ');
  end
  L{end+1} = sprintf('  [%d] %s: %s',k,o.name,s);
end
end

function sc_closeall(S)
for k = 1:S.nsc
  o = S.sc{k};
  if ~isempty(o.fig) && ishandle(o.fig), delete(o.fig); end
end
try, delete(findall(0,'Type','figure','-regexp','Tag',['^VAM2_SCOPE_' S.mdl '_\d+$'])); catch, end
end
