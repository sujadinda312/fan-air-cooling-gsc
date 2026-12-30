function mdl = build_building_v2_model(saveModel, days)
% BUILD_BUILDING_V2_MODEL Build the Simscape model 'building_v2'.
%   mdl = build_building_v2_model(saveModel, days) creates a Simscape
%   (Foundation Library, Thermal domain) model of the four-node building
%   thermal network described in docs/building_model_v2.md:
%
%     air node -- convection -- half conduction -- mass -- half conduction
%              -- convection -- atmosphere node
%
%   for each surface (wall, roof, window). All temperatures inside Simscape
%   are in Kelvin; conversion to/from degrees Celsius is done at the
%   interfaces with explicit 273.15 offsets.
%
%   saveModel (default true): save to models/simscape/building_v2.slx
%   days      (default 7)   : simulation stop time = days*86400 s

if nargin < 1 || isempty(saveModel)
    saveModel = true;
end
if nargin < 2 || isempty(days)
    days = 7;
end

mdl = 'building_v2';

thisDir  = fileparts(mfilename('fullpath'));
repoRoot = fileparts(thisDir);
addpath(fullfile(repoRoot, 'src'));

p = params_building_v2();

% Start from a clean in-memory model
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);

% -------------------------------------------------------------------------
% Model workspace parameters (computed from params_building_v2)
% -------------------------------------------------------------------------
hws = get_param(mdl, 'ModelWorkspace');
hws.assignin('A_wall',       p.A(1));
hws.assignin('A_roof',       p.A(2));
hws.assignin('A_win',        p.A(3));
hws.assignin('L_wall',       p.L(1));
hws.assignin('L_roof',       p.L(2));
hws.assignin('L_win',        p.L(3));
hws.assignin('k_wall',       p.k(1));
hws.assignin('k_roof',       p.k(2));
hws.assignin('k_win',        p.k(3));
hws.assignin('h_in_wall',    p.h_in(1));
hws.assignin('h_in_roof',    p.h_in(2));
hws.assignin('h_in_win',     p.h_in(3));
hws.assignin('h_out_wall',   p.h_out(1));
hws.assignin('h_out_roof',   p.h_out(2));
hws.assignin('h_out_win',    p.h_out(3));
hws.assignin('C_air',        p.C_air);
hws.assignin('C_wall',       p.C_s(1));
hws.assignin('C_roof',       p.C_s(2));
hws.assignin('C_win',        p.C_s(3));
hws.assignin('Q_int',        p.Q_int);
hws.assignin('Q_fan',        0);
hws.assignin('Tout_mean',    p.Tout_mean);
hws.assignin('Tout_amp',     p.Tout_amp);
hws.assignin('Tout_peak_hour', p.Tout_peak_hour);
hws.assignin('Tout_phase',   pi/2 - 2*pi*p.Tout_peak_hour/24);
hws.assignin('Ta0',          p.Ta0);
hws.assignin('Tm0_wall',     p.Tm0(1));
hws.assignin('Tm0_roof',     p.Tm0(2));
hws.assignin('Tm0_win',      p.Tm0(3));

% -------------------------------------------------------------------------
% Simscape library blocks (looked up by name to handle library path details)
% -------------------------------------------------------------------------
load_system('fl_lib');
load_system('nesl_utility');

bCond     = findLibBlock('Conductive Heat Transfer');
bConv     = findLibBlock('Convective Heat Transfer');
bMass     = findLibBlock('Thermal Mass');
bRef      = findLibBlock('Thermal Reference');
bTempSrc  = findLibBlock('Controlled Temperature Source');
bHeatSrc  = findLibBlock('Controlled Heat Flow Rate Source');
bTempSens = findLibBlock('Temperature Sensor');

% -------------------------------------------------------------------------
% Simulink blocks
% -------------------------------------------------------------------------
% Outdoor temperature in degrees Celsius:
%   Tout = Tout_mean + Tout_amp*sin(2*pi*t/86400 + Tout_phase)
add_block('simulink/Sources/Sine Wave', [mdl '/Tout_C'], ...
    'SineType', 'Time based', ...
    'Amplitude', 'Tout_amp', ...
    'Bias', 'Tout_mean', ...
    'Frequency', '2*pi/86400', ...
    'Phase', 'Tout_phase', ...
    'SampleTime', '0', ...
    'Position', [40 20 130 60]);

% Heat inputs
add_block('simulink/Sources/Constant', [mdl '/Q_int'], ...
    'Value', 'Q_int', 'Position', [40 520 100 550]);
add_block('simulink/Sources/Constant', [mdl '/Q_fan'], ...
    'Value', 'Q_fan', 'Position', [40 590 100 620]);
add_block('simulink/Math Operations/Sum', [mdl '/Q_total'], ...
    'Inputs', '++', 'Position', [150 535 185 595]);

% Celsius to Kelvin conversion at the outdoor temperature interface
add_block('simulink/Sources/Constant', [mdl '/Offset_K'], ...
    'Value', '273.15', 'Position', [40 90 100 120]);
