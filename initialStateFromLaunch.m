function state0 = initialStateFromLaunch(speed, quadrantAngleDeg, directionDeg, cfg)
%INITIALSTATEFROMLAUNCH Build [x y z vx vy vz roll rollRate] launch state.

theta = deg2rad(quadrantAngleDeg);
psi = deg2rad(directionDeg);

vx = speed * cos(theta) * cos(psi);
vz = speed * cos(theta) * sin(psi);
vy = speed * sin(theta);

state0 = [0; 0; 0; vx; vy; vz; cfg.motion.roll0; cfg.motion.spin0];
end
