function prediction = recursivePredictTrajectory(model, truth, cfg)
%RECURSIVEPREDICTTRAJECTORY Recursive prediction with periodic correction.

t = truth.t;
pos = truth.position;
dt = median(diff(t));
inputLen = round(cfg.window.inputSeconds / dt) + 1;
startTime = cfg.window.predictionStartSeconds;
horizon = cfg.window.horizonSeconds;
correctionPeriod = cfg.window.correctionPeriodSeconds;

[~, startIdx] = min(abs(t - startTime));
startIdx = max(startIdx, inputLen);
nSteps = round(horizon / dt);

window = pos(startIdx-inputLen+1:startIdx, :).';
pred = zeros(nSteps + 1, 3);
truthFuture = zeros(nSteps + 1, 3);
predTime = zeros(nSteps + 1, 1);
pred(1, :) = pos(startIdx, :);
truthFuture(1, :) = pos(startIdx, :);
predTime(1) = t(startIdx);

for k = 1:nSteps
    nextIdx = min(startIdx + k, size(pos, 1));
    nextTime = t(startIdx) + k * dt;
    sinceStart = nextTime - startTime;

    useCorrection = k > 1 && abs(mod(sinceStart, correctionPeriod)) < 0.5*dt && nextIdx <= size(pos, 1);
    if useCorrection
        window = pos(nextIdx-inputLen+1:nextIdx, :).';
        nextPred = pos(nextIdx, :);
    else
        xNorm = (window - model.normInfo.mu) ./ model.normInfo.sigma;
        yNorm = predictOneStep(model, xNorm);
        nextPred = invertNormalization(yNorm, model.normInfo);
        nextPred = nextPred(:).';
        window = [window(:, 2:end), nextPred.'];
    end

    pred(k+1, :) = nextPred;
    truthFuture(k+1, :) = pos(nextIdx, :);
    predTime(k+1) = nextTime;
end

prediction.t = predTime;
prediction.predicted = pred;
prediction.truth = truthFuture;
prediction.startTime = startTime;
prediction.horizonSeconds = horizon;
prediction.inputSeconds = cfg.window.inputSeconds;
prediction.correctionPeriodSeconds = correctionPeriod;
end
