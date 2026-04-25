% Fresh results package for BM520 report requirements:
% 4.1 Performance Metrics: BER vs SNR (+ MSE/MAE/runtime)
% 4.2 Figures: original vs reconstructed, residuals, feature-style plot
% 4.3 Tables: summary tables for all tested methods
%
% Output folder: c:\Telemetry\results_fresh

clear;
clc;
close all;
rng(42);

outDir = fullfile(fileparts(mfilename('fullpath')), 'results_fresh');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

% --------------------------
% Configuration (fresh run)
% --------------------------
Nt = 2;
Nr = 2;
snrDbList = 0:2:20;
nTrain = 3500;
nTestPerSnr = 1200;
snrProbe = 10;      % for detailed reconstruction/residual figures
nProbeSamples = 300;

fprintf('Preparing fresh run in %s\n', outDir);

% --------------------------
% Train MMSE-refinement NN
% --------------------------
fprintf('Training MMSE-refinement NN...\n');
netMMSE = train_mmse_refiner_local(Nt, Nr, nTrain, snrDbList);

% --------------------------
% Train no-CSI NN (y-only)
% --------------------------
fprintf('Training no-CSI NN...\n');
netNoCsi = train_no_csi_local(Nt, Nr, nTrain, snrDbList);

% --------------------------
% Evaluate BER + metrics
% --------------------------
fprintf('Evaluating BER and metrics...\n');
berZF = zeros(size(snrDbList));
berMMSE = zeros(size(snrDbList));
berMMSE_NN = zeros(size(snrDbList));
berNoCSI_NN = zeros(size(snrDbList));

mseZF = zeros(size(snrDbList));
mseMMSE = zeros(size(snrDbList));
mseMMSE_NN = zeros(size(snrDbList));
mseNoCSI_NN = zeros(size(snrDbList));

maeZF = zeros(size(snrDbList));
maeMMSE = zeros(size(snrDbList));
maeMMSE_NN = zeros(size(snrDbList));
maeNoCSI_NN = zeros(size(snrDbList));

tZF = zeros(size(snrDbList));
tMMSE = zeros(size(snrDbList));
tMMSE_NN = zeros(size(snrDbList));
tNoCSI_NN = zeros(size(snrDbList));

