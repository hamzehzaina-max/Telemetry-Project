% BM520 project script:
% Approach 1 (ZF/MMSE) + simple NN refinement of MMSE outputs.
% Includes:
% 1) BER vs SNR for multiple antenna sizes
% 2) Runtime and rough complexity comparison
% 3) Sensitivity to noise (SNR sweep) and interference

clear;
clc;
close all;

rng(7); % Reproducible results

% Make sure helper functions in this same folder are visible
thisFile = mfilename('fullpath');
thisDir = fileparts(thisFile);
if ~isempty(thisDir) && ~contains(path, thisDir)
    addpath(thisDir);
end

% Sanity checks for required helper files
if exist('train_nn_refiner', 'file') ~= 2
    error('Missing function file: train_nn_refiner.m in %s', thisDir);
end
if exist('evaluate_methods', 'file') ~= 2
    error('Missing function file: evaluate_methods.m in %s', thisDir);
end

% Base simulation parameters
cfgBase.snrDbList = 0:2:20;         % SNR sweep
cfgBase.trainSnrDbList = 0:2:20;
cfgBase.nTrain = 6000;              % Increase to 12000 for final run
cfgBase.nTestPerSnr = 1500;         % Increase to 4000 for final run
cfgBase.interferenceLevels = [0, 0.25]; % 0 = no interference, >0 adds co-channel interference
antennaSizes = [2, 4];              % Different antenna sizes required by booklet

allResults = struct();
resultIdx = 0;

for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    Nr = antennaSizes(a);
    cfg = cfgBase;
    cfg.Nt = Nt;
    cfg.Nr = Nr;

    fprintf('\n=== Training NN for %dx%d MIMO ===\n', Nt, Nr);
    [net, tr] = train_nn_refiner(cfg);
    fprintf('NN training finished. Best val MSE = %.4e\n', tr.best_vperf);

    for ii = 1:numel(cfg.interferenceLevels)
        cfg.interferencePower = cfg.interferenceLevels(ii);
        fprintf('Evaluating %dx%d with interference power %.2f ...\n', Nt, Nr, cfg.interferencePower);
        resultIdx = resultIdx + 1;
        allResults(resultIdx).Nt = Nt;
        allResults(resultIdx).Nr = Nr;
        allResults(resultIdx).interferencePower = cfg.interferencePower;
        allResults(resultIdx).results = evaluate_methods(cfg, net);
    end
end

% BER plots for each antenna size (clean channel only)
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower == 0, allResults), 1);
    r = allResults(idx).results;

    figure('Color', 'w');
    semilogy(cfgBase.snrDbList, r.berZF, '-o', 'LineWidth', 1.4); hold on;
    semilogy(cfgBase.snrDbList, r.berMMSE, '-s', 'LineWidth', 1.4);
    semilogy(cfgBase.snrDbList, r.berMMSE_NN, '-^', 'LineWidth', 1.4);
    grid on;
    xlabel('SNR (dB)');
    ylabel('BER');
    title(sprintf('%dx%d MIMO BPSK: ZF vs MMSE vs MMSE+NN (No Interference)', Nt, Nt));
    legend('ZF', 'MMSE', 'MMSE + NN', 'Location', 'southwest');
    saveas(gcf, sprintf('BER_%dx%d_NoInterference.png', Nt, Nt));
end

% BER plots for each antenna size (with interference)
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower > 0, allResults), 1);
    r = allResults(idx).results;

    figure('Color', 'w');
    semilogy(cfgBase.snrDbList, r.berZF, '-o', 'LineWidth', 1.4); hold on;
    semilogy(cfgBase.snrDbList, r.berMMSE, '-s', 'LineWidth', 1.4);
    semilogy(cfgBase.snrDbList, r.berMMSE_NN, '-^', 'LineWidth', 1.4);
    grid on;
    xlabel('SNR (dB)');
    ylabel('BER');
    title(sprintf('%dx%d MIMO BPSK: ZF vs MMSE vs MMSE+NN (With Interference)', Nt, Nt));
    legend('ZF', 'MMSE', 'MMSE + NN', 'Location', 'southwest');
    saveas(gcf, sprintf('BER_%dx%d_WithInterference.png', Nt, Nt));
end

% Combined BER figure (2x2 and 4x4, no interference)
figure('Color', 'w');
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower == 0, allResults), 1);
    r = allResults(idx).results;
    subplot(1, numel(antennaSizes), a);
    semilogy(cfgBase.snrDbList, r.berZF, '-o', 'LineWidth', 1.3); hold on;
    semilogy(cfgBase.snrDbList, r.berMMSE, '-s', 'LineWidth', 1.3);
    semilogy(cfgBase.snrDbList, r.berMMSE_NN, '-^', 'LineWidth', 1.3);
    grid on;
    xlabel('SNR (dB)');
    ylabel('BER');
    title(sprintf('%dx%d (No Interference)', Nt, Nt));
    legend('ZF', 'MMSE', 'MMSE + NN', 'Location', 'southwest');
end
sgtitle('BER Comparison Across Antenna Sizes');
saveas(gcf, 'BER_Combined_NoInterference.png');

