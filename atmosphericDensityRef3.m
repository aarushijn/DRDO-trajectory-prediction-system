function rho = atmosphericDensityRef3(altitude, p)
%ATMOSPHERICDENSITYREF3 Exponential standard-atmosphere approximation.

rho = p.rho0 * exp(-max(altitude, 0) / p.scaleHeight);
end
