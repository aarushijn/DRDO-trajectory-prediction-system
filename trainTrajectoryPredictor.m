function model = trainTrajectoryPredictor(XTrain, YTrain, XVal, YVal, cfg)
%TRAINTRAJECTORYPREDICTOR Train CNN-BiLSTM-style or ridge fallback model.

canUseDL = cfg.model.useDeepLearning && exist("trainNetwork", "file") == 2 && ...
    exist("bilstmLayer", "file") == 2 && exist("convolution1dLayer", "file") == 2;

if canUseDL
    layers = [
        sequenceInputLayer(3, "Name", "input")
        convolution1dLayer(3, 32, "Padding", "same", "Name", "conv1")
        reluLayer("Name", "relu1")
        convolution1dLayer(3, 64, "Padding", "same", "Name", "conv2")
        reluLayer("Name", "relu2")
        bilstmLayer(64, "OutputMode", "last", "Name", "bilstm")
        dropoutLayer(0.2, "Name", "dropout")
        fullyConnectedLayer(3, "Name", "fc")
        regressionLayer("Name", "regression")];

    options = trainingOptions("adam", ...
        "MaxEpochs", cfg.model.maxEpochs, ...
        "InitialLearnRate", cfg.model.learnRate, ...
        "MiniBatchSize", cfg.model.miniBatchSize, ...
        "Shuffle", "every-epoch", ...
        "ValidationData", {XVal, YVal}, ...
        "Verbose", false, ...
        "Plots", "none");

    model.kind = "CNN-BiLSTM";
    model.net = trainNetwork(XTrain, YTrain, layers, options);
else
    [Phi, Y] = makeRidgeDesign(XTrain, YTrain);
    lambda = cfg.model.ridgeLambda;
    model.kind = "RidgeRecursive";
    model.W = (Phi.' * Phi + lambda * eye(size(Phi, 2))) \ (Phi.' * Y);
end
end

function [Phi, Y] = makeRidgeDesign(X, YRows)
n = numel(X);
inputLen = size(X{1}, 2);
Phi = zeros(n, 3*inputLen + 7);
for i = 1:n
    seq = X{i};
    vel = seq(:, end) - seq(:, end-1);
    if inputLen >= 3
        acc = seq(:, end) - 2*seq(:, end-1) + seq(:, end-2);
    else
        acc = zeros(3, 1);
    end
    Phi(i, :) = [seq(:).', vel.', acc.', 1];
end
Y = YRows;
end
