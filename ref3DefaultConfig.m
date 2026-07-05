function cfg = ref3DefaultConfig(projectRoot)
%REF3DEFAULTCONFIG Tunable settings for the paper-3 MATLAB project.

if nargin < 1
    projectRoot = pwd;
end

cfg.paths.projectRoot = projectRoot;
cfg.paths.srcDir = fullfile(projectRoot, "src");
cfg.paths.dataDir = fullfile(projectRoot, "data");
cfg.paths.resultsDir = fullfile(projectRoot, "results");
if ~isfolder(cfg.paths.dataDir), mkdir(cfg.paths.dataDir); end
if ~isfolder(cfg.paths.resultsDir), mkdir(cfg.paths.resultsDir); end

cfg.dataset.rebuild = true;
cfg.dataset.integrationDt = 0.01;       % Paper RK step.
cfg.dataset.saveEvery = 10;             % Store every 0.10 s to keep files light.
cfg.dataset.tMax = 65;
cfg.dataset.speedStep = 5;
cfg.dataset.angleStep = 1;
cfg.dataset.speedGrid = 705:cfg.dataset.speedStep:1000;   % (700,1000]
cfg.dataset.angleGrid = 36:cfg.dataset.angleStep:55;      % (35,55]
cfg.dataset.directionDeg = 96.595;
cfg.dataset.maxTrajectories = inf;      % Set lower for quick debugging.

cfg.motion.g = 9.80665;
cfg.motion.mass = 45.5;
cfg.motion.diameter = 0.155;
cfg.motion.length = 0.82;
cfg.motion.area = pi * (cfg.motion.diameter / 2)^2;
cfg.motion.inertiaPolar = 0.095;
cfg.motion.rho0 = 1.225;
cfg.motion.scaleHeight = 8500;
cfg.motion.Cx0 = 0.24;
cfg.motion.Cx2 = 2.10;
cfg.motion.CyPrime = 1.85;
cfg.motion.CzMagnus = 0.025;
cfg.motion.mrxPrime = 0.035;
cfg.motion.spin0 = 2600 * 2*pi/60;
cfg.motion.roll0 = 0;
cfg.motion.windX = 8;
cfg.motion.windZ = -3;
cfg.motion.windShearX = 0.0015;
cfg.motion.windShearZ = -0.0010;
cfg.motion.maneuverAccelStd = 1.6;
cfg.motion.maneuverPulseProb = 0.35;
cfg.motion.maneuverPulseAccel = 8.0;
cfg.motion.alphaGain = 0.006;

cfg.window.inputSeconds = 0.5;          % Paper uses 39.5 s to 40 s.
cfg.window.predictionStartSeconds = 40;
cfg.window.observationStartSeconds = 20;
cfg.window.horizonSeconds = 20;
cfg.window.correctionPeriodSeconds = 5;
cfg.window.trainingStride = 5;

cfg.split.trainRatio = 0.70;
cfg.split.valRatio = 0.15;
cfg.split.testRatio = 0.15;

cfg.model.useDeepLearning = true;
cfg.model.maxEpochs = 20;
cfg.model.miniBatchSize = 128;
cfg.model.learnRate = 1e-4;
cfg.model.ridgeLambda = 1e-3;

cfg.pn.navigationConstant = 3.5;
cfg.pn.missileSpeed = 1021;
cfg.pn.maxAccel = 90;
cfg.pn.dt = 0.02;
cfg.pn.startPosition = [-15000; 0];
cfg.pn.startHeadingDeg = 25;
cfg.pn.hitRadius = 10;
end
