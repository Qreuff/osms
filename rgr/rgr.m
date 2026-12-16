clc; clear; close all;

NUM = 16;
Gpoly = [1 0 0 0 0 1 1 1];
M = length(Gpoly) - 1;
Glen = 31;
N = 10;
fs = 1000;
H = 8;

%1
name = input('1 введите имя и фамилию: ', 's');

%2
data = ascii_encode(name);
L = length(data);
fprintf('2 L = %d бит\n', L);

figure;
stairs(data);
ylim([-0.5 1.5]);
grid on;
title('2 L последовательность из битов');
xlabel('бит');
ylabel('значение');

%3
header = dec2bin(length(name), H) - '0';
fprintf('3 заголовок (число символов): %s\n', num2str(header, '%d'));
crc = crc_div([header data zeros(1, M)], Gpoly);
fprintf('3 CRC: %s\n', num2str(crc, '%d'));
data_crc = [header data crc];

%4
sync  = gold_seq(mod(NUM, 32), mod(NUM + 7, 32), Glen);
frame = [sync data_crc];
F = length(frame);

figure;
stairs(frame);
ylim([-0.5 1.5]);
grid on;
title('4 синхронизация');
xlabel('бит');
ylabel('значение');

%5
tx = repelem(frame, N);
total = length(tx);

figure;
plot(tx);
ylim([-0.5 1.5]);
grid on;
title('5 умножение битов');
xlabel('бит');
ylabel('значение');

%6
shift = input(sprintf('6 введите число от 0 до %d (задержка): ', total));
Signal = zeros(1, 2*total);
Signal(shift+1 : shift+total) = tx;

figure;
plot(Signal);
ylim([-0.5 1.5]);
grid on;
title('6 сигнал с задержкой');
xlabel('бит');
ylabel('значение');

%7
sigma = input('7 введите число для шума 0-1: ');
noise = normrnd(0, sigma, 1, length(Signal));
rx = Signal + noise;

figure;
hold on;
plot(0:shift-1, rx(1:shift), 'w');
plot(shift:shift+total-1, rx(shift+1:shift+total), 'b');
plot(shift+total:length(rx)-1, rx(shift+total+1:end), 'w');
grid on;
xlabel('временные отсчёты');
ylabel('амплитуда');
title('принятый сигнал с шумом');

%8
ref = repelem(sync, N);
[start, c] = corr_rx(rx, ref);
fprintf('8 синхропоследовательность начинается с %d (введено %d)\n', start - 1, shift);
rx_cut = rx(start:end);

figure; 
plot(c);
grid on;
title('8 корреляция принятого сигнала с синхропоследовательностью');
xlabel('отсчеты');
ylabel('корреляция');

%9
P = N / 2;

head_bits = detect_bits(rx_cut, N, Glen + H, P);%39
header_rx = head_bits(Glen+1 : Glen+H);%8
chars = bin2dec(char(header_rx + '0'));
L_rx  = 8 * chars;

nbits = Glen + H + L_rx + M;
nsamp = N * nbits;
fprintf('9 заголовок: %s, символов %d, бит данных %d\n', num2str(header_rx, '%d'), chars, L_rx);
fprintf('9 приемник обрабатывает %d бит, остальное отбрасывается\n', nbits);

last = min(start + nsamp - 1, length(rx));
rx_cut = rx(start : last);
fprintf('9 отброшено до пакета: %d отсчетов, после пакета: %d\n', start - 1, length(rx) - last);

bits_rx = detect_bits(rx_cut, N, nbits, P);

%10
bits_rx = bits_rx(Glen+1 : end);

%11
r = crc_div(bits_rx, Gpoly);
if any(r)
    disp('11 ошибка CRC не сошлось');
else
    disp('11 ошибок нет');
end

%12
if ~any(r)
    text_rx = ascii_decode(bits_rx(H+1 : end-M));
    fprintf('12 текст на приеме:  %s\n', text_rx);
end

%13
N_fft = length(Signal);
f = (-N_fft/2 : N_fft/2 - 1) * (fs / N_fft);

figure;
subplot(2, 1, 1);
plot(f, abs(fftshift(fft(Signal))) / N_fft, 'b');
ylim([0 0.06]); grid on;
title('13 cпектр передаваемого сигнала');
xlabel('частота'); ylabel('амплитуда');

subplot(2, 1, 2);
plot(f, abs(fftshift(fft(rx))) / N_fft, 'r');
ylim([0 0.06]); grid on;
title('13 спектр принимаемого сигнала (с шумом)');
xlabel('частота'); ylabel('амплитуда');

sig_short  = repelem(frame, N / 2);
sig_medium = repelem(frame, N);
sig_long   = repelem(frame, 2 * N);

N_cmp = length(sig_long);
f_cmp = (-N_cmp/2 : N_cmp/2 - 1) * (fs / N_cmp);

S_short  = abs(fftshift(fft(sig_short  - mean(sig_short),  N_cmp)));
S_medium = abs(fftshift(fft(sig_medium - mean(sig_medium), N_cmp)));
S_long   = abs(fftshift(fft(sig_long   - mean(sig_long),   N_cmp)));

figure;
plot(f_cmp, S_short  / max(S_short),  'r'); hold on;
plot(f_cmp, S_medium / max(S_medium), 'b');
plot(f_cmp, S_long   / max(S_long),   'g');
grid on;
xlabel('частота, Гц'); ylabel('нормированная амплитуда');
title('13 спектры при разной длительности символа');
legend('короткие (N/2)', 'средние (N)', 'длинные (2*N)');

function bits = ascii_encode(text)
    bits = [];
    for i = 1:length(text)
        code = double(text(i));
        b = dec2bin(code, 8) - '0';
        bits = [bits b];
    end
end

function text = ascii_decode(bits)
    text = '';
    for i = 1:8:length(bits)
        b = bits(i:i+7);
        code = 0;
        for j = 1:8
            code = code * 2 + b(j);
        end
        text = [text char(code)];
    end
end

function r = crc_div(bits, G)
    n = length(G);
    for i = 1 : length(bits) - n + 1
        if bits(i) == 1
            bits(i : i+n-1) = xor(bits(i : i+n-1), G);
        end
    end
    r = bits(end-n+2 : end);
end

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

function [start, c] = corr_rx(rx, ref)
    ref = 2*ref - 1;
    n = length(ref);
    c = zeros(1, length(rx) - n + 1);
    for k = 1:length(c)
        segment = rx(k:k+n-1);
        c(k) = sum(segment .* ref) / ...
            (sqrt(sum(segment.^2)) * sqrt(sum(ref.^2)));
    end
    [~, start] = max(c);
end

function bits = detect_bits(rx, N, nbits, P)
    rx = [rx zeros(1, nbits*N)];
    bits = zeros(1, nbits);
    for k = 1:nbits
        s = sum(rx((k-1)*N + 1 : k*N));
        bits(k) = s > P;
    end
end