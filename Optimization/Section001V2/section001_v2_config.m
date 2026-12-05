function cfg = section001_v2_config(simulatorRoot)
%SECTION001_V2_CONFIG Shared fixed-cycle Section_001 scene settings.
% This is a preliminary Stage 3 interface, not a validated research baseline.

if nargin ~= 1 || isempty(simulatorRoot)
    error('P6N1:MissingSimulatorRoot', ...
        'Pass the external, pinned simulator source directory.');
end

simulatorRoot = char(string(simulatorRoot));
if ~isfolder(simulatorRoot)
    error('P6N1:SimulatorRootNotFound', ...
        'Simulator source directory does not exist: %s', simulatorRoot);
end

cfg.SceneID = 'Section_001';
cfg.PhaseOrder = {'EW_through','EW_protected_left', ...
    'NS_through','NS_protected_left'};
cfg.PhaseCount = numel(cfg.PhaseOrder);
cfg.DecisionDimension = cfg.PhaseCount - 1;
cfg.CycleMode = 'Fixed';
cfg.PhaseLowerBoundSeconds = 10 * ones(1,cfg.PhaseCount);
cfg.PhaseUpperBoundSeconds = 30 * ones(1,cfg.PhaseCount);
cfg.TotalGreenSeconds = 60;
cfg.YellowSecondsPerPhase = 3.0;
cfg.AllRedSecondsPerPhase = 1.5;
cfg.CycleSeconds = cfg.TotalGreenSeconds + cfg.PhaseCount * ...
    (cfg.YellowSecondsPerPhase + cfg.AllRedSecondsPerPhase);
cfg.InitialSignalPlan = [15 15 15 15];
cfg.SimulationSeconds = 120;
cfg.Inflow = [300 300 300 300];
cfg.TurnWeights = [20 60 20];
cfg.MotorcycleShare = 0.35;
cfg.CarFollowingModel = 'Gipps';
cfg.TrafficSeed = 7;
cfg.CostField = 'totalWaitSeconds';
cfg.EnableVisualization = false;
cfg.PlaybackSpeed = 0;
cfg.ShowPaths = false;
cfg.IntegerizationRule = ...
    'round each independent coordinate to nearest integer, then derive final phase; never clip';
cfg.ConstraintTolerance = 1e-9;
cfg.MaxSimulatorCalls = 2;

cfg.RepositoryURL = ...
    'https://github.com/Sirius170/TwoStageIntersectionSimulation.git';
cfg.SourceCommit = ...
    '6e42dee5410ea7913260eb15cd0c345415990655';
cfg.SourceRoot = simulatorRoot;
cfg.SimulatorFunction = 'runWuProjectV2Simulation';
cfg.SimulatorRelativePath = fullfile( ...
    '02_模擬核心','runWuProjectV2Simulation.m');

if cfg.DecisionDimension ~= cfg.PhaseCount - 1 || ...
        numel(cfg.PhaseLowerBoundSeconds) ~= cfg.PhaseCount || ...
        numel(cfg.PhaseUpperBoundSeconds) ~= cfg.PhaseCount
    error('P6N1:InvalidSceneDimensions', ...
        'Fixed-cycle decoder dimensions and phase bounds are inconsistent.');
end
if abs(cfg.CycleSeconds - 78) > cfg.ConstraintTolerance || ...
        abs(sum(cfg.InitialSignalPlan)-cfg.TotalGreenSeconds) > cfg.ConstraintTolerance || ...
        any(cfg.InitialSignalPlan < cfg.PhaseLowerBoundSeconds) || ...
        any(cfg.InitialSignalPlan > cfg.PhaseUpperBoundSeconds)
    error('P6N1:InvalidSceneSettings', ...
        'Section_001 preliminary fixed-cycle settings are inconsistent.');
end
end