clear; close all; clc;

data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_Dsk_common_subjects.mat");
movie = data.aligned_timeseries.movie_ts;
rest = data.aligned_timeseries.rest_ts;
smt = data.aligned_timeseries.smt_ts;

% The time-series dimension is [subjects x timepoints x ROIs].
% Movie and rest/SMT were acquired with different repetition times.
conditions = {"movie", movie, 2.47; "rest", rest, 1.97; "smt", smt, 1.97};

results = struct();
figure('Color', 'w');
hold on;

for condition_idx = 1:size(conditions, 1)
	condition_name = conditions{condition_idx, 1};
	timeseries_data = conditions{condition_idx, 2};
	TR = conditions{condition_idx, 3};
	Fs = 1 / TR;

	[n_subjects, n_timepoints, n_rois] = size(timeseries_data);
	fprintf('%s: %d subjects x %d timepoints x %d ROIs\n', ...
		condition_name, n_subjects, n_timepoints, n_rois);

	% Remove the mean separately for every subject and ROI.  This prevents
	% the large zero-frequency component from dominating the spectrum.
	timeseries_data = timeseries_data - mean(timeseries_data, 2, 'omitnan');

	% FFT along dimension 2, followed by averaging power across subjects/ROIs.
	spectrum = fft(timeseries_data, [], 2);
	power_spectrum = abs(spectrum / n_timepoints).^2;
	n_positive = floor(n_timepoints / 2) + 1;
	power_spectrum = power_spectrum(:, 1:n_positive, :);
	if n_timepoints > 2
		power_spectrum(:, 2:end-1, :) = 2 * power_spectrum(:, 2:end-1, :);
	end
	frequencies = (0:n_positive-1) * (Fs / n_timepoints);
	mean_power = squeeze(mean(power_spectrum, [1 3], 'omitnan'));

	% Exclude DC when identifying the signal peak and its power band.
	nonzero = frequencies > 0;
	signal_power = mean_power(nonzero);
	signal_frequencies = frequencies(nonzero);
	[~, peak_idx] = max(signal_power);
	peak_frequency = signal_frequencies(peak_idx);

	% Report the narrowest frequency interval containing 95% of power.
	cumulative_power = cumsum(signal_power) / sum(signal_power);
	lower_idx = find(cumulative_power >= 0.025, 1, 'first');
	upper_idx = find(cumulative_power >= 0.975, 1, 'first');
	power_band = [signal_frequencies(lower_idx), signal_frequencies(upper_idx)];

	results.(condition_name).frequency = frequencies;
	results.(condition_name).power = mean_power;
	results.(condition_name).peak_frequency = peak_frequency;
	results.(condition_name).power_band_95 = power_band;

	plot(frequencies, mean_power, 'LineWidth', 1.5, ...
		'DisplayName', char(condition_name));
	fprintf('  Peak frequency: %.4f Hz\n', peak_frequency);
	fprintf('  Central 95%% power band: %.4f-%.4f Hz\n', ...
		power_band(1), power_band(2));
end

xline(1 / 60, '--k', '0.0167 Hz (60 s)', 'LabelVerticalAlignment', 'bottom');
xlabel('Frequency (Hz)');
ylabel('Mean one-sided power');
title('Mean FFT power spectrum');
legend('Location', 'best');
grid on;
xlim([0, Fs / 2]);
hold off;