add_block('simulink/Math Operations/Sum', [mdl '/Tout_to_K'], ...
    'Inputs', '++', 'Position', [170 25 205 85]);

% Kelvin to Celsius conversion at the indoor temperature sensor interface
add_block('simulink/Sources/Constant', [mdl '/Offset_C'], ...
    'Value', '273.15', 'Position', [420 790 480 820]);
add_block('simulink/Math Operations/Sum', [mdl '/Ta_to_C'], ...
    'Inputs', '+-', 'Position', [530 720 565 780]);

% Signal to physical-signal converters
add_block('nesl_utility/Simulink-PS Converter', [mdl '/Tout_SL2PS'], ...
    'Unit', 'K', 'Position', [250 35 290 65]);
add_block('nesl_utility/Simulink-PS Converter', [mdl '/Q_SL2PS'], ...
    'Unit', 'W', 'Position', [235 550 275 580]);
add_block('nesl_utility/PS-Simulink Converter', [mdl '/Ta_PS2SL'], ...
    'Unit', 'K', 'Position', [420 715 460 745]);

% Time-series logging (temperatures in degrees Celsius)
add_block('simulink/Sinks/To Workspace', [mdl '/Ta_log'], ...
    'VariableName', 'Ta_log', 'SaveFormat', 'Timeseries', ...
    'MaxDataPoints', 'inf', 'Position', [620 725 710 755]);
add_block('simulink/Sinks/To Workspace', [mdl '/Tout_log'], ...
    'VariableName', 'Tout_log', 'SaveFormat', 'Timeseries', ...
    'MaxDataPoints', 'inf', 'Position', [40 150 130 180]);

% -------------------------------------------------------------------------
% Simscape thermal network
% -------------------------------------------------------------------------
% Indoor air thermal mass (C_air represented as mass*sp_heat = C_air)
add_block(bMass, [mdl '/Air'], ...
    'mass', 'C_air', ...
    'sp_heat', '1', ...
    'T_specify', 'on', ...
    'T_priority', 'High', ...
    'T', 'Ta0 + 273.15', ...
    'Position', [160 235 220 295]);

% Surfaces: wall, roof, window
surface = { ...
    'wall',   'C_wall', 'Tm0_wall'; ...
    'roof',   'C_roof', 'Tm0_roof'; ...
    'win',    'C_win',  'Tm0_win'  };

for k = 1:size(surface, 1)
    tag = surface{k, 1};
    Cname = surface{k, 2};
    T0name = surface{k, 3};
    y = 60 + (k - 1) * 180;

    % Indoor convection: air node -> conductive layer
    add_block(bConv, [mdl '/Conv_in_' tag], ...
        'area', ['A_' tag], ...
        'heat_tr_coeff', ['h_in_' tag], ...
        'Position', [360 y 440 y + 40]);

    % Indoor half of the conduction layer
    add_block(bCond, [mdl '/Cond_in_' tag], ...
        'area', ['A_' tag], ...
        'thickness', ['L_' tag '/2'], ...
        'th_cond', ['k_' tag], ...
        'Position', [500 y 580 y + 40]);

    % Surface thermal mass (C_i represented as mass*sp_heat = C_i)
    add_block(bMass, [mdl '/Mass_' tag], ...
        'mass', Cname, ...
        'sp_heat', '1', ...
        'T_specify', 'on', ...
        'T_priority', 'High', ...
        'T', [T0name ' + 273.15'], ...
        'Position', [650 y - 5 710 y + 45]);

    % Outdoor half of the conduction layer
    add_block(bCond, [mdl '/Cond_out_' tag], ...
        'area', ['A_' tag], ...
        'thickness', ['L_' tag '/2'], ...
        'th_cond', ['k_' tag], ...
        'Position', [800 y 880 y + 40]);

    % Outdoor convection: conductive layer -> atmosphere node
    add_block(bConv, [mdl '/Conv_out_' tag], ...
        'area', ['A_' tag], ...
        'heat_tr_coeff', ['h_out_' tag], ...
        'Position', [940 y 1020 y + 40]);
end

% Atmosphere temperature source (absolute temperature in Kelvin)
add_block(bTempSrc, [mdl '/Tout_source'], ...
    'Position', [1150 235 1210 295]);

% Heat flow into the air node (W)
add_block(bHeatSrc, [mdl '/Q_source'], ...
    'Position', [300 550 360 610]);

% Absolute temperature sensor on the air node (difference against 0 K)
add_block(bTempSens, [mdl '/T_air_sensor'], ...
    'Position', [300 710 360 765]);

% Thermal reference at absolute zero (0 K)
add_block(bRef, [mdl '/Thermal_Ref'], ...
    'Position', [900 620 940 660]);

% Solver configuration for the Simscape network
add_block('nesl_utility/Solver Configuration', [mdl '/Solver_Configuration'], ...
    'Position', [180 390 240 430]);

% -------------------------------------------------------------------------
% Connections
% -------------------------------------------------------------------------
H = @(name) get_param([mdl '/' name], 'PortHandles');

