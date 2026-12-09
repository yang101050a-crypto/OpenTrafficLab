function result = run_section001_v2_optimizer(cfg,algorithm,solverOverrides,runOverrides)
%RUN_SECTION001_V2_OPTIMIZER Run one existing Branch 2 optimizer through the shared Objective.
% solverOverrides is a struct of native options (or a native optimoptions
% object for PSO/GA/SA). runOverrides contains the shared Simulator budget
% and independent optimizer/proposal seeds. No files are created or saved.

if nargin < 2
    error('OTL:NotEnoughInputs', ...
        'Pass cfg and one algorithm name: CPO-DE, PSO, GA, SA, or GWO.');
end
if nargin < 3 || isempty(solverOverrides)
    solverOverrides = struct();
end
if nargin < 4 || isempty(runOverrides)
    runOverrides = struct();
end
if ~isstruct(cfg) || ~isscalar(cfg) || ...
        ~isstruct(runOverrides) || ~isscalar(runOverrides)
    error('OTL:InvalidRunInputs', ...
        'cfg and runOverrides must be scalar structs.');
end

algorithm = canonical_algorithm(algorithm);
runOverrides = merge_run_overrides(cfg,runOverrides,algorithm);
cfg.MaxSimulatorCalls = runOverrides.MaxSimulatorCalls;
nvars = cfg.DecisionDimension;
lb = cfg.DecisionLowerBoundSeconds;
ub = cfg.DecisionUpperBoundSeconds;
if numel(lb) ~= nvars || numel(ub) ~= nvars
    error('OTL:InvalidSearchBounds', ...
        'Decision bounds do not match DecisionDimension.');
end
initialCandidates = default_initial_candidates(cfg);
proposalStream = RandStream('mt19937ar','Seed',runOverrides.ProposalSeed);
solverOptions = build_solver_options(algorithm,solverOverrides, ...
    cfg,runOverrides,initialCandidates,@integer_exchange_neighbor);
if strcmp(algorithm,'SA')
    runOverrides.InitialTemperature = solverOptions.InitialTemperature;
end

validate_initial_candidates(algorithm,solverOptions,runOverrides,cfg);

runDir = fileparts(mfilename('fullpath'));
originalPath = path;
originalRng = rng;
originalPwd = pwd;
environmentCleanup = onCleanup( ...
    @() restore_environment(originalPath,originalRng,originalPwd));
addpath(runDir,'-begin');
if strcmp(algorithm,'CPO-DE')
    ensure_cpode_path(runDir);
end

[objectiveFcn,getEvaluationRecords,getSimulatorCallCount] = ...
    make_section001_v2_common_objective(cfg);
objectiveEvaluationCount = 0;
solverReturned = false;
solverBestRawX = [];
solverBestCost = NaN;
solverExitFlag = NaN;
solverOutput = struct();
solverConvergence = [];
solverConvergenceRecords = [];
solverErrorIdentifier = "";
solverErrorMessage = "";
solverErrorStack = [];
startTimer = tic;

try
    if any(strcmp(algorithm,{'PSO','GA','SA'}))
        rng(runOverrides.OptimizerSeed,'twister');
    end
    switch algorithm
        case 'CPO-DE'
            [solverBestRawX,solverBestCost,solverConvergence,solverOutput] = ...
                section001_v2_shared_cpode_optimizer(@objective_wrapper,lb,ub,solverOptions);
            if isfield(solverOutput,'exitFlag')
                solverExitFlag = solverOutput.exitFlag;
            end
        case 'PSO'
            [solverBestRawX,solverBestCost,solverExitFlag,solverOutput] = ...
                particleswarm(@objective_wrapper,nvars,lb,ub,solverOptions);
        case 'GA'
            [solverBestRawX,solverBestCost,solverExitFlag,solverOutput] = ...
                ga(@objective_wrapper,nvars,[],[],[],[],lb,ub,[],solverOptions);
        case 'SA'
            [solverBestRawX,solverBestCost,solverExitFlag,solverOutput] = ...
                simulannealbnd(@objective_wrapper,runOverrides.InitialRawX, ...
                    lb,ub,solverOptions);
        case 'GWO'
            feasiblePlans = enumerate_feasible_plans(cfg);
            gwoStream = RandStream('mt19937ar', ...
                'Seed',solverOptions.OptimizerSeed);
            initialPopulation = make_gwo_initial_population( ...
                solverOptions,feasiblePlans,gwoStream,cfg);
            [solverBestRawX,solverBestCost,solverConvergence, ...
                solverConvergenceRecords,solverOutput] = ...
                section001_v2_common_gwo_search( ...
                    solverOptions.PopulationSize, ...
                    solverOptions.MaxIterations,initialPopulation, ...
                    gwoStream,feasiblePlans,cfg,@objective_wrapper, ...
                    solverOptions.Display);
            solverExitFlag = 1;
    end
    solverReturned = true;
