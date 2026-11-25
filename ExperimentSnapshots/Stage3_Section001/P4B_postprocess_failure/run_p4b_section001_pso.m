function run_p4b_section001_pso()
runDir = fileparts(mfilename('fullpath'));
p1Root = ['C:' char(92) 'Users' char(92) 'User' char(92) 'Documents' char(92) 'MATLAB' char(92) 'OpenTrafficLab_P1_Isolated_20261123'];
simCoreFolder = fullfile(p1Root, '02_模擬核心');
visualFolder = fullfile(p1Root, '03_道路與視覺化');
mapFile = fullfile(p1Root, '04_道路資料', 'intersectionMap_v3_twoStage_v4.mat');
expectedPref = fullfile(runDir, 'MATLAB_PREFDIR_P4B');
assert(strcmpi(strtrim(getenv('MATLAB_PREFDIR')), strtrim(expectedPref)), ...
    'P4B:UnexpectedPrefEnvironment', 'MATLAB_PREFDIR is not isolated under P-4B.');
assert(strcmpi(strtrim(prefdir), strtrim(expectedPref)), ...
    'P4B:UnexpectedPrefDir', 'MATLAB is not using the P-4B preference folder.');
assert(strcmp(version('-release'), '2026a'), 'P4B:WrongRelease', ...
    'Expected MATLAB R2026a, got %s.', version('-release'));
assert(isfile(mapFile), 'P4B:MissingMap', 'Pinned Section_001 map data is missing.');

originalPath = path;
originalRng = rng;
originalFigures = findall(groot, 'Type', 'figure');
outerCleanup = onCleanup(@() p4b_restore_environment(originalPath, originalRng, originalFigures));

addpath(runDir, p1Root, simCoreFolder, visualFolder, '-begin');
expectedSim = fullfile(simCoreFolder, 'runWuProjectV2Simulation.m');
expectedRoot = fullfile(p1Root, 'getWuProjectRoot.m');
expectedShow = fullfile(visualFolder, 'showRoadV4.m');
expectedLights = fullfile(visualFolder, 'setRoadLightsV4.m');
expectedPose = fullfile(visualFolder, 'roadPoseV4.m');
expectedDraw = fullfile(visualFolder, 'drawRoadVehicleV4.m');
pswPath = which('particleswarm');
assert(~isempty(pswPath), 'P4B:ParticleswarmUnavailable', 'particleswarm is unavailable.');
assert(strcmpi(which('runWuProjectV2Simulation'), expectedSim), ...
    'P4B:SimulatorPathMismatch', 'Simulator did not resolve to the pinned P-1 source.');
assert(strcmpi(which('getWuProjectRoot'), expectedRoot), ...
    'P4B:RootPathMismatch', 'Root helper resolved unexpectedly.');
assert(strcmpi(which('showRoadV4'), expectedShow), ...
    'P4B:GraphicsPathMismatch', 'Road drawing function resolved unexpectedly.');
assert(strcmpi(which('setRoadLightsV4'), expectedLights), ...
    'P4B:SignalPathMismatch', 'Signal drawing function resolved unexpectedly.');
assert(strcmpi(which('roadPoseV4'), expectedPose), ...
    'P4B:RoadPosePathMismatch', 'Road pose function resolved unexpectedly.');
assert(strcmpi(which('drawRoadVehicleV4'), expectedDraw), ...
    'P4B:VehicleDrawPathMismatch', 'Vehicle drawing function resolved unexpectedly.');
fprintf('MATLAB_VERSION=%s\nMATLAB_RELEASE=%s\n', version, version('-release'));
fprintf('PARTICLESWARM_PATH=%s\nSECTION001_SIMULATOR_PATH=%s\n', pswPath, which('runWuProjectV2Simulation'));
fprintf('SECTION001_ROOT_HELPER=%s\nGRAPHICS_PREFLIGHT=', which('getWuProjectRoot'));
probe = figure('Visible', 'off', 'Name', 'P4B graphics preflight');
probeAx = axes('Parent', probe);
plot(probeAx, 0:1, [0 1]);
drawnow;
close(probe);
fprintf('PASS\n');