for i = 1:numel(snrDbList)
    snrDb = snrDbList(i);

    errZF = 0; errMMSE = 0; errMMSE_NN = 0; errNoCsi = 0;
    mseAccZF = 0; mseAccMMSE = 0; mseAccMMSE_NN = 0; mseAccNoCsi = 0;
    maeAccZF = 0; maeAccMMSE = 0; maeAccMMSE_NN = 0; maeAccNoCsi = 0;
    bitsTotal = 0;
    tAccZF = 0; tAccMMSE = 0; tAccMMSE_NN = 0; tAccNoCsi = 0;

    for k = 1:nTestPerSnr
        bits = randi([0 1], Nt, 1);
        x = 2 * bits - 1; % BPSK

        H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
        snrLin = 10^(snrDb / 10);
        sigma2 = 1 / snrLin;
        n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
        y = H * x + n;

        % ZF
        tt = tic;
        xZF = pinv(H) * y;
        tAccZF = tAccZF + toc(tt);
        bZF = real(xZF) > 0;

        % MMSE
        tt = tic;
        W = (H' * H + sigma2 * eye(Nt)) \ (H');
        xMMSE = W * y;
        tAccMMSE = tAccMMSE + toc(tt);
        bMMSE = real(xMMSE) > 0;

        % MMSE + NN
        tt = tic;
        featMMSE = [real(xMMSE); imag(xMMSE)];
        xMMSE_NN = netMMSE(featMMSE);
        tAccMMSE_NN = tAccMMSE_NN + toc(tt);
        bMMSE_NN = xMMSE_NN > 0;

        % No-CSI NN
        tt = tic;
        featY = [real(y); imag(y)];
        xNoCsi = netNoCsi(featY);
        tAccNoCsi = tAccNoCsi + toc(tt);
        bNoCsi = xNoCsi > 0;

        % bit errors
        errZF = errZF + sum(bZF ~= bits);
        errMMSE = errMMSE + sum(bMMSE ~= bits);
        errMMSE_NN = errMMSE_NN + sum(bMMSE_NN ~= bits);
        errNoCsi = errNoCsi + sum(bNoCsi ~= bits);
        bitsTotal = bitsTotal + Nt;

        % symbol-domain errors (real part for BPSK)
        mseAccZF = mseAccZF + mean((real(xZF) - x).^2);
        mseAccMMSE = mseAccMMSE + mean((real(xMMSE) - x).^2);
        mseAccMMSE_NN = mseAccMMSE_NN + mean((xMMSE_NN - x).^2);
        mseAccNoCsi = mseAccNoCsi + mean((xNoCsi - x).^2);

        maeAccZF = maeAccZF + mean(abs(real(xZF) - x));
        maeAccMMSE = maeAccMMSE + mean(abs(real(xMMSE) - x));
        maeAccMMSE_NN = maeAccMMSE_NN + mean(abs(xMMSE_NN - x));
        maeAccNoCsi = maeAccNoCsi + mean(abs(xNoCsi - x));
    end

    berZF(i) = errZF / bitsTotal;
    berMMSE(i) = errMMSE / bitsTotal;
    berMMSE_NN(i) = errMMSE_NN / bitsTotal;
    berNoCSI_NN(i) = errNoCsi / bitsTotal;

    mseZF(i) = mseAccZF / nTestPerSnr;
    mseMMSE(i) = mseAccMMSE / nTestPerSnr;
    mseMMSE_NN(i) = mseAccMMSE_NN / nTestPerSnr;
    mseNoCSI_NN(i) = mseAccNoCsi / nTestPerSnr;

    maeZF(i) = maeAccZF / nTestPerSnr;
    maeMMSE(i) = maeAccMMSE / nTestPerSnr;
    maeMMSE_NN(i) = maeAccMMSE_NN / nTestPerSnr;
    maeNoCSI_NN(i) = maeAccNoCsi / nTestPerSnr;

    tZF(i) = tAccZF / nTestPerSnr;
    tMMSE(i) = tAccMMSE / nTestPerSnr;
    tMMSE_NN(i) = tAccMMSE_NN / nTestPerSnr;
    tNoCSI_NN(i) = tAccNoCsi / nTestPerSnr;
end

% --------------------------
% 4.2 Figures
% --------------------------

% Figure 1: BER vs SNR
figure('Color', 'w');
semilogy(snrDbList, berZF, '-o', 'LineWidth', 1.4); hold on;
semilogy(snrDbList, berMMSE, '-s', 'LineWidth', 1.4);
semilogy(snrDbList, berMMSE_NN, '-^', 'LineWidth', 1.4);
semilogy(snrDbList, berNoCSI_NN, '-d', 'LineWidth', 1.4);
grid on;
xlabel('SNR (dB)');
ylabel('BER');
title('BER vs SNR (Fresh Run, 2x2)');
legend('ZF', 'MMSE', 'MMSE+NN', 'No-CSI NN', 'Location', 'southwest');
saveas(gcf, fullfile(outDir, 'Fig1_BER_vs_SNR.png'));

% Probe data for reconstruction/residual/features
[xTrueSeq, xRecMMSE, xRecMMSE_NN, residualMMSE, residualMMSE_NN, ...
 featTrue, featMMSE, featMMSE_NN] = probe_sequences(Nt, Nr, snrProbe, nProbeSamples, netMMSE);

% Figure 2: Original vs reconstructed symbols (zoomed for readability)
figure('Color', 'w');
t = 1:numel(xTrueSeq);
showN = min(120, numel(xTrueSeq));
tShow = 1:showN;
stairs(tShow, xTrueSeq(tShow), 'k-', 'LineWidth', 1.4); hold on;
plot(tShow, xRecMMSE(tShow), 'b.', 'MarkerSize', 8);
plot(tShow, xRecMMSE_NN(tShow), 'r.', 'MarkerSize', 8);
grid on;
xlabel('Sample index');
ylabel('Symbol value');
title(sprintf('Original vs Reconstructed Symbols (First %d Samples) at %d dB', showN, snrProbe));
legend('Original', 'MMSE recon.', 'MMSE+NN recon.', 'Location', 'best');
saveas(gcf, fullfile(outDir, 'Fig2_Original_vs_Reconstructed.png'));

