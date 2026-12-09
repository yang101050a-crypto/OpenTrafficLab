function [result,experimentRecord,storedFiles,figureHandle] = ...
    run_experiment(cfg,algorithm,solverOverrides,runOverrides,metadata)
%RUN_EXPERIMENT Run Shared and save one experiment.
% Iteration callbacks only copy solver state; they never evaluate candidates,
% call the Simulator, or request random numbers.

if nargin < 5 || ~isstruct(metadata) || ~isscalar(metadata)
    error('OpenTraffic:InvalidExperimentMetadata', ...
        'metadata must be one scalar struct.');
end
algorithm = upper(strtrim(char(string(algorithm))));
allowedAlgorithms = {'CPO-DE','PSO','GA','SA','GWO'};
if ~any(strcmp(algorithm,allowedAlgorithms))
    error('OpenTraffic:InvalidAlgorithm', ...
        'Choose CPO-DE, PSO, GA, SA, or GWO.');
end
if ~isstruct(solverOverrides) || ~isscalar(solverOverrides)
    error('OpenTraffic:InvalidSolverOptions', ...
        'solverOverrides must be one scalar struct.');
end
if ~isfield(metadata,'ResultsRoot') || isempty(metadata.ResultsRoot)
    error('OpenTraffic:MissingResultsRoot','metadata.ResultsRoot is required.');
end

startedAt = datetime('now','TimeZone','local');
idClock = startedAt;
idClock.Format = 'yyyyMMdd_HHmmss_SSS';
uuidText = char(java.util.UUID.randomUUID());
uuidText = upper(regexprep(uuidText,'[^0-9A-Fa-f]',''));
experimentId = sprintf('%s_%s_%s',char(idClock), ...
    regexprep(algorithm,'[^A-Z0-9]',''),uuidText(1:12));
originalSolverOverrides = solverOverrides;
[solverOverrides,getIterationEvents] = attach_iteration_capture( ...
    algorithm,solverOverrides);
rngBeforeOptimization = rng;
result = run_optimizer( ...
    cfg,algorithm,solverOverrides,runOverrides);
rngAfterOptimization = rng;
optimizerRngPreserved = isequaln( ...
    rngBeforeOptimization,rngAfterOptimization);
if ~optimizerRngPreserved
    rng(rngBeforeOptimization);
    error('OpenTraffic:OptimizerRngChanged', ...
        'Shared optimizer returned with a changed MATLAB RNG state.');
end
result = add_best_traffic_statistics(result);
iterationEvents = getIterationEvents();
iterationHistory = make_iteration_history( ...
    iterationEvents,result,algorithm);
completedIterations = iteration_count(result,iterationHistory);
[initialCost,initialCostEvaluation] = find_initial_cost(result,cfg);
if isfinite(initialCost) && initialCost ~= 0 && isfinite(result.BestCost)
    improvementPercent = 100*(initialCost-result.BestCost)/abs(initialCost);
else
    improvementPercent = NaN;
end
result.ExperimentID = experimentId;
result.StartedAt = startedAt;
result.InitialCost = initialCost;
result.InitialCostEvaluation = initialCostEvaluation;
result.ImprovementPercent = improvementPercent;
result.IterationsCompleted = completedIterations;
result.IterationHistory = iterationHistory;
result.OptimizerRngPreserved = optimizerRngPreserved;

finishedAt = datetime('now','TimeZone','local');
settings = struct();
settings.Algorithm = algorithm;
settings.SolverOverrides = originalSolverOverrides;
settings.RunOverrides = runOverrides;
settings.OptimizerSeed = result.OptimizerSeed;
settings.ProposalSeed = result.ProposalSeed;
settings.GWOSeed = cfg.GWOSeed;
settings.ActiveOptimizerSeed = result.OptimizerSeed;
if strcmp(algorithm,'GWO')
    settings.ActiveOptimizerSeed = cfg.GWOSeed;
end
settings.TrafficSeed = cfg.TrafficSeed;
settings.SharedVersion = metadata_text(metadata,'SharedVersion');
settings.SimulatorVersion = metadata_text(metadata,'SimulatorVersion');
settings.ExperimentNotes = metadata_text(metadata,'ExperimentNotes');
settings.SimulatorRoot = metadata_text(metadata,'SimulatorRoot');
settings.ResultsRoot = char(string(metadata.ResultsRoot));
settings.StartedAt = startedAt;
settings.FinishedAt = finishedAt;
settings.InitialCostEvaluation = initialCostEvaluation;

