function p = params_building_v1()
% PARAMS_BUILDING_V1 Parameters for the one-zone building thermal model (v1).
% Returns a struct p with geometry, envelope material properties,
% convection coefficients, thermal capacitances, conductances, scenario
% data, and the initial state.

% --- Geometry (m) ---
p.len = 30;
p.wid = 10;
p.ht  = 4;
p.wallArea   = 2*(p.len + p.wid)*p.ht;
p.roofArea   = 601.08399675282431;
p.windowArea = 6;

% --- Envelope material properties ---
% Each path stores: L (m), k (W/(m K)), rho (kg/m^3), c (J/(kg K)),
% area (m^2), and convection coefficients [inside outside] (W/(m^2 K)).

% Wall
p.wall.L    = 0.2;
p.wall.k    = 0.038;
p.wall.rho  = 1920;
p.wall.c    = 835;
p.wall.A    = p.wallArea;
p.wall.hIn  = 24;
p.wall.hOut = 34;

% Roof
p.roof.L    = 0.2;
p.roof.k    = 0.038;
p.roof.rho  = 32;
p.roof.c    = 835;
p.roof.A    = p.roofArea;
p.roof.hIn  = 12;
p.roof.hOut = 38;

% Window
p.window.L    = 0.01;
p.window.k    = 0.78;
p.window.rho  = 2700;
p.window.c    = 840;
p.window.A    = p.windowArea;
p.window.hIn  = 25;
p.window.hOut = 32;

% --- Convection coefficients [inside outside] (W/(m^2 K)) ---
p.hConv = [p.wall.hIn,   p.wall.hOut; ...
           p.roof.hIn,   p.roof.hOut; ...
           p.window.hIn, p.window.hOut];

% --- Air thermal capacitance (J/K) ---
p.C_air = 1496.0387502928907 * 1005.4;

% --- Envelope thermal capacitance (J/K) ---
paths = {p.wall, p.roof, p.window};
C_paths = zeros(1, numel(paths));
for i = 1:numel(paths)
    m = paths{i};
    C_paths(i) = m.rho * m.L * m.A * m.c;
end
p.C_wall   = C_paths(1);
p.C_roof   = C_paths(2);
p.C_window = C_paths(3);
p.C_env    = sum(C_paths);

% --- Path conductances (W/K) ---
% G = 1 / (1/(h_in*A) + L/(k*A) + 1/(h_out*A))
G_paths = zeros(1, numel(paths));
for i = 1:numel(paths)
    m = paths{i};
    R_path = 1/(m.hIn*m.A) + m.L/(m.k*m.A) + 1/(m.hOut*m.A);
    G_paths(i) = 1/R_path;
end
p.G_wall   = G_paths(1);
p.G_roof   = G_paths(2);
p.G_window = G_paths(3);
p.G_env    = sum(G_paths);

% Split of the total envelope resistance between inside and outside (K/W)
p.R_in  = 1/(2*p.G_env);
p.R_out = 1/(2*p.G_env);

% --- Scenario ---
p.Tout_mean      = 27;   % Daily mean outdoor temperature (deg C)
p.Tout_amp       = 4;    % Daily outdoor temperature amplitude (deg C)
p.Tout_peak_hour = 14;   % Hour at which the outdoor temperature peaks
p.Q_int          = 800;  % Constant internal heat gain (W)

% --- Initial state (steady state at Tout_mean with Q_int) ---
p.Te0 = p.Tout_mean + p.Q_int*p.R_out;
p.Ta0 = p.Te0 + p.Q_int*p.R_in;
end