% Combined BER figure (2x2 and 4x4, with interference)
figure('Color', 'w');
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower > 0, allResults), 1);
    r = allResults(idx).results;
    subplot(1, numel(antennaSizes), a);
    semilogy(cfgBase.snrDbList, r.berZF, '-o', 'LineWidth', 1.3); hold on;
    semilogy(cfgBase.snrDbList, r.berMMSE, '-s', 'LineWidth', 1.3);
    semilogy(cfgBase.snrDbList, r.berMMSE_NN, '-^', 'LineWidth', 1.3);
    grid on;
    xlabel('SNR (dB)');
    ylabel('BER');
    title(sprintf('%dx%d (With Interference)', Nt, Nt));
    legend('ZF', 'MMSE', 'MMSE + NN', 'Location', 'southwest');
end
sgtitle('BER Comparison with Interference');
saveas(gcf, 'BER_Combined_WithInterference.png');

% Runtime and complexity tables (no interference scenario)
fprintf('\n=== Runtime and Complexity (No Interference) ===\n');
runtimeRows = [];
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower == 0, allResults), 1);
    r = allResults(idx).results;
    runtimeRows = [runtimeRows; ...
        Nt, r.avgTimeZF * 1e3, r.avgTimeMMSE * 1e3, r.avgTimeNN * 1e3, ...
        r.flopsZF, r.flopsMMSE, r.flopsNN]; %#ok<AGROW>
end

TRuntime = array2table(runtimeRows, 'VariableNames', ...
    {'AntennaSize','TimeZF_ms','TimeMMSE_ms','TimeNN_ms','FLOPs_ZF','FLOPs_MMSE','FLOPs_NN'});
disp(TRuntime);

% Runtime comparison figure
figure('Color', 'w');
bar(runtimeRows(:, 2:4), 'grouped');
grid on;
set(gca, 'XTickLabel', arrayfun(@(n) sprintf('%dx%d', n, n), antennaSizes, 'UniformOutput', false));
xlabel('Antenna Size');
ylabel('Average Time per Detection (ms)');
title('Runtime Comparison: ZF vs MMSE vs MMSE+NN');
legend({'ZF', 'MMSE', 'MMSE+NN'}, 'Location', 'northwest');
saveas(gcf, 'Runtime_Comparison.png');

% FLOPs comparison figure
figure('Color', 'w');
bar(runtimeRows(:, 5:7), 'grouped');
grid on;
set(gca, 'XTickLabel', arrayfun(@(n) sprintf('%dx%d', n, n), antennaSizes, 'UniformOutput', false));
xlabel('Antenna Size');
ylabel('Approximate FLOPs per Detection');
title('Complexity Comparison (Approx. FLOPs)');
legend({'ZF', 'MMSE', 'MMSE+NN'}, 'Location', 'northwest');
saveas(gcf, 'Complexity_FLOPs_Comparison.png');

% Interference sensitivity summary at 10 dB
snrProbe = 10;
snrIdx = find(cfgBase.snrDbList == snrProbe, 1);
fprintf('\n=== Sensitivity to Interference at %d dB ===\n', snrProbe);
senseRows = [];
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx0 = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower == 0, allResults), 1);
    idxI = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower > 0, allResults), 1);
    r0 = allResults(idx0).results;
    rI = allResults(idxI).results;
    senseRows = [senseRows; ...
        Nt, r0.berZF(snrIdx), rI.berZF(snrIdx), ...
        r0.berMMSE(snrIdx), rI.berMMSE(snrIdx), ...
        r0.berMMSE_NN(snrIdx), rI.berMMSE_NN(snrIdx)]; %#ok<AGROW>
end

TSense = array2table(senseRows, 'VariableNames', ...
    {'AntennaSize','ZF_noIntf','ZF_withIntf','MMSE_noIntf','MMSE_withIntf', ...
     'MMSE_NN_noIntf','MMSE_NN_withIntf'});
disp(TSense);

% Interference impact figure at probe SNR
figure('Color', 'w');
for a = 1:numel(antennaSizes)
    Nt = antennaSizes(a);
    idx0 = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower == 0, allResults), 1);
    idxI = find(arrayfun(@(s) s.Nt == Nt && s.interferencePower > 0, allResults), 1);
    r0 = allResults(idx0).results;
    rI = allResults(idxI).results;

    subplot(1, numel(antennaSizes), a);
    vals = [r0.berZF(snrIdx), rI.berZF(snrIdx); ...
            r0.berMMSE(snrIdx), rI.berMMSE(snrIdx); ...
            r0.berMMSE_NN(snrIdx), rI.berMMSE_NN(snrIdx)];
    bar(vals);
    grid on;
    set(gca, 'XTickLabel', {'ZF','MMSE','MMSE+NN'});
    ylabel('BER');
    title(sprintf('%dx%d at %d dB', Nt, Nt, snrProbe));
    legend({'No Interference', 'With Interference'}, 'Location', 'northwest');
end
sgtitle('Interference Sensitivity at Probe SNR');
saveas(gcf, 'Interference_Sensitivity_10dB.png');

% BER table for reference (2x2 no interference)
idxRef = find(arrayfun(@(s) s.Nt == 2 && s.interferencePower == 0, allResults), 1);
rRef = allResults(idxRef).results;
TBer2x2 = table(cfgBase.snrDbList(:), rRef.berZF(:), rRef.berMMSE(:), rRef.berMMSE_NN(:), ...
    'VariableNames', {'SNR_dB','BER_ZF','BER_MMSE','BER_MMSE_NN'});
fprintf('\n=== BER Table (2x2, No Interference) ===\n');
disp(TBer2x2);

fprintf('\nDone. Requirement coverage: BER/SNR, multiple antenna sizes, runtime/complexity, noise+interference sensitivity.\n');

