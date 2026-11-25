function p4a_validate()
runDir = fileparts(mfilename('fullpath'));
pref = getenv('MATLAB_PREFDIR');
assert(~isempty(pref) && startsWith(pref, runDir, 'IgnoreCase', true), ...
    'P4A:UnexpectedPrefDir', 'MATLAB_PREFDIR must be under the isolated P-4A directory.');
assert(strcmp(version('-release'), '2026a'), 'P4A:WrongRelease', ...
    'Expected MATLAB R2026a, got %s.', version('-release'));
originalPath = path;
originalRng = rng;
originalFigures = findall(groot, 'Type', 'figure');
outerCleanup = onCleanup(@() p4a_restore_environment(originalPath, originalRng, originalFigures));
pswPath = which('particleswarm');
assert(~isempty(pswPath), 'P4A:ParticleswarmUnavailable', ...
    'particleswarm is not resolvable in this MATLAB session.');
fprintf('MATLAB_VERSION=%s\nMATLAB_RELEASE=%s\nPARTICLESWARM_PATH=%s\n', version, version('-release'), pswPath);
fprintf('SECTION_ID=Section_001\nCOST_NAME=P4A_FixtureOnly\nREAL_SIMULATOR_CALLS=0\n');
LB = [10 10 10 10];
UB = [15 15 15 15];
initialSwarm = [15 15 15 15];
nvars = 4;
maxCalls = 12;
objectiveCalls = 0;
fixtureCalls = 0;
objectiveReturns = 0;
simulatorCalls = 0;
evalRecords = p4a_empty_records();
convergence = zeros(0, 3);
optimizerErrorId = '';
optimizerErrorMessage = '';
bestRawX = [];
bestCost = NaN;
exitFlag = NaN;
output = struct('funccount', NaN, 'iterations', NaN, 'message', '');
candidateCsv = fullfile(runDir, 'p4a_candidates.csv');
candidateMat = fullfile(runDir, 'p4a_candidates.mat');
options = optimoptions('particleswarm', ...
    'SwarmSize', 6, 'MaxIterations', 1, ...
    'InitialSwarmMatrix', initialSwarm, ...
    'UseParallel', false, 'UseVectorized', false, ...
    'HybridFcn', [], 'OutputFcn', @psoOutputFcn, 'Display', 'off');
fprintf('OPTIONS_SWARMSIZE=%d\nOPTIONS_MAXITERATIONS=%d\nOPTIONS_INITIAL_SWARM=%s\n', ...
    options.SwarmSize, options.MaxIterations, mat2str(options.InitialSwarmMatrix));
fprintf('OPTIONS_USEPARALLEL=%d\nOPTIONS_USEVECTORIZED=%d\nOPTIONS_HYBRID_EMPTY=%d\n', ...
    options.UseParallel, options.UseVectorized, isempty(options.HybridFcn));
rng(12, 'twister');
solverReturned = false;
try
    [bestRawX, bestCost, exitFlag, output] = particleswarm(@objectiveFcn, nvars, LB, UB, options);
    solverReturned = true;
catch ME
    optimizerErrorId = ME.identifier;
    optimizerErrorMessage = ME.message;
end
if ~isempty(evalRecords), saveCandidateRecords(); end
outputFEs = NaN;
if isstruct(output) && isfield(output, 'funccount'), outputFEs = output.funccount; end
rawMatrix = zeros(0,4);
effectiveMatrix = zeros(0,4);
recordedCosts = zeros(0,1);
allPass = false;
if ~isempty(evalRecords)
    rawMatrix = [[evalRecords.Raw1]' [evalRecords.Raw2]' [evalRecords.Raw3]' [evalRecords.Raw4]'];
    effectiveMatrix = [[evalRecords.Effective1]' [evalRecords.Effective2]' ...
        [evalRecords.Effective3]' [evalRecords.Effective4]'];
    recordedCosts = [evalRecords.Cost]';
    allPass = all(string({evalRecords.Status}) == "PASS");
end
initialSeen = ~isempty(rawMatrix) && any(all(abs(rawMatrix - initialSwarm) < 1e-12, 2));
distinctRaw = size(unique(rawMatrix, 'rows'), 1);
distinctEffective = size(unique(effectiveMatrix, 'rows'), 1);
bestRecorded = false;
bestEffective = [];
if ~isempty(bestRawX) && all(isfinite(bestRawX)) && isfinite(bestCost)
    bestEffective = round(bestRawX);
    bestRecorded = any(all(effectiveMatrix == bestEffective, 2) & ...
        abs(recordedCosts - bestCost) <= 1e-9);
