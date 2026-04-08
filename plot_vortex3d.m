%% ============================================
% 3D Wake Vortex Visualization
% Standard body-axis version
%
% Axes:
%   x_b : forward positive
%   y_b : right positive
%   z_b : downward positive
%
% Therefore wake mainly exists at x < 0 (aft region)
% =============================================

clearvars -except out x_data y_data z_data
close all
clc

%% 1 读取Simulink轨迹
% 这里默认 out.x_data / y_data / z_data 也已经是标准 body 风格坐标
% 如果你的轨迹还是旧定义，需要额外转换

try
    x = out.x_data;
    y = out.y_data;
    z = out.z_data;
catch
    x = x_data;
    y = y_data;
    z = z_data;
end

if size(x,2) > 1
    x = x(:,2);
    y = y(:,2);
    z = z(:,2);
end

x = x(:);
y = y(:);
z = z(:);

%% 2 尾涡参数（要与Simulink一致）
Gamma = 17;         % circulation
b_v   = 12;         % vortex spacing
r_c0  = 0.6;        % initial core radius
L_d   = 96;         % downstream decay length

x_on   = 20;
x_full = 60;

use_exp_decay    = 1;
U_ref            = 150;
enable_sink      = 1;
enable_diffusion = 1;

%% 3 建立空间网格（标准 body 坐标）
% x<0 表示在加油机后方
x_range = -120:4:20;
y_range = -30:2:30;
z_range = -20:1:10;

[X,Y,Z] = meshgrid(x_range, y_range, z_range);

U = zeros(size(X));
V = zeros(size(X));
W = zeros(size(X));

%% 4 计算风场
for i = 1:numel(X)

    xr = X(i);   % body x, forward positive
    yr = Y(i);   % body y, right positive
    zr = Z(i);   % body z, downward positive

    [u,v,w,~,~,~,~] = tailVortexPair_HB( ...
        xr, yr, zr, ...
        Gamma, b_v, r_c0, L_d, ...
        x_on, x_full, ...
        use_exp_decay, ...
        U_ref, ...
        enable_sink, ...
        enable_diffusion);

    U(i) = u;
    V(i) = v;
    W(i) = w;
end

Vmag = sqrt(U.^2 + V.^2 + W.^2);

%% 5 三维图
figure('Color','w')

% 查看后方 40 m 截面
x_slice = -40;
hs = slice(X,Y,Z,Vmag,x_slice,[],[]);
set(hs,'EdgeColor','none','FaceColor','interp');

shading interp
colormap(jet)

cb = colorbar;
cb.Label.String = 'Velocity magnitude (m/s)';

xlabel('x_b (m)')
ylabel('y_b (m)')
zlabel('z_b (m)')
title({'Wake Vortex Velocity Magnitude', ...
       'Standard body axes: x forward+, y right+, z down+'})

grid on
axis equal
view(3)
hold on

%% 6 流线
% 从后方区域发射流线
startx = -25 * ones(16,1);
starty = linspace(-12,12,16)';
startz = 3 * ones(16,1);   % z>0 means below tanker

h_stream = streamline(X,Y,Z,U,V,W,startx,starty,startz);
set(h_stream,'Color',[0 0.45 0.9],'LineWidth',1.2);

%% 7 风矢量场
step_x = 4;
step_y = 3;
step_z = 3;

hq = quiver3( ...
    X(1:step_y:end,1:step_x:end,1:step_z:end), ...
    Y(1:step_y:end,1:step_x:end,1:step_z:end), ...
    Z(1:step_y:end,1:step_x:end,1:step_z:end), ...
    U(1:step_y:end,1:step_x:end,1:step_z:end), ...
    V(1:step_y:end,1:step_x:end,1:step_z:end), ...
    W(1:step_y:end,1:step_x:end,1:step_z:end), ...
    1.8,'k');

hq.LineWidth = 0.7;
hq.MaxHeadSize = 0.8;

%% 8 Receiver轨迹
h_traj = plot3(x,y,z,'r','LineWidth',2.5);

plot3(x(1),  y(1),  z(1),  'go', 'MarkerFaceColor','g', 'MarkerSize',6);
plot3(x(end),y(end),z(end),'mo', 'MarkerFaceColor','m', 'MarkerSize',6);

%% 9 尾涡核心轨迹（标准 body 坐标）
% 左涡在负 y，右涡在正 y
x_core = linspace(min(x_range), -0.1, 200);

y1 = -b_v/2;   % left vortex
y2 =  b_v/2;   % right vortex

z_core = zeros(size(x_core));

for k = 1:numel(x_core)
    xd = max(-x_core(k),0);   % downstream distance

    if U_ref < 1e-3
        t_age = 0;
    else
        t_age = xd / U_ref;
    end

    if enable_sink == 1
        ws = Gamma / (4*pi*b_v);
        z_core(k) = ws * t_age;
    else
        z_core(k) = 0;
    end
end

h_core1 = plot3(x_core, y1*ones(size(x_core)), z_core, ...
    'k--','LineWidth',1.5);
h_core2 = plot3(x_core, y2*ones(size(x_core)), z_core, ...
    'k--','LineWidth',1.5);

x_mark = -40;              % aft 40 m in body axes
xd = max(-x_mark,0);

if U_ref < 1e-3
    t_age = 0;
else
    t_age = xd / U_ref;
end

if enable_sink == 1
    ws = Gamma / (4*pi*b_v);
    z_mark = ws * t_age;
else
    z_mark = 0;
end

plot3(x_mark, y1, z_mark, 'ko', 'MarkerFaceColor','k', 'MarkerSize',7)
plot3(x_mark, y2, z_mark, 'ko', 'MarkerFaceColor','k', 'MarkerSize',7)

%% 10 图例与坐标范围
xlim([min(x_range), max(x_range)])
ylim([min(y_range), max(y_range)])
zlim([min(z_range), max(z_range)])

legend([hs, h_stream(1), hq, h_traj, h_core1], ...
    {'Velocity slice','Streamlines','Wind vectors','Receiver trajectory','Vortex core path'}, ...
    'Location','northwest')

%% =========================================
%% 2D YZ 切片 (at body x = -40 m)
%% =========================================
x_cut = -40;

[~, ix] = min(abs(x_range - x_cut));

Vmag_slice = squeeze(Vmag(:, ix, :));
Y_slice    = squeeze(Y(:, ix, :));
Z_slice    = squeeze(Z(:, ix, :));

figure('Color','w')

contourf(Y_slice, Z_slice, Vmag_slice, 30, 'LineColor','none')
hold on

V_slice = squeeze(V(:, ix, :));
W_slice = squeeze(W(:, ix, :));

quiver(Y_slice, Z_slice, V_slice, W_slice, 'k')

colorbar
colormap(jet)

xlabel('y_b (m)')
ylabel('z_b (m)')
title(['Wake cross section at body x = ', num2str(x_range(ix)), ...
       ' m  (y right+, z down+)'])

axis equal
grid on