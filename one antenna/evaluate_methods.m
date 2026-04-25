function results = evaluate_methods(cfg, net)
% Evaluates BER, runtime, and rough FLOPs for ZF/MMSE/MMSE+NN.

Nt = cfg.Nt;
Nr = cfg.Nr;
snrDbList = cfg.snrDbList;
nTest = cfg.nTestPerSnr;
interferencePower = cfg.interferencePower;

berZF = zeros(size(snrDbList));
berMMSE = zeros(size(snrDbList));
berMMSE_NN = zeros(size(snrDbList));

timeZF = zeros(size(snrDbList));
timeMMSE = zeros(size(snrDbList));
timeNN = zeros(size(snrDbList));

for i = 1:numel(snrDbList)
    snrDb = snrDbList(i);
    errZF = 0;
    errMMSE = 0;
    errNN = 0;
    totalBits = 0;
    tZFAcc = 0;
    tMMSEAcc = 0;
    tNNAcc = 0;

    for k = 1:nTest
        bits = randi([0 1], Nt, 1);
        x = 2 * bits - 1;

        H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);
        snrLin = 10^(snrDb / 10);
        sigma2 = 1 / snrLin;
        n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
        interf = sqrt(interferencePower / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));
        y = H * x + n + interf;

        % ZF
        t0 = tic;
        xZF = pinv(H) * y;
        tZFAcc = tZFAcc + toc(t0);
        bitsZF = real(xZF) > 0;

        % MMSE
        t0 = tic;
        Wmmse = (H' * H + sigma2 * eye(Nt)) \ (H');
        xMMSE = Wmmse * y;
        tMMSEAcc = tMMSEAcc + toc(t0);
        bitsMMSE = real(xMMSE) > 0;

        % MMSE + NN refinement
        t0 = tic;
        feat = [real(xMMSE); imag(xMMSE)];
        xNN = net(feat);
        tNNAcc = tNNAcc + toc(t0);
        bitsNN = xNN > 0;

        errZF = errZF + sum(bitsZF ~= bits);
        errMMSE = errMMSE + sum(bitsMMSE ~= bits);
        errNN = errNN + sum(bitsNN ~= bits);
        totalBits = totalBits + Nt;
    end

    berZF(i) = errZF / totalBits;
    berMMSE(i) = errMMSE / totalBits;
    berMMSE_NN(i) = errNN / totalBits;
    timeZF(i) = tZFAcc / nTest;
    timeMMSE(i) = tMMSEAcc / nTest;
    timeNN(i) = tNNAcc / nTest;
end

results.berZF = berZF;
results.berMMSE = berMMSE;
results.berMMSE_NN = berMMSE_NN;
results.avgTimeZF = mean(timeZF);
results.avgTimeMMSE = mean(timeMMSE);
results.avgTimeNN = mean(timeNN);
results.interferencePower = interferencePower;

% Rough operation-count estimates (per detected vector)
results.flopsZF = (8 / 3) * Nt^3 + 8 * Nr * Nt^2;
results.flopsMMSE = (16 / 3) * Nt^3 + 8 * Nr * Nt^2 + 8 * Nr * Nt;
hiddenSize = max(16, 4 * Nt);
inDim = 2 * Nt;
outDim = Nt;
results.flopsNN = 2 * hiddenSize * inDim + 2 * outDim * hiddenSize;
end

