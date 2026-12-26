function m = comfort_metrics(t, Ta, lim)
% COMFORT_METRICS Comfort metrics for a simulated air temperature trace.
%   m = comfort_metrics(t, Ta, lim) resamples (t, Ta) to a 60 s grid and
%   returns a struct with fields:
%     comfort_pct          - percentage of samples inside [lim.lower, lim.upper]
%     degree_hours_above   - integral of max(Ta - lim.upper, 0) over time (K*h)
%     degree_hours_below   - integral of max(lim.lower - Ta, 0) over time (K*h)
%     Tmin, Tmax, Tmean    - min, max and time-weighted mean of Ta (deg C)
%
%   t is in seconds, Ta in deg C, lim is the struct from comfort_limits.

t  = t(:);
Ta = Ta(:);

% Sort and remove duplicate time stamps before interpolation
[t, ia] = unique(t, 'sorted');
Ta = Ta(ia);

% Resample onto a uniform 60 s grid covering [t(1), t(end)]
tEnd = t(end);
tGrid = (t(1):60:tEnd)';
if tGrid(end) < tEnd
    tGrid(end+1, 1) = tEnd;
end
if numel(t) < 2
    TaGrid = repmat(Ta(1), size(tGrid));
else
    TaGrid = interp1(t, Ta, tGrid, 'linear');
end

% Comfort band occupancy
inBand = (TaGrid >= lim.lower) & (TaGrid <= lim.upper);

% Degree-hours above / below the band
above = max(TaGrid - lim.upper, 0);
below = max(lim.lower - TaGrid, 0);

Tspan = tGrid(end) - tGrid(1);
if Tspan > 0
    Tmean = trapz(tGrid, TaGrid) / Tspan;
else
    Tmean = TaGrid(1);
end

m.comfort_pct        = 100 * mean(inBand);
m.degree_hours_above = trapz(tGrid, above) / 3600;
m.degree_hours_below = trapz(tGrid, below) / 3600;
m.Tmin               = min(TaGrid);
m.Tmax               = max(TaGrid);
m.Tmean              = Tmean;
end