end
candidateCsv = fullfile(runDir, 'p4a_candidates.csv');
candidateMat = fullfile(runDir, 'p4a_candidates.mat');
candidateCsvOk = false;
candidateMatOk = false;
if isfile(candidateCsv)
    candidateTable = readtable(candidateCsv, 'TextType', 'string');
    candidateCsvOk = height(candidateTable) == objectiveCalls;
end
if isfile(candidateMat)
    loadedCandidates = load(candidateMat, 'snapshot');
    candidateMatOk = isfield(loadedCandidates, 'snapshot') && ...
        numel(loadedCandidates.snapshot.Records) == objectiveCalls;
end
recordFixtureOk = runRecordFixtureValidation();
clear outerCleanup;
outerPathRestored = isequal(path, originalPath);
outerRngRestored = isequaln(rng, originalRng);
figuresAfter = findall(groot, 'Type', 'figure');
outerFiguresPreserved = numel(figuresAfter) == numel(originalFigures) && ...
    all(ismember(figuresAfter, originalFigures));
evalPathOk = isempty(evalRecords) || all([evalRecords.PathRestored]);
evalRngOk = isempty(evalRecords) || all([evalRecords.RngRestored]);
evalFiguresOk = isempty(evalRecords) || all([evalRecords.FiguresPreserved]);
acceptance = solverReturned && isfinite(outputFEs) && outputFEs == objectiveCalls && ...
    objectiveReturns == objectiveCalls && objectiveCalls <= maxCalls && ...
    fixtureCalls <= maxCalls && simulatorCalls == 0 && initialSeen && ...
    distinctEffective >= 2 && bestRecorded && allPass && candidateCsvOk && ...
    candidateMatOk && recordFixtureOk && outerPathRestored && outerRngRestored && ...
    outerFiguresPreserved && evalPathOk && evalRngOk && evalFiguresOk;
summary = struct('SectionID', 'Section_001', 'CostName', 'P4A_FixtureOnly', ...
    'LB', LB, 'UB', UB, 'Options', struct('SwarmSize', 6, 'MaxIterations', 1, ...
    'InitialSwarmMatrix', initialSwarm, 'UseParallel', false, ...
    'UseVectorized', false, 'HybridFcn', [], 'RandomSeed', 12), ...
    'SolverReturned', solverReturned, 'ObjectiveCalls', objectiveCalls, ...
    'FixtureCalls', fixtureCalls, 'ObjectiveReturns', objectiveReturns, ...
    'SimulatorCalls', simulatorCalls, 'FEs', outputFEs, ...
    'BestRawX', bestRawX, 'BestEffectiveX', bestEffective, ...
    'BestFixtureCost', bestCost, 'ExitFlag', exitFlag, ...
    'Convergence', convergence, 'DistinctRawCandidates', distinctRaw, ...
    'DistinctEffectiveCandidates', distinctEffective, ...
    'InitialCandidateSeen', initialSeen, 'BestWasEvaluated', bestRecorded, ...
    'AllEvaluationsPassed', allPass, 'CandidateCsvReadback', candidateCsvOk, ...
    'CandidateMatReadback', candidateMatOk, 'RecordFixturePassed', recordFixtureOk, ...
    'OuterPathRestored', outerPathRestored, 'OuterRngRestored', outerRngRestored, ...
    'OuterFiguresPreserved', outerFiguresPreserved, ...
    'EvaluationPathRestored', evalPathOk, 'EvaluationRngRestored', evalRngOk, ...
    'EvaluationFiguresPreserved', evalFiguresOk, ...
    'OptimizerErrorIdentifier', optimizerErrorId, ...
    'OptimizerErrorMessage', optimizerErrorMessage, 'Acceptance', acceptance);
save(fullfile(runDir, 'p4a_summary.mat'), 'summary');
fprintf('SOLVER_RETURNED=%d\nOUTPUT_FUNCCOUNT=%g\nOBJECTIVE_CALLS=%d\nFIXTURE_CALLS=%d\nOBJECTIVE_RETURNS=%d\n', ...
    solverReturned, outputFEs, objectiveCalls, fixtureCalls, objectiveReturns);
fprintf('SIMULATOR_CALLS=%d\nINITIAL_CANDIDATE_SEEN=%d\nDISTINCT_RAW=%d\nDISTINCT_EFFECTIVE=%d\n', ...
    simulatorCalls, initialSeen, distinctRaw, distinctEffective);
