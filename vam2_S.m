classdef vam2_S < handle
  % state container of the Virtual Arduino Mega engine v2 (handle class)
  properties
    blk = ''; mdl = ''; alive = false; cfg = ''; realtime = true; speed = 1; noise = false;
    nb = 0; bpath = {}; bkind = zeros(1,0); bpin = zeros(1,0); bpin2 = zeros(1,0);
    bval = zeros(1,0); bout = zeros(1,0); bmeta = {}; bvec = {}; bprof = zeros(1,0);
    unsupported = {}; lis = {};
    lvl = zeros(1,70); acc = zeros(1,70); avg = zeros(1,70); accT = 0; newWin = false;
    mode = zeros(1,70); flash = -ones(1,70); claimed = false(1,70); pwmF = zeros(1,70);
    pin_in = nan(1,70); pin_own = zeros(1,70); modpins = zeros(1,0); hasIn = false; drag = [];
    tcur = 0; wall0 = []; nextDraw = 0; nextInfo = 0;
    mods = {}; ser = ''; serDirty = false; txAct = -1;
    nsc = 0; sc = {}; lstSc = []; txtSc = [];
    fig = []; ax = []; axm = []; axi = []; pnl = []; h = struct(); ctl = {}; txtSer = []; txtInfo = []; btn = [];
  end
end
