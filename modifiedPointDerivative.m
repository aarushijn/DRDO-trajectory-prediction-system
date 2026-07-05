function dx = modifiedPointDerivative(t, x, scenario, cfg)
%MODIFIEDPOINTDERIVATIVE Paper-inspired modified mass-point equations.
% State is [x;y;z;Vx;Vy;Vz;gamma;gammaDot]. Coordinates are range,
% altitude, and lateral deviation, matching the data saved in the paper.

p = cfg.motion;
pos = x(1:3);
vel = x(4:6);
gammaDot = x(8);

rho = atmosphericDensityRef3(pos(2), p);
wind = windModel(t, pos, scenario, p);
rel = vel - wind;
Vr = max(norm(rel), 1);

alphaVec = equilibriumAlpha(rel, gammaDot, scenario, p);
alpha = norm(alphaVec);
q = 0.5 * rho * Vr^2;

dragCoeff = p.Cx0 + p.Cx2 * alpha^2;
dragAccel = -(q * p.area * dragCoeff / p.mass) * (rel / Vr);
liftAccel = (q * p.area * p.CyPrime / p.mass) * alphaVec;
magnusAccel = (0.5 * rho * p.area * p.diameter * p.CzMagnus * gammaDot / p.mass) * cross([1; 0; 0], rel);
gravityAccel = [0; -p.g; 0];
disturbanceAccel = externalDisturbance(t, scenario);

accel = dragAccel + liftAccel + magnusAccel + gravityAccel + disturbanceAccel;

rollDamping = rho * p.area * p.length * p.diameter * p.mrxPrime * Vr / (2 * p.inertiaPolar);
gammaDDot = -rollDamping * gammaDot;

dx = zeros(8, 1);
dx(1:3) = vel;
dx(4:6) = accel;
dx(7) = gammaDot;
dx(8) = gammaDDot;
end

function wind = windModel(t, pos, scenario, p)
alt = max(pos(2), 0);
wind = [ ...
    scenario.windXBias + p.windShearX * alt + 1.2 * sin(0.09 * t + scenario.disturbancePhase); ...
    0; ...
    scenario.windZBias + p.windShearZ * alt + 1.0 * cos(0.07 * t + scenario.disturbancePhase)];
end

function alphaVec = equilibriumAlpha(rel, gammaDot, scenario, p)
Vr = max(norm(rel), 1);
spinTerm = p.alphaGain * gammaDot / Vr^2;
alphaVec = spinTerm * [rel(3); -0.35 * rel(2); -rel(1)];
alphaVec = alphaVec + 0.0008 * scenario.accelBias;
alphaNorm = norm(alphaVec);
if alphaNorm > 0.20
    alphaVec = alphaVec * (0.20 / alphaNorm);
end
end

function a = externalDisturbance(t, scenario)
a = scenario.accelBias .* [sin(0.21*t + scenario.disturbancePhase); ...
    cos(0.17*t + 0.5*scenario.disturbancePhase); ...
    sin(0.13*t)];

if scenario.hasPulse && t >= scenario.pulseStart && t <= scenario.pulseStart + scenario.pulseDuration
    a = a + scenario.pulseAccel;
end
end