catch ME
    solverErrorIdentifier = string(ME.identifier);
    solverErrorMessage = string(ME.message);
    solverErrorStack = ME.stack;
end
runtimeSeconds = toc(startTimer);
clear environmentCleanup;

evaluationRecords = getEvaluationRecords();
simulatorCalls = getSimulatorCallCount();
[bestRecord,bestRecordIndex] = best_observed_record(evaluationRecords);
convergenceHistory = make_convergence_history(evaluationRecords);
trafficStatistics = traffic_statistics(bestRecord);

if solverReturned
    if isempty(bestRecord)
        status = "NO_FEASIBLE_RESULT";
        message = "Solver returned without a validated Simulator cost.";
    else
        status = "SUCCESS";
        message = "Solver returned; BestCost is selected from validated records.";
    end
elseif solverErrorIdentifier == "P6N1:SimulatorCallBudget"
    status = "BUDGET_EXHAUSTED";
    message = "The configured real Simulator call budget stopped the search.";
else
    status = "ERROR";
    message = solverErrorMessage;
end

result = struct();
result.Algorithm = algorithm;
result.Status = status;
result.Message = message;
result.SceneConfig = cfg;
result.BestRawSolution = [];
result.BestSolution = [];
result.BestPhaseSeconds = [];
result.BestCost = NaN;
result.BestRecordIndex = bestRecordIndex;
if ~isempty(bestRecord)
    result.BestRawSolution = bestRecord.RawX;
    result.BestSolution = bestRecord.EffectiveX;
    result.BestPhaseSeconds = bestRecord.EffectiveX;
    result.BestCost = bestRecord.Cost;
