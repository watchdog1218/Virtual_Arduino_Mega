classdef vam2_Sc < handle
  % state of one Scope block seen by the Virtual Arduino engine (handle class: buffers are updated in place)
  properties
    path = ''; name = ''; nin = 1; sname = {};
    init = false; w = zeros(1,1); off = zeros(1,1); Wt = 0; cap = 40000; n = 0; t = zeros(1,0); Y = zeros(0,0); cur = zeros(0,1);
    span = 10; paused = false; auto = true; fig = []; h = struct();
  end
end
