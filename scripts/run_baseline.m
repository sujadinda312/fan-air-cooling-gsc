function result = run_baseline(days)
% RUN_BASELINE Baseline simulation of the one-zone building with the fan off.
%   result = run_baseline(days) simulates the building model for 'days'
%   (default 7) with qFanFun = 0, evaluates comfort against the 80% adaptive
%   band, prints the metrics, and saves the temperature plot to
%   results/plots/baseline_fan_off.png.

if nargin < 1 || isempty(days)
    days = 7;
end

thisDir  = fileparts(mfilename('fullpath'));
repoRoot = fileparts(thisDir);
addpath(fullfile(repoRoot, 'src'));

p   = params_building_v1();
lim = comfort_limits(p.Tout_mean, 80);

% Fan off
qFanFun = @(t, x) 0;

% Simulation settings
tEnd = days * 24 * 3600;
x0   = [p.Ta0; p.Te0];
opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-6, 'MaxStep', 600);

[t, x] = ode45(@(t, x) building_v1_ode(t, x, p, qFanFun), [0 tEnd], x0, opts);
Ta = x(:, 1);
Te = x(:, 2);

% Comfort metrics
m = comfort_metrics(t, Ta, lim);

% Print metrics
fprintf('=== Baseline run: fan off, %g days ===\n', days);
fprintf('Comfort band (%g%%): %.2f to %.2f C (Tcomf = %.2f C)\n', ...
    lim.level, lim.lower, lim.upper, lim.Tcomf);
fprintf('Ta range      : %.2f to %.2f C\n', m.Tmin, m.Tmax);
fprintf('Ta mean       : %.2f C\n', m.Tmean);
fprintf('Comfort       : %.1f %%\n', m.comfort_pct);
fprintf('Degree-hours above band: %.1f K*h\n', m.degree_hours_above);
fprintf('Degree-hours below band: %.1f K*h\n', m.degree_hours_below);

% Plot
plotDir = fullfile(repoRoot, 'results', 'plots');
if ~exist(plotDir, 'dir')
    mkdir(plotDir);
end
plotFile = fullfile(plotDir, 'baseline_fan_off.png');

fig = figure('Visible', 'off', 'Color', 'w');
plot(t/3600, Ta, 'b-', 'LineWidth', 1.2);
hold on;
plot(t/3600, Te, 'Color', [0.85 0.33 0.10], 'LineWidth', 1.2);
yline(lim.upper, 'r--', 'Comfort upper');
yline(lim.lower, 'r--', 'Comfort lower');
hold off;
grid on;
xlabel('Time (h)');
ylabel('Temperature (deg C)');
title(sprintf('Baseline: fan off, %g days', days));
legend('Ta (zone air)', 'Te (envelope)', 'Comfort upper', 'Comfort lower', ...
    'Location', 'best');
saveas(fig, plotFile);
close(fig);

fprintf('Plot saved to: %s\n', plotFile);

result = struct();
result.days     = days;
result.p        = p;
result.lim      = lim;
result.t        = t;
result.Ta       = Ta;
result.Te       = Te;
result.metrics  = m;
result.plotFile = plotFile;
end
