function run_p3r_section001_cpo()
runDir = fileparts(mfilename('fullpath'));
p3Root = fileparts(runDir);
formalRoot = 'C:\Users\User\Documents\MATLAB\OpenTrafficLab_Git';
p1Root = 'C:\Users\User\Documents\MATLAB\OpenTrafficLab_P1_Isolated_20261123';
expectedPrefDir = getenv('MATLAB_PREFDIR');
assert(~isempty(expectedPrefDir), 'P3:MissingPrefDir', 'MATLAB_PREFDIR is not set for this process.');
actualPrefDir = prefdir;
fprintf('MATLAB_PREFDIR=%s\n', actualPrefDir);
assert(strcmpi(strtrim(actualPrefDir), strtrim(expectedPrefDir)), ...
    'P3:UnexpectedPrefDir', 'MATLAB is not using the isolated P-3 preferences folder.');
releaseName = version('-release');
fprintf('MATLAB_VERSION=%s\n', version);
fprintf('MATLAB_RELEASE=%s\n', releaseName);
assert(strcmp(releaseName, '2026a'), 'P3:WrongMatlabRelease', ...
    'Expected MATLAB R2026a, got %s.', releaseName);

originalPath = path;
originalRng = rng;
originalFigures = findall(groot, 'Type', 'figure');
outerCleanup = onCleanup(@restoreOuterEnvironment);

cpoFolder = fullfile(formalRoot, 'Optimization', 'CPODE');
simCoreFolder = fullfile(p1Root, '02_模擬核心');
visualFolder = fullfile(p1Root, '03_道路與視覺化');
mapFile = fullfile(p1Root, '04_道路資料', 'intersectionMap_v3_twoStage_v4.mat');
expectedCpo = fullfile(cpoFolder, 'CPO_DE_Optimizer.m');
expectedSim = fullfile(simCoreFolder, 'runWuProjectV2Simulation.m');
expectedRootHelper = fullfile(p1Root, 'getWuProjectRoot.m');
expectedShowRoad = fullfile(visualFolder, 'showRoadV4.m');
expectedSetLights = fullfile(visualFolder, 'setRoadLightsV4.m');
expectedRoadPose = fullfile(visualFolder, 'roadPoseV4.m');
expectedDrawVehicle = fullfile(visualFolder, 'drawRoadVehicleV4.m');
expectedAdapter = fullfile(runDir, 'section001_evaluate.m');
assert(isfile(mapFile), 'P3:MissingMap', 'Section_001 map file is missing.');
addpath(cpoFolder, p1Root, simCoreFolder, visualFolder, '-begin');
assert(strcmpi(which('CPO_DE_Optimizer'), expectedCpo), ...
    'P3:CpoPathMismatch', 'CPO-DE path resolved to an unexpected file.');
assert(strcmpi(which('runWuProjectV2Simulation'), expectedSim), ...
    'P3:SimulatorPathMismatch', 'Simulator path resolved to an unexpected file.');
assert(strcmpi(which('getWuProjectRoot'), expectedRootHelper), ...
    'P3:RootHelperPathMismatch', 'Section root helper resolved unexpectedly.');
assert(strcmpi(which('showRoadV4'), expectedShowRoad), ...
    'P3:GraphicsPathMismatch', 'Road drawing function resolved unexpectedly.');
assert(strcmpi(which('setRoadLightsV4'), expectedSetLights), ...
    'P3:SignalPathMismatch', 'Signal drawing function resolved unexpectedly.');
assert(strcmpi(which('roadPoseV4'), expectedRoadPose), ...
    'P3:RoadPosePathMismatch', 'Road pose function resolved unexpectedly.');
assert(strcmpi(which('drawRoadVehicleV4'), expectedDrawVehicle), ...
    'P3:VehicleDrawPathMismatch', 'Vehicle drawing function resolved unexpectedly.');
assert(strcmpi(which('section001_evaluate'), expectedAdapter), ...
    'P3:AdapterPathMismatch', 'Section adapter resolved unexpectedly.');
fprintf('CPO_DE_PATH=%s\n', which('CPO_DE_Optimizer'));
fprintf('SECTION001_SIMULATOR_PATH=%s\n', which('runWuProjectV2Simulation'));
fprintf('PATH_PREFLIGHT=PASS\n');