% Figure 3: Residual comparison
figure('Color', 'w');
plot(t, residualMMSE, 'b-', 'LineWidth', 1.0); hold on;
plot(t, residualMMSE_NN, 'r-', 'LineWidth', 1.0);
grid on;
xlabel('Sample index');
ylabel('Residual (estimate - original)');
title(sprintf('Residual Signals at %d dB', snrProbe));
legend('MMSE residual', 'MMSE+NN residual', 'Location', 'best');
saveas(gcf, fullfile(outDir, 'Fig3_Residual_Signals.png'));

% Figure 4: Feature distribution by true class (cleaner than dense scatter)
figure('Color', 'w');
idxNeg = featTrue < 0;
idxPos = featTrue > 0;

xA = [ones(sum(idxNeg),1); 2*ones(sum(idxPos),1)];
yA = [featMMSE(idxNeg); featMMSE(idxPos)];
xB = [3*ones(sum(idxNeg),1); 4*ones(sum(idxPos),1)];
yB = [featMMSE_NN(idxNeg); featMMSE_NN(idxPos)];

boxchart(xA, yA, 'BoxFaceColor', [0.2 0.5 0.9]); hold on;
boxchart(xB, yB, 'BoxFaceColor', [0.9 0.3 0.3]);
grid on;
xlabel('Class / Method group');
ylabel('Estimated symbol value');
title(sprintf('Feature Distribution by True Class at %d dB', snrProbe));
set(gca, 'XTick', [1 2 3 4], ...
    'XTickLabel', {'MMSE | true=-1','MMSE | true=+1','MMSE+NN | true=-1','MMSE+NN | true=+1'});
xtickangle(20);
saveas(gcf, fullfile(outDir, 'Fig4_Feature_Scatter.png'));

% --------------------------
% 4.3 Tables
% --------------------------

% Table A: per-SNR metrics
Tsnr = table( ...
    snrDbList(:), ...
    berZF(:), berMMSE(:), berMMSE_NN(:), berNoCSI_NN(:), ...
    mseZF(:), mseMMSE(:), mseMMSE_NN(:), mseNoCSI_NN(:), ...
    maeZF(:), maeMMSE(:), maeMMSE_NN(:), maeNoCSI_NN(:), ...
    'VariableNames', { ...
    'SNR_dB', ...
    'BER_ZF','BER_MMSE','BER_MMSE_NN','BER_NoCSI_NN', ...
    'MSE_ZF','MSE_MMSE','MSE_MMSE_NN','MSE_NoCSI_NN', ...
    'MAE_ZF','MAE_MMSE','MAE_MMSE_NN','MAE_NoCSI_NN'} ...
    );
writetable(Tsnr, fullfile(outDir, 'Table1_Metrics_vs_SNR.csv'));

% Table B: method summary (averaged over SNR)
methodNames = {'ZF'; 'MMSE'; 'MMSE_NN'; 'NoCSI_NN'};
avgBER = [mean(berZF); mean(berMMSE); mean(berMMSE_NN); mean(berNoCSI_NN)];
avgMSE = [mean(mseZF); mean(mseMMSE); mean(mseMMSE_NN); mean(mseNoCSI_NN)];
avgMAE = [mean(maeZF); mean(maeMMSE); mean(maeMMSE_NN); mean(maeNoCSI_NN)];
avgRuntimeMs = [mean(tZF); mean(tMMSE); mean(tMMSE_NN); mean(tNoCSI_NN)] * 1e3;
Tsum = table(methodNames, avgBER, avgMSE, avgMAE, avgRuntimeMs, ...
    'VariableNames', {'Method','AvgBER','AvgMSE','AvgMAE','AvgRuntime_ms'});
