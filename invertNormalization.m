function y = invertNormalization(yNorm, normInfo)
%INVERTNORMALIZATION Convert normalized 3-by-N or N-by-3 data to meters.

if size(yNorm, 1) == 3
    y = yNorm .* normInfo.sigma + normInfo.mu;
else
    y = yNorm .* normInfo.sigma.' + normInfo.mu.';
end
end
