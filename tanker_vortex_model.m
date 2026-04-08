clc; clear; close all;

%% ================== 1. 加油机与尾涡参数 ==================
m   = 1.5e5;       % kg
g   = 9.81;        % m/s^2
rho = 1.225;       % kg/m^3
V   = 230;         % m/s
b   = 60;          % m  翼展

Gamma = m*g/(rho*V*b);   % 环量
rc0   = 0.05*b;          % 初始涡核半径
nu_t  = 0.15;            % 湍流扩散系数

t = 10;                  % 尾流发展时间 (s)
rc = sqrt(rc0^2 + 4*nu_t*t);

%% ================== 2. 受油机采样平面 ==================
y = linspace(-40, 40, 150);    % 横向范围
z = linspace(-25, 10, 120);    % 垂向范围（下为负）

[Y,Z] = meshgrid(y,z);

Vy = zeros(size(Y));
Vz = zeros(size(Z));

%% ================== 3. 双尾涡诱导速度计算 ==================
for i = 1:numel(Y)

    % 左右尾涡位置
    yL = Y(i) - b/2;
    zL = Z(i);
    yR = Y(i) + b/2;
    zR = Z(i);

    rL = sqrt(yL^2 + zL^2) + 1e-6;
    rR = sqrt(yR^2 + zR^2) + 1e-6;

    % Hallock-Burnham 切向速度
    VtL =  Gamma/(2*pi*rL) * (1 - exp(-rL^2/rc^2));
    VtR = -Gamma/(2*pi*rR) * (1 - exp(-rR^2/rc^2));

    % 转为笛卡尔
    Vy(i) = -VtL*zL/rL - VtR*zR/rR;
    Vz(i) =  VtL*yL/rL + VtR*yR/rR;
end

%% ================== 4. 画图 ==================

% 下洗速度云图
figure;
contourf(Y, Z, Vz, 30, 'LineColor', 'none');
colorbar;
xlabel('y 横向 (m)');
ylabel('z 垂向 (m)');
title('加油机尾流涡诱导下洗速度 V_z (m/s)');
axis equal tight;

% 横向诱导速度云图
figure;
contourf(Y, Z, Vy, 30, 'LineColor', 'none');
colorbar;
xlabel('y 横向 (m)');
ylabel('z 垂向 (m)');
title('加油机尾流涡诱导横向速度 V_y (m/s)');
axis equal tight;

% 合速度矢量图
figure;
quiver(Y, Z, Vy, Vz, 'k');
xlabel('y 横向 (m)');
ylabel('z 垂向 (m)');
title('尾流涡诱导速度矢量场');
axis equal tight;
%%  接口封装
function [vy, vz] = tankerWake(y, z, t, param)
% 加油机尾流涡模型（可用于仿真）

rc = sqrt(param.rc0^2 + 4*param.nu_t*t);

% 左右尾涡
yL = y - param.b/2;   zL = z;
yR = y + param.b/2;   zR = z;

rL = sqrt(yL^2 + zL^2) + 1e-6;
rR = sqrt(yR^2 + zR^2) + 1e-6;

VtL =  param.Gamma/(2*pi*rL) * (1 - exp(-rL^2/rc^2));
VtR = -param.Gamma/(2*pi*rR) * (1 - exp(-rR^2/rc^2));

vy = -VtL*zL/rL - VtR*zR/rR;
vz =  VtL*yL/rL + VtR*yR/rR;
end