sectionID = 'Section_001';
phaseSemantics = '[EW_through, EW_protected_left, NS_through, NS_protected_left]';
costName = 'Section001_AccumulatedStoppedSeconds';
costDefinition = 'result.totalWaitSeconds; accumulated stopped seconds in the simulator; no START_HERE2 virtual-queue penalty';
LB = [10 10 10 10];
UB = [15 15 15 15];
initialSwarm = [15 15 15 15];
nvars = 4;
maxSimulatorCalls = 12;
cfg = struct('LB', LB, 'UB', UB, 'SimulationSeconds', 78, ...
    'Inflow', [300 300 300 300], 'TurnWeights', [20 60 20], ...
    'MotorcycleShare', 0.35, 'PlaybackSpeed', 0, ...
    'ShowPaths', false, 'CarFollowingModel', 'Gipps');

candidateCsv = fullfile(runDir, 'p4b_candidates.csv');
candidateMat = fullfile(runDir, 'p4b_candidates.mat');
summaryMat = fullfile(runDir, 'p4b_summary.mat');
convergenceCsv = fullfile(runDir, 'p4b_convergence.csv');
assert(~isfile(candidateCsv) && ~isfile(candidateMat) && ...
    ~isfile(summaryMat) && ~isfile(convergenceCsv), ...
    'P4B:RefuseOverwrite', 'Refusing to overwrite any P-4B result file.');

objectiveCalls = 0;
simulatorCallsAttempted = 0;
simulatorCallsCompleted = 0;
objectiveCostReturns = 0;
activeEvalId = 0;
evalRecords = p4b_empty_records();
convergence = zeros(0, 3);
solverReturned = false;
bestRawX = [];
bestCost = NaN;
exitFlag = NaN;
output = struct('funccount', NaN, 'iterations', NaN, 'message', '');
optimizerErrorIdentifier = '';
optimizerErrorMessage = '';
rng(12, 'twister');
options = optimoptions('particleswarm', ...
    'SwarmSize', 6, 'MaxIterations', 1, ...
    'InitialSwarmMatrix', initialSwarm, ...
    'UseParallel', false, 'UseVectorized', false, ...
    'HybridFcn', [], 'OutputFcn', @psoOutputFcn, 'Display', 'off');
fprintf('SECTION_ID=%s\nPHASE_SEMANTICS=%s\n', sectionID, phaseSemantics);
fprintf('COST_NAME=%s\nCOST_DEFINITION=%s\n', costName, costDefinition);
fprintf('LB=%s\nUB=%s\n', mat2str(LB), mat2str(UB));
fprintf('OPTIONS_SWARMSIZE=%d\nOPTIONS_MAXITERATIONS=%d\n', options.SwarmSize, options.MaxIterations);
fprintf('OPTIONS_INITIAL_SWARM=%s\n', mat2str(options.InitialSwarmMatrix));
fprintf('OPTIONS_USEPARALLEL=%d\nOPTIONS_USEVECTORIZED=%d\nOPTIONS_HYBRID_EMPTY=%d\n', ...
    options.UseParallel, options.UseVectorized, isempty(options.HybridFcn));
fprintf('SIMULATION_SECONDS=%g\nINFLOW=%s\nTURN_WEIGHTS=%s\n', ...
    cfg.SimulationSeconds, mat2str(cfg.Inflow), mat2str(cfg.TurnWeights));
fprintf('MOTORCYCLE_SHARE=%g\nPLAYBACK_SPEED=%g\nSHOW_PATHS=%d\nCAR_FOLLOWING_MODEL=%s\n', ...
    cfg.MotorcycleShare, cfg.PlaybackSpeed, cfg.ShowPaths, cfg.CarFollowingModel);
fprintf('MAX_REAL_SIMULATOR_CALLS=%d\nINITIAL_SWARM_FIRST_ROW=%s\n', ...
    maxSimulatorCalls, mat2str(initialSwarm));

