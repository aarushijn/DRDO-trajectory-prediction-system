function dataset = generateRef3Dataset(cfg)
%GENERATEREF3DATASET Generate trajectories using ref-paper-3 motion equations.

speeds = cfg.dataset.speedGrid;
angles = cfg.dataset.angleGrid;
nTotal = min(numel(speeds) * numel(angles), cfg.dataset.maxTrajectories);
trajectories = cell(nTotal, 1);
conditions = struct("initialSpeed", {}, "quadrantAngleDeg", {}, "directionDeg", {}, "scenario", {});

k = 0;
for i = 1:numel(speeds)
    for j = 1:numel(angles)
        if k >= nTotal
            break;
        end
        k = k + 1;
        scenario = makeScenario(cfg, k, speeds(i), angles(j));
        x0 = initialStateFromLaunch(speeds(i), angles(j), cfg.dataset.directionDeg, cfg);
        trajectories{k} = simulateModifiedPointTrajectory(x0, scenario, cfg);
        conditions(k).initialSpeed = speeds(i);
        conditions(k).quadrantAngleDeg = angles(j);
        conditions(k).directionDeg = cfg.dataset.directionDeg;
        conditions(k).scenario = scenario;
    end
end

dataset.trajectories = trajectories;
dataset.conditions = conditions;
dataset.meta.integrationDt = cfg.dataset.integrationDt;
dataset.meta.saveDt = cfg.dataset.integrationDt * cfg.dataset.saveEvery;
dataset.meta.description = "Ref-paper-3 style dataset: 1200 projectile paths from modified mass-point equations.";
end

function scenario = makeScenario(cfg, idx, speed, angleDeg)
scenario.id = idx;
scenario.windXBias = cfg.motion.windX + 2.5 * sin(0.013 * idx);
scenario.windZBias = cfg.motion.windZ + 2.0 * cos(0.017 * idx);
scenario.disturbancePhase = 0.11 * idx;
scenario.accelBias = cfg.motion.maneuverAccelStd * [ ...
    0.20 * sin(speed / 80); ...
    0.15 * cos(angleDeg / 7); ...
    0.35 * sin(idx / 9)];

scenario.hasPulse = mod(idx, round(1 / cfg.motion.maneuverPulseProb)) == 0;
scenario.pulseStart = 24 + mod(idx, 13);
scenario.pulseDuration = 2.5 + 0.1 * mod(idx, 11);
scenario.pulseAccel = cfg.motion.maneuverPulseAccel * [0; 0.35 * sin(idx); cos(idx / 3)];
end
