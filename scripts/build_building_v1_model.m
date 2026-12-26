function mdl = build_building_v1_model(saveModel, days)
% BUILD_BUILDING_V1_MODEL Build the Simulink model 'building_v1'.
%   mdl = build_building_v1_model(saveModel, days) builds a Simulink model
%   named building_v1 that implements the two ODEs of building_v1_ode:
%
%     C_air*dTa/dt = (Te-Ta)/R_in + Q_int + Q_fan
%     C_env*dTe/dt = (To-Te)/R_out - (Te-Ta)/R_in
%
%   with basic Simulink blocks (Sum, Gain, Integrator, Constant, Sine Wave,
%   To Workspace). Parameters live in the model workspace and are
%   referenced by name.
%
%   saveModel (default true): save to models/simulink/building_v1.slx
%   days      (default 7)   : simulation stop time = days*86400 s

if nargin < 1 || isempty(saveModel)
    saveModel = true;
end
if nargin < 2 || isempty(days)
    days = 7;
end

mdl = 'building_v1';

thisDir  = fileparts(mfilename('fullpath'));
repoRoot = fileparts(thisDir);
addpath(fullfile(repoRoot, 'src'));

p = params_building_v1();

% Start from a clean in-memory model
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);

% -------------------------------------------------------------------------
% Model workspace parameters (referenced by name in block parameters)
% -------------------------------------------------------------------------
hws = get_param(mdl, 'ModelWorkspace');
hws.assignin('R_in',       p.R_in);
hws.assignin('R_out',      p.R_out);
hws.assignin('C_air',      p.C_air);
hws.assignin('C_env',      p.C_env);
hws.assignin('Q_int',      p.Q_int);
hws.assignin('Q_fan',      0);
hws.assignin('Tout_mean',  p.Tout_mean);
hws.assignin('Tout_amp',   p.Tout_amp);
hws.assignin('Tout_phase', pi/2 - 2*pi*p.Tout_peak_hour/24);
hws.assignin('Ta0',        p.Ta0);
hws.assignin('Te0',        p.Te0);

% -------------------------------------------------------------------------
% Blocks
% -------------------------------------------------------------------------
% Outdoor temperature: Tout = Tout_mean + Tout_amp*sin(2*pi*t/86400 + Tout_phase)
add_block('simulink/Sources/Sine Wave', [mdl '/Tout'], ...
    'SineType', 'Time based', ...
    'Amplitude', 'Tout_amp', ...
    'Bias', 'Tout_mean', ...
    'Frequency', '2*pi/86400', ...
    'Phase', 'Tout_phase', ...
    'SampleTime', '0', ...
    'Position', [40 80 130 130]);

% Heat inputs
add_block('simulink/Sources/Constant', [mdl '/Q_int'], ...
    'Value', 'Q_int', 'Position', [300 360 360 390]);
add_block('simulink/Sources/Constant', [mdl '/Q_fan'], ...
    'Value', 'Q_fan', 'Position', [300 430 360 460]);

% (To - Te) and (To - Te)/R_out
add_block('simulink/Math Operations/Sum', [mdl '/Sum_To_minus_Te'], ...
    'Inputs', '+-', 'Position', [210 95 240 125]);
add_block('simulink/Math Operations/Gain', [mdl '/Gain_out'], ...
    'Gain', '1/R_out', 'Position', [300 95 360 120]);

% (Te - Ta) and (Te - Ta)/R_in
add_block('simulink/Math Operations/Sum', [mdl '/Sum_Te_minus_Ta'], ...
    'Inputs', '+-', 'Position', [210 275 240 305]);
add_block('simulink/Math Operations/Gain', [mdl '/Gain_in'], ...
    'Gain', '1/R_in', 'Position', [300 275 360 300]);

% Net heat into the air: (Te - Ta)/R_in + Q_int + Q_fan
add_block('simulink/Math Operations/Sum', [mdl '/Sum_Q'], ...
    'Inputs', '+++', 'Position', [430 255 460 315]);
add_block('simulink/Math Operations/Gain', [mdl '/Gain_Cair'], ...
    'Gain', '1/C_air', 'Position', [520 275 580 300]);

% Net heat into the envelope: (To - Te)/R_out - (Te - Ta)/R_in
add_block('simulink/Math Operations/Sum', [mdl '/Sum_Env'], ...
    'Inputs', '+-', 'Position', [430 95 460 125]);
