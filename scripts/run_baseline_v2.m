function result = run_baseline_v2(days)
%RUN_BASELINE_V2 Fan-off baseline of building model v2 (reference ODE).
%   result = run_baseline_v2()     7 simulated days
if nargin < 1, days = 7; end
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'));

p = params_building_v2();
noFan = @(t, x) 0;
opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-6, 'MaxStep', 600);
[t, x] = ode45(@(t, x) building_v2_ode(t, x, p, noFan), ...
               [0 days*86400], [p.Ta0; p.Tm0], opts);

% Comfort band: ASHRAE 55 adaptive model, 80 % acceptability [TBC]
tc  = 0.31*p.Tout_mean + 17.8;
lim = [tc - 3.5, tc + 3.5];

tg = (0:60:t(end))';
Tg = interp1(t, x(:, 1), tg, 'linear');
result.days = days;
result.limits = lim;
result.comfort_pct        = 100*mean(Tg >= lim(1) & Tg <= lim(2));
result.degree_hours_above = sum(max(Tg - lim(2), 0))*60/3600;   % [K h]
result.degree_hours_below = sum(max(lim(1) - Tg, 0))*60/3600;   % [K h]
result.Tmin = min(Tg);  result.Tmax = max(Tg);  result.Tmean = mean(Tg);

fprintf('Baseline v2 (fan off), %d days\n', days);
fprintf('  Indoor air: %.2f to %.2f C (mean %.2f C)\n', result.Tmin, result.Tmax, result.Tmean);
fprintf('  Comfort band (80%%): %.2f to %.2f C\n', lim(1), lim(2));
fprintf('  Time in comfort band: %.1f %%\n', result.comfort_pct);
fprintf('  Degree-hours above band: %.1f K h\n', result.degree_hours_above);
fprintf('  Masses at end (wall, roof, window): %.3f %.3f %.3f C\n', x(end, 2:4));

% Plot (light theme, legend outside the axes)
plotDir = fullfile(root, 'results', 'plots');
if ~exist(plotDir, 'dir'), mkdir(plotDir); end
th = t/3600;
To = p.Tout_mean + p.Tout_amp*cos(2*pi*(th - p.Tout_peak_hour)/24);
fig = figure('Visible', 'off', 'Color', 'w');
ax = axes(fig);  hold(ax, 'on');
h1 = plot(ax, th, To, 'Color', [0.55 0.55 0.55]);
h2 = plot(ax, th, x(:, 1), 'b', 'LineWidth', 1.5);
yline(ax, lim(1), '--r', 'Comfort low');
yline(ax, lim(2), '--r', 'Comfort high');
set(ax, 'Color', 'w', 'XColor', 'k', 'YColor', 'k');
grid(ax, 'on');  xlim(ax, [0 days*24]);
xlabel(ax, 'Time (h)');  ylabel(ax, 'Temperature (C)');
title(ax, 'Baseline v2: fan off', 'Color', 'k');
legend(ax, [h1 h2], {'Outdoor', 'Indoor air'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal');
exportgraphics(fig, fullfile(plotDir, 'baseline_v2_fan_off.png'), 'Resolution', 150);
close(fig);
end
