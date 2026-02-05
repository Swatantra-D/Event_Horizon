%% Plot timeseries for first subject
% Load timeseries data
clear all; close all; clc;

% data_path = 'C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd.mat';
data_path = "C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd_std_bp.mat";
data = load(data_path);

% Display variable names to understand structure
disp('Variables in the loaded file:');
disp(fieldnames(data));

% Get the main data variable (typically the first field)
field_names = fieldnames(data);
timeseries_data = data.(field_names{1});

% Display dimensions
disp(['Data dimensions: ' num2str(size(timeseries_data))]);

% Extract first subject's timeseries
% Assuming structure is either [subjects x timepoints x ROIs] or [timepoints x ROIs x subjects]
% or [ROIs x timepoints x subjects]
dims = size(timeseries_data);
disp(['Number of dimensions: ' num2str(length(dims))]);

% Try to extract first subject's data
if length(dims) == 3
    % Check which dimension is likely subjects (usually smallest or last)
    [~, min_idx] = min(dims);
    
    if min_idx == 1
        first_subject = squeeze(timeseries_data(1, :, :));
    elseif min_idx == 3
        first_subject = squeeze(timeseries_data(:, :, 1));
    else
        first_subject = squeeze(timeseries_data(:, 1, :));
    end
elseif length(dims) == 2
    % Data might be [timepoints x ROIs] for a single subject already
    first_subject = timeseries_data;
else
    error('Unexpected data dimensions');
end

% Plot the timeseries
figure('Position', [100, 100, 1200, 600]);

% Plot all ROIs
subplot(2,1,1);
plot(first_subject);
xlabel('Time Points');
ylabel('Signal');
title('Timeseries for First Subject - All ROIs');
legend('Location', 'eastoutside');
grid on;

% Plot mean across ROIs
subplot(2,1,2);
plot(mean(first_subject, 2), 'LineWidth', 2);
xlabel('Time Points');
ylabel('Mean Signal');
title('Mean Timeseries for First Subject (averaged across ROIs)');
grid on;

% Display some statistics
disp('First subject timeseries statistics:');
disp(['Size: ' num2str(size(first_subject))]);
disp(['Mean: ' num2str(mean(first_subject(:)))]);
disp(['Std: ' num2str(std(first_subject(:)))]);
disp(['Min: ' num2str(min(first_subject(:)))]);
disp(['Max: ' num2str(max(first_subject(:)))]);

%% Check if data is bandpassed - Frequency Analysis
% Assume TR (repetition time) - common fMRI values are 0.72s, 1s, 2s, etc.
% You may need to adjust this based on your actual TR
TR = 2.47; % seconds - adjust if you know the actual TR
Fs = 1/TR; % Sampling frequency (Hz)

% Take mean timeseries across ROIs for frequency analysis
mean_ts = mean(first_subject, 2);
N = length(mean_ts);

% Detrend the signal
mean_ts_detrended = detrend(mean_ts);

% Compute power spectral density using pwelch
figure('Position', [100, 100, 1200, 800]);

subplot(3,1,1);
[pxx, f] = pwelch(mean_ts_detrended, [], [], [], Fs);
plot(f, 10*log10(pxx), 'LineWidth', 1.5);
xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Power Spectral Density - Mean Timeseries');
grid on;
xlim([0 min(0.25, Fs/2)]); % Focus on physiologically relevant frequencies

% Also compute FFT for a cleaner view
subplot(3,1,2);
Y = fft(mean_ts_detrended);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f_fft = Fs*(0:(N/2))/N;
plot(f_fft, P1, 'LineWidth', 1.5);
xlabel('Frequency (Hz)');
ylabel('|Amplitude|');
title('Single-Sided Amplitude Spectrum');
grid on;
xlim([0 min(0.25, Fs/2)]);

% Plot for multiple ROIs to check consistency
subplot(3,1,3);
n_rois_to_plot = min(5, size(first_subject, 2)); % Plot up to 5 ROIs
hold on;
for roi = 1:n_rois_to_plot
    roi_ts = detrend(first_subject(:, roi));
    [pxx_roi, f_roi] = pwelch(roi_ts, [], [], [], Fs);
    plot(f_roi, 10*log10(pxx_roi), 'LineWidth', 1, 'DisplayName', ['ROI ' num2str(roi)]);
end
xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title(['Power Spectral Density - First ' num2str(n_rois_to_plot) ' ROIs']);
legend('show');
grid on;
xlim([0 min(0.25, Fs/2)]);
hold off;

% Check for bandpass characteristics
disp(' ');
disp('=== BANDPASS FILTER CHECK ===');
disp(['Sampling frequency: ' num2str(Fs) ' Hz']);
disp(['Nyquist frequency: ' num2str(Fs/2) ' Hz']);

% Find dominant frequency range
[pxx_check, f_check] = pwelch(mean_ts_detrended, [], [], 2048, Fs);
[~, max_idx] = max(pxx_check);
disp(['Peak power at frequency: ' num2str(f_check(max_idx)) ' Hz']);

% Check power in different frequency bands
low_freq = f_check < 0.01;
very_low_freq = f_check < 0.008;
high_freq = f_check > 0.15;
typical_band = (f_check >= 0.01) & (f_check <= 0.1);

power_low = sum(pxx_check(low_freq));
power_very_low = sum(pxx_check(very_low_freq));
power_high = sum(pxx_check(high_freq));
power_typical = sum(pxx_check(typical_band));
total_power = sum(pxx_check);

disp(['Power below 0.01 Hz: ' num2str(100*power_low/total_power, '%.2f') '%']);
disp(['Power below 0.008 Hz: ' num2str(100*power_very_low/total_power, '%.2f') '%']);
disp(['Power above 0.15 Hz: ' num2str(100*power_high/total_power, '%.2f') '%']);
disp(['Power in 0.01-0.1 Hz band: ' num2str(100*power_typical/total_power, '%.2f') '%']);

if power_typical/total_power > 0.7
    disp('=> Data appears to be BANDPASSED (most power in 0.01-0.1 Hz)');
elseif power_very_low/total_power > 0.3
    disp('=> Data appears to have strong LOW FREQUENCY components (may not be high-pass filtered)');
else
    disp('=> Frequency distribution is UNCLEAR - check the plots');
end
