%% ============================================
% 3D Wake Vortex Visualization
% Hallock-Burnham vortex model
% =============================================



%% 1 读取Simulink轨迹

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

%% 2 尾涡参数

Gamma = 17;        % circulation
b_v   = 12;         % vortex spacing
r_c   = 0.8;        % core radius
L_d   = 96;        % decay distance

x_on  = 20;
x_full = 60;

use_exp_decay = 1;

%% 3 建立空间网格

x_range = -10:4:120;
y_range = -30:2:30;
z_range = -20:1:10;

[X,Y,Z] = meshgrid(x_range,y_range,z_range);

U = zeros(size(X));
V = zeros(size(X));
W = zeros(size(X));

%% 4 计算风场

for i = 1:numel(X)

    xr = X(i);
    yr = Y(i);
    zr = Z(i);

    [u,v,w,~,~,~] = tailVortexPair_HB( ...
        xr, yr, zr, ...
        Gamma, b_v, r_c, L_d, ...
        x_on, x_full, ...
        use_exp_decay);

    U(i) = u;
    V(i) = v;
    W(i) = w;

end

Vmag = sqrt(U.^2 + V.^2 + W.^2);

%% =========================================
%% 5 速度云图 (论文常用)
%% =========================================

figure

slice(X,Y,Z,Vmag,40,[],[])

shading interp
colormap(jet)
colorbar

xlabel('x (m)')
ylabel('y (m)')
zlabel('z (m)')

title('Wake Vortex Velocity Magnitude')

grid on
axis equal
view(3)

hold on

%% =========================================
%% 6 流线结构 (尾涡核心)
%% =========================================

startx = zeros(20,1)+5;
starty = linspace(-20,20,20)';
startz = -5*ones(20,1);

streamline(X,Y,Z,U,V,W,startx,starty,startz)

%% =========================================
%% 7 风矢量场
%% =========================================

step = 3;

quiver3(X(1:step:end,1:step:end,1:step:end), ...
        Y(1:step:end,1:step:end,1:step:end), ...
        Z(1:step:end,1:step:end,1:step:end), ...
        U(1:step:end,1:step:end,1:step:end), ...
        V(1:step:end,1:step:end,1:step:end), ...
        W(1:step:end,1:step:end,1:step:end), ...
        2,'k')

%% =========================================
%% 8 Receiver轨迹
%% =========================================

plot3(x,y,z,'r','LineWidth',3)

%% =========================================
%% 9 尾涡核心
%% =========================================

y1 =  b_v/2;
y2 = -b_v/2;

plot3(0,y1,0,'ko','MarkerFaceColor','k','MarkerSize',8)
plot3(0,y2,0,'ko','MarkerFaceColor','k','MarkerSize',8)

%% =========================================

legend('Velocity Field','Streamlines','Wind Vector','Receiver Trajectory')