probe = figure('Visible', 'off', 'Name', 'P3 graphics preflight');
probeAx = axes('Parent', probe);
plot(probeAx, 0:1, [0 1]);
drawnow;
close(probe);
fprintf('GRAPHICS_PREFLIGHT=PASS\n');

experimentId = 'P3_Section001_CPODE_20261123_02';
LB = [10 10 10 10];
UB = [15 15 15 15];
initialPopulation = [15 15 15 15];
cfg = struct();
cfg.SectionID = 'Section_001';
cfg.PhaseSemantics = '[EW_through, EW_protected_left, NS_through, NS_protected_left]';
cfg.CostName = 'Section001_AccumulatedStoppedSeconds';
cfg.CostDefinition = 'result.totalWaitSeconds; accumulated stopped-time seconds; no OTL virtual-queue penalty';
cfg.SimulationSeconds = 78;
cfg.Inflow = [300 300 300 300];
cfg.TurnWeights = [20 60 20];
cfg.MotorcycleShare = 0.35;
cfg.PlaybackSpeed = 0;
cfg.ShowPaths = false;
cfg.CarFollowingModel = 'Gipps';
cfg.TrafficRng = 'Section_001 core resets rng(7,''twister''); objective restores optimizer RNG after each evaluation';
cfg.LB = LB;
cfg.UB = UB;
cfg.Projection = 'round';

candidateCsv = fullfile(runDir, 'candidate_costs.csv');
candidateMat = fullfile(runDir, 'candidate_records.mat');
summaryMat = fullfile(runDir, 'run_summary.mat');
assert(~isfile(candidateCsv) && ~isfile(candidateMat) && ~isfile(summaryMat), ...
    'P3:RefuseOverwrite', 'Refusing to overwrite an existing P-3 result.');
fprintf('EXPERIMENT_ID=%s\n', experimentId);
fprintf('SECTION=%s\n', cfg.SectionID);
fprintf('PHASE_SEMANTICS=%s\n', cfg.PhaseSemantics);
fprintf('LB=%s\n', mat2str(LB));
fprintf('UB=%s\n', mat2str(UB));
fprintf('POPULATION_SIZE=6\nMAX_FES=12\nRANDOM_SEED=12\n');
fprintf('INITIAL_POPULATION=%s\nPROJECTION=round\nVECTORIZED=false\n', mat2str(initialPopulation));
fprintf('SIMULATION_SECONDS=%g\nINFLOW=%s\nTURN_WEIGHTS=%s\n', ...
    cfg.SimulationSeconds, mat2str(cfg.Inflow), mat2str(cfg.TurnWeights));
fprintf('MOTORCYCLE_SHARE=%g\nPLAYBACK_SPEED=%g\nSHOW_PATHS=%d\nCAR_FOLLOWING_MODEL=%s\n', ...
    cfg.MotorcycleShare, cfg.PlaybackSpeed, cfg.ShowPaths, cfg.CarFollowingModel);
fprintf('COST_NAME=%s\nCOST_DEFINITION=%s\n', cfg.CostName, cfg.CostDefinition);
fprintf('MAX_SIMULATOR_CALLS=12\n');
fprintf('OTL_PHASE_MAPPING=none; candidate uses Section_001 phase semantics\n');

objectiveCalls = 0;
simulatorCalls = 0;
simulatorCallsCompleted = 0;
evalRecords = p3r_empty_records();
simulatorAttemptedByEval = false(1, 12);
simulatorCompletedByEval = false(1, 12);
options = struct();
options.PopulationSize = 6;
options.MaxFEs = 12;
options.RandomSeed = 12;
options.InitialPopulation = initialPopulation;
options.ProjectionFcn = @(X) round(X);
options.Vectorized = false;
options.Display = false;
assert(~isfield(options, 'MaxIterations'), 'P3:MaxIterationsOverride', ...
    'MaxIterations must be absent so MaxFEs controls the run.');
fprintf('MAX_ITERATIONS_FIELD=absent\n');

optimizerError = [];
bestX = [];
bestCost = NaN;
convergence = [];
info = struct();
try
    [bestX, bestCost, convergence, info] = CPO_DE_Optimizer(@objectiveFcn, LB, UB, options);
catch ME
    optimizerError = ME;
end

clear outerCleanup;
outerPathRestored = isequal(path, originalPath);
outerRngRestored = isequaln(rng, originalRng);
outerFigures = findall(groot, 'Type', 'figure');
outerFiguresPreserved = numel(outerFigures) == numel(originalFigures) && ...
    all(ismember(outerFigures, originalFigures));

