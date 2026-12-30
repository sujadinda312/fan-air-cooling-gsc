function dx = building_v2_ode(t, x, p, qFanFun)
%BUILDING_V2_ODE Four-node thermal model of one zone (reference solution).
%   State x = [Ta; Tw; Tr; Tn]: indoor air and the masses of wall, roof and
%   window [C]. qFanFun(t, x) returns the heat flow into the indoor air
%   caused by the fan [W] (negative cools the room); 0 when the fan is off.
%
%       C_air dTa/dt = Q_int + Q_fan + Q_inf - sum_i (Ta - Tm_i)/R_am_i
%       C_i  dTm_i/dt = (Ta - Tm_i)/R_am_i - (Tm_i - To)/R_ma_i
%       Q_inf = mdot_inf * c_air * (To - Ta)       (infiltration, 0 by default)
Ta = x(1);
Tm = x(2:4);
To = outdoor_temp(t, p);

q_am = (Ta - Tm) ./ p.R_am;          % [W] air  -> each mass
q_ma = (Tm - To) ./ p.R_ma;          % [W] each mass -> outdoor
Qinf = p.mdot_inf * p.c_air * (To - Ta);

dTa = (p.Q_int + qFanFun(t, x) + Qinf - sum(q_am)) / p.C_air;
dTm = (q_am - q_ma) ./ p.C_s;
dx  = [dTa; dTm];
end

function T = outdoor_temp(t, p)
% Daily cosine around Tout_mean with its maximum at Tout_peak_hour.
T = p.Tout_mean + p.Tout_amp * cos(2*pi*(t/3600 - p.Tout_peak_hour)/24);
end
