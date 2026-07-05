function plotRef3Results(dataset, splitInfo, prediction, pn, testMetrics, cfg)
%PLOTREF3RESULTS Save project figures.

resultsDir = cfg.paths.resultsDir;

figure("Color", "w", "Name", "Dataset trajectories");
hold on; grid on;
sampleIds = splitInfo.trainTrajectoryIds(1:min(25, numel(splitInfo.trainTrajectoryIds)));
for id = sampleIds
    p = dataset.trajectories{id}.position;
    plot3(p(:,1), p(:,3), p(:,2), "LineWidth", 0.7);
end
xlabel("Range x (m)"); ylabel("Lateral z (m)"); zlabel("Altitude y (m)");
title("Generated trajectories from modified mass-point equations");
view(35, 20);
saveas(gcf, fullfile(resultsDir, "01_dataset_trajectories.png"));

figure("Color", "w", "Name", "Recursive prediction");
tRel = prediction.t - prediction.t(1);
labels = ["Range x (m)", "Altitude y (m)", "Lateral z (m)"];
for i = 1:3
    subplot(3,1,i);
    plot(tRel, prediction.truth(:,i), "k", "LineWidth", 1.2); hold on; grid on;
    plot(tRel, prediction.predicted(:,i), "r--", "LineWidth", 1.1);
    ylabel(labels(i));
    if i == 1
        title("Recursive prediction with correction");
        legend("Truth", "Predicted", "Location", "best");
    end
end
xlabel("Seconds after prediction start");
saveas(gcf, fullfile(resultsDir, "02_recursive_prediction.png"));

figure("Color", "w", "Name", "Prediction errors");
err = prediction.predicted - prediction.truth;
plot(tRel, vecnorm(err, 2, 2), "LineWidth", 1.2); grid on;
xlabel("Seconds after prediction start");
ylabel("3D error (m)");
title("Recursive prediction 3D error");
saveas(gcf, fullfile(resultsDir, "03_recursive_error.png"));

figure("Color", "w", "Name", "PN guidance demo");
plot(pn.target(:,1), pn.target(:,2), "k", "LineWidth", 1.2); hold on; grid on;
plot(pn.missile(:,1), pn.missile(:,2), "b--", "LineWidth", 1.2);
xlabel("Range x (m)"); ylabel("Altitude y (m)");
title(sprintf("Proportional navigation demo, min miss %.1f m", pn.minMissDistance));
legend("Predicted target path", "Interceptor", "Location", "best");
saveas(gcf, fullfile(resultsDir, "04_pn_guidance_demo.png"));

figure("Color", "w", "Name", "One-step test scatter");
scatter3(testMetrics.truth(:,1), testMetrics.truth(:,3), testMetrics.truth(:,2), 8, "k", "filled"); hold on; grid on;
scatter3(testMetrics.predicted(:,1), testMetrics.predicted(:,3), testMetrics.predicted(:,2), 8, "r");
xlabel("Range x (m)"); ylabel("Lateral z (m)"); zlabel("Altitude y (m)");
title(sprintf("One-step test predictions, RMSE 3D %.2f m", testMetrics.rmse3d));
legend("Truth", "Predicted", "Location", "best");
view(35, 20);
saveas(gcf, fullfile(resultsDir, "05_one_step_test_predictions.png"));
end