recordTable = table();
candidateMatrix = zeros(0, 4);
recordedCosts = zeros(0, 1);
allRecordsPassed = false;
if ~isempty(evalRecords)
    recordTable = struct2table(evalRecords);
    candidateMatrix = [recordTable.Phase1, recordTable.Phase2, ...
        recordTable.Phase3, recordTable.Phase4];
    recordedCosts = recordTable.Cost;
    allRecordsPassed = all(strcmp(string(recordTable.Status), 'PASS'));
end
uniqueCandidateCount = size(unique(candidateMatrix, 'rows'), 1);
initialEvaluated = any(all(candidateMatrix == initialPopulation, 2));
bestWasEvaluated = false;
if ~isempty(bestX) && isfinite(bestCost) && ~isempty(candidateMatrix)
    bestRow = all(candidateMatrix == reshape(bestX, 1, 4), 2) & ...
        abs(recordedCosts - bestCost) <= 1e-9;
    bestWasEvaluated = any(bestRow);
end
fEsReported = NaN;
if isstruct(info) && isfield(info, 'FEs'), fEsReported = info.FEs; end
feCountMatches = isfinite(fEsReported) && fEsReported == objectiveCalls;
simCallsMatch = simulatorCalls == objectiveCalls && ...
    simulatorCallsCompleted == simulatorCalls;
fEsWithinLimit = isfinite(fEsReported) && fEsReported <= 12 && objectiveCalls <= 12;
costsVary = numel(unique(recordedCosts(isfinite(recordedCosts)))) > 1;
searchReturned = isempty(optimizerError) && ~isempty(bestX) && isfinite(bestCost);
checks = struct();
checks.SearchReturned = searchReturned;
checks.FEsWithin12 = fEsWithinLimit;
checks.FEsMatchObjectiveCalls = feCountMatches;
checks.SimulatorCallsMatchObjectiveCalls = simCallsMatch;
checks.InitialCandidateWasEvaluated = initialEvaluated;
checks.BestCandidateWasActuallyEvaluated = bestWasEvaluated;
checks.AtLeastTwoDistinctCandidates = uniqueCandidateCount >= 2;
checks.AllEvaluationsPassed = allRecordsPassed;
checks.OuterPathRestored = outerPathRestored;
checks.OuterRngRestored = outerRngRestored;
checks.OuterFiguresPreserved = outerFiguresPreserved;

initialCost = NaN;
if initialEvaluated
    initialRows = all(candidateMatrix == initialPopulation, 2);
    initialCost = recordedCosts(find(initialRows, 1, 'first'));
end
summary = struct();
summary.ExperimentID = experimentId;
summary.SectionID = cfg.SectionID;
summary.Status = 'OPTIMIZER_ERROR';
if searchReturned, summary.Status = 'COMPLETED'; end
summary.Config = cfg;
summary.Options = struct('PopulationSize', 6, 'MaxFEs', 12, ...
    'RandomSeed', 12, 'InitialPopulation', initialPopulation, ...
    'ProjectionFcn', 'round', 'Vectorized', false, 'MaxIterations', 'absent');
summary.ObjectiveCalls = objectiveCalls;
summary.SimulatorCallsAttempted = simulatorCalls;
summary.SimulatorCallsCompleted = simulatorCallsCompleted;
summary.Info = info;
summary.FEs = fEsReported;
summary.InitialCost = initialCost;
summary.BestCandidate = bestX;
summary.BestCost = bestCost;
summary.Convergence = convergence;
summary.DistinctCandidateCount = uniqueCandidateCount;
summary.CostsVary = costsVary;
summary.Checks = checks;
summary.Records = evalRecords;
summary.OuterPathRestored = outerPathRestored;
summary.OuterRngRestored = outerRngRestored;
summary.OuterFiguresPreserved = outerFiguresPreserved;
summary.OptimizerErrorIdentifier = '';
summary.OptimizerErrorMessage = '';
if ~isempty(optimizerError)
    summary.OptimizerErrorIdentifier = optimizerError.identifier;
    summary.OptimizerErrorMessage = optimizerError.message;
end
save(summaryMat, 'summary');
fprintf('SEARCH_RETURNED=%d\nFES_REPORTED=%g\nOBJECTIVE_CALLS=%d\n', ...
    searchReturned, fEsReported, objectiveCalls);