try
    [bestRawX, bestCost, exitFlag, output] = particleswarm(@objectiveFcn, nvars, LB, UB, options);
    solverReturned = true;
catch ME
    optimizerErrorIdentifier = ME.identifier;
    optimizerErrorMessage = ME.message;
end

if ~isempty(evalRecords)
    saveCandidateRecords();
end
outputFEs = NaN;
if isstruct(output) && isfield(output, 'funccount')
    outputFEs = output.funccount;
end
iterations = NaN;
if isstruct(output) && isfield(output, 'iterations')
    iterations = output.iterations;
end
rawMatrix = zeros(0, 4);
effectiveMatrix = zeros(0, 4);
recordedCosts = zeros(0, 1);
validRows = false(0, 1);
allEvaluationsPassed = false;
initialEvaluated = false;
initialWasFirst = false;
initialCost = NaN;
distinctEffective = 0;
duplicateEffectiveRows = 0;
bestEffectiveX = [];
bestRawWasEvaluated = false;
bestEffectiveWasEvaluated = false;
if ~isempty(evalRecords)
    rawMatrix = [[evalRecords.Raw1]' [evalRecords.Raw2]' [evalRecords.Raw3]' [evalRecords.Raw4]'];
    effectiveMatrix = [[evalRecords.Effective1]' [evalRecords.Effective2]' ...
        [evalRecords.Effective3]' [evalRecords.Effective4]'];
    recordedCosts = [evalRecords.Cost]';
    validRows = arrayfun(@(r) r.SimulatorCallCompleted && r.CostReturned && ...
        r.Status == "PASS" && all(isfinite([r.Effective1 r.Effective2 r.Effective3 r.Effective4])), evalRecords)';
    allEvaluationsPassed = all(string({evalRecords.Status}) == "PASS");
    if any(validRows)
        distinctEffective = size(unique(effectiveMatrix(validRows, :), 'rows'), 1);
        duplicateEffectiveRows = sum(validRows) - distinctEffective;
    end
    initialRows = all(abs(rawMatrix - initialSwarm) < 1e-12, 2) & validRows;
    initialEvaluated = any(initialRows);
    initialWasFirst = initialEvaluated && find(initialRows, 1, 'first') == 1;
    if initialEvaluated
        initialCost = recordedCosts(find(initialRows, 1, 'first'));
    end
    if ~isempty(bestRawX) && all(isfinite(bestRawX)) && isfinite(bestCost)
        bestEffectiveX = round(bestRawX);
        bestRawWasEvaluated = any(all(abs(rawMatrix - bestRawX) < 1e-12, 2) & ...
            abs(recordedCosts - bestCost) <= 1e-9 & validRows);
        bestEffectiveWasEvaluated = any(all(effectiveMatrix == bestEffectiveX, 2) & ...
            abs(recordedCosts - bestCost) <= 1e-9 & validRows);
    end
end

candidateCsvOk = false;
candidateMatOk = false;
if isfile(candidateCsv)
    candidateTableBack = readtable(candidateCsv, 'TextType', 'string');
    candidateCsvOk = height(candidateTableBack) == numel(evalRecords);
end
if isfile(candidateMat)
    candidateMatBack = load(candidateMat, 'snapshot');
    candidateMatOk = isfield(candidateMatBack, 'snapshot') && ...
        numel(candidateMatBack.snapshot.Records) == numel(evalRecords);
end
convergenceTable = table(convergence(:,1), convergence(:,2), convergence(:,3), ...
    'VariableNames', {'Iteration', 'BestCost', 'FunctionEvaluations'});
writetable(convergenceTable, convergenceCsv);
convergenceCsvOk = height(readtable(convergenceCsv)) == size(convergence, 1);
clear outerCleanup;
outerPathRestored = isequal(path, originalPath);
outerRngRestored = isequaln(rng, originalRng);
figuresAfter = findall(groot, 'Type', 'figure');
outerFiguresPreserved = numel(figuresAfter) == numel(originalFigures) && ...
    all(ismember(figuresAfter, originalFigures));
