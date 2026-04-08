%% 参数设置
V = 200;        % 飞行速度 m/s
Lu = 533.4;    % 纵向尺度 m
Lv = 266.7;    % 侧向尺度
Lw = 266.7;    % 垂向尺度

sigma_u = 3; % m/s   轻度=1，中度=3，重度=8
sigma_v = 3; 
sigma_w = 3;

%% 建立连续 Dryden 系统
s = tf('s');

Gu = sigma_u*sqrt(2*V/Lu)/(s + V/Lu);
Gv = sigma_v*sqrt(3*V/Lv)/(s + V/Lv);
Gw = sigma_w*sqrt(3*V/Lw)/(s + V/Lw);

%% 离散化
Ts = 0.01; % 采样周期
Gu_d = c2d(Gu, Ts, 'tustin');
Gv_d = c2d(Gv, Ts, 'tustin');
Gw_d = c2d(Gw, Ts, 'tustin');

%% 生成白噪声驱动
t = 0:Ts:100;
N = length(t);

wu = randn(N,1);
wv = randn(N,1);
ww = randn(N,1);

ug = lsim(Gu_d, wu, t); % x方向风速
vg = lsim(Gv_d, wv, t); % y方向风速
wg = lsim(Gw_d, ww, t); % z方向风速

%% 锥套参数
md = 30;  ld = 15;  xi = 0.5;  rho = 1.225;  rd = 0.3;

N = length(ug);  % 与Dryden输出长度一致

% 初始化状态
x = zeros(N,1);
dx = zeros(N,1);
ddx = zeros(N,1);
y = zeros(N,1);
z = zeros(N,1);
dy = zeros(N,1);
dz = zeros(N,1);
ddy = zeros(N,1);
ddz = zeros(N,1);

for i = 2:N
    % 阻力项
    Fx_D = 0.5 * rho * (ug(i)^2) * xi * (pi*rd^2/4) * sign(ug(i));
    Fx_wind = 0.5 * rho * ((ug(i)-dx(i-1))^2) * xi * (pi*rd^2/4) * sign(ug(i)-dx(i-1));
    Fy_D = 10*0.5 * rho * (vg(i)^2) * xi * (pi*rd^2/4) * sign(vg(i));
    Fz_D = 10*0.5 * rho * (wg(i)^2) * xi * (pi*rd^2/4) * sign(wg(i));
    Fy_wind = 10*0.5 * rho * ((vg(i)-dy(i-1))^2) * xi * (pi*rd^2/4) * sign(vg(i)-dy(i-1));
    Fz_wind = 10*0.5 * rho * ((wg(i)-dz(i-1))^2) * xi * (pi*rd^2/4) * sign(wg(i)-dz(i-1));
    % x方向非线性动力学
    x_ratio = min(max(x(i-1)/ld,-0.999),0.999);
    ddx(i) = (Fx_wind - Fx_D * x_ratio/sqrt(1-x_ratio^2) - xi*dx(i-1))/md;
    dx(i) = dx(i-1) + ddx(i)*Ts;
    x(i) = x(i-1) + dx(i)*Ts;
    
    % y方向非线性动力学
    y_ratio = min(max(y(i-1)/ld,-0.999),0.999);
    ddy(i) = (Fy_wind - Fy_D * y_ratio/sqrt(1-y_ratio^2) - 10*xi*dy(i-1))/md;
    dy(i) = dy(i-1) + ddy(i)*Ts;
    y(i) = y(i-1) + dy(i)*Ts;
    
    % z方向非线性动力学
    z_ratio = min(max(z(i-1)/ld,-0.999),0.999);
    ddz(i) = (Fz_wind - Fz_D * z_ratio/sqrt(1-z_ratio^2) - 10*xi*dz(i-1))/md;
    dz(i) = dz(i-1) + ddz(i)*Ts;
    z(i) = z(i-1) + dz(i)*Ts;
end

%% 绘图
figure
subplot(3,1,1); plot(t,x); ylabel('x (m)'); title('锥套 x方向位移量');
subplot(3,1,2); plot(t,y); ylabel('y (m)'); title('锥套 y方向位移量');
subplot(3,1,3); plot(t,z); ylabel('z (m)'); title('锥套 z方向位移量');
xlabel('Time (s)');
