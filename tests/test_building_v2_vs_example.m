function tests = test_building_v2_vs_example
%TEST_BUILDING_V2_VS_EXAMPLE Requirement R04 for building model v2.
%   Compares the room temperature of model v2 with the MathWorks Simscape
%   "House Heating System" example with the heater switched off.
%   The reference file data/reference/example_heater_off.csv (columns
%   time_s, room_C) is generated locally from the example and is NOT
%   committed. If it is missing, the test is skipped.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'));
testCase.TestData.file = fullfile(root, 'data', 'reference', 'example_heater_off.csv');
end

function testMatchesExampleHeaterOff(testCase)
f = testCase.TestData.file;
assumeTrue(testCase, isfile(f), ...
    ['Reference file missing: ' f '. See docs/building_model_v2.md.']);
T = readtable(f);

p = params_building_v2();
p.Tout_mean = 12;  p.Tout_amp = 8;  p.Tout_peak_hour = 6;   % 12 + 8*sin(2*pi*t/86400)
p.Q_int = 0;  p.mdot_inf = 0;
x0 = 20*ones(4, 1);                                          % [TBC] initial temperatures
noFan = @(t, x) 0;
opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-8);
sol = ode45(@(t, x) building_v2_ode(t, x, p, noFan), [0 max(T.time_s)], x0, opts);
ref = deval(sol, T.time_s);
maxDiff = max(abs(ref(1, :)' - T.room_C));
verifyLessThanOrEqual(testCase, maxDiff, 0.5);               % R04, [C]
end
