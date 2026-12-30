function tests = test_building_v2_simscape_matches_ode
%TEST_BUILDING_V2_SIMSCAPE_MATCHES_ODE Compare Simscape model v2 with ODE.
%   Builds building_v2 in memory (saveModel = false), simulates 7 days, and
%   verifies that the indoor air temperature matches the reference
%   building_v2_ode solution (ode45, tolerance 1e-9) at the Simscape time
%   points to within 0.02 C. Also verifies that the initial air temperature
%   equals p.Ta0.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
repoRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(repoRoot, 'src'), fullfile(repoRoot, 'scripts'));

p = params_building_v2();

% Build the Simscape model in memory and simulate 7 days
mdl = build_building_v2_model(false);
simOut = sim(mdl, 'ReturnWorkspaceOutputs', 'on');

TaLog = simOut.get('Ta_log');
tSim  = TaLog.Time(:);
TaSim = TaLog.Data(:);

% Reference ODE solution with tight tolerances, evaluated at Simscape times
qFanFun = @(t, x) 0;
opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-9);
sol = ode45(@(t, x) building_v2_ode(t, x, p, qFanFun), ...
    [0 tSim(end)], [p.Ta0; p.Tm0], opts);
Yref = deval(sol, tSim);
TaRef = Yref(1, :).';

diffAbs = abs(TaSim - TaRef);
[maxDiff, iMax] = max(diffAbs);

testCase.TestData.p      = p;
testCase.TestData.mdl    = mdl;
testCase.TestData.tSim   = tSim;
testCase.TestData.TaSim  = TaSim;
testCase.TestData.TaRef  = TaRef;
testCase.TestData.maxDiff = maxDiff;
testCase.TestData.iMax   = iMax;
end

function teardownOnce(testCase)
if isfield(testCase.TestData, 'mdl') && bdIsLoaded(testCase.TestData.mdl)
    close_system(testCase.TestData.mdl, 0);
end
end

function testSimscapeMatchesOde(testCase)
d = testCase.TestData;
fprintf('Simscape samples: %d, final time: %.1f s (%.2f days)\n', ...
    numel(d.tSim), d.tSim(end), d.tSim(end)/86400);
fprintf('Max |Ta_simscape - Ta_ode| = %.6g C at t = %.1f s (%.4f h)\n', ...
    d.maxDiff, d.tSim(d.iMax), d.tSim(d.iMax)/3600);
fprintf('Ta_simscape at that time = %.6f C, Ta_ode = %.6f C\n', ...
    d.TaSim(d.iMax), d.TaRef(d.iMax));
verifyLessThan(testCase, d.maxDiff, 0.02);
end

function testInitialAirTemperatureEqualsTa0(testCase)
d = testCase.TestData;
fprintf('Initial Ta_simscape = %.12f C, p.Ta0 = %.12f C, diff = %.3e C\n', ...
    d.TaSim(1), d.p.Ta0, abs(d.TaSim(1) - d.p.Ta0));
verifyEqual(testCase, d.TaSim(1), d.p.Ta0, 'AbsTol', 1e-9);
end
