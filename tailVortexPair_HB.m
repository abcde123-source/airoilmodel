function [ub, vb, wb, g, f, s, S] = tailVortexPair_HB( ...
    x_rel_b, y_rel_b, z_rel_b, ...
    Gamma, b_v, r_c0, L_d, ...
    x_on, x_full, ...
    use_exp_decay, ...
    U_ref, ...
    enable_sink, ...
    enable_diffusion)

% =========================================================
% Advanced Hallock-Burnham wake vortex model
% Standard body-axis version
%
% Body-axis convention:
%   x_rel_b : forward positive
%   y_rel_b : right positive
%   z_rel_b : downward positive
%
% Wake is behind tanker, so downstream distance is:
%   x_down = -x_rel_b
%
% Outputs:
%   ub, vb, wb : induced wind components in body axes
% =========================================================

%% 1) Convert body x to downstream distance
x_down = -x_rel_b;

%% 2) Wake formation gate
if x_full ~= x_on
    s = (x_down - x_on) / (x_full - x_on);
else
    s = 0;
end

s = min(max(s,0),1);
g = s*s*(3 - 2*s);

%% 3) Downstream decay
xd = max(x_down,0);

if L_d <= 0
    f = 1;
else
    if use_exp_decay == 1
        f = exp(-xd/L_d);
    else
        xx = xd/L_d;
        f = 1/(1+xx)^2;
    end
end

S = g*f;

%% 4) Wake age
if U_ref < 1e-3
    t_age = 0;
else
    t_age = xd / U_ref;
end

%% 5) Vortex sink
if enable_sink == 1
    ws = Gamma / (4*pi*b_v);
    z_sink = ws * t_age;   % z positive downward
else
    z_sink = 0;
end

%% 6) Core diffusion
if enable_diffusion == 1
    k_diff = 0.03;
    r_c = r_c0 + k_diff*t_age;
else
    r_c = r_c0;
end

%% 7) Vortex centers in standard body axes
% left vortex  -> negative y
% right vortex -> positive y
yL = -0.5*b_v;
yR =  0.5*b_v;
z0 = z_sink;

GammaL =  -Gamma;
GammaR =  Gamma;

%% 8) Induced velocity
[vL,wL] = oneVortexHB_body(y_rel_b, z_rel_b, yL, z0, GammaL, r_c);
[vR,wR] = oneVortexHB_body(y_rel_b, z_rel_b, yR, z0, GammaR, r_c);

vb = S*(vL + vR);
wb = S*(wL + wR);
ub = 0;

end

% =========================================================
% Single HB vortex in body-style yz plane
% y: right positive
% z: down positive
% =========================================================
function [v,w] = oneVortexHB_body(y,z,y0,z0,Gamma,rc)

dy = y - y0;
dz = z - z0;

r2 = dy*dy + dz*dz;
r  = sqrt(max(r2,1e-12));

Vtheta = (Gamma/(2*pi*r)) * (r2/(r2+rc*rc));

v = -Vtheta * dz/r;
w =  Vtheta * dy/r;

end