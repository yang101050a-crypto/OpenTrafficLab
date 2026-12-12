function cfg = config(simulatorRoot,overrides)
%CONFIG Adapt the teammate's shared signal config.
% getSignalOptimizationConfig is the source of truth for scene settings.
% Only optimizer seeds and the Simulator-call budget are caller-overridable.

if nargin < 1 || isempty(simulatorRoot)
    error('OTL:MissingSimulatorRoot', ...
        'Pass the existing teammate Simulator checkout directory.');
end
if nargin < 2 || isempty(overrides)
    overrides = struct();
end
if nargin > 2 || ~isstruct(overrides) || ~isscalar(overrides)
    error('OTL:InvalidConfigOverrides', ...
        'Overrides must be one scalar struct.');
end

simulatorRoot = char(string(simulatorRoot));
if ~isfolder(simulatorRoot)
    error('OTL:SimulatorRootNotFound', ...
        'Simulator directory does not exist: %s',simulatorRoot);
end

configRelativePath = fullfile('04_評分與計算','getSignalOptimizationConfig.m');
configPath = fullfile(simulatorRoot,configRelativePath);
if ~isfile(configPath)
    error('OTL:MissingTeammateConfig', ...
        'The teammate config function was not found: %s',configPath);
end

originalPath = path;
pathCleanup = onCleanup(@() path(originalPath));
addpath(fileparts(configPath),'-begin');
resolvedConfig = which('getSignalOptimizationConfig');
if isempty(resolvedConfig) || ~same_path(resolvedConfig,configPath)
    error('OTL:TeammateConfigPathMismatch', ...
        'MATLAB resolved getSignalOptimizationConfig to %s.',resolvedConfig);
end
teamConfig = getSignalOptimizationConfig();
validate_team_config(teamConfig);
clear pathCleanup;
if ~isequal(path,originalPath)
    error('OTL:ConfigPathNotRestored', ...
        'Config construction did not restore the MATLAB path.');
end

cfg.SceneID = 'Section_001';
cfg.TeamConfigFunction = 'getSignalOptimizationConfig';
cfg.TeamConfigRelativePath = configRelativePath;
cfg.TeamConfig = teamConfig;
cfg.ObjectiveFunction = 'evaluateSignalPlan';
cfg.ObjectiveRelativePath = fullfile( ...
    '04_評分與計算','evaluateSignalPlan.m');
cfg.SimulatorFunction = 'runWuProjectV2Simulation';
cfg.SimulatorRelativePath = fullfile( ...
    '02_模擬核心','runWuProjectV2Simulation.m');
cfg.SourceRoot = simulatorRoot;

cfg.PhaseOrder = {'EW_through','EW_protected_left', ...
    'NS_through','NS_protected_left'};
cfg.PhaseCount = double(teamConfig.phaseCount);
cfg.DecisionDimension = cfg.PhaseCount-1;
cfg.DerivedPhaseIndex = cfg.PhaseCount;
cfg.CycleMode = char(string(teamConfig.cycleMode));
cfg.CycleSeconds = double(teamConfig.cycleSeconds);
cfg.TotalGreenSeconds = double(teamConfig.totalGreenSeconds);
cfg.YellowSecondsPerPhase = double(teamConfig.yellowSecondsPerPhase);
cfg.AllRedSecondsPerPhase = double(teamConfig.allRedSecondsPerPhase);
cfg.PhaseLowerBoundSeconds = ...
    double(teamConfig.minGreenSeconds)*ones(1,cfg.PhaseCount);
cfg.PhaseUpperBoundSeconds = ...
    double(teamConfig.maxGreenSeconds)*ones(1,cfg.PhaseCount);
cfg.DecisionLowerBoundSeconds = ...
    cfg.PhaseLowerBoundSeconds(1:cfg.DecisionDimension);
cfg.DecisionUpperBoundSeconds = ...
    cfg.PhaseUpperBoundSeconds(1:cfg.DecisionDimension);