fprintf('BEST_RAW_X=%s\nBEST_EFFECTIVE_X=%s\nBEST_FIXTURE_COST=%g\nBEST_WAS_EVALUATED=%d\n', ...
    mat2str(bestRawX), mat2str(bestEffective), bestCost, bestRecorded);
fprintf('CANDIDATE_CSV_READBACK=%d\nCANDIDATE_MAT_READBACK=%d\nRECORD_FIXTURE=%d\n', ...
    candidateCsvOk, candidateMatOk, recordFixtureOk);
fprintf('OUTER_PATH_RESTORED=%d\nOUTER_RNG_RESTORED=%d\nOUTER_FIGURES_PRESERVED=%d\n', ...
    outerPathRestored, outerRngRestored, outerFiguresPreserved);
fprintf('EVAL_PATH_RESTORED=%d\nEVAL_RNG_RESTORED=%d\nEVAL_FIGURES_PRESERVED=%d\n', ...
    evalPathOk, evalRngOk, evalFiguresOk);
fprintf('P4A_CRITICAL_ACCEPTANCE=%d\n', acceptance);
if ~isempty(optimizerErrorId)
    fprintf('OPTIMIZER_ERROR_IDENTIFIER=%s\nOPTIMIZER_ERROR_MESSAGE=%s\n', ...
        optimizerErrorId, optimizerErrorMessage);
end
if ~acceptance
    error('P4A:AcceptanceFailure', 'P-4A fixture validation did not meet all acceptance checks.');
