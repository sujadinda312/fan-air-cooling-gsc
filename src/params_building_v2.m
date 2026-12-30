function p = params_building_v2()
%PARAMS_BUILDING_V2 Parameters of the multi-surface building model v2.
%   Same building data as the MathWorks Simscape "House Heating System"
%   example (see docs/reference/reference_models.md). The envelope is split
%   into three parallel paths (wall, roof, window). Each path is
%       indoor air - convection - half conduction - [thermal mass] -
%       half conduction - convection - outdoor air
%   Values marked [TBC] are assumptions to be replaced by our own data.

p.names = {'wall'; 'roof'; 'window'};

% --- Surface data (column vectors: wall, roof, window) ---
wallArea = 2*(30 + 10)*4;                         % m^2
p.A     = [wallArea; 601.08399675282431; 6];      % area           [m^2]
p.L     = [0.2; 0.2; 0.01];                       % thickness      [m]
p.k     = [0.038; 0.038; 0.78];                   % conductivity   [W/(m K)]
p.rho   = [1920; 32; 2700];                       % density        [kg/m^3]
p.c     = [835; 835; 840];                        % specific heat  [J/(kg K)]
p.h_in  = [24; 12; 25];                           % inside convection  [W/(m^2 K)]
p.h_out = [34; 38; 32];                           % outside convection [W/(m^2 K)]

% --- Heat capacities [J/K] ---
p.c_air = 1005.4;                                 % J/(kg K)
p.C_air = 1496.0387502928907 * p.c_air;           % indoor air
p.C_s   = p.rho .* p.L .* p.A .* p.c;             % wall, roof, window mass

% --- Thermal resistances [K/W] ---
p.R_am = 1./(p.h_in .* p.A)  + (p.L/2) ./ (p.k .* p.A);   % air  -> mass
p.R_ma = (p.L/2) ./ (p.k .* p.A) + 1./(p.h_out .* p.A);   % mass -> outdoor
p.G_path = 1 ./ (p.R_am + p.R_ma);                % conductance of each path [W/K]
p.G_env  = sum(p.G_path);                         % total envelope [W/K]

% --- Scenario [TBC] ---
p.Tout_mean      = 27;     % [C]
p.Tout_amp       = 4;      % [C] half of the daily swing
p.Tout_peak_hour = 14;     % [h]
p.Q_int          = 800;    % [W] internal gains [TBC]
p.mdot_inf       = 0;      % [kg/s] infiltration air flow (0 = none) [TBC]

% --- Initial state: steady state of the daily-mean conditions [C] ---
Gtot  = p.G_env + p.mdot_inf*p.c_air;
p.Ta0 = p.Tout_mean + p.Q_int/Gtot;                                 % indoor air
p.Tm0 = p.Tout_mean + p.G_path .* (p.Ta0 - p.Tout_mean) .* p.R_ma;  % masses
end