% Outdoor temperature signal path (Simulink)
add_line(mdl, H('Tout_C').Outport(1), H('Tout_to_K').Inport(1), 'autorouting', 'on');
add_line(mdl, H('Offset_K').Outport(1), H('Tout_to_K').Inport(2), 'autorouting', 'on');
add_line(mdl, H('Tout_to_K').Outport(1), H('Tout_SL2PS').Inport(1), 'autorouting', 'on');
add_line(mdl, H('Tout_SL2PS').RConn(1), H('Tout_source').RConn(1), 'autorouting', 'on');
add_line(mdl, H('Tout_C').Outport(1), H('Tout_log').Inport(1), 'autorouting', 'on');

% Heat flow signal path (Simulink)
add_line(mdl, H('Q_int').Outport(1), H('Q_total').Inport(1), 'autorouting', 'on');
add_line(mdl, H('Q_fan').Outport(1), H('Q_total').Inport(2), 'autorouting', 'on');
add_line(mdl, H('Q_total').Outport(1), H('Q_SL2PS').Inport(1), 'autorouting', 'on');
add_line(mdl, H('Q_SL2PS').RConn(1), H('Q_source').RConn(1), 'autorouting', 'on');

% Indoor air temperature measurement path (Simulink)
add_line(mdl, H('T_air_sensor').RConn(2), H('Ta_PS2SL').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Ta_PS2SL').Outport(1), H('Ta_to_C').Inport(1), 'autorouting', 'on');
add_line(mdl, H('Offset_C').Outport(1), H('Ta_to_C').Inport(2), 'autorouting', 'on');
add_line(mdl, H('Ta_to_C').Outport(1), H('Ta_log').Inport(1), 'autorouting', 'on');

% Air node hub: indoor air mass, inner convections, heat source, sensor, solver
add_line(mdl, H('Air').LConn(1), H('Conv_in_wall').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Air').LConn(1), H('Conv_in_roof').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Air').LConn(1), H('Conv_in_win').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Air').LConn(1), H('Q_source').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Air').LConn(1), H('T_air_sensor').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Air').LConn(1), H('Solver_Configuration').RConn(1), 'autorouting', 'on');

% Surface chains
for k = 1:size(surface, 1)
    tag = surface{k, 1};
    % inner convection -> inner half conduction -> mass node
    add_line(mdl, H(['Conv_in_' tag]).RConn(1), H(['Cond_in_' tag]).LConn(1), 'autorouting', 'on');
    add_line(mdl, H(['Cond_in_' tag]).RConn(1), H(['Mass_' tag]).LConn(1), 'autorouting', 'on');
    % mass node -> outer half conduction -> outer convection
    add_line(mdl, H(['Cond_out_' tag]).LConn(1), H(['Mass_' tag]).LConn(1), 'autorouting', 'on');
    add_line(mdl, H(['Cond_out_' tag]).RConn(1), H(['Conv_out_' tag]).LConn(1), 'autorouting', 'on');
    % outer convection -> atmosphere node
    add_line(mdl, H(['Conv_out_' tag]).RConn(1), H('Tout_source').LConn(1), 'autorouting', 'on');
end

% Reference (0 K) connections consumers: temperature source, heat source, sensor
add_line(mdl, H('Tout_source').RConn(2), H('Thermal_Ref').LConn(1), 'autorouting', 'on');
add_line(mdl, H('Q_source').RConn(2), H('Thermal_Ref').LConn(1), 'autorouting', 'on');
add_line(mdl, H('T_air_sensor').RConn(1), H('Thermal_Ref').LConn(1), 'autorouting', 'on');

% -------------------------------------------------------------------------
% Solver configuration
% -------------------------------------------------------------------------
set_param(mdl, ...
    'SolverType', 'Variable-step', ...
    'Solver', 'ode15s', ...
    'MaxStep', '600', ...
    'RelTol', '1e-6', ...
    'AbsTol', '1e-8', ...
    'StopTime', sprintf('%g', days * 86400));

% -------------------------------------------------------------------------
% Optional save
% -------------------------------------------------------------------------
if saveModel
    modelDir = fullfile(repoRoot, 'models', 'simscape');
    if ~exist(modelDir, 'dir')
        mkdir(modelDir);
    end
    save_system(mdl, fullfile(modelDir, [mdl '.slx']));
end
end

function blkPath = findLibBlock(blockName)
%FINDLIBBLOCK Find a Simscape Foundation Library block by its display name.
%   Library block names may contain line breaks, so search by name instead
%   of hard-coding the library path string.
load_system('fl_lib');
blocks = find_system('fl_lib', 'SearchDepth', 8, 'Type', 'Block');
for k = 1:numel(blocks)
    nm = strrep(get_param(blocks{k}, 'Name'), newline, ' ');
    if strcmp(nm, blockName)
        blkPath = blocks{k};
        return;
    end
end
error('build_building_v2_model:blockNotFound', ...
    'Block "%s" not found in fl_lib.', blockName);
end
