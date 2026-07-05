function metrics = evaluatePrediction(model, XTest, YTest)
%EVALUATEPREDICTION One-step prediction metrics on normalized test windows.

predNorm = zeros(size(YTest));
for i = 1:numel(XTest)
    predNorm(i, :) = predictOneStep(model, XTest{i});
end

pred = invertNormalization(predNorm, model.normInfo);
truth = invertNormalization(YTest, model.normInfo);
err = pred - truth;
metrics.rmse = sqrt(mean(err.^2, 1));
metrics.rmse3d = sqrt(mean(sum(err.^2, 2)));
metrics.mean3dError = mean(vecnorm(err, 2, 2));
metrics.predicted = pred;
metrics.truth = truth;
end