experimentRecord = struct();
experimentRecord.SchemaVersion = '1.0';
experimentRecord.ExperimentID = experimentId;
experimentRecord.Algorithm = algorithm;
experimentRecord.Settings = settings;
experimentRecord.SceneConfig = cfg;
experimentRecord.Result = result;
experimentRecord.InitialCost = initialCost;
experimentRecord.ImprovementPercent = improvementPercent;
experimentRecord.IterationsCompleted = completedIterations;
experimentRecord.EvaluationRecords = result.EvaluationRecords;
experimentRecord.ConvergenceHistory = result.ConvergenceHistory;
experimentRecord.TrafficStatistics = result.TrafficStatistics;
experimentRecord.IterationHistory = iterationHistory;
experimentRecord.NativeSearchData = struct( ...
    'SolverOutput',result.SolverOutput, ...
    'SolverConvergenceHistory',result.SolverConvergenceHistory, ...
    'SolverConvergenceRecords',result.SolverConvergenceRecords, ...
    'OutputFunctionEvents',iterationEvents);
experimentRecord.StopStatus = result.Status;
experimentRecord.StopReason = result.Message;
experimentRecord.ErrorIdentifier = result.ErrorIdentifier;
experimentRecord.ErrorMessage = result.ErrorMessage;

% Logging and plotting preserve the post-optimization MATLAB RNG state.
rngBeforeRecording = rng;
rngCleanup = onCleanup(@() rng(rngBeforeRecording));
storedFiles = save_results( ...
    experimentRecord,metadata.ResultsRoot);
figureHandle = plot_convergence_by_simulator_calls( ...
    result,experimentId,algorithm);
clear rngCleanup
if ~isequaln(rngBeforeRecording,rng)
    rng(rngBeforeRecording);
    error('OpenTraffic:RecordingRngChanged', ...
        'Experiment recording changed the MATLAB RNG state.');
end
end

function [solverOverrides,getEvents] = attach_iteration_capture( ...
        algorithm,solverOverrides)
iterationEvents = empty_iteration_events();
switch algorithm
    case 'CPO-DE'
        userCallback = option_value(solverOverrides,'ProgressFcn',[]);
        solverOverrides.ProgressFcn = @capture_cpode;
    case 'PSO'
        userCallback = option_value(solverOverrides,'OutputFcn',[]);
        solverOverrides.OutputFcn = @capture_pso;
    case 'GA'
        userCallback = option_value(solverOverrides,'OutputFcn',[]);
        solverOverrides.OutputFcn = @capture_ga;
    case 'SA'
        userCallback = option_value(solverOverrides,'OutputFcn',[]);
        solverOverrides.OutputFcn = @capture_sa;
    otherwise
        userCallback = [];
end
getEvents = @read_events;

    function value = read_events()
        value = iterationEvents;
    end

    function capture_cpode(iteration,maxIterations,bestCost, ...
            functionEvaluations,maxFunctionEvaluations)
        callbackList = callback_list(userCallback);
        for callbackIndex = 1:numel(callbackList)
            callbackList{callbackIndex}(iteration,maxIterations, ...
                bestCost,functionEvaluations,maxFunctionEvaluations);
        end
        add_event(iteration,functionEvaluations,bestCost,[], ...
            'CPO-DE ProgressFcn',struct('MaxIterations',maxIterations, ...
            'MaxFunctionEvaluations',maxFunctionEvaluations));
    end

    function stop = capture_pso(optimValues,state)
        stop = false;
        if strcmpi(string(state),'iter')
            add_event(field_number(optimValues,'iteration',NaN), ...
                field_number(optimValues,'funccount',NaN), ...
                field_number(optimValues,'bestfval',NaN), ...
                field_value(optimValues,'bestx',[]), ...
                'MATLAB particleswarm OutputFcn',optimValues);
        end
        callbackList = callback_list(userCallback);
        for callbackIndex = 1:numel(callbackList)
            stop = stop || logical(callbackList{callbackIndex}( ...
                optimValues,state));
        end
    end

    function [state,options,optchanged] = capture_ga(options,state,flag)
        optchanged = false;
        callbackList = callback_list(userCallback);
        for callbackIndex = 1:numel(callbackList)
            [state,options,changed] = callbackList{callbackIndex}( ...
                options,state,flag);
            optchanged = optchanged || logical(changed);
        end
        if strcmpi(string(flag),'iter')
            bestCost = NaN;
            bestRaw = [];
            if isfield(state,'Best') && ~isempty(state.Best)
                bestCost = double(state.Best(end));
            end
            if isfield(state,'Score') && isfield(state,'Population') && ...
                    ~isempty(state.Score) && ~isempty(state.Population)
                [~,bestIndex] = min(double(state.Score(:)));
                if bestIndex <= size(state.Population,1)
                    bestRaw = state.Population(bestIndex,:);
                end
            end
            add_event(field_number(state,'Generation',NaN), ...
                field_number(state,'FunEval',NaN),bestCost,bestRaw, ...
                'MATLAB ga OutputFcn',state);
        end
    end

    function [stop,options,optchanged] = capture_sa(options,optimValues,flag)
        stop = false;
        optchanged = false;
        if strcmpi(string(flag),'iter')
            add_event(field_number(optimValues,'iteration',NaN), ...
                field_number(optimValues,'funccount',NaN), ...
                field_number(optimValues,'bestfval',NaN), ...
                field_value(optimValues,'bestx',[]), ...
                'MATLAB simulannealbnd OutputFcn',optimValues);
        end
        callbackList = callback_list(userCallback);
        for callbackIndex = 1:numel(callbackList)
            [callbackStop,options,changed] = callbackList{callbackIndex}( ...
                options,optimValues,flag);
            stop = stop || logical(callbackStop);
            optchanged = optchanged || logical(changed);
        end
    end

    function add_event(iteration,functionEvaluations,bestCost,rawX,source,native)
        event = struct('Iteration',double(iteration), ...
            'FunctionEvaluations',double(functionEvaluations), ...
            'NativeBestCost',double(bestCost),'BestRawX',rawX, ...
            'Source',string(source),'NativeData',native);
        iterationEvents(end+1,1) = event;
    end