evaluationPathRestored = ~isempty(evalRecords) && all([evalRecords.PathRestored]);
evaluationRngRestored = ~isempty(evalRecords) && all([evalRecords.RngRestored]);
evaluationFiguresPreserved = ~isempty(evalRecords) && all([evalRecords.FiguresPreserved]);
simulatorCountsMatch = simulatorCallsAttempted == simulatorCallsCompleted && ...
    simulatorCallsCompleted == objectiveCostReturns;
acceptance = solverReturned && isfinite(outputFEs) && outputFEs == objectiveCalls && ...
    objectiveCalls <= maxSimulatorCalls && simulatorCallsAttempted <= maxSimulatorCalls && ...
    simulatorCallsAttempted == objectiveCalls && simulatorCountsMatch && ...
    initialEvaluated && initialWasFirst && distinctEffective >= 2 && ...
    bestRawWasEvaluated && bestEffectiveWasEvaluated && allEvaluationsPassed && ...
    candidateCsvOk && candidateMatOk && convergenceCsvOk && ~isempty(convergence) && ...
    outerPathRestored && outerRngRestored && outerFiguresPreserved && ...
    evaluationPathRestored && evaluationRngRestored && evaluationFiguresPreserved;

summary = struct();
summary.SectionID = sectionID;
summary.PhaseSemantics = phaseSemantics;
summary.CostName = costName;
summary.CostDefinition = costDefinition;
summary.MATLABVersion = version;
summary.MATLABRelease = version('-release');
summary.ParticleswarmPath = pswPath;
summary.SimulatorPath = which('runWuProjectV2Simulation');
summary.Options = struct('nvars', nvars, 'SwarmSize', 6, 'MaxIterations', 1, ...
    'RandomSeed', 12, 'InitialSwarmMatrix', initialSwarm, 'UseParallel', false, ...
    'UseVectorized', false, 'HybridFcn', [], 'LB', LB, 'UB', UB);
summary.Simulation = cfg;
summary.SolverReturned = solverReturned;
summary.ObjectiveCalls = objectiveCalls;
summary.SimulatorCallsAttempted = simulatorCallsAttempted;
summary.SimulatorCallsCompleted = simulatorCallsCompleted;
summary.ObjectiveCostReturns = objectiveCostReturns;
summary.OutputFunccount = outputFEs;
summary.OutputIterations = iterations;
summary.ExitFlag = exitFlag;
summary.BestRawX = bestRawX;
summary.BestEffectiveX = bestEffectiveX;
summary.BestCost = bestCost;
summary.InitialCost = initialCost;
summary.InitialEvaluated = initialEvaluated;
summary.InitialWasFirst = initialWasFirst;
summary.BestRawWasEvaluated = bestRawWasEvaluated;
summary.BestEffectiveWasEvaluated = bestEffectiveWasEvaluated;
summary.DistinctEffectiveCandidates = distinctEffective;
summary.DuplicateEffectiveRows = duplicateEffectiveRows;
summary.Convergence = convergence;
summary.CandidateCsvReadback = candidateCsvOk;
summary.CandidateMatReadback = candidateMatOk;
summary.ConvergenceCsvReadback = convergenceCsvOk;
summary.OuterPathRestored = outerPathRestored;
summary.OuterRngRestored = outerRngRestored;
summary.OuterFiguresPreserved = outerFiguresPreserved;
summary.EvaluationPathRestored = evaluationPathRestored;
summary.EvaluationRngRestored = evaluationRngRestored;
summary.EvaluationFiguresPreserved = evaluationFiguresPreserved;
summary.SimulatorCountsMatch = simulatorCountsMatch;
summary.AllEvaluationsPassed = allEvaluationsPassed;
summary.OptimizerErrorIdentifier = optimizerErrorIdentifier;
summary.OptimizerErrorMessage = optimizerErrorMessage;
summary.Acceptance = acceptance;
save(summaryMat, 'summary', '-v7');

