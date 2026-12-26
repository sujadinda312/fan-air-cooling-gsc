function tests = test_model_matches_ode
% TEST_MODEL_MATCHES_ODE Check that the Simulink model matches the MATLAB ODE.
%   Builds building_v1 in memory (saveModel = false), simulates 7 days, and
%   verifies max |Ta_simulink - Ta_ode45| < 0.01 C against a reference
%   ode45 solution (tolerance 1e-9) evaluated at the Simulink time points.

tests = functiontests(localfunctions);
end

function testSimulinkMatchesOde45(testCase)
repoRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(repoRoot, 'src'), fullfile(repoRoot, 'scripts'));

mdl = build_building_v1_model(false, 7);
cleanupObj = onCleanup(@() closeModel(mdl));

simOut = sim(mdl, 'ReturnWorkspaceOutputs', 'on');

TaLog = simOut.get('Ta_log');
tSim  = TaLog.Time(:);
TaSim = TaLog.Data(:);

% Reference ODE solution with tight tolerances, evaluated at Simulink times
p = params_building_v1();
qFanFun = @(t, x) 0;
opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-9);
sol = ode45(@(t, x) building_v1_ode(t, x, p, qFanFun), ...
    [0 7*24*3600], [p.Ta0; p.Te0], opts);
Yref = deval(sol, tSim);
TaRef = Yref(1, :).';

maxDiff = max(abs(TaSim - TaRef));
[~, iMax] = max(abs(TaSim - TaRef));

fprintf('Simulink samples: %d, final time: %.1f s (%.2f days)\n', ...
    numel(tSim), tSim(end), tSim(end)/86400);
fprintf('Max |Ta_simulink - Ta_ode45| = %.6g C at t = %.1f s\n', ...
    maxDiff, tSim(iMax));
fprintf('Ta_simulink at that time = %.6f C, Ta_ode45 = %.6f C\n', ...
    TaSim(iMax), TaRef(iMax));

verifyLessThan(testCase, maxDiff, 0.01);
end

function closeModel(mdl)
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
end
