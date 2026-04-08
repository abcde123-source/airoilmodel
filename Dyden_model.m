%%    参数设置
V = 200;        % 飞行速度 m/s
Lu = 533.4;    % 纵向尺度 m
Lv = 566.7;    %紊流尺度
Lw = 266.7;

sigma_u = 3; % m/s             紊流强度=1--轻度；=3--中度；=8--重度
sigma_v = 3; 
sigma_w = 3;

%% 建立连续系统
s = tf('s');

Gu = sigma_u*sqrt(2*V/Lu)/(s + V/Lu);
Gv = sigma_v*sqrt(3*V/Lv)/(s + V/Lv);
Gw = sigma_w*sqrt(3*V/Lw)/(s + V/Lw);

%% 离散化
Ts = 0.01; % 采样周期

Gu_d = c2d(Gu, Ts, 'tustin');
Gv_d = c2d(Gv, Ts, 'tustin');
Gw_d = c2d(Gw, Ts, 'tustin');

[numu,denu] = tfdata(Gu_d,'v');
[numv,denv] = tfdata(Gv_d,'v');
[numw,denw] = tfdata(Gw_d,'v');

%% 驱动白噪声，生成紊流
t = 0:Ts:100;
N = length(t);

wu = randn(N,1);
wv = randn(N,1);
ww = randn(N,1);

ug = lsim(Gu_d, wu, t);
vg = lsim(Gv_d, wv, t);
wg = lsim(Gw_d, ww, t);

%% 绘图
figure
subplot(3,1,1); plot(t,ug); ylabel('u_g (m/s)')
subplot(3,1,2); plot(t,vg); ylabel('v_g (m/s)')
subplot(3,1,3); plot(t,wg); ylabel('w_g (m/s)')
xlabel('Time (s)')