end

function events = empty_iteration_events()
events = struct('Iteration',{},'FunctionEvaluations',{}, ...
    'NativeBestCost',{},'BestRawX',{},'Source',{},'NativeData',{});
end

function callbacks = callback_list(value)
if isempty(value)
    callbacks = {};
elseif isa(value,'function_handle')
    callbacks = {value};
elseif iscell(value) && all(cellfun(@(x)isa(x,'function_handle'),value))
    callbacks = value;
else
    error('OpenTraffic:InvalidOutputFunction', ...
        'OutputFcn/ProgressFcn must be a function handle or cell array of handles.');
end
end

function value = option_value(options,name,defaultValue)
if isstruct(options) && isfield(options,name)
    value = options.(name);
else
    value = defaultValue;
end
end

function value = field_number(source,name,defaultValue)
value = defaultValue;
if isstruct(source) && isfield(source,name) && ...
        isnumeric(source.(name)) && isscalar(source.(name)) && ...
        isreal(source.(name)) && isfinite(source.(name))
    value = double(source.(name));
end
end

function value = field_value(source,name,defaultValue)
if isstruct(source) && isfield(source,name)
    value = source.(name);
else
    value = defaultValue;
end
end

function history = make_iteration_history(events,result,algorithm)
if strcmp(algorithm,'GWO') && ~isempty(result.SolverConvergenceRecords)
    sourceRecords = result.SolverConvergenceRecords;
    events = empty_iteration_events();
    for k = 1:numel(sourceRecords)
        item = sourceRecords(k);
        events(end+1,1) = struct( ...
            'Iteration',double(item.Iteration), ...
            'FunctionEvaluations',double(item.FunctionEvaluations), ...
            'NativeBestCost',double(item.BestObservedCost), ...
            'BestRawX',item.AlphaRawX, ...
            'Source',"Shared GWO ConvergenceRecords", ...
            'NativeData',item); %#ok<AGROW>
    end
end
history = struct('Iteration',{},'FunctionEvaluations',{}, ...
    'SimulatorCalls',{},'BestPhaseSeconds',{},'BestCost',{}, ...
    'NativeBestCost',{},'BestRawX',{},'Source',{},'NativeData',{});
if isempty(events)
    return
