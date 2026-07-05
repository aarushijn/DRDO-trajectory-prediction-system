function normInfo = fitNormalization(X, Y)
%FITNORMALIZATION Fit mean/std for sequence positions and outputs.

allX = [];
for i = 1:numel(X)
    allX = [allX, X{i}]; %#ok<AGROW>
end
mu = mean([allX, Y.'], 2);
sigma = std([allX, Y.'], 0, 2);
sigma(sigma < 1e-9) = 1;

normInfo.mu = mu;
normInfo.sigma = sigma;
end
