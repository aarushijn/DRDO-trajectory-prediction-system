function pn = simulatePNGuidance2D(prediction, cfg)
%SIMULATEPNGUIDANCE2D Small transcript-based proportional-navigation demo.

targetXZ = [prediction.predicted(:, 1), prediction.predicted(:, 2)];
targetT = prediction.t - prediction.t(1);

dt = cfg.pn.dt;
tEnd = targetT(end);
n = floor(tEnd / dt) + 1;
missile = zeros(n, 2);
heading = deg2rad(cfg.pn.startHeadingDeg);
missile(1, :) = cfg.pn.startPosition.';
rangeHist = zeros(n, 1);
cmdHist = zeros(n, 1);

prevLos = [];
minMiss = inf;
hit = false;
hitTime = NaN;

for k = 1:n-1
    tk = (k - 1) * dt;
    target = interp1(targetT, targetXZ, tk, "linear", "extrap");
    rel = target(:) - missile(k, :).';
    range = norm(rel);
    los = atan2(rel(2), rel(1));
    if isempty(prevLos)
        losRate = 0;
    else
        losRate = wrapToPiLocal(los - prevLos) / dt;
    end
    prevLos = los;

    aCmd = cfg.pn.navigationConstant * cfg.pn.missileSpeed * losRate;
    aCmd = min(max(aCmd, -cfg.pn.maxAccel), cfg.pn.maxAccel);
    heading = heading + (aCmd / cfg.pn.missileSpeed) * dt;

    missile(k+1, :) = missile(k, :) + cfg.pn.missileSpeed * [cos(heading), sin(heading)] * dt;
    rangeHist(k) = range;
    cmdHist(k) = aCmd;

    if range < minMiss
        minMiss = range;
    end
    if range <= cfg.pn.hitRadius && ~hit
        hit = true;
        hitTime = tk;
        missile = missile(1:k+1, :);
        rangeHist = rangeHist(1:k);
        cmdHist = cmdHist(1:k);
        break;
    end
end

pn.t = (0:size(missile, 1)-1).' * dt;
pn.missile = missile;
pn.target = interp1(targetT, targetXZ, min(pn.t, targetT(end)), "linear", "extrap");
pn.range = rangeHist;
pn.accelCommand = cmdHist;
pn.minMissDistance = minMiss;
pn.hit = hit;
pn.hitTime = hitTime;
end

function a = wrapToPiLocal(a)
a = mod(a + pi, 2*pi) - pi;
end
