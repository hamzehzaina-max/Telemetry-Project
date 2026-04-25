% Generate extra Results-section figures for BM520 report:
% 1) True vs estimated symbol scatter (MMSE and MMSE+NN)
% 2) Residual error histograms (MMSE and MMSE+NN)
%
% Output folder: c:\Telemetry\results_extra

clear;
clc;
close all;
rng(21);

thisDir = fileparts(mfilename('fullpath'));
if ~isempty(thisDir) && ~contains(path, thisDir)
    addpath(thisDir);
end

if exist('train_nn_refiner', 'file') ~= 2
    error('Missing train_nn_refiner.m in %s', thisDir);
end

% Simulation settings (small run)
cfg.Nt = 2;
cfg.Nr = 2;
cfg.snrDbList = 0:2:20;
cfg.trainSnrDbList = 0:2:20;
cfg.nTrain = 3000;
cfg.nTestPerSnr = 800;
cfg.interferencePower = 0;

snrProbe = 10;     % Figure point for residual/scatter
nSamples = 3000;   % Number of symbols for figure generation

outDir = fullfile(thisDir, 'results_extra');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

fprintf('Training NN for additional result figures...\n');
net = train_nn_refiner(cfg);

% Collect symbol-level samples at probe SNR
trueSym = zeros(cfg.Nt, nSamples);
mmseSym = zeros(cfg.Nt, nSamples);
nnSym = zeros(cfg.Nt, nSamples);

for k = 1:nSamples
    bits = randi([0 1], cfg.Nt, 1);
    x = 2 * bits - 1;

    H = (randn(cfg.Nr, cfg.Nt) + 1i * randn(cfg.Nr, cfg.Nt)) / sqrt(2);
    snrLin = 10^(snrProbe / 10);
    sigma2 = 1 / snrLin;
    n = sqrt(sigma2 / 2) * (randn(cfg.Nr, 1) + 1i * randn(cfg.Nr, 1));
    y = H * x + n;

    Wmmse = (H' * H + sigma2 * eye(cfg.Nt)) \ (H');
    xMMSE = Wmmse * y;

    feat = [real(xMMSE); imag(xMMSE)];
    xNN = net(feat);

    trueSym(:, k) = x;
    mmseSym(:, k) = xMMSE;
    nnSym(:, k) = xNN;
end

% Flatten for plotting
t = trueSym(:);
m = real(mmseSym(:));
nnh = nnSym(:);

% Figure 1: True vs estimated scatter
figure('Color', 'w');
scatter(t, m, 8, 'filled', 'MarkerFaceAlpha', 0.20); hold on;
scatter(t, nnh, 8, 'filled', 'MarkerFaceAlpha', 0.20);
grid on;
xlabel('True BPSK symbol');
ylabel('Estimated symbol value');
title(sprintf('True vs Estimated Symbols at %d dB', snrProbe));
legend('MMSE estimate', 'MMSE+NN estimate', 'Location', 'best');
saveas(gcf, fullfile(outDir, 'True_vs_Estimated_Symbols_10dB.png'));

% Figure 2: Residual histograms
resMMSE = m - t;
resNN = nnh - t;

figure('Color', 'w');
histogram(resMMSE, 60, 'Normalization', 'pdf'); hold on;
histogram(resNN, 60, 'Normalization', 'pdf');
grid on;
xlabel('Residual error (estimate - true)');
ylabel('Density');
title(sprintf('Residual Error Distribution at %d dB', snrProbe));
legend('MMSE residual', 'MMSE+NN residual', 'Location', 'best');
saveas(gcf, fullfile(outDir, 'Residual_Error_Histogram_10dB.png'));

% Optional CSV summary for this section
summaryRows = {
    'SNR_dB', snrProbe;
    'MSE_MMSE', mean((m - t).^2);
    'MSE_MMSE_NN', mean((nnh - t).^2);
    'MeanAbsErr_MMSE', mean(abs(m - t));
    'MeanAbsErr_MMSE_NN', mean(abs(nnh - t));
    };
T = cell2table(summaryRows, 'VariableNames', {'Metric', 'Value'});
writetable(T, fullfile(outDir, 'Residual_Summary_10dB.csv'));

fprintf('\nSaved extra results figures to: %s\n', outDir);
fprintf('- True_vs_Estimated_Symbols_10dB.png\n');
fprintf('- Residual_Error_Histogram_10dB.png\n');
fprintf('- Residual_Summary_10dB.csv\n');