fprintf('SOLVER_RETURNED=%d\nOUTPUT_FUNCCOUNT=%g\nOUTPUT_ITERATIONS=%g\n', ...
    solverReturned, outputFEs, iterations);
fprintf('OBJECTIVE_CALLS=%d\nSIMULATOR_CALLS_ATTEMPTED=%d\nSIMULATOR_CALLS_COMPLETED=%d\nCOST_RETURNS=%d\n', ...
    objectiveCalls, simulatorCallsAttempted, simulatorCallsCompleted, objectiveCostReturns);
fprintf('INITIAL_EVALUATED=%d\nINITIAL_WAS_FIRST=%d\nINITIAL_COST=%.9f\n', ...
    initialEvaluated, initialWasFirst, initialCost);
fprintf('DISTINCT_EFFECTIVE=%d\nDUPLICATE_EFFECTIVE_ROWS=%d\n', distinctEffective, duplicateEffectiveRows);
fprintf('BEST_RAW_X=%s\nBEST_EFFECTIVE_X=%s\nBEST_COST=%.9f\n', ...
    mat2str(bestRawX), mat2str(bestEffectiveX), bestCost);
fprintf('BEST_RAW_WAS_EVALUATED=%d\nBEST_EFFECTIVE_WAS_EVALUATED=%d\n', ...
    bestRawWasEvaluated, bestEffectiveWasEvaluated);
fprintf('CONVERGENCE=%s\n', mat2str(convergence));
fprintf('CANDIDATE_CSV_READBACK=%d\nCANDIDATE_MAT_READBACK=%d\nCONVERGENCE_CSV_READBACK=%d\n', ...
    candidateCsvOk, candidateMatOk, convergenceCsvOk);
fprintf('OUTER_PATH_RESTORED=%d\nOUTER_RNG_RESTORED=%d\nOUTER_FIGURES_PRESERVED=%d\n', ...
    outerPathRestored, outerRngRestored, outerFiguresPreserved);
fprintf('EVAL_PATH_RESTORED=%d\nEVAL_RNG_RESTORED=%d\nEVAL_FIGURES_PRESERVED=%d\n', ...
    evaluationPathRestored, evaluationRngRestored, evaluationFiguresPreserved);
fprintf('SIMULATOR_COUNTS_MATCH=%d\nP4B_CRITICAL_ACCEPTANCE=%d\n', simulatorCountsMatch, acceptance);
if ~isempty(optimizerErrorIdentifier)
    fprintf('OPTIMIZER_ERROR_IDENTIFIER=%s\nOPTIMIZER_ERROR_MESSAGE=%s\n', ...
        optimizerErrorIdentifier, optimizerErrorMessage);
end
if ~acceptance
    error('P4B:AcceptanceFailure', 'P-4B did not meet all real-integration acceptance checks.');
