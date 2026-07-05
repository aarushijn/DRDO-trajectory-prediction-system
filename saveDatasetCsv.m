function saveDatasetCsv(dataset, cfg)
%SAVEDATASETCSV Save a compact CSV preview of several generated trajectories.

rows = [];
maxTraj = min(20, numel(dataset.trajectories));
for id = 1:maxTraj
    tr = dataset.trajectories{id};
    n = numel(tr.t);
    rows = [rows; [id * ones(n,1), tr.t, tr.position, tr.velocity]]; %#ok<AGROW>
end

T = array2table(rows, "VariableNames", ...
    ["trajectory_id", "time_s", "x_m", "y_m", "z_m", "vx_mps", "vy_mps", "vz_mps"]);
writetable(T, fullfile(cfg.paths.dataDir, "ref3_dataset_preview.csv"));
end
