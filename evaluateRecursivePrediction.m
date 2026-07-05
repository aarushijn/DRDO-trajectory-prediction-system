function metrics = evaluateRecursivePrediction(prediction)
%EVALUATERECURSIVEPREDICTION Metrics for recursive trajectory prediction.

err = prediction.predicted - prediction.truth;
metrics.endpointError = norm(err(end, :));
metrics.mean3dError = mean(vecnorm(err, 2, 2));
metrics.rmse = sqrt(mean(err.^2, 1));
end
