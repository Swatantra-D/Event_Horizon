clear;

mat_path = "C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_hcp_with_age_no_bandpass.mat";
data = load(mat_path);

% Support a few common saved structures
if isfield(data, "rest_only")
    rest = data.rest_only.rest_ts;
    subject_ids = data.rest_only.subject_ids;
    ages = data.rest_only.age;
elseif isfield(data, "aligned_timeseries")
    rest = data.aligned_timeseries.rest_ts;
    subject_ids = data.aligned_timeseries.subject_ids;
    ages = data.aligned_timeseries.age;
else
    error("The loaded .mat file does not contain a recognized rest-timeseries structure.");
end

% Time-series format: [subjects x timepoints x ROIs]
[n_subjects, n_timepoints, n_rois] = size(rest);

% Rest TR (update if your file stores a different TR)
TR = 1.97;
Fs = 1 / TR;

fprintf('Rest: %d subjects x %d timepoints x %d ROIs\n', ...
    n_subjects, n_timepoints, n_rois);

% Remove mean per subject and ROI to reduce the DC component
rest = rest - mean(rest, 2, 'omitnan');

% FFT along time dimension
spectrum = fft(rest, [], 2);
power_spectrum = abs(spectrum / n_timepoints).^2;

% Keep one-sided spectrum
n_positive = floor(n_timepoints / 2) + 1;
power_spectrum = power_spectrum(:, 1:n_positive, :);

if n_timepoints > 2
    power_spectrum(:, 2:end-1, :) = 2 * power_spectrum(:, 2:end-1, :);
end

frequencies = (0:n_positive-1) * (Fs / n_timepoints);

% Average power across subjects and ROIs
mean_power = squeeze(mean(power_spectrum, [1 3], 'omitnan'));

% Exclude DC for peak detection
nonzero = frequencies > 0;
signal_power = mean_power(nonzero);
signal_frequencies = frequencies(nonzero);

[~, peak_idx] = max(signal_power);
peak_frequency = signal_frequencies(peak_idx);

% 95% central power band
cumulative_power = cumsum(signal_power) / sum(signal_power);
lower_idx = find(cumulative_power >= 0.025, 1, 'first');
upper_idx = find(cumulative_power >= 0.975, 1, 'first');
power_band = [signal_frequencies(lower_idx), signal_frequencies(upper_idx)];

fprintf('Peak frequency: %.4f Hz\n', peak_frequency);
fprintf('95%% power band: %.4f-%.4f Hz\n', power_band(1), power_band(2));

% Plot
figure('Color', 'w');
plot(frequencies, mean_power, 'LineWidth', 1.8, 'Color', [0 0.45 0.74]);
xlabel('Frequency (Hz)');
ylabel('Mean one-sided power');
title('Rest FFT power spectrum');
grid on;
xlim([0, Fs/2]);
hold on;
xline(peak_frequency, '--r', sprintf('Peak = %.3f Hz', peak_frequency), ...
    'LabelVerticalAlignment', 'bottom');
xline(1/60, '--k', '0.0167 Hz (60 s)', 'LabelVerticalAlignment', 'bottom');
legend('Rest', 'Peak', '60 s');