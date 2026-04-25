% BM520 outstanding extensions script (2x2 focus)
% Covers:
% 1) LDPC coded vs uncoded BER
% 2) No-CSI ML detector (NN sees y only, no H)
% 3) Robustness to CSI mismatch
% Saves baseline and outstanding figures with generic filenames.

clear;
clc;
close all;
rng(11);

thisDir = fileparts(mfilename('fullpath'));
if ~isempty(thisDir) && ~contains(path, thisDir)
    addpath(thisDir);
end

Nt = 2;
Nr = 2;
snrDbList = 0:2:20;
nTest = 1200;
interferencePower = 0.25;

%% Part A: Save current baseline 2x2 images (clean + interference)
[berZF0, berMMSE0, berNN0] = ber_baseline_2x2(snrDbList, nTest, 0);
figure('Color', 'w');
semilogy(snrDbList, berZF0, '-o', 'LineWidth', 1.4); hold on;
semilogy(snrDbList, berMMSE0, '-s', 'LineWidth', 1.4);
semilogy(snrDbList, berNN0, '-^', 'LineWidth', 1.4);
grid on; xlabel('SNR (dB)'); ylabel('BER');
title('Two Antenna Baseline (No Interference)');
legend('ZF', 'MMSE', 'MMSE+NN', 'Location', 'southwest');
saveas(gcf, 'Baseline_2x2_NoInterference.png');

[berZF1, berMMSE1, berNN1] = ber_baseline_2x2(snrDbList, nTest, interferencePower);
figure('Color', 'w');
semilogy(snrDbList, berZF1, '-o', 'LineWidth', 1.4); hold on;
semilogy(snrDbList, berMMSE1, '-s', 'LineWidth', 1.4);
semilogy(snrDbList, berNN1, '-^', 'LineWidth', 1.4);
grid on; xlabel('SNR (dB)'); ylabel('BER');
title('Two Antenna Baseline (With Interference)');
legend('ZF', 'MMSE', 'MMSE+NN', 'Location', 'southwest');
saveas(gcf, 'Baseline_2x2_WithInterference.png');

%% Part B: LDPC coded vs uncoded BER (MMSE detector)
Hldpc = [1 1 0 1 0 0 0 0 1 0 0 0 0 0 0 0;
         0 1 1 0 1 0 0 0 0 1 0 0 0 0 0 0;
         0 0 1 1 0 1 0 0 0 0 1 0 0 0 0 0;
         0 0 0 1 1 0 1 0 0 0 0 1 0 0 0 0;
         0 0 0 0 1 1 0 1 0 0 0 0 1 0 0 0;
         1 0 0 0 0 1 1 0 0 0 0 0 0 1 0 0;
         0 1 0 0 0 0 1 1 0 0 0 0 0 0 1 0;
         1 0 1 0 0 0 0 1 0 0 0 0 0 0 0 1];
P = Hldpc(:, 1:8)';
Gldpc = [eye(8), P];

berUncoded = zeros(size(snrDbList));
berCoded = zeros(size(snrDbList));

for i = 1:numel(snrDbList)
    snrDb = snrDbList(i);
    [berUncoded(i), berCoded(i)] = ldpc_vs_uncoded_mmse(snrDb, Nt, Nr, nTest, Gldpc, Hldpc);
end

figure('Color', 'w');
semilogy(snrDbList, berUncoded, '-o', 'LineWidth', 1.4); hold on;
semilogy(snrDbList, berCoded, '-s', 'LineWidth', 1.4);
grid on; xlabel('SNR (dB)'); ylabel('BER');
title('LDPC-Coded vs Uncoded BER (MMSE, 2x2)');
legend('Uncoded MMSE', 'LDPC-coded MMSE', 'Location', 'southwest');
saveas(gcf, 'LDPC_vs_Uncoded_MMSE_2x2.png');

%% Part C: No-CSI ML detector (NN learns from y only)
netNoCsi = train_no_csi_nn(Nt, Nr, 8000, 0:2:20);
berNoCsiNN = zeros(size(snrDbList));
berMMSEPerfect = zeros(size(snrDbList));
for i = 1:numel(snrDbList)
    [berNoCsiNN(i), berMMSEPerfect(i)] = eval_no_csi_vs_mmse(snrDbList(i), Nt, Nr, nTest, netNoCsi);
