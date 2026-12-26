function lim = comfort_limits(toutMean, level)
% COMFORT_LIMITS Adaptive comfort limits (ASHRAE 55 adaptive model).
%   lim = comfort_limits(toutMean, level) returns a struct with the
%   comfort temperature Tcomf = 0.31*toutMean + 17.8 and the acceptable
%   band Tcomf +/- halfBand, where halfBand is 3.5 C for level 80 and
%   2.5 C for level 90.
%
%   lim fields: level, Tcomf, halfBand, lower, upper.

if nargin < 2 || isempty(level)
    level = 80;
end

Tcomf = 0.31*toutMean + 17.8;

switch level
    case 80
        halfBand = 3.5;
    case 90
        halfBand = 2.5;
    otherwise
        error('comfort_limits:level', ...
            'Unsupported comfort level %g. Use 80 or 90.', level);
end

lim.level    = level;
lim.Tcomf    = Tcomf;
lim.halfBand = halfBand;
lim.lower    = Tcomf - halfBand;
lim.upper    = Tcomf + halfBand;
end
