clc; clear; close all;

num = 16;
N   = 31;

x = mod(num, 32);
y = mod(num + 7, 32);

g1 = gold_seq(x, y, N);
disp('последовательность Голда:'); disp(g1);
b1 = 2*g1 - 1;

%2 автокорреляция
R = zeros(1, N);
for k = 0:N-1
    R(k+1) = sum(b1 .* circshift(b1, k)) / N;
end
disp(table((0:N-1)', R', 'VariableNames', {'Sdvig', 'R'}));

%3 вторая последовательность
g2 = gold_seq(mod(x+1, 32), mod(y-5, 32), N);
b2 = 2*g2 - 1;
disp('вторая последовательность:'); disp(g2);

%4 взаимная корреляция
c = xcorr(b1, b2, 0) / N;
fprintf('взаимная корреляция (xcorr) = %.4f\n', c);

%5
[ac, lags] = xcorr(b1, b1, 'coeff');
try
    acf = autocorr(b1, 'NumLags', N-1);
    disp('autocorr выполнен');
catch
    disp('autocorr недоступен');
end

%6 график
figure;
subplot(2,1,1);
stem(lags, ac, 'filled'); grid on;
xlabel('задержка'); ylabel('R');
title('автокорреляция');


function out = gold_seq(xv, yv, len)
    xr = bitget(xv, 5:-1:1);
    yr = bitget(yv, 5:-1:1);
    out = zeros(1, len);
    for n = 1:len
        out(n) = xor(xr(5), yr(5));
        fx = xor(xr(4), xr(5));
        fy = xor(yr(2), yr(5));
        xr = [fx, xr(1:4)];
        yr = [fy, yr(1:4)];
    end
end