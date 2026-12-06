power_BS = 46;
power_UE = 24;
coef_BS = 21;
zapas_pr = 15;
zapas_INTERF = 1;
f_GHz = 1.8;
f_MHz = f_GHz * 1000;
BW_UL = 10e6;
BW_DL = 20e6;
NF_BS = 2.4;
NF_UE = 6;
SINR_UL = 4;
SINR_DL = 2;
MIMO = 3; 
Feeder = 2 + 0.4 + 0.5;
S_macro = 100;
S_micro = 4;
h_BS = 30;
h_ms = 1.5;
dh = 20;
w = 20;
b = 40;
phi = 60;

%ul
Therm_UL = -174 + 10 * log10(BW_UL);
RxSens_BS = NF_BS + Therm_UL + SINR_UL;
MAPL_UL = power_UE - Feeder + coef_BS + MIMO - zapas_INTERF - zapas_pr - RxSens_BS;

%dl
Therm_DL = -174 + 10 * log10(BW_DL);
RxSens_UE = NF_UE + Therm_DL + SINR_DL;
MAPL_DL = power_BS - Feeder + coef_BS + MIMO - zapas_INTERF - zapas_pr - RxSens_UE;

fprintf('RxSens BS = %.2f дБм\nRxSens UE = %.2f дБм\n', RxSens_BS, RxSens_UE);
fprintf('MAPL_UL = %.2f дБ\nMAPL_DL = %.2f дБ\n', MAPL_UL, MAPL_DL);

%3
% UMiNLOS
PL_umi = @(d) 26 * log10(f_GHz) + 22.7 + 36.7 * log10(d * 1000);

% COST231-Hata 
A = 46.3;
B = 33.9;
a_ms = 3.2 * (log10(11.75 * h_ms)) ^ 2 - 4.97;
s_big   = 44.9 - 6.55 * log10(f_MHz); % d >= 1 км
s_small = (47.88 + 13.9 * log10(f_MHz) - 13.9 * log10(h_BS)) / log10(50); % d < 1 км
PL_cost = @(d) A + B * log10(f_MHz) - 13.82 * log10(h_BS) - a_ms + (d>=1) .* s_big .* log10(d) + (d<1) .* s_small .* log10(d);

% Walfish-Ikegami
L11 = -18 * log10(1 + h_BS - dh);
ka = 54 - 0.8 * (h_BS - dh);
kd = 18;
kf = -4 + 0.7*(f_MHz/925 - 1);
if phi < 35
    L = -10 + 0.354 * phi;
elseif phi < 55
    L = 2.5 + 0.075 * phi;
else
    L = 4.0 - 0.114 * phi;
end
PL_wi = @(d) wi_nlos(d, f_MHz, w, b, dh, h_ms, L11, ka, kd, kf, L);

d = 0.01 : 0.001 : 5; % км
figure;
hold on;
grid on;
plot(d, PL_umi(d), 'r', 'LineWidth', 1.5);
plot(d, PL_cost(d), 'b', 'LineWidth', 1.5);
plot(d, PL_wi(d), 'g', 'LineWidth', 1.5);
xlabel('Расстояние d, км');
ylabel('Потери сигнала, дБ');
yline(MAPL_UL, 'b', 'LineWidth', 1.5);
yline(MAPL_DL, 'g--', 'LineWidth', 1.5);
legend('UMiNLOS', 'COST231-Hata', 'Walfish-Ikegami', sprintf('MAPL\\_UL=%.1f дБ', MAPL_UL), sprintf('MAPL\\_DL=%.1f дБ', MAPL_DL), 'Location', 'southeast');
title('Потери сигнала для f = 1.8 ГГц');

%4
d = 0.001:0.001:50;
R_UL = d(find(PL_cost(d) >= MAPL_UL, 1));
R_DL = d(find(PL_cost(d) >= MAPL_DL, 1));
R_macro = min(R_UL, R_DL);
S_site = 1.95*R_macro^2;
N_macro = ceil(S_macro/S_site);
fprintf('\nМакросоты: R_UL = %.3f км, R_DL = %.3f км, R = %.3f км\n', R_UL, R_DL, R_macro);
fprintf('Площадь одной БС = %.3f км**2, нужно БС: %d\n', S_site, N_macro);

d = 0.001:0.001:5;
r_UL = d(find(PL_umi(d) >= MAPL_UL, 1));
r_DL = d(find(PL_umi(d) >= MAPL_DL, 1));
R_micro = min(r_UL, r_DL);
S_site_m = 1.95*R_micro^2;
N_micro = ceil(S_micro/S_site_m);
fprintf('\nМикросоты: R_UL = %.0f м, R_DL = %.0f м, R = %.0f м\n', r_UL*1000, r_DL*1000, R_micro*1000);
fprintf('Площадь одной БС = %.3f км**2, нужно БС: %d\n', S_site_m, N_micro);

%Walfish-Ikegami
function PL = wi_nlos(d, f, w, b, dh, hms, L11, ka, kd, kf, Lori)
    L0 = 32.44 + 20*log10(f) + 20*log10(d);
    L1 = L11 + ka + kd*log10(d) + kf*log10(f) - 9*log10(b);
    L2 = -16.9 - 10*log10(w) + 10*log10(f) + 20*log10(dh - hms) + Lori;
    PL = L0 + (L1 + L2).*((L1 + L2) > 0);
end