cfg.InitialSignalPlan = double(teamConfig.initialPhases(:)');
cfg.SimulationSeconds = double(teamConfig.simulationSeconds);
cfg.Inflow = double(teamConfig.inflow(:)');
cfg.TurnWeights = double(teamConfig.turnWeights(:)');
cfg.PlaybackSpeed = double(teamConfig.playbackSpeed);
cfg.MotorcycleShare = double(teamConfig.motorcycleShare);
cfg.ShowPaths = logical(teamConfig.showPaths);
cfg.CarFollowingModel = char(string(teamConfig.carFollowingModel));
cfg.EnableVisualization = logical(teamConfig.enableVisualization);
cfg.PedestrianWaitIncluded = false;
cfg.CostField = 'totalWaitSeconds';
cfg.IntegerizationRule = ...
    'round independent coordinates, derive final phase from teammate totalGreenSeconds; never clip';
cfg.ConstraintTolerance = 1e-9;
cfg.ObjectiveTolerance = 1e-8;

% The pinned Simulator source itself calls rng(7,'twister'); this is metadata,
% not a caller-controlled seed and is not forwarded as an argument.
cfg.TrafficSeed = 7;
cfg.TrafficSeedIsFixed = true;
cfg.TrafficSeedDescription = ...
    'Fixed inside runWuProjectV2Simulation.m as rng(7,''twister'')';

cfg.MaxSimulatorCalls = 2;
cfg.OptimizerSeed = 12;
cfg.ProposalSeed = 101;
cfg.GWOSeed = 303;

allowedOverrides = {'MaxSimulatorCalls','OptimizerSeed','ProposalSeed','GWOSeed'};
overrideNames = fieldnames(overrides);
for k = 1:numel(overrideNames)
    name = overrideNames{k};
    if strcmp(name,'TrafficSeed')
        error('OTL:FixedSimulatorSeed', ...
            'TrafficSeed is fixed to 7 inside the current Simulator.');
    end
    if ~any(strcmp(name,allowedOverrides))
        error('OTL:UnsupportedSceneOverride', ...
            ['Scene settings come from getSignalOptimizationConfig; ' ...
             'unsupported override: %s'],name);
    end
    cfg.(name) = overrides.(name);
end

validateattributes(cfg.MaxSimulatorCalls,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(cfg.OptimizerSeed,{'numeric'}, ...
    {'scalar','real','finite','integer','nonnegative'});
validateattributes(cfg.ProposalSeed,{'numeric'}, ...
    {'scalar','real','finite','integer','nonnegative'});
validateattributes(cfg.GWOSeed,{'numeric'}, ...
    {'scalar','real','finite','integer','nonnegative'});
end

function validate_team_config(teamConfig)
required = {'cycleMode','cycleSeconds','yellowSecondsPerPhase', ...
    'allRedSecondsPerPhase','phaseCount','totalGreenSeconds', ...
    'minGreenSeconds','maxGreenSeconds','initialPhases', ...
    'simulationSeconds','inflow','turnWeights','playbackSpeed', ...
    'motorcycleShare','showPaths','carFollowingModel','enableVisualization'};
if ~isstruct(teamConfig) || ~isscalar(teamConfig) || ...
        ~all(isfield(teamConfig,required))
    error('OTL:InvalidTeammateConfig', ...
        'getSignalOptimizationConfig returned an incomplete config.');
end
if ~strcmpi(string(teamConfig.cycleMode),'fixed')
    error('OTL:UnsupportedCycleMode', ...
        'The current shared Decoder supports the teammate fixed-cycle config.');
end
validateattributes(teamConfig.cycleSeconds,{'numeric'}, ...
    {'scalar','real','finite','positive'});
validateattributes(teamConfig.phaseCount,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(teamConfig.totalGreenSeconds,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(teamConfig.yellowSecondsPerPhase,{'numeric'}, ...
    {'scalar','real','finite','nonnegative'});
validateattributes(teamConfig.allRedSecondsPerPhase,{'numeric'}, ...
    {'scalar','real','finite','nonnegative'});
validateattributes(teamConfig.minGreenSeconds,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(teamConfig.maxGreenSeconds,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(teamConfig.initialPhases,{'numeric'}, ...
    {'vector','real','finite'});
validateattributes(teamConfig.simulationSeconds,{'numeric'}, ...
    {'scalar','real','finite','positive'});
validateattributes(teamConfig.inflow,{'numeric'}, ...
    {'vector','real','finite','nonnegative'});
validateattributes(teamConfig.turnWeights,{'numeric'}, ...
    {'vector','real','finite','nonnegative'});
validateattributes(teamConfig.motorcycleShare,{'numeric'}, ...
    {'scalar','real','finite','>=',0,'<=',1});
validateattributes(teamConfig.playbackSpeed,{'numeric'}, ...
    {'scalar','real','finite','nonnegative'});
if teamConfig.phaseCount ~= 4 || ...
        numel(teamConfig.initialPhases) ~= teamConfig.phaseCount || ...
        numel(teamConfig.inflow) ~= 4 || numel(teamConfig.turnWeights) ~= 3 || ...
        abs(sum(teamConfig.turnWeights)-100) > 1e-9 || ...
        abs(teamConfig.totalGreenSeconds - ...
            (teamConfig.cycleSeconds-teamConfig.phaseCount * ...
            (teamConfig.yellowSecondsPerPhase+teamConfig.allRedSecondsPerPhase))) > 1e-9 || ...
        teamConfig.maxGreenSeconds < teamConfig.minGreenSeconds || ...
        any(teamConfig.initialPhases < teamConfig.minGreenSeconds) || ...
        any(teamConfig.initialPhases > teamConfig.maxGreenSeconds) || ...
        abs(sum(teamConfig.initialPhases)-teamConfig.totalGreenSeconds) > 1e-9
    error('OTL:InconsistentTeammateConfig', ...
        'The teammate config has inconsistent four-phase fixed-cycle values.');
end
if ~islogical(teamConfig.showPaths) || ~isscalar(teamConfig.showPaths) || ...
        ~islogical(teamConfig.enableVisualization) || ...
        ~isscalar(teamConfig.enableVisualization)
    error('OTL:InvalidTeammateVisualizationConfig', ...
        'Teammate visualization flags must be logical scalars.');
end
if ~ischar(teamConfig.carFollowingModel) && ...
        ~(isstring(teamConfig.carFollowingModel) && ...
        isscalar(teamConfig.carFollowingModel))
    error('OTL:InvalidTeammateCarFollowingModel', ...
        'Teammate CarFollowingModel must be a text scalar.');
end
end

function tf = same_path(firstPath,secondPath)
firstPath = char(firstPath);
secondPath = char(secondPath);
try
    firstFile = java.io.File(firstPath);
    secondFile = java.io.File(secondPath);
    tf = java.nio.file.Files.isSameFile(firstFile.toPath(),secondFile.toPath());
catch
    tf = strcmpi(strrep(firstPath,char(92),'/'), ...
        strrep(secondPath,char(92),'/'));
end
end
