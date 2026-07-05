function yNorm = predictOneStep(model, xNorm)
%PREDICTONESTEP Predict one normalized future [x y z] sample.

if model.kind == "CNN-BiLSTM"
    yNorm = predict(model.net, {xNorm}, "MiniBatchSize", 1);
    yNorm = yNorm(1, :);
else
    inputLen = size(xNorm, 2);
    vel = xNorm(:, end) - xNorm(:, end-1);
    if inputLen >= 3
        acc = xNorm(:, end) - 2*xNorm(:, end-1) + xNorm(:, end-2);
    else
        acc = zeros(3, 1);
    end
    phi = [xNorm(:).', vel.', acc.', 1];
    yNorm = phi * model.W;
end
end
