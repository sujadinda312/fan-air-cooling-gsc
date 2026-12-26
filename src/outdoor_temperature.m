function T = outdoor_temperature(t, p)
% OUTDOOR_TEMPERATURE Outdoor air temperature (deg C) at time t (s).
% Daily sinusoidal profile: mean p.Tout_mean, amplitude p.Tout_amp,
% peaking at hour p.Tout_peak_hour.

T = p.Tout_mean + p.Tout_amp*cos(2*pi*(t/3600 - p.Tout_peak_hour)/24);
end
