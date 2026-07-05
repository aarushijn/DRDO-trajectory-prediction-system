function [XTrain, YTrain, XVal, YVal, XTest, YTest, splitInfo] = buildPredictionWindows(dataset, cfg)
%BUILDPREDICTIONWINDOWS Convert trajectories into sequence windows.

nTraj = numel(dataset.trajectories);
ids = randperm(nTraj);
nTrain = floor(cfg.split.trainRatio * nTraj);
nVal = floor(cfg.split.valRatio * nTraj);

trainIds = ids(1:nTrain);
valIds = ids(nTrain+1:nTrain+nVal);
testIds = ids(nTrain+nVal+1:end);

inputLen = round(cfg.window.inputSeconds / dataset.meta.saveDt) + 1;
stride = cfg.window.trainingStride;

[XTrain, YTrain] = collectWindows(dataset, trainIds, inputLen, stride);
[XVal, YVal] = collectWindows(dataset, valIds, inputLen, stride);
[XTest, YTest] = collectWindows(dataset, testIds, inputLen, stride);

splitInfo.trainTrajectoryIds = trainIds;
splitInfo.valTrajectoryIds = valIds;
splitInfo.testTrajectoryIds = testIds;
splitInfo.inputLen = inputLen;
end

function [X, Y] = collectWindows(dataset, ids, inputLen, stride)
X = {};
Y = [];

for id = ids
    pos = dataset.trajectories{id}.position;
    n = size(pos, 1);
    if n <= inputLen + 1
        continue;
    end
    for k = 1:stride:(n - inputLen)
        X{end+1, 1} = pos(k:k+inputLen-1, :).'; %#ok<AGROW>
        Y(end+1, :) = pos(k+inputLen, :); %#ok<AGROW>
    end
end
end
