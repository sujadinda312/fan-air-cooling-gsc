function tests = test_energy_balance
% TEST_ENERGY_BALANCE Function-based tests for the building model energy balance.
%   Uses p from params_building_v1 with Tout_mean = 25 C, Tout_amp = 0,
%   Q_int = 0, initial state [35; 35], fan off, simulated for 30 days.

tests = functiontests(localfunctions);
end

function testFinalAirTemperature(testCase)
% Final zone air temperature must settle within 0.5 K of the 25 C ambient.
[t, x, p] = runCase();
TaFinal = x(end, 1);
fprintf('Final Ta = %.6f C after %.1f days (expected 25 +/- 0.5 C)\n', ...
    TaFinal, t(end)/86400);
verifyLessThanOrEqual(testCase, abs(TaFinal - 25), 0.5);
end

function testEnergyBalance(testCase)
% Energy balance: (Ef - E0) + integral((Te - 25)/R_out dt) must be ~0.
[t, x, p] = runCase();
E = p.C_air*x(:, 1) + p.C_env*x(:, 2);
E0 = E(1);
Ef = E(end);
intOut = trapz(t, (x(:, 2) - 25)/p.R_out);
err = abs((Ef - E0) + intOut) / abs(Ef - E0);
fprintf('E0 = %.6g J, Ef = %.6g J, integral = %.6g J, relative error = %.4f %%\n', ...
    E0, Ef, intOut, 100*err);
verifyLessThanOrEqual(testCase, err, 0.01);
end

function [t, x, p] = runCase()
% Simulate the 30-day free-floating cool-down case.
repoRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(repoRoot, 'src'));

p = params_building_v1();
p.Tout_mean = 25;
p.Tout_amp  = 0;
p.Q_int     = 0;

x0 = [35; 35];
qFanFun = @(t, x) 0;

opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-6, 'MaxStep', 600);
tEnd = 30*24*3600;
[t, x] = ode45(@(t, x) building_v1_ode(t, x, p, qFanFun), [0 tEnd], x0, opts);
end