end

    function value = objectiveFcn(rawX)
        objectiveCalls = objectiveCalls + 1;
        evalId = objectiveCalls;
        rawRow = NaN(1, 4);
        if isnumeric(rawX) && isvector(rawX) && numel(rawX) == 4
            rawRow = double(rawX(:)');
        end
        effectiveX = NaN(1, 4);
        rec = p4b_make_record(evalId, rawRow, effectiveX);
        evalRecords = p4b_append_record(evalRecords, rec);
        evalPath = path;
        evalRng = rng;
        evalFigures = findall(groot, 'Type', 'figure');
        evalCleanup = onCleanup(@() p4b_restore_environment(evalPath, evalRng, evalFigures));
        started = tic;
        value = NaN;
        costReturnCountIncremented = false;
        try
            saveCandidateRecords();
            if objectiveCalls > maxSimulatorCalls
                error('P4B:ObjectiveCallLimit', 'Objective call limit exceeded; no simulator call was made.');
            end
            validateattributes(rawRow, {'numeric'}, {'vector', 'numel', 4, 'real', 'finite'});
            assert(all(rawRow >= LB & rawRow <= UB), ...
                'P4B:RawOutOfBounds', 'PSO rawX is outside the approved bounds.');
            effectiveX = round(rawRow);
            assert(all(effectiveX == round(effectiveX) & effectiveX >= LB & effectiveX <= UB), ...
                'P4B:EffectiveOutOfBounds', 'Rounded effectiveX is outside the approved integer bounds.');
            evalRecords(evalId).EffectiveX = string(mat2str(effectiveX));
            evalRecords(evalId).Effective1 = effectiveX(1);
            evalRecords(evalId).Effective2 = effectiveX(2);
            evalRecords(evalId).Effective3 = effectiveX(3);
            evalRecords(evalId).Effective4 = effectiveX(4);
            evalRecords(evalId).Status = "READY";
            saveCandidateRecords();
            if simulatorCallsAttempted >= maxSimulatorCalls
                error('P4B:SimulatorCallBudgetReached', 'Hard simulator-call cap reached before invocation.');
            end
            activeEvalId = evalId;
            [cost, result] = p4b_section001_evaluate(effectiveX, cfg, ...
                @beforeSimulatorCall, @afterSimulatorReturn);
            recordResultSummary(evalId, result);
            clear evalCleanup;
            pathOk = isequal(path, evalPath);
            rngOk = isequaln(rng, evalRng);
            figuresNow = findall(groot, 'Type', 'figure');
            figuresOk = numel(figuresNow) == numel(evalFigures) && all(ismember(figuresNow, evalFigures));
            evalRecords(evalId).Cost = double(cost);
            evalRecords(evalId).Status = "PASS";
            evalRecords(evalId).ErrorIdentifier = "";
            evalRecords(evalId).ErrorMessage = "";
            evalRecords(evalId).PathRestored = pathOk;
            evalRecords(evalId).RngRestored = rngOk;
            evalRecords(evalId).FiguresPreserved = figuresOk;
            evalRecords(evalId).ElapsedSeconds = toc(started);
            evalRecords(evalId).CostReturned = true;
            objectiveCostReturns = objectiveCostReturns + 1;
            costReturnCountIncremented = true;
            saveCandidateRecords();
            value = double(cost);
        catch ME
            if costReturnCountIncremented
                objectiveCostReturns = objectiveCostReturns - 1;
            end
            clear evalCleanup;
            pathOk = isequal(path, evalPath);
            rngOk = isequaln(rng, evalRng);
            figuresNow = findall(groot, 'Type', 'figure');
            figuresOk = numel(figuresNow) == numel(evalFigures) && all(ismember(figuresNow, evalFigures));
            evalRecords(evalId).Cost = NaN;
            evalRecords(evalId).Status = "ERROR";
            evalRecords(evalId).ErrorIdentifier = string(ME.identifier);
            evalRecords(evalId).ErrorMessage = string(ME.message);
            evalRecords(evalId).CostReturned = false;
            evalRecords(evalId).PathRestored = pathOk;
            evalRecords(evalId).RngRestored = rngOk;
            evalRecords(evalId).FiguresPreserved = figuresOk;
            evalRecords(evalId).ElapsedSeconds = toc(started);
            try
                saveCandidateRecords();
            catch
            end
            rethrow(ME);
        end
    end

    function stop = psoOutputFcn(optimValues, state)
        if strcmp(state, 'iter')
            convergence(end + 1, :) = [optimValues.iteration, optimValues.bestfval, optimValues.funccount];
        end
        stop = false;
    end

    function beforeSimulatorCall()
        if activeEvalId < 1 || activeEvalId > numel(evalRecords)
            error('P4B:MissingActiveEvaluation', 'Simulator call has no active objective record.');
        end
        if simulatorCallsAttempted >= maxSimulatorCalls
            error('P4B:SimulatorCallBudgetReached', 'Hard simulator-call cap reached before invocation.');
        end
        evalRecords(activeEvalId).SimulatorCallAttempted = true;
        evalRecords(activeEvalId).Status = "SIMULATOR_CALL_STARTED";
        simulatorCallsAttempted = simulatorCallsAttempted + 1;
        try
            saveCandidateRecords();
        catch ME
            simulatorCallsAttempted = simulatorCallsAttempted - 1;
            evalRecords(activeEvalId).SimulatorCallAttempted = false;
            rethrow(ME);
        end
        fprintf('REAL_SIMULATOR_CALL_BEGIN=%d\n', simulatorCallsAttempted);
    end

    function afterSimulatorReturn()
        simulatorCallsCompleted = simulatorCallsCompleted + 1;
        evalRecords(activeEvalId).SimulatorCallCompleted = true;
        fprintf('REAL_SIMULATOR_CALL_COMPLETE=%d\n', simulatorCallsCompleted);
        saveCandidateRecords();
    end

    function recordResultSummary(evalId, result)
        evalRecords(evalId).TotalWaitSeconds = double(result.totalWaitSeconds);
        evalRecords(evalId).WaitingByApproach = string(mat2str(result.waitingByApproach));
        evalRecords(evalId).TwoStageWaitSeconds = double(result.twoStageWaitSeconds);
        evalRecords(evalId).CompletedCars = double(result.completedCars);
        evalRecords(evalId).CompletedMotorcycles = double(result.completedMotorcycles);
        evalRecords(evalId).TwoStageCompleted = double(result.twoStageCompleted);
        evalRecords(evalId).PhaseLogRows = double(size(result.phaseLog, 1));
        evalRecords(evalId).ArrivalsScheduled = double(result.arrivalsScheduled);
        evalRecords(evalId).ArrivalsSpawned = double(result.arrivalsSpawned);
        evalRecords(evalId).RemainingActive = double(result.remainingActive);
    end

    function saveCandidateRecords()
        snapshot = struct('Records', evalRecords, ...
            'ObjectiveCalls', objectiveCalls, ...
            'SimulatorCallsAttempted', simulatorCallsAttempted, ...
            'SimulatorCallsCompleted', simulatorCallsCompleted, ...
            'ObjectiveCostReturns', objectiveCostReturns);
        save(candidateMat, 'snapshot', '-v7');
        if ~isempty(evalRecords)
            recordTable = struct2table(evalRecords);
            writetable(recordTable, candidateCsv);
        end
    end
end

function rec = p4b_make_record(evalId, rawX, effectiveX)
rec = struct('EvalId', double(evalId), ...
    'RawX', string(mat2str(rawX)), ...
    'Raw1', double(rawX(1)), 'Raw2', double(rawX(2)), ...
    'Raw3', double(rawX(3)), 'Raw4', double(rawX(4)), ...
    'EffectiveX', string(mat2str(effectiveX)), ...
    'Effective1', double(effectiveX(1)), 'Effective2', double(effectiveX(2)), ...
    'Effective3', double(effectiveX(3)), 'Effective4', double(effectiveX(4)), ...
    'CostName', "Section001_AccumulatedStoppedSeconds", ...
    'Cost', NaN, 'Status', "STARTED", ...
    'ErrorIdentifier', "", 'ErrorMessage', "", 'CostReturned', false, ...
    'SimulatorCallAttempted', false, 'SimulatorCallCompleted', false, ...
    'TotalWaitSeconds', NaN, 'WaitingByApproach', "", 'TwoStageWaitSeconds', NaN, ...
    'CompletedCars', NaN, 'CompletedMotorcycles', NaN, 'TwoStageCompleted', NaN, ...
    'PhaseLogRows', NaN, 'ArrivalsScheduled', NaN, 'ArrivalsSpawned', NaN, ...
    'RemainingActive', NaN, 'PathRestored', false, 'RngRestored', false, ...
    'FiguresPreserved', false, 'ElapsedSeconds', NaN);
end

function p4b_restore_environment(pathValue, rngValue, figureSet)
p4b_close_new_figures(figureSet);
path(pathValue);
rng(rngValue);
end

function p4b_close_new_figures(originalFigures)
figuresNow = findall(groot, 'Type', 'figure');
for k = 1:numel(figuresNow)
    f = figuresNow(k);
    if ~any(ismember(f, originalFigures)) && isgraphics(f)
        close(f);
    end
end
end