writetable(Tsum, fullfile(outDir, 'Table2_Method_Summary.csv'));

% Also save MAT for reproducibility
save(fullfile(outDir, 'FreshRun_Data.mat'));

fprintf('\nFresh results complete.\n');
fprintf('Output folder: %s\n', outDir);
fprintf('Figures:\n');
fprintf('- Fig1_BER_vs_SNR.png\n');
fprintf('- Fig2_Original_vs_Reconstructed.png\n');
fprintf('- Fig3_Residual_Signals.png\n');
fprintf('- Fig4_Feature_Scatter.png\n');
fprintf('Tables:\n');
fprintf('- Table1_Metrics_vs_SNR.csv\n');
fprintf('- Table2_Method_Summary.csv\n');


% ===== Local functions =====
function net = train_mmse_refiner_local(Nt, Nr, nTrain, snrList)
X = zeros(2 * Nt, nTrain);
T = zeros(Nt, nTrain);
for k = 1:nTrain
    snrDb = snrList(randi(numel(snrList)));
    bits = randi([0 1], Nt, 1);
    x = 2 * bits - 1;
    H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    sigma2 = 1 / (10^(snrDb / 10));
    n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
    y = H * x + n;
    W = (H' * H + sigma2 * eye(Nt)) \ (H');
    xMMSE = W * y;
    X(:, k) = [real(xMMSE); imag(xMMSE)];
    T(:, k) = x;
end
net = fitnet(max(16, 4 * Nt), 'trainlm');
net.trainParam.showWindow = false;
net.trainParam.epochs = 60;
net.divideParam.trainRatio = 0.70;
net.divideParam.valRatio = 0.15;
net.divideParam.testRatio = 0.15;
net = train(net, X, T);
end

function net = train_no_csi_local(Nt, Nr, nTrain, snrList)
X = zeros(2 * Nr, nTrain);
T = zeros(Nt, nTrain);
for k = 1:nTrain
    snrDb = snrList(randi(numel(snrList)));
    bits = randi([0 1], Nt, 1);
    x = 2 * bits - 1;
    H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    sigma2 = 1 / (10^(snrDb / 10));
    n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
    y = H * x + n;
    X(:, k) = [real(y); imag(y)];
    T(:, k) = x;
end
net = fitnet(24, 'trainlm');
net.trainParam.showWindow = false;
net.trainParam.epochs = 80;
net.divideParam.trainRatio = 0.70;
net.divideParam.valRatio = 0.15;
net.divideParam.testRatio = 0.15;
net = train(net, X, T);
end

function [xTrueSeq, xRecMMSE, xRecMMSE_NN, resMMSE, resMMSE_NN, ...
          featTrue, featMMSE, featMMSE_NN] = probe_sequences(Nt, Nr, snrDb, nSamples, net)
xTrueSeq = zeros(nSamples * Nt, 1);
xRecMMSE = zeros(nSamples * Nt, 1);
xRecMMSE_NN = zeros(nSamples * Nt, 1);

idx = 1;
for k = 1:nSamples
    bits = randi([0 1], Nt, 1);
    x = 2 * bits - 1;
    H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    sigma2 = 1 / (10^(snrDb / 10));
    n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
    y = H * x + n;

    W = (H' * H + sigma2 * eye(Nt)) \ (H');
    xMMSEc = W * y;
    xMMSE = real(xMMSEc);
    xNN = net([real(xMMSEc); imag(xMMSEc)]);

    xTrueSeq(idx:idx + Nt - 1) = x;
    xRecMMSE(idx:idx + Nt - 1) = xMMSE;
    xRecMMSE_NN(idx:idx + Nt - 1) = xNN;
    idx = idx + Nt;
end

resMMSE = xRecMMSE - xTrueSeq;
resMMSE_NN = xRecMMSE_NN - xTrueSeq;

featTrue = xTrueSeq;
featMMSE = xRecMMSE;
featMMSE_NN = xRecMMSE_NN;
end