end
result.SolverRawSolution = solverBestRawX;
result.SolverCost = solverBestCost;
result.ExitFlag = solverExitFlag;
result.SolverOutput = solverOutput;
result.SolverConvergenceHistory = solverConvergence;
result.SolverConvergenceRecords = solverConvergenceRecords;
result.ConvergenceHistory = convergenceHistory;
result.FunctionEvaluations = objectiveEvaluationCount;
result.BudgetRejectedEvaluations = sum(string({evaluationRecords.Status})' == "BUDGET_REJECTED");
result.ValidatedCostEvaluations = sum(string({evaluationRecords.Status})' == "PASS");
result.RealSimulatorCalls = simulatorCalls;
result.RuntimeSeconds = runtimeSeconds;
result.TrafficStatistics = trafficStatistics;
result.EvaluationRecords = evaluationRecords;
result.MaxSimulatorCalls = cfg.MaxSimulatorCalls;
result.OptimizerSeed = runOverrides.OptimizerSeed;
result.ProposalSeed = runOverrides.ProposalSeed;
result.SolverReturned = solverReturned;
result.ErrorIdentifier = solverErrorIdentifier;
result.ErrorMessage = solverErrorMessage;
result.ErrorStack = solverErrorStack;

    function value = objective_wrapper(rawX,varargin)
        objectiveEvaluationCount = objectiveEvaluationCount + 1;
        try
            value = objectiveFcn(rawX);
            if strcmp(algorithm,'GA') && ...
                    value >= runOverrides.InfeasiblePenalty
                error('OTL:CostReachedPenalty', ...
                    'Validated Cost must be below the configured GA infeasibility penalty.');
            end
        catch ME
            if strcmp(ME.identifier,'P6N1:InfeasibleCandidate')
                if strcmp(algorithm,'GA')
                    value = runOverrides.InfeasiblePenalty;
                else
                    value = Inf;
                end
            else
                rethrow(ME);
            end
        end
    end

    function newX = integer_exchange_neighbor(optimValues,~)
        currentX = double(round(optimValues.x(:)'));
        decoded = decode_section001_v2_common_candidate(currentX,cfg);
        if ~decoded.feasible
            error('OTL:InvalidSAState', ...
                'SA current point failed the shared Decoder.');
        end
        temperature = double(optimValues.temperature(:)');
        if isempty(temperature) || any(~isfinite(temperature))
            error('OTL:InvalidSATemperature', ...
                'SA supplied an empty or non-finite temperature vector.');
        end
        ratio = min(1,max(runOverrides.TemperatureFloorRatio, ...
            mean(temperature)/runOverrides.InitialTemperature));
        maxStep = max(runOverrides.StepMinimumCapSeconds, ...
            round(runOverrides.StepMaxAtInitialTemperature*ratio));
        [donors,receivers] = find_transfer_pairs(decoded.effectiveX, ...
            cfg.PhaseLowerBoundSeconds,cfg.PhaseUpperBoundSeconds);
        if isempty(donors)
            newX = currentX;
            return
        end
        pairIndex = randi(proposalStream,numel(donors));
        donor = donors(pairIndex);
        receiver = receivers(pairIndex);
        availableFromDonor = decoded.effectiveX(donor)- ...
            cfg.PhaseLowerBoundSeconds(donor);
        availableAtReceiver = cfg.PhaseUpperBoundSeconds(receiver)- ...
            decoded.effectiveX(receiver);
        maxTransfer = min([maxStep,availableFromDonor,availableAtReceiver]);
        if maxTransfer < 1
            error('OTL:InvalidSATransfer', ...
                'A selected phase pair has no legal transfer capacity.');
        end
        transfer = randi(proposalStream,[1,maxTransfer]);
        newPlan = decoded.effectiveX;
        newPlan(donor) = newPlan(donor)-transfer;
        newPlan(receiver) = newPlan(receiver)+transfer;
        newX = newPlan(1:cfg.DecisionDimension);
        nextDecoded = decode_section001_v2_common_candidate(newX,cfg);
        if ~nextDecoded.feasible || ...
                ~isequal(nextDecoded.effectiveX,newPlan)
            error('OTL:InvalidSAProposal', ...
                'Integer-exchange proposal failed the shared Decoder.');
        end
    end
end

function algorithm = canonical_algorithm(value)
if ~(ischar(value) || (isstring(value) && isscalar(value)))
    error('OTL:InvalidAlgorithm','Algorithm must be a text scalar.');
end
key = upper(strrep(strrep(char(string(value)),'_','-'),' ',''));
switch key
    case {'CPO-DE','CPODE'}
        algorithm = 'CPO-DE';
    case 'PSO'
        algorithm = 'PSO';
    case 'GA'
        algorithm = 'GA';
    case 'SA'
        algorithm = 'SA';
    case 'GWO'
        algorithm = 'GWO';
    otherwise
        error('OTL:UnknownAlgorithm', ...
            'Choose CPO-DE, PSO, GA, SA, or GWO.');
end
end

function runOptions = merge_run_overrides(cfg,overrides,algorithm)
optimizerSeed = cfg.OptimizerSeed;
if strcmp(algorithm,'GWO')
    optimizerSeed = cfg.GWOSeed;
end
defaults = struct( ...
    'MaxSimulatorCalls',cfg.MaxSimulatorCalls, ...
    'OptimizerSeed',optimizerSeed, ...
    'ProposalSeed',cfg.ProposalSeed, ...
    'InfeasiblePenalty',1e6, ...
    'InitialRawX',cfg.InitialSignalPlan(1:cfg.DecisionDimension), ...
    'InitialTemperature',1500, ...
    'StepMaxAtInitialTemperature',15, ...
    'StepMinimumCapSeconds',3, ...
    'TemperatureFloorRatio',0.2);
names = fieldnames(overrides);
for k = 1:numel(names)
    if ~isfield(defaults,names{k})
        error('OTL:UnknownRunOverride', ...
            'Unsupported run setting: %s',names{k});
    end
    defaults.(names{k}) = overrides.(names{k});
end
validateattributes(defaults.MaxSimulatorCalls,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(defaults.OptimizerSeed,{'numeric'}, ...
    {'scalar','real','finite','integer','nonnegative'});
validateattributes(defaults.ProposalSeed,{'numeric'}, ...
    {'scalar','real','finite','integer','nonnegative'});
validateattributes(defaults.InfeasiblePenalty,{'numeric'}, ...
    {'scalar','real','finite','positive'});
validateattributes(defaults.InitialTemperature,{'numeric'}, ...
    {'scalar','real','finite','positive'});
validateattributes(defaults.StepMaxAtInitialTemperature,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(defaults.StepMinimumCapSeconds,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
validateattributes(defaults.TemperatureFloorRatio,{'numeric'}, ...
    {'scalar','real','finite','>',0,'<=',1});
if ~isnumeric(defaults.InitialRawX) || ~isreal(defaults.InitialRawX) || ...
        ~isvector(defaults.InitialRawX) || any(~isfinite(defaults.InitialRawX(:)))
    error('OTL:InvalidInitialRawX', ...
        'InitialRawX must be a finite real numeric vector.');
end
defaults.InitialRawX = double(defaults.InitialRawX(:)');
runOptions = defaults;
end

function options = build_solver_options(algorithm,provided,cfg,runOptions, ...
        initialCandidates,saNeighbor)
switch algorithm
    case 'CPO-DE'
        defaults = struct('PopulationSize',4,'MaxFEs',12, ...
            'MaxIterations',[],'F',0.5,'CR',0.8,'Vectorized',false, ...
            'Display',false,'ProgressFcn',[],'RandomSeed',runOptions.OptimizerSeed, ...
            'InitialPopulation',initialCandidates, ...
            'ProjectionFcn',@(X) round(X));
        options = merge_struct_options(defaults,provided,'CPO-DE');
        validateattributes(options.PopulationSize,{'numeric'}, ...
            {'scalar','real','finite','integer','>=',3});
        if isempty(options.MaxIterations) && ...
                options.MaxFEs < options.PopulationSize
            error('OTL:InvalidCPODEBudget', ...
                'MaxFEs must be at least PopulationSize.');
        end
        if isstruct(provided) && ~isfield(provided,'InitialPopulation') && ...
                size(options.InitialPopulation,1) > options.PopulationSize
            options.InitialPopulation = ...
                options.InitialPopulation(1:options.PopulationSize,:);
        end
    case 'PSO'
        defaults = struct('SwarmSize',4,'MaxIterations',2, ...
            'InitialPoints',initialCandidates,'UseParallel',false, ...
            'UseVectorized',false,'HybridFcn',[],'OutputFcn',[], ...
            'PlotFcn',[],'Display','off');
        options = build_matlab_options('particleswarm',defaults,provided);
        if isprop(options,'SwarmSize')
            validateattributes(options.SwarmSize,{'numeric'}, ...
                {'scalar','real','finite','integer','positive'});
            if isstruct(provided) && ~isfield(provided,'InitialPoints') && ...
                    size(options.InitialPoints,1) > options.SwarmSize
                options.InitialPoints = ...
                    options.InitialPoints(1:options.SwarmSize,:);
            end
        end
        assert_serial_scalar_objective(options);
    case 'GA'
        defaults = struct('PopulationSize',4,'MaxGenerations',2, ...
            'EliteCount',1,'InitialPopulationMatrix',initialCandidates, ...
            'CreationFcn',@gacreationuniform, ...
            'SelectionFcn',@selectionstochunif, ...
            'CrossoverFcn',@crossoverscattered, ...
            'MutationFcn',@mutationadaptfeasible, ...
            'CrossoverFraction',0.8,'FitnessScalingFcn',@fitscalingrank, ...
            'UseParallel',false,'UseVectorized',false,'HybridFcn',[], ...
            'OutputFcn',[],'PlotFcn',[],'Display','off');
        options = build_matlab_options('ga',defaults,provided);
        if isprop(options,'PopulationSize')
            validateattributes(options.PopulationSize,{'numeric'}, ...
                {'scalar','real','finite','integer','positive'});
            if isstruct(provided) && ~isfield(provided,'InitialPopulationMatrix') && ...
                    size(options.InitialPopulationMatrix,1) > options.PopulationSize
                options.InitialPopulationMatrix = ...
                    options.InitialPopulationMatrix(1:options.PopulationSize,:);
            end
        end
        assert_serial_scalar_objective(options);
    case 'SA'
        defaults = struct('InitialTemperature',runOptions.InitialTemperature, ...
            'TemperatureFcn',@temperatureexp,'AcceptanceFcn',@acceptancesa, ...
            'AnnealingFcn',saNeighbor,'ReannealInterval',40, ...
            'MaxIterations',10,'MaxFunctionEvaluations',11, ...
            'HybridFcn',[],'PlotFcn',[],'OutputFcn',[],'Display','off');
        options = build_matlab_options('simulannealbnd',defaults,provided);
    case 'GWO'
        defaults = struct('PopulationSize',4,'MaxIterations',3, ...
            'OptimizerSeed',runOptions.OptimizerSeed, ...
            'InitialPopulation',[],'Display',false);
        options = merge_struct_options(defaults,provided,'GWO');
end
if any(strcmp(algorithm,{'CPO-DE','PSO','GA','SA'}))
    if strcmp(algorithm,'CPO-DE')
        if options.Vectorized
            error('OTL:UnsafeVectorizedObjective', ...
                'The shared simulator budget requires one candidate per objective call.');
        end
    end
end
end

function options = merge_struct_options(defaults,provided,label)
if isempty(provided)
    provided = struct();
end
if ~isstruct(provided) || ~isscalar(provided)
    error('OTL:InvalidSolverOptions', ...
        '%s solver overrides must be a scalar struct.',label);
end
names = fieldnames(provided);
for k = 1:numel(names)
    if ~isfield(defaults,names{k})
        error('OTL:UnknownSolverOption', ...
            'Unsupported %s option: %s',label,names{k});
    end
    defaults.(names{k}) = provided.(names{k});
end
options = defaults;
end

function options = build_matlab_options(solverName,defaults,provided)
if isempty(provided)
    provided = struct();
end
if isobject(provided)
    options = provided;
    return
end
if ~isstruct(provided) || ~isscalar(provided)
    error('OTL:InvalidSolverOptions', ...
        'Pass a scalar options struct or a native optimoptions object.');
end
template = optimoptions(solverName);
available = properties(template);
names = fieldnames(defaults);
values = struct2cell(defaults);
overrideNames = fieldnames(provided);
overrideValues = struct2cell(provided);
for k = 1:numel(overrideNames)
    idx = find(strcmpi(names,overrideNames{k}),1);
    if isempty(idx)
        names{end+1,1} = overrideNames{k};
        values{end+1,1} = overrideValues{k};
    else
        values{idx} = overrideValues{k};
    end
end
pairs = cell(1,2*numel(names));
for k = 1:numel(names)
    propertyIndex = find(strcmpi(available,names{k}),1);
    if isempty(propertyIndex)
        error('OTL:UnknownSolverOption', ...
            '%s does not expose solver option %s.',solverName,names{k});
    end
    pairs{2*k-1} = available{propertyIndex};
    pairs{2*k} = values{k};
end
options = optimoptions(solverName,pairs{:});
end

function assert_serial_scalar_objective(options)
if isprop(options,'UseParallel') && logical(options.UseParallel)
    error('OTL:UnsafeParallelObjective', ...
        'UseParallel must remain false so the shared simulator budget is exact.');
end
if isprop(options,'UseVectorized') && logical(options.UseVectorized)
    error('OTL:UnsafeVectorizedObjective', ...
        'UseVectorized must remain false so each candidate is validated and counted.');
end
end

function candidates = default_initial_candidates(cfg)
baseline = cfg.InitialSignalPlan(1:cfg.DecisionDimension);
candidates = baseline;
if cfg.DecisionDimension == 3 && cfg.PhaseCount == 4
    probes = [15 15 15;14 16 15;20 10 20;10 20 10];
    candidates = zeros(0,cfg.DecisionDimension);
    for k = 1:size(probes,1)
        decoded = decode_section001_v2_common_candidate(probes(k,:),cfg);
        if decoded.feasible && ...
                ~any(all(candidates == probes(k,:),2))
            candidates(end+1,:) = probes(k,:);
        end
    end
end
if isempty(candidates)
    decoded = decode_section001_v2_common_candidate(baseline,cfg);
    if ~decoded.feasible
        error('OTL:InvalidInitialSignalPlan', ...
            'Initial signal plan failed the shared Decoder.');
    end
    candidates = baseline;
end
end

function validate_initial_candidates(algorithm,options,runOptions,cfg)
switch algorithm
    case 'CPO-DE'
        candidates = options.InitialPopulation;
    case 'PSO'
        candidates = options.InitialPoints;
    case 'GA'
        candidates = options.InitialPopulationMatrix;
    case 'SA'
        candidates = runOptions.InitialRawX;
    otherwise
        candidates = options.InitialPopulation;
end
if isempty(candidates)
    return
end
if ~isnumeric(candidates) || size(candidates,2) ~= cfg.DecisionDimension || ...
        any(~isfinite(candidates(:)))
    error('OTL:InvalidInitialCandidates', ...
        'Initial candidates must be a finite matrix with DecisionDimension columns.');
end
for k = 1:size(candidates,1)
    decoded = decode_section001_v2_common_candidate(candidates(k,:),cfg);
    if ~decoded.feasible
        error('OTL:InfeasibleInitialCandidate', ...
            'Initial candidate %d failed the shared Decoder: %s', ...
            k,strjoin(decoded.violationReasons,'; '));
    end
end
end

function plans = make_gwo_initial_population(options,feasiblePlans,stream,cfg)
if ~isempty(options.InitialPopulation)
    plans = double(options.InitialPopulation);
    if ~isequal(size(plans),[options.PopulationSize,cfg.DecisionDimension])
        error('OTL:InvalidGWOInitialPopulation', ...
            'GWO InitialPopulation must match PopulationSize and DecisionDimension.');
    end
    for k = 1:size(plans,1)
        decoded = decode_section001_v2_common_candidate(plans(k,:),cfg);
        if ~decoded.feasible
            error('OTL:InfeasibleInitialCandidate', ...
                'GWO initial candidate %d failed the shared Decoder.',k);
        end
    end
else
    indices = randi(stream,size(feasiblePlans,1),options.PopulationSize,1);
    plans = feasiblePlans(indices,1:cfg.DecisionDimension);
end
end

function plans = enumerate_feasible_plans(cfg)
nvars = cfg.DecisionDimension;
lower = ceil(cfg.PhaseLowerBoundSeconds(:)');
upper = floor(cfg.PhaseUpperBoundSeconds(:)');
axes = cell(1,nvars);
for k = 1:nvars
    axes{k} = lower(k):upper(k);
end
grid = cell(1,nvars);
[grid{:}] = ndgrid(axes{:});
prefix = zeros(numel(grid{1}),nvars);
for k = 1:nvars
    prefix(:,k) = grid{k}(:);
end
last = cfg.TotalGreenSeconds-sum(prefix,2);
valid = last >= lower(end) & last <= upper(end);
plans = [prefix(valid,:),last(valid)];
if isempty(plans)
    error('OTL:NoFeasiblePlans', ...
        'No integer phase plan satisfies the configured fixed-cycle bounds.');
end
end

function projected = project_to_feasible(rawX,plans,cfg)
rawX = round(double(rawX(:)'));
rawPlan = [rawX,cfg.TotalGreenSeconds-sum(rawX)];
dist2 = sum((plans-rawPlan).^2,2);
[~,idx] = min(dist2);
projected = plans(idx,1:cfg.DecisionDimension);
decoded = decode_section001_v2_common_candidate(projected,cfg);
if ~decoded.feasible || ~isequal(decoded.effectiveX,plans(idx,:))
    error('OTL:InvalidGWOProjection', ...
        'GWO feasible projection failed the shared Decoder.');
end
end

function [donors,receivers] = find_transfer_pairs(plan,lower,upper)
donors = zeros(0,1);
receivers = zeros(0,1);
for donor = 1:numel(plan)
    if plan(donor) <= lower(donor)
        continue
    end
    for receiver = 1:numel(plan)
        if receiver ~= donor && plan(receiver) < upper(receiver)
            donors(end+1,1) = donor;
            receivers(end+1,1) = receiver;
        end
    end
end
end

function [bestRecord,bestIndex] = best_observed_record(records)
bestRecord = [];
bestIndex = 0;
if isempty(records)
    return
end
statuses = string({records.Status})';
feasible = logical([records.Feasible])';
costs = double([records.Cost])';
mask = statuses == "PASS" & feasible & isfinite(costs);
if any(mask)
    indices = find(mask);
    [~,localIndex] = min(costs(mask));
    bestIndex = indices(localIndex);
    bestRecord = records(bestIndex);
end
end

function history = make_convergence_history(records)
template = struct('Evaluation',0,'CurrentCost',NaN,'BestCost',NaN, ...
    'BestSolution',[],'SimulatorCalls',0);
history = repmat(template,numel(records),1);
bestCost = Inf;
bestSolution = [];
for k = 1:numel(records)
    r = records(k);
    if r.Status == "PASS" && r.Feasible && isfinite(r.Cost) && r.Cost < bestCost
        bestCost = r.Cost;
        bestSolution = r.EffectiveX;
    end
    history(k).Evaluation = r.Evaluation;
    history(k).CurrentCost = r.Cost;
    history(k).BestCost = bestCost;
    history(k).BestSolution = bestSolution;
    history(k).SimulatorCalls = r.SimulatorCallCount;
end
end

function stats = traffic_statistics(record)
stats = struct();
if isempty(record)
    return
end
stats.TotalWaitSeconds = record.Cost;
stats.CompletedCars = record.CompletedCars;
stats.CompletedMotorcycles = record.CompletedMotorcycles;
stats.CompletedVehicles = record.CompletedVehicles;
stats.RemainingActive = record.RemainingActive;
stats.ArrivalsScheduled = record.ArrivalsScheduled;
stats.ArrivalsSpawned = record.ArrivalsSpawned;
stats.SimulationSeconds = record.SimulationSeconds;
stats.CycleDurationSeconds = record.CycleDurationSeconds;
stats.PhaseSeconds = record.SimulatorPhaseSeconds;
stats.TrafficSeed = record.TrafficSeed;
stats.VisualizationEnabled = record.VisualizationEnabled;
end


function ensure_cpode_path(runDir)
expectedFile = fullfile(runDir,'section001_v2_shared_cpode_optimizer.m');
if ~isfile(expectedFile)
    error('OTL:MissingCPODE','Shared CPO-DE implementation was not found.');
end
addpath(runDir,'-begin');
resolved = which('section001_v2_shared_cpode_optimizer');
if isempty(resolved) || ~same_path(resolved,expectedFile)
    error('OTL:CPODEPathMismatch', ...
        'CPO-DE resolved to an unexpected Shared source file.');
end
end
function tf = same_path(firstPath,secondPath)
tf = strcmpi(strrep(char(firstPath),'\','/'), ...
    strrep(char(secondPath),'\','/'));
end

function restore_environment(pathValue,rngValue,pwdValue)
path(pathValue);
rng(rngValue);
if ~strcmp(pwd,pwdValue)
    cd(pwdValue);
end
end