end

figure('Color', 'w');
semilogy(snrDbList, berMMSEPerfect, '-s', 'LineWidth', 1.4); hold on;
semilogy(snrDbList, berNoCsiNN, '-^', 'LineWidth', 1.4);
grid on; xlabel('SNR (dB)'); ylabel('BER');
title('No-CSI ML Detector vs MMSE (Perfect CSI)');
legend('MMSE (Perfect CSI)', 'NN (No CSI)', 'Location', 'southwest');
saveas(gcf, 'NoCSI_ML_vs_MMSE_2x2.png');

%% Part D: Robustness to CSI mismatch
csiMismatchLevels = [0, 0.1, 0.2];
berMismatch = zeros(numel(csiMismatchLevels), numel(snrDbList));
for m = 1:numel(csiMismatchLevels)
    for i = 1:numel(snrDbList)
        berMismatch(m, i) = eval_mmse_csi_mismatch(snrDbList(i), Nt, Nr, nTest, csiMismatchLevels(m));
    end
end

figure('Color', 'w');
styles = {'-o', '-s', '-^'};
for m = 1:numel(csiMismatchLevels)
    semilogy(snrDbList, berMismatch(m, :), styles{m}, 'LineWidth', 1.4); hold on;
end
grid on; xlabel('SNR (dB)'); ylabel('BER');
title('MMSE Robustness to CSI Mismatch (2x2)');
legend('Mismatch=0', 'Mismatch=0.1', 'Mismatch=0.2', 'Location', 'southwest');
saveas(gcf, 'CSI_Mismatch_Robustness_2x2.png');

%% Save summary table
T = table(snrDbList(:), berUncoded(:), berCoded(:), berMMSEPerfect(:), berNoCsiNN(:), ...
    berMismatch(1, :)', berMismatch(2, :)', berMismatch(3, :)', ...
    'VariableNames', {'SNR_dB', 'BER_Uncoded_MMSE', 'BER_LDPC_MMSE', ...
    'BER_MMSE_PerfectCSI', 'BER_NN_NoCSI', 'BER_MMSE_Mismatch0', ...
    'BER_MMSE_Mismatch01', 'BER_MMSE_Mismatch02'});
writetable(T, 'Outstanding_Summary_2x2.csv');

fprintf('\nOutstanding run complete. Generated key files:\n');
fprintf('- Baseline_2x2_NoInterference.png\n');
fprintf('- Baseline_2x2_WithInterference.png\n');
fprintf('- LDPC_vs_Uncoded_MMSE_2x2.png\n');
fprintf('- NoCSI_ML_vs_MMSE_2x2.png\n');
fprintf('- CSI_Mismatch_Robustness_2x2.png\n');
fprintf('- Outstanding_Summary_2x2.csv\n');

%% Local functions
function [berZF, berMMSE, berNN] = ber_baseline_2x2(snrDbList, nTest, interferencePower)
Nt = 2;
Nr = 2;
cfg.Nt = Nt;
cfg.Nr = Nr;
cfg.snrDbList = snrDbList;
cfg.nTestPerSnr = nTest;
cfg.interferencePower = interferencePower;
cfg.nTrain = 3000;
cfg.trainSnrDbList = snrDbList;
net = train_nn_refiner(cfg);
r = evaluate_methods(cfg, net);
berZF = r.berZF;
berMMSE = r.berMMSE;
berNN = r.berMMSE_NN;
end

function [berUncoded, berCoded] = ldpc_vs_uncoded_mmse(snrDb, Nt, Nr, nFrames, G, H)
k = size(G, 1);
n = size(G, 2);
errUncoded = 0;
totUncoded = 0;
errCoded = 0;
totCoded = 0;

