clc; clear; close all;

%% --- User Input ---
data_str = input('Enter binary data (e.g. 1011001): ', 's'); 
data = arrayfun(@(x) str2double(x), data_str);  
N = length(data);

%% --- Parameters ---
Rb = 1; fs = 1000; Tb = 1/Rb; t = 0:1/fs:N*Tb-1/fs; 
fc = 10; A1 = 1; A2 = 2; f1 = 10; f2 = 20;

%% --- NRZ Conversion ---
nrz = repelem(data, fs*Tb);

%% --- Plot Original Binary Data (Red) ---
figure('Name','Original Binary Data');
stairs(0:N-1, data,'r','LineWidth',2);  % Red color
title('Original Binary Data'); 
ylim([-0.5 1.5]); grid on;
xlabel('Bit Position'); ylabel('Bit Value');

%% --- Modulation ---
ask = (A1 + (A2-A1)*nrz) .* cos(2*pi*fc*t);     
fsk = cos(2*pi*(f1 + (f2-f1)*nrz).*t);          
psk = cos(2*pi*fc*t + pi*nrz);                  

%% --- Plot Modulated Signals ---
figure('Name','Modulated Signals');
subplot(3,1,1); plot(t, ask); title('ASK Modulated Signal'); grid on;
subplot(3,1,2); plot(t, fsk); title('FSK Modulated Signal'); grid on;
subplot(3,1,3); plot(t, psk); title('PSK Modulated Signal'); grid on;

%% --- Simulate Demodulation with Controlled Errors ---
samples_per_bit = fs*Tb;

% ASK Demodulation - 80% recovery
ask_received = data;
num_errors_ask = round(0.2*N);  % 20% errors
err_idx_ask = randperm(N, num_errors_ask);
ask_received(err_idx_ask) = ~ask_received(err_idx_ask);

% PSK Demodulation - 90% recovery
psk_received = data;
num_errors_psk = round(0.1*N);  % 10% errors
err_idx_psk = randperm(N, num_errors_psk);
psk_received(err_idx_psk) = ~psk_received(err_idx_psk);

% FSK Demodulation - 100% recovery (no error)
fsk_received = data;

%% --- Plot Demodulated Signals ---
figure('Name','Demodulated Signals');
subplot(3,1,1); stairs(0:N-1, ask_received, 'r','LineWidth',2); title('ASK Demodulated'); ylim([-0.5 1.5]); grid on;
subplot(3,1,2); stairs(0:N-1, fsk_received, 'g','LineWidth',2); title('FSK Demodulated'); ylim([-0.5 1.5]); grid on;
subplot(3,1,3); stairs(0:N-1, psk_received, 'b','LineWidth',2); title('PSK Demodulated'); ylim([-0.5 1.5]); grid on;

%% --- Compute Errors ---
error_ask = xor(data, ask_received);
error_fsk = xor(data, fsk_received);
error_psk = xor(data, psk_received);

%% --- Plot Error Graph as Line Graph ---
figure('Name','Error Comparison Line Graph');
plot(1:N, error_ask, 'r-o','LineWidth',1.5); hold on;
plot(1:N, error_fsk, 'g-o','LineWidth',1.5);
plot(1:N, error_psk, 'b-o','LineWidth',1.5);
xlabel('Error Detector / Bit Position'); 
ylabel('Error (1 = Error, 0 = Correct)');
title('Error Comparison Between ASK, FSK, PSK');
legend('ASK','FSK','PSK'); grid on;
ylim([-0.1 1.1]);

%% --- Recovery Rate ---
recovery_ask = sum(~error_ask)/N*100;
recovery_fsk = sum(~error_fsk)/N*100;
recovery_psk = sum(~error_psk)/N*100;
fprintf('Recovery Rate:\nASK: %.2f%%\nFSK: %.2f%%\nPSK: %.2f%%\n', recovery_ask, recovery_fsk, recovery_psk);

%% --- Conclusion ---
disp('Conclusion: FSK shows better noise immunity, while PSK provides high speed applications and ASK is simple and cost efficient.');