fprintf('SIMULATOR_CALLS_ATTEMPTED=%d\nSIMULATOR_CALLS_COMPLETED=%d\n', ...
    simulatorCalls, simulatorCallsCompleted);
fprintf('INITIAL_EVALUATED=%d\nINITIAL_COST=%g\n', initialEvaluated, initialCost);
fprintf('BEST_CANDIDATE=%s\nBEST_COST=%g\n', mat2str(bestX), bestCost);
fprintf('DISTINCT_CANDIDATES=%d\nCOSTS_VARY=%d\n', uniqueCandidateCount, costsVary);
fprintf('CONVERGENCE=%s\n', mat2str(convergence));
fprintf('OUTER_PATH_RESTORED=%d\nOUTER_RNG_RESTORED=%d\nOUTER_FIGURES_PRESERVED=%d\n', ...
    outerPathRestored, outerRngRestored, outerFiguresPreserved);
disp(checks);
if ~isempty(optimizerError)
    fprintf('OPTIMIZER_ERROR_IDENTIFIER=%s\nOPTIMIZER_ERROR_MESSAGE=%s\n', ...
        optimizerError.identifier, optimizerError.message);
    rethrow(optimizerError);
end
criticalChecks = fEsWithinLimit && feCountMatches && simCallsMatch && ...
    initialEvaluated && bestWasEvaluated && uniqueCandidateCount >= 2 && ...
    allRecordsPassed && outerPathRestored && outerRngRestored && outerFiguresPreserved;
fprintf('P3_CRITICAL_ACCEPTANCE=%d\n', criticalChecks);
if ~criticalChecks
    error('P3:AcceptanceFailure', 'One or more P-3 critical checks failed; see saved records and log.');