end

    function value = objectiveFcn(rawX)
        objectiveCalls = objectiveCalls + 1;
        evalId = objectiveCalls;
        rawRow = NaN(1,4);
        if isnumeric(rawX) && isvector(rawX) && numel(rawX) == 4
            rawRow = double(rawX(:)');
        end
        effectiveX = NaN(1,4);
        cost = NaN;
        status = 'ERROR';
        errId = '';
        errMsg = '';
        caught = [];
        evalPath = path;
        evalRng = rng;
        evalFigures = findall(groot, 'Type', 'figure');
        evalCleanup = onCleanup(@() p4a_restore_environment(evalPath, evalRng, evalFigures));
        started = tic;
        try
            if objectiveCalls > maxCalls
                error('P4A:ObjectiveCallLimit', 'Fixture objective call cap of 12 was reached.');
            end
            [cost, effectiveX] = p4a_section001_objective(rawRow, LB, UB, ...
                @fixtureEvaluator, fixtureCalls, maxCalls);
            status = 'PASS';
        catch ME
            caught = ME;
            errId = ME.identifier;
            errMsg = ME.message;
        end
        clear evalCleanup;
        pathOk = isequal(path, evalPath);
        rngOk = isequaln(rng, evalRng);
        figuresNow = findall(groot, 'Type', 'figure');
        figuresOk = numel(figuresNow) == numel(evalFigures) && all(ismember(figuresNow, evalFigures));
        rec = p4a_make_record(evalId, rawRow, effectiveX, cost, status, errId, errMsg, ...
            status == "PASS", pathOk, rngOk, figuresOk, toc(started));
        evalRecords = p4a_append_record(evalRecords, rec);
        saveCandidateRecords();
        if ~isempty(caught), rethrow(caught); end
        objectiveReturns = objectiveReturns + 1;
        value = cost;
    end

    function cost = fixtureEvaluator(effectiveX)
        fixtureCalls = fixtureCalls + 1;
        cost = sum((effectiveX - [12 12 12 12]).^2);
    end

    function stop = psoOutputFcn(optimValues, state)
        if strcmp(state, 'iter')
            convergence(end + 1,:) = [optimValues.iteration, optimValues.bestfval, optimValues.funccount];
        end
        stop = false;
    end

    function saveCandidateRecords()
        recordTable = struct2table(evalRecords);
        writetable(recordTable, candidateCsv);
        snapshot = struct('Records', evalRecords, 'ObjectiveCalls', objectiveCalls, ...
            'FixtureCalls', fixtureCalls, 'ObjectiveReturns', objectiveReturns);
        save(candidateMat, 'snapshot');
    end

    function result = runRecordFixtureValidation()
        fixtureCsv = fullfile(runDir, 'p4a_record_fixture.csv');
        fixtureMat = fullfile(runDir, 'p4a_record_fixture.mat');
        assert(~isfile(fixtureCsv) && ~isfile(fixtureMat), ...
            'P4A:RefuseOverwrite', 'Refusing to overwrite existing fixture record files.');
        records = p4a_empty_records();
        raw = [15 15 15 15];
        records = p4a_append_record(records, p4a_make_record(-1, raw, raw, 123.45, ...
            'FIXTURE_SUCCESS_NO_SIM', '', 'FIXTURE_ONLY', true, false, false, false, 0));
        badRaw = [NaN 10 10 10];
        caughtError = [];
        errorEvaluatorCalls = 0;
        try
            p4a_section001_objective(badRaw, LB, UB, @errorEvaluator, 0, maxCalls);
        catch ME
            caughtError = ME;
        end
        records = p4a_append_record(records, p4a_make_record(-2, badRaw, NaN(1,4), NaN, ...
            'FIXTURE_ERROR_NO_SIM', caughtError.identifier, caughtError.message, false, false, false, false, 0));
        budgetBlocked = false;
        budgetErrorId = '';
        try
            p4a_section001_objective(raw, LB, UB, @errorEvaluator, maxCalls, maxCalls);
        catch ME
            budgetBlocked = strcmp(ME.identifier, 'P4A:SectionCallBudgetReached');
            budgetErrorId = ME.identifier;
        end
        records = p4a_append_record(records, p4a_make_record(-3, raw, raw, NaN, ...
            'FIXTURE_BUDGET_BLOCKED_NO_SIM', budgetErrorId, 'Evaluator was not called at limit.', ...
            false, false, false, false, 0));
        recordTable = struct2table(records);
        writetable(recordTable, fixtureCsv);
        save(fixtureMat, 'records');
        tableBack = readtable(fixtureCsv, 'TextType', 'string');
        loaded = load(fixtureMat, 'records');
        schemaOk = isequal(fieldnames(records(1)), fieldnames(records(2))) && ...
            isequal(fieldnames(records(1)), fieldnames(records(3)));
        result = numel(loaded.records) == 3 && height(tableBack) == 3 && ...
            schemaOk && ~isempty(caughtError) && budgetBlocked && errorEvaluatorCalls == 0 && ...
            string(loaded.records(1).Status) == "FIXTURE_SUCCESS_NO_SIM" && ...
            string(loaded.records(2).Status) == "FIXTURE_ERROR_NO_SIM" && ...
            string(loaded.records(3).Status) == "FIXTURE_BUDGET_BLOCKED_NO_SIM" && ...
            isnan(loaded.records(2).Cost) && isnan(loaded.records(3).Cost);
        fprintf('RECORD_FIXTURE_ONLY=1\nRECORD_FIXTURE_COUNT=%d\nSUCCESS_ERROR_SCHEMA=%d\nCSV_MAT_READBACK=%d\n', ...
            numel(loaded.records), schemaOk, height(tableBack) == 3);
        fprintf('ERROR_RECORD_PRESERVED=%d\nBUDGET_BLOCKED_BEFORE_EVALUATOR=%d\n', ...
            ~isempty(caughtError), budgetBlocked && errorEvaluatorCalls == 0);
    end

    function value = errorEvaluator(~)
        errorEvaluatorCalls = errorEvaluatorCalls + 1;
        value = 0;
    end

end

function p4a_restore_environment(pathValue, rngValue, figureSet)
p4a_close_new_figures(figureSet);
path(pathValue);
rng(rngValue);
end

function rec = p4a_make_record(evalId, rawX, effectiveX, cost, status, errId, errMsg, ...
    costReturned, pathOk, rngOk, figuresOk, elapsed)
rec = struct('EvalId', evalId, ...
    'RawX', string(mat2str(rawX)), ...
    'Raw1', rawX(1), 'Raw2', rawX(2), 'Raw3', rawX(3), 'Raw4', rawX(4), ...
    'EffectiveX', string(mat2str(effectiveX)), ...
    'Effective1', effectiveX(1), 'Effective2', effectiveX(2), ...
    'Effective3', effectiveX(3), 'Effective4', effectiveX(4), ...
    'CostName', "P4A_FixtureOnly", 'Cost', double(cost), ...
    'Status', string(status), 'ErrorIdentifier', string(errId), ...
    'ErrorMessage', string(errMsg), 'CostReturned', logical(costReturned), ...
    'IsFixture', true, 'SimulatorCallAttempted', false, 'SimulatorCallCompleted', false, ...
    'PathRestored', logical(pathOk), 'RngRestored', logical(rngOk), ...
    'FiguresPreserved', logical(figuresOk), 'ElapsedSeconds', double(elapsed));
end

function p4a_close_new_figures(originalFigures)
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