end
records = result.EvaluationRecords;
for k = 1:numel(events)
    event = events(k);
    if ~isfinite(event.Iteration) || event.Iteration < 1
        continue
    end
    evalCount = event.FunctionEvaluations;
    if ~isfinite(evalCount) || evalCount < 1
        evalCount = inf;
    end
    if isempty(records)
        eligible = [];
    else
        eligible = records(double([records.Evaluation]) <= evalCount);
    end
    bestRecord = [];
    if ~isempty(eligible)
        passed = string({eligible.Status})' == "PASS" & ...
            logical([eligible.Feasible])' & isfinite(double([eligible.Cost])');
        if any(passed)
            validRecords = eligible(passed);
            [~,index] = min(double([validRecords.Cost]));
            bestRecord = validRecords(index);
        end
    end
    cumulativeCalls = 0;
    if ~isempty(eligible)
        cumulativeCalls = max(double([eligible.SimulatorCallCount]));
    end
    if isempty(bestRecord)
        bestPhases = NaN(1,4);
        validatedBestCost = NaN;
    else
        bestPhases = double(bestRecord.EffectiveX(:)');
        validatedBestCost = double(bestRecord.Cost);
    end
    history(end+1,1) = struct( ...
        'Iteration',double(event.Iteration), ...
        'FunctionEvaluations',double(event.FunctionEvaluations), ...
        'SimulatorCalls',cumulativeCalls, ...
        'BestPhaseSeconds',bestPhases, ...
        'BestCost',validatedBestCost, ...
        'NativeBestCost',double(event.NativeBestCost), ...
        'BestRawX',event.BestRawX,'Source',event.Source, ...
        'NativeData',event.NativeData); %#ok<AGROW>
end
if ~isempty(history)
    [~,uniqueIndices] = unique([history.Iteration],'stable');
    history = history(sort(uniqueIndices));
end
end

function [initialCost,evaluationIndex] = find_initial_cost(result,cfg)
initialCost = NaN;
evaluationIndex = NaN;
if isempty(result.EvaluationRecords) || ~isfield(cfg,'InitialSignalPlan')
    return
end
baseline = double(cfg.InitialSignalPlan(:)');
records = result.EvaluationRecords;
for k = 1:numel(records)
    current = double(records(k).EffectiveX(:)');
    if records(k).Status == "PASS" && records(k).Feasible && ...
            isfinite(records(k).Cost) && numel(current)==numel(baseline) && ...
            all(abs(current-baseline) <= cfg.ConstraintTolerance)
        initialCost = double(records(k).Cost);
        evaluationIndex = double(records(k).Evaluation);
        return
    end
end
end

function count = iteration_count(result,history)
count = 0;
if ~isempty(history)
    count = max([history.Iteration]);
    return
end
output = result.SolverOutput;
fields = {'IterationsCompleted','Iterations','iterations', ...
    'generations','Generation'};
for k = 1:numel(fields)
    if isstruct(output) && isfield(output,fields{k}) && ...
            isnumeric(output.(fields{k})) && isscalar(output.(fields{k})) && ...
            isfinite(output.(fields{k}))
        count = double(output.(fields{k}));
        return
    end
end
end

function figureHandle = plot_convergence_by_simulator_calls(result,experimentId,algorithm)
figureHandle = figure('Name',['OpenTraffic 收斂曲線｜' algorithm], ...
    'NumberTitle','off','Color','w','Visible','on');
axesHandle = axes('Parent',figureHandle);
history = result.ConvergenceHistory;
if isempty(history)
    plot(axesHandle,NaN,NaN,'-o');
    text(axesHandle,0.5,0.5,'本次沒有可繪製的有效評估資料', ...
        'Units','normalized','HorizontalAlignment','center');
else
    calls = double([history.SimulatorCalls]);
    bestCosts = double([history.BestCost]);
    valid = isfinite(calls) & isfinite(bestCosts);
    calls = calls(valid);
    bestCosts = bestCosts(valid);
    if isempty(calls)
        plot(axesHandle,NaN,NaN,'-o');
        text(axesHandle,0.5,0.5,'本次沒有可繪製的有效評估資料', ...
            'Units','normalized','HorizontalAlignment','center');
    else
        uniqueCalls = unique(calls,'stable');
        curveCosts = NaN(size(uniqueCalls));
        for k = 1:numel(uniqueCalls)
            idx = find(calls==uniqueCalls(k),1,'last');
            curveCosts(k) = bestCosts(idx);
        end
        plot(axesHandle,uniqueCalls,curveCosts,'-o','LineWidth',1.5);
        grid(axesHandle,'on');
    end
end
title(axesHandle,sprintf('%s｜%s',algorithm,experimentId), ...
    'Interpreter','none');
xlabel(axesHandle,'累積 Simulator 呼叫次數');
ylabel(axesHandle,'歷史最佳 Cost（秒）');
end

function result = add_best_traffic_statistics(result)
stats = result.TrafficStatistics;
stats.TwoStageCompleted = NaN;
stats.TwoStageWaitSeconds = NaN;
records = result.EvaluationRecords;
index = result.BestRecordIndex;
if isnumeric(index) && isscalar(index) && isfinite(index) && ...
        index >= 1 && index <= numel(records) && index == fix(index)
    bestRecord = records(index);
    if isfield(bestRecord,'TwoStageCompleted') && ...
            isnumeric(bestRecord.TwoStageCompleted) && ...
            isscalar(bestRecord.TwoStageCompleted) && ...
            isfinite(bestRecord.TwoStageCompleted)
        stats.TwoStageCompleted = double(bestRecord.TwoStageCompleted);
    end
    if isfield(bestRecord,'TwoStageWaitSeconds') && ...
            isnumeric(bestRecord.TwoStageWaitSeconds) && ...
            isscalar(bestRecord.TwoStageWaitSeconds) && ...
            isfinite(bestRecord.TwoStageWaitSeconds)
        stats.TwoStageWaitSeconds = double(bestRecord.TwoStageWaitSeconds);
    end
end
result.TrafficStatistics = stats;
end
function value = metadata_text(metadata,name)
if isfield(metadata,name) && ~isempty(metadata.(name))
    value = char(string(metadata.(name)));
else
    value = '';
end
end