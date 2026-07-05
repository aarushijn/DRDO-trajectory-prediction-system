function traj = simulateModifiedPointTrajectory(state0, scenario, cfg)
%SIMULATEMODIFIEDPOINTTRAJECTORY RK4 solve of the modified mass-point model.

dt = cfg.dataset.integrationDt;
nSteps = floor(cfg.dataset.tMax / dt) + 1;
saveEvery = cfg.dataset.saveEvery;
nSave = ceil(nSteps / saveEvery);

tOut = zeros(nSave, 1);
xOut = zeros(nSave, numel(state0));
saveIdx = 1;

t = 0;
state = state0(:);
for step = 1:nSteps
    if mod(step - 1, saveEvery) == 0
        tOut(saveIdx) = t;
        xOut(saveIdx, :) = state.';
        saveIdx = saveIdx + 1;
    end

    if t > 1 && state(2) < 0
        break;
    end

    state = rk4StepRef3(@(tt, xx) modifiedPointDerivative(tt, xx, scenario, cfg), t, state, dt);
    t = t + dt;
end

tOut = tOut(1:saveIdx-1);
xOut = xOut(1:saveIdx-1, :);

traj.t = tOut;
traj.state = xOut;
traj.position = xOut(:, 1:3);
traj.velocity = xOut(:, 4:6);
traj.roll = xOut(:, 7);
traj.rollRate = xOut(:, 8);
end