end

    function value = objectiveFcn(x)
        objectiveCalls = objectiveCalls + 1;
        evalNumber = objectiveCalls;
        candidate = NaN(1, 4);
        if isnumeric(x) && isvector(x) && numel(x) == 4
            candidate = double(x(:)');
        end
        evalPath = path;
        evalRng = rng;
        evalFigures = findall(groot, 'Type', 'figure');
        evalCleanup = onCleanup(@() restoreEvaluationEnvironment(evalPath, evalRng, evalFigures));
        started = tic;
        cost = NaN;
        result = struct();
        status = 'ERROR';
        errId = '';
        errMsg = '';
        simulatorAttempted = false;
        simulatorCompleted = false;
        caught = [];
        try
            validateattributes(x, {'numeric'}, {'vector', 'numel', 4, 'real', 'finite'});
            candidate = double(x(:)');
            assert(all(candidate >= LB & candidate <= UB), ...
                'P3:CandidateOutOfBounds', 'Candidate is outside the approved bounds.');
            assert(all(candidate == round(candidate)), ...
                'P3:NonIntegerCandidate', 'Candidate phase durations must be integers.');
            [cost, result] = section001_evaluate(candidate, cfg, @() markSimulatorCall(evalNumber), @() markSimulatorComplete(evalNumber));


            validateattributes(cost, {'numeric'}, {'scalar', 'real', 'finite', 'nonnegative'});
            status = 'PASS';
        catch ME
            caught = ME;
            errId = ME.identifier;
            errMsg = ME.message;
        end
        simulatorAttempted = simulatorAttemptedByEval(evalNumber);
        simulatorCompleted = simulatorCompletedByEval(evalNumber);
        clear evalCleanup;
        pathOk = isequal(path, evalPath);
        rngOk = isequaln(rng, evalRng);
        figuresNow = findall(groot, 'Type', 'figure');
        figsOk = numel(figuresNow) == numel(evalFigures) && ...
            all(ismember(figuresNow, evalFigures));
        if ~(pathOk && rngOk && figsOk) && isempty(caught)
            caught = MException('P3:EnvironmentRestoreFailure', ...
                'Per-evaluation path, RNG, or figure state was not restored.');
            errId = caught.identifier;
            errMsg = caught.message;
            status = 'ERROR_ENVIRONMENT_RESTORE';
        end
        waits = NaN(1, 4);
        if isstruct(result) && isfield(result, 'waitingByApproach') && numel(result.waitingByApproach) == 4
            waits = reshape(double(result.waitingByApproach), 1, 4);
        end
        rec = struct('Evaluation', evalNumber, ...
            'InputVector', string(mat2str(x)), ...
            'Phase1', candidate(1), 'Phase2', candidate(2), ...
            'Phase3', candidate(3), 'Phase4', candidate(4), ...
            'CostName', string(cfg.CostName), 'Cost', double(cost), ...
            'WaitingW', waits(1), 'WaitingE', waits(2), ...
            'WaitingN', waits(3), 'WaitingS', waits(4), ...
            'TwoStageWaitSeconds', numericResultField(result, 'twoStageWaitSeconds'), ...
            'CompletedCars', numericResultField(result, 'completedCars'), ...
            'CompletedMotorcycles', numericResultField(result, 'completedMotorcycles'), ...
            'TwoStageCompleted', numericResultField(result, 'twoStageCompleted'), ...
            'ArrivalsScheduled', numericResultField(result, 'arrivalsScheduled'), ...
            'ArrivalsSpawned', numericResultField(result, 'arrivalsSpawned'), ...
            'RemainingActive', numericResultField(result, 'remainingActive'), ...
            'PhaseLogRows', phaseLogRows(result), ...
            'SimulatorCallAttempted', simulatorAttempted, ...
            'SimulatorCallCompleted', simulatorCompleted, ...
            'EvaluationWallSeconds', toc(started), ...
            'Status', string(status), 'ErrorIdentifier', string(errId), ...
            'ErrorMessage', string(errMsg), ...
            'PathRestored', pathOk, 'RngRestored', rngOk, 'FiguresPreserved', figsOk);
        evalRecords = p3r_append_record(evalRecords, rec);
        saveRecords();
        fprintf('CANDIDATE_EVAL=%d\nPHASES=%s\nCOST_NAME=%s\nCOST=%.9f\nSTATUS=%s\n', ...
            evalNumber, mat2str(candidate), cfg.CostName, cost, status);
        fprintf('SIMULATOR_CALL_ATTEMPTED=%d\nSIMULATOR_CALL_COMPLETED=%d\n', ...
            simulatorAttempted, simulatorCompleted);
        fprintf('EVAL_PATH_RESTORED=%d\nEVAL_RNG_RESTORED=%d\nEVAL_FIGURES_PRESERVED=%d\n', ...
            pathOk, rngOk, figsOk);
        if ~isempty(caught), rethrow(caught); end
        value = cost;
    end

    function markSimulatorCall(evalIndex)
        simulatorCalls = simulatorCalls + 1;
        simulatorAttemptedByEval(evalIndex) = true;
        fprintf('REAL_SIMULATOR_CALL_BEGIN=%d\n', simulatorCalls);
    end

    function markSimulatorComplete(evalIndex)
        simulatorCallsCompleted = simulatorCallsCompleted + 1;
        simulatorCompletedByEval(evalIndex) = true;
        fprintf('REAL_SIMULATOR_CALL_COMPLETE=%d\n', simulatorCallsCompleted);
    end

    function saveRecords()
        if isempty(evalRecords), return; end
        recordTableNow = struct2table(evalRecords);
        writetable(recordTableNow, candidateCsv);
        snapshot = struct('ExperimentID', experimentId, ...
            'Config', cfg, 'LB', LB, 'UB', UB, ...
            'ObjectiveCalls', objectiveCalls, ...
            'SimulatorCallsAttempted', simulatorCalls, ...
            'SimulatorCallsCompleted', simulatorCallsCompleted, ...
            'Records', evalRecords);
        save(candidateMat, 'snapshot');
    end

    function restoreEvaluationEnvironment(pathValue, rngValue, figureSet)
        closeNewFigures(figureSet);
        path(pathValue);
        rng(rngValue);
    end

    function restoreOuterEnvironment()
        closeNewFigures(originalFigures);
        path(originalPath);
        rng(originalRng);
    end
end

function closeNewFigures(originalFigures)
figuresNow = findall(groot, 'Type', 'figure');
for k = 1:numel(figuresNow)
    if ~any(figuresNow(k) == originalFigures)
        try
            close(figuresNow(k));
        catch
        end
    end
end
end

function value = numericResultField(result, fieldName)
value = NaN;
if isstruct(result) && isfield(result, fieldName) && ...
        isnumeric(result.(fieldName)) && isscalar(result.(fieldName))
    value = double(result.(fieldName));
end
end

function count = phaseLogRows(result)
count = NaN;
if isstruct(result) && isfield(result, 'phaseLog') && isnumeric(result.phaseLog)
    count = size(result.phaseLog, 1);
end
end