for f = 1:nFrames
    % Uncoded frame (k bits per stream)
    bitsU = randi([0 1], Nt, k);
    rxBitsU = zeros(Nt, k);
    for t = 1:k
        x = 2 * bitsU(:, t) - 1;
        rxBitsU(:, t) = mimo_mmse_hard(x, Nt, Nr, snrDb, 0);
    end
    errUncoded = errUncoded + sum(rxBitsU(:) ~= bitsU(:));
    totUncoded = totUncoded + numel(bitsU);

    % LDPC-coded frame (encode each stream independently)
    bitsC = randi([0 1], Nt, k);
    c = zeros(Nt, n);
    for s = 1:Nt
        c(s, :) = mod(bitsC(s, :) * G, 2);
    end

    cHat = zeros(Nt, n);
    for t = 1:n
        x = 2 * c(:, t) - 1;
        cHat(:, t) = mimo_mmse_hard(x, Nt, Nr, snrDb, 0);
    end

    uHat = zeros(Nt, k);
    for s = 1:Nt
        cDec = ldpc_bitflip_decode(cHat(s, :), H, 12);
        uHat(s, :) = cDec(1:k);
    end

    errCoded = errCoded + sum(uHat(:) ~= bitsC(:));
    totCoded = totCoded + numel(bitsC);
end

berUncoded = errUncoded / totUncoded;
berCoded = errCoded / totCoded;
end

function bitsHat = mimo_mmse_hard(x, Nt, Nr, snrDb, interferencePower)
H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
snrLin = 10^(snrDb / 10);
sigma2 = 1 / snrLin;
n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
interf = sqrt(interferencePower / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
y = H * x + n + interf;
W = (H' * H + sigma2 * eye(Nt)) \ (H');
xHat = W * y;
bitsHat = real(xHat) > 0;
end

function cDec = ldpc_bitflip_decode(cIn, H, nIter)
cDec = cIn(:)';
for it = 1:nIter
    s = mod(H * cDec', 2); % syndrome
    if all(s == 0)
        return;
    end
    unsatCount = H' * s; % count unsatisfied checks per bit
    thr = max(2, floor(max(unsatCount) * 0.6));
    flipIdx = find(unsatCount >= thr)';
    cDec(flipIdx) = 1 - cDec(flipIdx);
end
end

function net = train_no_csi_nn(Nt, Nr, nTrain, snrPool)
X = zeros(2 * Nr, nTrain);
T = zeros(Nt, nTrain);
for k = 1:nTrain
    snrDb = snrPool(randi(numel(snrPool)));
    bits = randi([0 1], Nt, 1);
    x = 2 * bits - 1;
    H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    snrLin = 10^(snrDb / 10);
    sigma2 = 1 / snrLin;
    n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
    y = H * x + n;
    X(:, k) = [real(y); imag(y)];
    T(:, k) = x;
end
net = fitnet(24, 'trainlm');
net.trainParam.showWindow = false;
net.trainParam.epochs = 80;
net.divideParam.trainRatio = 0.7;
net.divideParam.valRatio = 0.15;
net.divideParam.testRatio = 0.15;
net = train(net, X, T);
end

function [berNN, berMMSE] = eval_no_csi_vs_mmse(snrDb, Nt, Nr, nTest, net)
errNN = 0;
errMMSE = 0;
tot = 0;
for k = 1:nTest
    bits = randi([0 1], Nt, 1);
    x = 2 * bits - 1;
    H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    snrLin = 10^(snrDb / 10);
    sigma2 = 1 / snrLin;
    n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
    y = H * x + n;

    feat = [real(y); imag(y)];
    xNN = net(feat);
    bNN = xNN > 0;

    W = (H' * H + sigma2 * eye(Nt)) \ (H');
    xM = W * y;
    bM = real(xM) > 0;

    errNN = errNN + sum(bNN ~= bits);
    errMMSE = errMMSE + sum(bM ~= bits);
    tot = tot + Nt;
end
berNN = errNN / tot;
berMMSE = errMMSE / tot;
end

function ber = eval_mmse_csi_mismatch(snrDb, Nt, Nr, nTest, mismatchLevel)
err = 0;
tot = 0;
for k = 1:nTest
    bits = randi([0 1], Nt, 1);
    x = 2 * bits - 1;
    H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    Hest = H + mismatchLevel * (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
    snrLin = 10^(snrDb / 10);
    sigma2 = 1 / snrLin;
    n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
    y = H * x + n;
    W = (Hest' * Hest + sigma2 * eye(Nt)) \ (Hest');
    xHat = W * y;
    bHat = real(xHat) > 0;
    err = err + sum(bHat ~= bits);
    tot = tot + Nt;
end
ber = err / tot;
end