add_block('simulink/Math Operations/Gain', [mdl '/Gain_Cenv'], ...
    'Gain', '1/C_env', 'Position', [520 95 580 120]);

% State integrators
add_block('simulink/Continuous/Integrator', [mdl '/Integrator_Ta'], ...
    'InitialCondition', 'Ta0', 'Position', [670 270 710 310]);
add_block('simulink/Continuous/Integrator', [mdl '/Integrator_Te'], ...
    'InitialCondition', 'Te0', 'Position', [670 90 710 130]);

% Time-series logging
add_block('simulink/Sinks/To Workspace', [mdl '/Ta_log'], ...
    'VariableName', 'Ta_log', 'SaveFormat', 'Timeseries', ...
    'MaxDataPoints', 'inf', 'Position', [820 280 910 310]);
add_block('simulink/Sinks/To Workspace', [mdl '/Te_log'], ...
    'VariableName', 'Te_log', 'SaveFormat', 'Timeseries', ...
    'MaxDataPoints', 'inf', 'Position', [820 100 910 130]);
add_block('simulink/Sinks/To Workspace', [mdl '/Tout_log'], ...
    'VariableName', 'Tout_log', 'SaveFormat', 'Timeseries', ...
    'MaxDataPoints', 'inf', 'Position', [820 20 910 50]);

% -------------------------------------------------------------------------
% Connections
% -------------------------------------------------------------------------
% Air (Ta) path: dTa/dt = [ (Te-Ta)/R_in + Q_int + Q_fan ] / C_air
add_line(mdl, 'Integrator_Te/1', 'Sum_Te_minus_Ta/1', 'autorouting', 'on');
add_line(mdl, 'Integrator_Ta/1', 'Sum_Te_minus_Ta/2', 'autorouting', 'on');
add_line(mdl, 'Sum_Te_minus_Ta/1', 'Gain_in/1', 'autorouting', 'on');
add_line(mdl, 'Gain_in/1', 'Sum_Q/1', 'autorouting', 'on');
add_line(mdl, 'Q_int/1', 'Sum_Q/2', 'autorouting', 'on');
add_line(mdl, 'Q_fan/1', 'Sum_Q/3', 'autorouting', 'on');
add_line(mdl, 'Sum_Q/1', 'Gain_Cair/1', 'autorouting', 'on');
add_line(mdl, 'Gain_Cair/1', 'Integrator_Ta/1', 'autorouting', 'on');

% Envelope (Te) path: dTe/dt = [ (To-Te)/R_out - (Te-Ta)/R_in ] / C_env
add_line(mdl, 'Tout/1', 'Sum_To_minus_Te/1', 'autorouting', 'on');
add_line(mdl, 'Integrator_Te/1', 'Sum_To_minus_Te/2', 'autorouting', 'on');
add_line(mdl, 'Sum_To_minus_Te/1', 'Gain_out/1', 'autorouting', 'on');
add_line(mdl, 'Gain_out/1', 'Sum_Env/1', 'autorouting', 'on');
add_line(mdl, 'Gain_in/1', 'Sum_Env/2', 'autorouting', 'on');
add_line(mdl, 'Sum_Env/1', 'Gain_Cenv/1', 'autorouting', 'on');
add_line(mdl, 'Gain_Cenv/1', 'Integrator_Te/1', 'autorouting', 'on');

% Logging
add_line(mdl, 'Integrator_Ta/1', 'Ta_log/1', 'autorouting', 'on');
add_line(mdl, 'Integrator_Te/1', 'Te_log/1', 'autorouting', 'on');
add_line(mdl, 'Tout/1', 'Tout_log/1', 'autorouting', 'on');

% -------------------------------------------------------------------------
% Solver configuration
% -------------------------------------------------------------------------
set_param(mdl, ...
    'SolverType', 'Variable-step', ...
    'Solver', 'ode45', ...
    'MaxStep', '600', ...
    'RelTol', '1e-6', ...
    'AbsTol', '1e-6', ...
    'StopTime', sprintf('%g', days*24*3600));

% -------------------------------------------------------------------------
% Optional save
% -------------------------------------------------------------------------
if saveModel
    modelDir = fullfile(repoRoot, 'models', 'simulink');
    if ~exist(modelDir, 'dir')
        mkdir(modelDir);
    end
    save_system(mdl, fullfile(modelDir, [mdl '.slx']));
end
end
