# Ref Paper 3 MATLAB Project

This project is focused on `ref_paper_3`: projectile trajectory and launch-point prediction based on recursive sequence prediction with correction.

Run in MATLAB:

```matlab
run_ref3_project
```

What it includes:

- Dataset generation from modified mass-point equations solved by RK4.
- Sampling like the paper: initial velocity `(700,1000] m/s` with `5 m/s` interval and quadrant angle `(35,55] deg` with `1 deg` interval, giving 1200 trajectories.
- Stored features: time, range `x`, altitude `y`, lateral deviation `z`, and velocity.
- Recursive future trajectory prediction using the latest 0.5 s observation window.
- Correction every 5 s using the latest available target observation.
- CNN-BiLSTM sequence model when Deep Learning Toolbox is available.
- Ridge recursive fallback when Deep Learning Toolbox is unavailable.
- Small proportional-navigation guidance demo based on the transcript equation `a_m = N * V_m * lambda_dot`.

Notes:

- The paper references aerodynamic parameters from another source. This project keeps the equation structure and uses clearly exposed placeholder coefficients in `src/ref3DefaultConfig.m`.
- The integrator step is `0.01 s`, while saved data is decimated to `0.10 s` to keep the dataset practical.
- Set `cfg.dataset.maxTrajectories` lower in `ref3DefaultConfig.m` for quick debugging.
