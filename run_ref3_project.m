% Ref-paper-3 target trajectory prediction project.
% Run this file from the ref3_target_prediction_project folder.

clear; clc; close all;

projectRoot = fileparts(mfilename("fullpath"));
addpath(projectRoot);

rng(42);
cfg = ref3DefaultConfig(projectRoot);

fprintf("\nREF PAPER 3 TRAJECTORY PREDICTION PROJECT\n");
fprintf("-----------------------------------------\n");
fprintf("Dataset source: modified mass-point equations solved with RK4.\n");
fprintf("Sampling: initial speed %.0f:%.0f:%.0f m/s, quadrant angle %.0f:%.0f:%.0f deg.\n", ...
    cfg.dataset.speedGrid(1), cfg.dataset.speedStep, cfg.dataset.speedGrid(end), ...
    cfg.dataset.angleGrid(1), cfg.dataset.angleStep, cfg.dataset.angleGrid(end));

datasetFile = fullfile(cfg.paths.dataDir, "ref3_dataset.mat");
if cfg.dataset.rebuild || ~isfile(datasetFile)
    dataset = generateRef3Dataset(cfg);
    save(datasetFile, "dataset", "-v7.3");
    saveDatasetCsv(dataset, cfg);
else
    loaded = load(datasetFile, "dataset");
    dataset = loaded.dataset;
end

fprintf("Trajectories available: %d\n", numel(dataset.trajectories));
fprintf("Stored sample interval: %.3f s (RK4 integration step %.3f s)\n", ...
    dataset.meta.saveDt, dataset.meta.integrationDt);

[XTrain, YTrain, XVal, YVal, XTest, YTest, splitInfo] = buildPredictionWindows(dataset, cfg);
normInfo = fitNormalization(XTrain, YTrain);
[XTrainN, YTrainN] = applyNormalization(XTrain, YTrain, normInfo);
[XValN, YValN] = applyNormalization(XVal, YVal, normInfo);
[XTestN, YTestN] = applyNormalization(XTest, YTest, normInfo);

fprintf("Training windows: %d, validation windows: %d, test windows: %d\n", ...
    numel(XTrainN), numel(XValN), numel(XTestN));

model = trainTrajectoryPredictor(XTrainN, YTrainN, XValN, YValN, cfg);
model.normInfo = normInfo;

testMetrics = evaluatePrediction(model, XTestN, YTestN);
fprintf("One-step test RMSE: x %.2f m, y %.2f m, z %.2f m, 3D %.2f m\n", ...
    testMetrics.rmse(1), testMetrics.rmse(2), testMetrics.rmse(3), testMetrics.rmse3d);

scenarioIndex = splitInfo.testTrajectoryIds(1);
truth = dataset.trajectories{scenarioIndex};
prediction = recursivePredictTrajectory(model, truth, cfg);
recMetrics = evaluateRecursivePrediction(prediction);

fprintf("Recursive horizon %.1f s endpoint error: %.2f m\n", ...
    prediction.horizonSeconds, recMetrics.endpointError);
fprintf("Recursive mean 3D error: %.2f m\n", recMetrics.mean3dError);

pn = simulatePNGuidance2D(prediction, cfg);
fprintf("PN transcript demo minimum miss distance: %.2f m\n", pn.minMissDistance);

plotRef3Results(dataset, splitInfo, prediction, pn, testMetrics, cfg);
save(fullfile(cfg.paths.resultsDir, "ref3_run_outputs.mat"), ...
    "cfg", "model", "testMetrics", "prediction", "recMetrics", "pn");

zipFile = fullfile(projectRoot, "ref3_target_prediction_matlab_scripts.zip");
makeProjectZip(projectRoot, zipFile);
fprintf("\nDone. Project zip written to:\n%s\n", zipFile);
