function [XN, YN] = applyNormalization(X, Y, normInfo)
%APPLYNORMALIZATION Normalize cell-array sequences and target rows.

XN = cell(size(X));
for i = 1:numel(X)
    XN{i} = (X{i} - normInfo.mu) ./ normInfo.sigma;
end
YN = (Y.' - normInfo.mu) ./ normInfo.sigma;
YN = YN.';
end
