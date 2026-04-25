function [net, tr] = train_nn_refiner(cfg)
% Trains a tiny feedforward NN to refine MMSE symbol estimates.
% Input features: [real(x_mmse); imag(x_mmse)] of size (2*Nt) x N
% Target: transmitted BPSK symbols x in {-1,+1} of size Nt x N

Nt = cfg.Nt;
Nr = cfg.Nr;
N = cfg.nTrain;
snrPool = cfg.trainSnrDbList;

X = zeros(2 * Nt, N);
T = zeros(Nt, N);

for k = 1:N
    snrDb = snrPool(randi(numel(snrPool)));
    [x, H, y, sigma2] = generate_one_sample(Nt, Nr, snrDb);

    % MMSE linear detector
    Wmmse = (H' * H + sigma2 * eye(Nt)) \ (H');
    xMMSE = Wmmse * y;

    X(:, k) = [real(xMMSE); imag(xMMSE)];
    T(:, k) = x; % target is transmitted symbols (-1/+1)
end

% Small network = easy and fast training
hiddenSize = max(16, 4 * Nt);
net = fitnet(hiddenSize, 'trainlm');
net.trainParam.epochs = 60;
net.trainParam.showWindow = false;
net.divideParam.trainRatio = 0.70;
net.divideParam.valRatio = 0.15;
net.divideParam.testRatio = 0.15;

[net, tr] = train(net, X, T);
end

function [x, H, y, sigma2] = generate_one_sample(Nt, Nr, snrDb)
% Generates one 2x2 MIMO sample for BPSK over Rayleigh + AWGN.

bits = randi([0 1], Nt, 1);
x = 2 * bits - 1; % BPSK symbols in {-1,+1}

H = (randn(Nr, Nt) + 1i * randn(Nr, Nt)) / sqrt(2);

snrLin = 10^(snrDb / 10);
sigma2 = 1 / snrLin;
n = sqrt(sigma2 / 2) * (randn(Nr, 1) + 1i * randn(Nr, 1));

y = H * x + n;
end

