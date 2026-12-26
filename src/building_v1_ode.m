function dx = building_v1_ode(t, x, p, qFanFun)
% BUILDING_V1_ODE State derivatives for the one-zone building model (v1).
%   x = [Ta; Te] (deg C), where Ta is the zone air temperature and Te is the
%   envelope (lumped) temperature.
%
%   C_air*dTa/dt = (Te-Ta)/R_in + Q_int + qFanFun(t, x)
%   C_env*dTe/dt = (To-Te)/R_out - (Te-Ta)/R_in

Ta = x(1);
Te = x(2);

% Outdoor temperature (deg C)
To = outdoor_temperature(t, p);

% Fan / additional heat input (W); zero when not supplied
if nargin < 4 || isempty(qFanFun)
    qFan = 0;
else
    qFan = qFanFun(t, x);
end

dTa = ((Te - Ta)/p.R_in + p.Q_int + qFan) / p.C_air;
dTe = ((To - Te)/p.R_out - (Te - Ta)/p.R_in) / p.C_env;

dx = [dTa; dTe];
end
