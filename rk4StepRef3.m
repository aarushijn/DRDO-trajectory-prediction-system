function xNext = rk4StepRef3(f, t, x, dt)
%RK4STEPREF3 One fourth-order Runge-Kutta step.

k1 = f(t, x);
k2 = f(t + 0.5*dt, x + 0.5*dt*k1);
k3 = f(t + 0.5*dt, x + 0.5*dt*k2);
k4 = f(t + dt, x + dt*k3);
xNext = x + (dt / 6) * (k1 + 2*k2 + 2*k3 + k4);
end
