function tests = test_building_v2_energy_balance
%TEST_BUILDING_V2_ENERGY_BALANCE Requirement R05 for building model v2.
%   Constant outdoor temperature, no gains, fan off, 30 simulated days.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'));
p = params_building_v2();
p.Tout_mean = 25;  p.Tout_amp = 0;  p.Q_int = 0;  p.mdot_inf = 0;
days = 30;
x0 = 35*ones(4, 1);
noFan = @(t, x) 0;
opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-8, 'MaxStep', 600);
[t, x] = ode45(@(t, x) building_v2_ode(t, x, p, noFan), [0 days*86400], x0, opts);
testCase.TestData.p = p;
testCase.TestData.t = t;
testCase.TestData.x = x;
end

function testConvergesToOutdoor(testCase)
d = testCase.TestData;
verifyLessThanOrEqual(testCase, abs(d.x(end, 1) - d.p.Tout_mean), 0.5);
end

function testEnergyBalance(testCase)
d  = testCase.TestData;  p = d.p;
tg = (0:60:d.t(end))';
xg = interp1(d.t, d.x, tg, 'pchip');
E  = @(x) p.C_air*x(:, 1) + x(:, 2:4)*p.C_s;      % stored energy [J]
dE = E(xg(end, :)) - E(xg(1, :));
qOut = sum((xg(:, 2:4) - p.Tout_mean) ./ p.R_ma', 2);   % heat to outdoors [W]
lost = trapz(tg, qOut);
relErr = abs(dE + lost) / abs(dE);
verifyLessThanOrEqual(testCase, relErr, 0.01);
end
