function [objectiveFcn,getRecords,getCallCount] = make_section001_v2_objective(cfg)
%MAKE_SECTION001_V2_OBJECTIVE Create a scene-level ObjectiveFcn/Simulator adapter.
% Invalid candidates are rejected before the real simulator. Each attempted
% simulator invocation is recorded and consumes the hard scene call budget.

verify_pinned_source(cfg);
callCount = 0;
records = empty_records();
objectiveFcn = @evaluateCandidate;
getRecords = @read_records;
getCallCount = @read_call_count;

    function snapshot = read_records()
        snapshot = records;
    end

    function count = read_call_count()
        count = callCount;
    end

    function cost = evaluateCandidate(rawX)
        record = empty_record();
        record.Evaluation = numel(records) + 1;
        record.RawX = rawX;
        record.TrafficSeed = cfg.TrafficSeed;
        record.SimulationSeconds = cfg.SimulationSeconds;
        record.SourceCommit = string(cfg.SourceCommit);
        started = tic;

        decoded = decode_section001_v2_candidate(rawX,cfg);
        record.EffectiveX = decoded.effectiveX;
        record.Feasible = decoded.feasible;
        record.ViolationReasons = decoded.violationReasons;

        if ~decoded.feasible
            record.Status = "REJECTED";
            record.ErrorIdentifier = "P6N1:InfeasibleCandidate";
            record.ErrorMessage = strjoin(decoded.violationReasons,newline);
            record.ElapsedSeconds = toc(started);
            record.SimulatorCallCount = callCount;
            append_record(record);
            error('P6N1:InfeasibleCandidate', ...
                'Candidate rejected before Simulator: %s',char(record.ErrorMessage));
        end
        if callCount >= cfg.MaxSimulatorCalls
            record.Status = "BUDGET_REJECTED";
            record.ErrorIdentifier = "P6N1:SimulatorCallBudget";
            record.ErrorMessage = 'Real simulator call budget is exhausted.';
            record.ElapsedSeconds = toc(started);
            record.SimulatorCallCount = callCount;
            append_record(record);
            error('P6N1:SimulatorCallBudget', ...
                'No more than %d real Simulator calls are allowed.', ...
                cfg.MaxSimulatorCalls);
        end

        originalPath = path;
        originalRng = rng;
        originalFigures = findall(groot,'Type','figure');
        environmentCleanup = onCleanup( ...
            @() restore_environment(originalPath,originalRng));

        try
            addpath(genpath(cfg.SourceRoot));
            verify_pinned_source(cfg);
            simulatorPath = which(cfg.SimulatorFunction);
            expectedPath = fullfile(cfg.SourceRoot,cfg.SimulatorRelativePath);
            if isempty(simulatorPath) || ~same_path(simulatorPath,expectedPath)
                error('P6N1:SimulatorPathMismatch', ...
                    'Expected pinned Simulator at %s; MATLAB resolved %s.', ...
                    expectedPath,simulatorPath);
            end

            % Count immediately before the actual function invocation. A
            % thrown Simulator error remains counted and is never retried.
            callCount = callCount + 1;
            record.SimulatorCallAttempted = true;
            record.SimulatorCallIndex = callCount;
            result = feval(cfg.SimulatorFunction, ...
                decoded.effectiveX, ...
                cfg.SimulationSeconds, ...
                cfg.Inflow, ...
                cfg.TurnWeights, ...
                cfg.PlaybackSpeed, ...
                cfg.MotorcycleShare, ...
                cfg.ShowPaths, ...
                cfg.CarFollowingModel, ...
                cfg.EnableVisualization);
            record.SimulatorCallCompleted = true;

            requiredFields = {'totalWaitSeconds','completedCars', ...
                'completedMotorcycles','remainingActive', ...
                'cycleDurationSeconds','phaseSeconds', ...
                'visualizationEnabled'};
            if ~isstruct(result) || ~all(isfield(result,requiredFields))
                error('P6N1:MissingSimulatorResultField', ...
                    'Simulator result is missing required summary fields.');
            end
            cost = double(result.totalWaitSeconds);
            validateattributes(cost,{'numeric'}, ...
                {'scalar','real','finite','nonnegative'});
            if abs(result.cycleDurationSeconds-cfg.CycleSeconds) > ...
                    cfg.ConstraintTolerance
                error('P6N1:CycleMismatch', ...
                    'Simulator cycle %.9g does not match configured cycle %.9g.', ...
                    result.cycleDurationSeconds,cfg.CycleSeconds);
            end
            if ~isequal(result.phaseSeconds(:)',decoded.effectiveX)
                error('P6N1:PhaseMismatch', ...
                    'Simulator result phases differ from the decoded candidate.');
            end
            if logical(result.visualizationEnabled) ~= cfg.EnableVisualization
                error('P6N1:VisualizationMismatch', ...
                    'Simulator visualization setting differs from the scene.');
            end

            record.Cost = cost;
            record.CompletedCars = double(result.completedCars);
            record.CompletedMotorcycles = double(result.completedMotorcycles);
            record.CompletedVehicles = record.CompletedCars + ...
                record.CompletedMotorcycles;
            record.RemainingActive = double(result.remainingActive);
            record.CycleDurationSeconds = double(result.cycleDurationSeconds);
            record.SimulatorPhaseSeconds = double(result.phaseSeconds(:)');
            record.VisualizationEnabled = logical(result.visualizationEnabled);
            record.ArrivalsScheduled = optional_field(result,'arrivalsScheduled');
            record.ArrivalsSpawned = optional_field(result,'arrivalsSpawned');

            clear environmentCleanup;
            record.PathRestored = isequal(path,originalPath);
            record.RngRestored = isequaln(rng,originalRng);
            record.FiguresPreserved = figures_preserved(originalFigures);
            if ~record.PathRestored || ~record.RngRestored || ...
                    ~record.FiguresPreserved
                error('P6N1:EnvironmentNotRestored', ...
                    'MATLAB path, RNG, or figure state changed after evaluation.');
            end

            record.Status = "PASS";
            record.ElapsedSeconds = toc(started);
            record.SimulatorCallCount = callCount;
            append_record(record);
        catch ME
            if exist('environmentCleanup','var') == 1
                clear environmentCleanup;
            end
            record.PathRestored = isequal(path,originalPath);
            record.RngRestored = isequaln(rng,originalRng);
            record.FiguresPreserved = figures_preserved(originalFigures);
            record.Status = "ERROR";
            record.ErrorIdentifier = string(ME.identifier);
            record.ErrorMessage = string(ME.message);
            record.ElapsedSeconds = toc(started);
            record.SimulatorCallCount = callCount;
            append_record(record);
            rethrow(ME);
        end
    end

    function append_record(record)
        records(end+1,1) = record;
    end
end

function records = empty_records()
records = empty_record();
records = records([]);
end

function record = empty_record()
record = struct( ...
    'Evaluation',0, ...
    'RawX',[], ...
    'EffectiveX',[], ...
    'Feasible',false, ...
    'ViolationReasons',strings(0,1), ...
    'SimulatorCallAttempted',false, ...
    'SimulatorCallCompleted',false, ...
    'SimulatorCallIndex',0, ...
    'SimulatorCallCount',0, ...
    'Cost',NaN, ...
    'CompletedCars',NaN, ...
    'CompletedMotorcycles',NaN, ...
    'CompletedVehicles',NaN, ...
    'RemainingActive',NaN, ...
    'SimulationSeconds',NaN, ...
    'CycleDurationSeconds',NaN, ...
    'SimulatorPhaseSeconds',[], ...
    'TrafficSeed',NaN, ...
    'VisualizationEnabled',false, ...
    'ArrivalsScheduled',NaN, ...
    'ArrivalsSpawned',NaN, ...
    'ElapsedSeconds',NaN, ...
    'SourceCommit',"", ...
    'Status',"NOT_RUN", ...
    'ErrorIdentifier',"", ...
    'ErrorMessage',"", ...
    'RngRestored',false, ...
    'PathRestored',false, ...
    'FiguresPreserved',false);
end

function verify_pinned_source(cfg)
if ~isfolder(cfg.SourceRoot) || ~isfile( ...
        fullfile(cfg.SourceRoot,cfg.SimulatorRelativePath))
    error('P6N1:SimulatorSourceMissing', ...
        'Pinned Simulator source is missing from %s.',cfg.SourceRoot);
end
[status,commitText] = system(sprintf( ...
    'git -C "%s" rev-parse HEAD',cfg.SourceRoot));
if status ~= 0 || ~strcmpi(strtrim(commitText),cfg.SourceCommit)
    error('P6N1:SimulatorCommitMismatch', ...
        'Expected Simulator commit %s; found %s.', ...
        cfg.SourceCommit,strtrim(commitText));
end
[status,dirtyText] = system(sprintf( ...
    'git -C "%s" status --porcelain --untracked-files=all',cfg.SourceRoot));
if status ~= 0 || ~isempty(strtrim(dirtyText))
    error('P6N1:SimulatorSourceDirty', ...
        'Pinned Simulator checkout is not clean: %s',strtrim(dirtyText));
end
end

function tf = same_path(firstPath,secondPath)
firstPath = strrep(char(firstPath),'\','/');
secondPath = strrep(char(secondPath),'\','/');
tf = strcmpi(firstPath,secondPath);
end

function restore_environment(originalPath,originalRng)
path(originalPath);
rng(originalRng);
end

function tf = figures_preserved(originalFigures)
currentFigures = findall(groot,'Type','figure');
tf = numel(currentFigures) == numel(originalFigures) && ...
    all(ismember(currentFigures,originalFigures));
end

function value = optional_field(result,fieldName)
if isfield(result,fieldName) && isscalar(result.(fieldName))
    value = double(result.(fieldName));
else
    value = NaN;
end
end