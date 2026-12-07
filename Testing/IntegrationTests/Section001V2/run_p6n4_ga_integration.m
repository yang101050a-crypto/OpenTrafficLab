function run_p6n4_ga_integration()
%RUN_P6N4_GA_INTEGRATION Initial GA integration with Section_001 V2.
% A bounded Stage 3 probe only; this is not formal GA stability testing.

runDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(fileparts(runDir)));
scenarioFolder = fullfile(repoRoot, 'Scenarios', 'Section001', 'V2');
sourceRoot = getenv('OPENTRAFFICLAB_SIMULATOR_ROOT');
sourceManifest = fullfile(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT'),'source_sha256.csv');
evidenceDir = fullfile(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT'),'OpenTrafficLab_P6N4_GA_Evidence_20261205_01');
maxObjectiveCalls = 12;
maxSimulatorCalls = 12;
infeasiblePenalty = 1e6;

assert(~isempty(getenv('OPENTRAFFICLAB_SIMULATOR_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT')), ...
    'P6N4:MissingPathEnvironment', ...
    'Set OPENTRAFFICLAB_SIMULATOR_ROOT, OPENTRAFFICLAB_N1_EVIDENCE_ROOT, and OPENTRAFFICLAB_EVIDENCE_ROOT before running.');
assert(strcmp(version('-release'),'2026a'), ...
    'P6N4:WrongMatlabRelease','Expected MATLAB R2026a.');
assert(isfolder(evidenceDir),'P6N4:MissingEvidenceDirectory', ...
    'Create the approved new evidence directory before running this batch.');
assert(isfolder(sourceRoot),'P6N4:MissingSimulatorSource', ...
    'Pinned external Simulator source directory is missing.');
assert(isfile(sourceManifest),'P6N4:MissingSourceManifest', ...
    'P-6-N1 source SHA-256 manifest is missing.');

outputNames = {'configuration.mat','source_sha256.csv', ...
    'candidate_records.mat','candidate_records.csv', ...
    'simulator_call_ledger.mat','simulator_call_ledger.csv', ...
    'ga_solver_outputs.mat','ga_output_callback.mat', ...
    'ga_output_callback.csv','ga_convergence.mat', ...
    'ga_convergence.csv','summary.mat','error.mat'};
for k = 1:numel(outputNames)
    assert(~isfile(fullfile(evidenceDir,outputNames{k})), ...
        'P6N4:RefuseOverwrite','Refusing to overwrite evidence file %s.', ...
        outputNames{k});
end

originalPath = path;
originalRng = rng;
originalPwd = pwd;
originalFigures = findall(groot,'Type','figure');
outerCleanup = onCleanup(@() restoreEnvironment( ...
    originalPath,originalRng,originalPwd,originalFigures));

addpath(scenarioFolder,'-begin');
assert(samePath(which('section001_v2_config'), ...
    fullfile(scenarioFolder,'section001_v2_config.m')), ...
    'P6N4:ConfigPathMismatch','Scene configuration resolved unexpectedly.');
assert(samePath(which('decode_section001_v2_candidate'), ...
    fullfile(scenarioFolder,'decode_section001_v2_candidate.m')), ...
    'P6N4:DecoderPathMismatch','Shared Decoder resolved unexpectedly.');
assert(samePath(which('make_section001_v2_objective'), ...
    fullfile(scenarioFolder,'make_section001_v2_objective.m')), ...
    'P6N4:ObjectivePathMismatch','Shared ObjectiveFcn resolved unexpectedly.');

cfg = section001_v2_config(sourceRoot);
assert(strcmp(cfg.SourceCommit,'6e42dee5410ea7913260eb15cd0c345415990655'), ...
    'P6N4:WrongSimulatorCommit','Scene config does not pin the approved source.');
% This changes only the local run copy, not the shared N1 scene file.
cfg.MaxSimulatorCalls = maxSimulatorCalls;

nvars = cfg.DecisionDimension;
LB = cfg.PhaseLowerBoundSeconds(1:nvars);
UB = cfg.PhaseUpperBoundSeconds(1:nvars);
initialPopulation = [15 15 15; 14 16 15; 20 10 20; 10 20 10];
assert(size(initialPopulation,1) == 4 && size(initialPopulation,2) == nvars, ...
    'P6N4:InitialPopulationSize','Initial population must be 4-by-nvars.');
assert(nvars == 3 && isequal(LB,[10 10 10]) && isequal(UB,[30 30 30]), ...
    'P6N4:UnexpectedSceneSearchSpace','Scene search space differs from approval.');

initialDecoded = cell(size(initialPopulation,1),1);
for k = 1:size(initialPopulation,1)
    initialDecoded{k} = decode_section001_v2_candidate( ...
        initialPopulation(k,:),cfg);
    assert(initialDecoded{k}.feasible,'P6N4:InvalidInitialCandidate', ...
        'Initial candidate %d is infeasible: %s',k, ...
        strjoin(initialDecoded{k}.violationReasons,'; '));
end
assert(size(unique(initialPopulation,'rows'),1) == size(initialPopulation,1), ...
    'P6N4:DuplicateInitialPopulation', ...
    'The four approved initial genotypes must be distinct.');

% Keep the branch's demonstrated GA operators and R2026a rank scaling.
% The output function only records GA state; it does not change the state.
options = optimoptions('ga', ...
    'PopulationSize',4, ...
    'MaxGenerations',2, ...
    'EliteCount',1, ...
    'InitialPopulationMatrix',initialPopulation, ...
    'CreationFcn',@gacreationuniform, ...
    'SelectionFcn',@selectionstochunif, ...
    'CrossoverFcn',@crossoverscattered, ...
    'MutationFcn',@mutationadaptfeasible, ...
    'CrossoverFraction',0.8, ...
    'FitnessScalingFcn',@fitscalingrank, ...
    'UseParallel',false, ...
    'UseVectorized',false, ...
    'HybridFcn',[], ...
    'OutputFcn',@gaOutputFcn, ...
    'PlotFcn',[], ...
    'Display','iter');

settings = struct();
settings.Solver = 'MATLAB ga';
settings.MATLABRelease = version('-release');
settings.nvars = nvars;
settings.LB = LB;
settings.UB = UB;
settings.PopulationSize = options.PopulationSize;
settings.MaxGenerations = options.MaxGenerations;
settings.EliteCount = options.EliteCount;
settings.InitialPopulationMatrix = initialPopulation;
settings.InitialScoresMatrixProvided = false;
settings.OptimizerSeed = 12;
settings.TrafficSeed = cfg.TrafficSeed;
settings.UseParallel = options.UseParallel;
settings.UseVectorized = options.UseVectorized;
settings.HybridFcn = [];
settings.PlotFcn = [];
settings.Display = options.Display;
settings.CreationFcn = func2str(options.CreationFcn);
settings.SelectionFcn = func2str(options.SelectionFcn);
settings.CrossoverFcn = func2str(options.CrossoverFcn);
settings.MutationFcn = func2str(options.MutationFcn);
settings.CrossoverFraction = options.CrossoverFraction;
settings.FitnessScalingFcn = func2str(options.FitnessScalingFcn);
settings.MaxObjectiveCalls = maxObjectiveCalls;
settings.MaxSimulatorCalls = maxSimulatorCalls;
settings.InfeasiblePenalty = infeasiblePenalty;
settings.InfeasiblePenaltyUnit = 'seconds; not a real traffic Cost';
settings.NativeEliteAndDuplicateBehaviorModified = false;
settings.OutputFcnChangesState = false;
settings.CustomCandidateCache = false;
settings.AutomaticRetry = false;
settings.InitialPopulationDecodedPlans = cellfun( ...
    @(x) x.effectiveX,initialDecoded,'UniformOutput',false);

copyfile(sourceManifest,fullfile(evidenceDir,'source_sha256.csv'));
save(fullfile(evidenceDir,'configuration.mat'), ...
    'cfg','settings','initialPopulation','initialDecoded','infeasiblePenalty', ...
    'maxObjectiveCalls','maxSimulatorCalls','-v7.3');

[sceneObjective,getAdapterRecords,getSimulatorCallCount] = ...
    make_section001_v2_objective(cfg);
records = repmat(emptyCandidateRecord(),0,1);
callbackRecords = repmat(emptyCallbackRecord(),0,1);
convergenceRows = zeros(0,7);
objectiveAttempts = 0;
objectiveReturns = 0;
sharedObjectiveCalls = 0;
budgetRejected = 0;

x = [];
fval = NaN;
exitflag = NaN;
output = struct('funccount',0,'generations',0,'message','');
population = zeros(0,nvars);
scores = zeros(0,1);
solverReturned = false;
solverErrorIdentifier = '';
solverErrorMessage = '';
solverErrorStack = [];
solverTimer = tic;

rng(12,'twister');
try
    [x,fval,exitflag,output,population,scores] = ...
        ga(@objectiveWrapper,nvars,[],[],[],[],LB,UB,[],options);
    solverReturned = true;
catch ME
    solverErrorIdentifier = ME.identifier;
    solverErrorMessage = ME.message;
    solverErrorStack = ME.stack;
end
solverElapsedSeconds = toc(solverTimer);

% Save the six untouched GA outputs immediately after the Solver returns.
save(fullfile(evidenceDir,'ga_solver_outputs.mat'), ...
    'x','fval','exitflag','output','population','scores','solverReturned', ...
    'solverErrorIdentifier','solverErrorMessage','solverErrorStack', ...
    'solverElapsedSeconds','-v7.3');

clear outerCleanup;
outerPathRestored = isequal(path,originalPath);
outerRngRestored = isequaln(rng,originalRng);
outerPwdRestored = strcmp(pwd,originalPwd);
outerFiguresPreserved = figuresMatch(originalFigures);

adapterRecords = getAdapterRecords();
simulatorCalls = getSimulatorCallCount();
saveCandidateArtifacts();
writeSimulatorLedger(adapterRecords);
save(fullfile(evidenceDir,'simulator_call_ledger.mat'), ...
    'adapterRecords','simulatorCalls','-v7.3');
save(fullfile(evidenceDir,'ga_output_callback.mat'), ...
    'callbackRecords','convergenceRows','-v7.3');
writeCallbackCsv();
writeConvergenceCsv();

reportedFEs = NaN;
if isstruct(output) && isfield(output,'funccount')
    reportedFEs = double(output.funccount);
end
if isempty(records)
    valueKinds = strings(0,1);
    recordStatuses = strings(0,1);
    recordFeasible = false(0,1);
else
    valueKinds = string({records.ValueKind})';
    recordStatuses = string({records.Status})';
    recordFeasible = logical([records.Feasible])';
end

if isempty(adapterRecords)
    adapterStatuses = strings(0,1);
    simAttempted = false(0,1);
    simCompleted = false(0,1);
    adapterCosts = zeros(0,1);
else
    adapterStatuses = string({adapterRecords.Status})';
    simAttempted = logical([adapterRecords.SimulatorCallAttempted])';
    simCompleted = logical([adapterRecords.SimulatorCallCompleted])';
    adapterCosts = double([adapterRecords.Cost])';
end
successfulCostMask = adapterStatuses == "PASS" & simCompleted & ...
    isfinite(adapterCosts) & adapterCosts >= 0;
successfulAdapterRecords = adapterRecords(successfulCostMask);
successfulPlans = strings(numel(successfulAdapterRecords),1);
for k = 1:numel(successfulAdapterRecords)
    successfulPlans(k) = string(mat2str( ...
        successfulAdapterRecords(k).EffectiveX));
end
distinctSuccessfulPlans = unique(successfulPlans);
infeasibleCount = sum(valueKinds == "INFEASIBLE_PENALTY");
failedSimulatorCalls = sum(simAttempted & adapterStatuses ~= "PASS");
adapterBudgetRejects = sum(adapterStatuses == "BUDGET_REJECTED");
budgetRejectsTotal = budgetRejected + adapterBudgetRejects;

initialPopulationEvaluated = false(size(initialPopulation,1),1);
for k = 1:size(initialPopulation,1)
    for j = 1:numel(records)
        if records(j).ValueKind == "TRUE_COST" && ...
                records(j).Status == "PASS" && records(j).Feasible && ...
                candidateRawMatches(records(j).RawX,initialPopulation(k,:))
            initialPopulationEvaluated(k) = true;
            break;
        end
    end
end

postInitialNewLegalCandidate = false;
for k = 1:numel(records)
    if records(k).EvalID <= size(initialPopulation,1) || ...
            records(k).ValueKind ~= "TRUE_COST" || ...
            records(k).Status ~= "PASS" || ~records(k).Feasible
        continue;
    end
    initialMatch = false;
    for j = 1:size(initialPopulation,1)
        if candidateRawMatches(records(k).RawX,initialPopulation(j,:))
            initialMatch = true;
            break;
        end
    end
    if ~initialMatch
        postInitialNewLegalCandidate = true;
        break;
    end
end

bestDecoded = struct('effectiveX',[],'feasible',false, ...
    'violationReasons',"Solver returned no candidate.");
solverBestRecordIndex = 0;
solverBestMatchesLedger = false;
if solverReturned && isnumeric(x) && numel(x) == nvars
    bestDecoded = decode_section001_v2_candidate(x,cfg);
    if bestDecoded.feasible && isfinite(fval) && fval < infeasiblePenalty
        solverBestRecordIndex = findMatchingCandidate(records,x,fval,cfg,true);
        solverBestMatchesLedger = solverBestRecordIndex > 0;
    end
end

lastGenerationBest = struct('RawX',[],'EffectiveX',[],'Score',NaN, ...
    'Feasible',false,'RecordIndex',0,'MatchesLedger',false);
if ~isempty(population) && size(population,2) == nvars && ...
        ~isempty(scores) && numel(scores) == size(population,1)
    [lastGenerationBest.Score,lastIndex] = min(double(scores(:)));
    lastGenerationBest.RawX = double(population(lastIndex,:));
    lastDecoded = decode_section001_v2_candidate( ...
        lastGenerationBest.RawX,cfg);
    lastGenerationBest.EffectiveX = lastDecoded.effectiveX;
    lastGenerationBest.Feasible = lastDecoded.feasible;
    lastGenerationBest.RecordIndex = findMatchingCandidate( ...
        records,lastGenerationBest.RawX,lastGenerationBest.Score,cfg,false);
    lastGenerationBest.MatchesLedger = ...
        lastGenerationBest.RecordIndex > 0;
end

trueCostMask = valueKinds == "TRUE_COST" & recordStatuses == "PASS" & ...
    recordFeasible & isfinite([records.TrueCost])' & ...
    [records.TrueCost]' < infeasiblePenalty;
historicalBestObserved = struct('EvalID',NaN,'RawX',[],'EffectiveX',[], ...
    'TrueCost',NaN,'RecordIndex',0,'IsTrueSimulatorCost',false);
if any(trueCostMask)
    trueIndices = find(trueCostMask);
    [historicalBestObserved.TrueCost,localBestIndex] = ...
        min([records(trueIndices).TrueCost]);
    historicalBestObserved.RecordIndex = trueIndices(localBestIndex);
    historicalBestObserved.EvalID = ...
        records(historicalBestObserved.RecordIndex).EvalID;
    historicalBestObserved.RawX = ...
        records(historicalBestObserved.RecordIndex).RawX;
    historicalBestObserved.EffectiveX = ...
        records(historicalBestObserved.RecordIndex).EffectiveX;
    historicalBestObserved.IsTrueSimulatorCost = true;
end

lastConvergenceMatchesOutput = ~isempty(convergenceRows) && ...
    isstruct(output) && isfield(output,'funccount') && ...
    convergenceRows(end,4) == reportedFEs;
allRealPlansLegal = true;
for k = 1:numel(successfulAdapterRecords)
    plan = double(successfulAdapterRecords(k).EffectiveX(:)');
    if numel(plan) ~= cfg.PhaseCount || any(plan ~= round(plan)) || ...
            any(plan < cfg.PhaseLowerBoundSeconds) || ...
            any(plan > cfg.PhaseUpperBoundSeconds) || ...
            abs(sum(plan)-cfg.TotalGreenSeconds) > cfg.ConstraintTolerance
        allRealPlansLegal = false;
        break;
    end
end
allTrueCostsBelowPenalty = isempty(successfulCostMask) || ...
    all(adapterCosts(successfulCostMask) < infeasiblePenalty);

checks = struct();
checks.InitialPopulationDecodedFeasible = ...
    all(cellfun(@(z) z.feasible,initialDecoded));
checks.InitialPopulationAllEvaluated = all(initialPopulationEvaluated);
checks.SolverReturned = solverReturned;
checks.SearchDimensionIsThree = nvars == 3;
checks.RealPlansFourPhaseIntegerAndFixedTotal = allRealPlansLegal;
checks.TrueCostsAllBelowFinitePenalty = allTrueCostsBelowPenalty;
checks.ObjectiveAttemptsWithinCap = objectiveAttempts <= maxObjectiveCalls;
checks.SolverFunccountWithinCap = reportedFEs <= maxObjectiveCalls;
checks.ObjectiveReturnsMatchFunccount = objectiveReturns == reportedFEs;
checks.SharedObjectiveCallsWithinCap = sharedObjectiveCalls <= maxObjectiveCalls;
checks.SimulatorCallsWithinCap = simulatorCalls <= maxSimulatorCalls;
checks.AtLeastTwoDistinctLegalPlansWithCosts = ...
    numel(distinctSuccessfulPlans) >= 2;
checks.PostInitialNewLegalCandidateEvaluated = ...
    postInitialNewLegalCandidate;
checks.SolverBestMatchesTrueCostLedger = solverBestMatchesLedger;
checks.HistoricalBestIsSavedTrueCost = ...
    historicalBestObserved.IsTrueSimulatorCost;
checks.LastGenerationBestComputed = ~isempty(lastGenerationBest.RawX);
checks.ConvergenceMatchesOutputFunccount = lastConvergenceMatchesOutput;
checks.PathRestored = outerPathRestored;
checks.RngRestored = outerRngRestored;
checks.PwdRestored = outerPwdRestored;
checks.FiguresPreserved = outerFiguresPreserved;
checks.AllRequired = all(cell2mat(struct2cell(checks)));

baselineCost = NaN;
for k = 1:numel(successfulAdapterRecords)
    if isequal(successfulAdapterRecords(k).EffectiveX,cfg.InitialSignalPlan)
        baselineCost = successfulAdapterRecords(k).Cost;
        break;
    end
end
bestCostMinusReference = NaN;
if historicalBestObserved.IsTrueSimulatorCost
    bestCostMinusReference = historicalBestObserved.TrueCost - 833;
end

metrics = struct( ...
    'SolverFunccount',reportedFEs, ...
    'ObjectiveAttempts',objectiveAttempts, ...
    'ObjectiveReturns',objectiveReturns, ...
    'SharedObjectiveCalls',sharedObjectiveCalls, ...
    'InfeasibleCandidates',infeasibleCount, ...
    'RealSimulatorCalls',simulatorCalls, ...
    'SuccessfulCosts',sum(successfulCostMask), ...
    'SimulatorFailures',failedSimulatorCalls, ...
    'BudgetRejections',budgetRejectsTotal, ...
    'DistinctSuccessfulPlans',numel(distinctSuccessfulPlans), ...
    'BaselineCostFromInitialPopulation',baselineCost, ...
    'ReferenceBaselineSeconds',833, ...
    'HistoricalBestMinusReference833',bestCostMinusReference, ...
    'SolverBestRecord',solverBestRecordIndex, ...
    'LastGenerationBestRecord',lastGenerationBest.RecordIndex, ...
    'HistoricalBestRecord',historicalBestObserved.RecordIndex, ...
    'SolverElapsedSeconds',solverElapsedSeconds);

summary = struct();
summary.Status = 'FAIL';
if checks.AllRequired
    summary.Status = 'PASS';
end
summary.SourceCommit = cfg.SourceCommit;
summary.Config = cfg;
summary.Settings = settings;
summary.InitialPopulationMatrix = initialPopulation;
summary.InitialDecodedPlans = cellfun( ...
    @(z) z.effectiveX,initialDecoded,'UniformOutput',false);
summary.SolverBestRawX = x;
summary.SolverBestEffectiveX = bestDecoded.effectiveX;
summary.SolverFval = fval;
summary.SolverBestRecordIndex = solverBestRecordIndex;
summary.LastGenerationBest = lastGenerationBest;
summary.HistoricalBestObserved = historicalBestObserved;
summary.ExitFlag = exitflag;
summary.Output = output;
summary.FinalPopulation = population;
summary.FinalScores = scores;
summary.Convergence = convergenceRows;
summary.OutputCallbackRecords = callbackRecords;
summary.Metrics = metrics;
summary.Checks = checks;
summary.AdapterRecords = adapterRecords;
summary.CandidateRecords = records;
summary.NativeFitnessReuse = struct( ...
    'StateWasModified',false, ...
    'CustomCacheUsed',false, ...
    'EvalElitesValues',[callbackRecords.EvalElites]', ...
    'HaveDuplicatesValues',[callbackRecords.HaveDuplicates]', ...
    'FunEvalValues',[callbackRecords.FunEval]', ...
    'ObjectiveRecordsAreActualWrapperCallsOnly',true);
summary.OuterEnvironmentRestored = struct( ...
    'Path',outerPathRestored,'RNG',outerRngRestored, ...
    'WorkingDirectory',outerPwdRestored,'Figures',outerFiguresPreserved);
summary.SolverErrorIdentifier = solverErrorIdentifier;
summary.SolverErrorMessage = solverErrorMessage;
summary.SolverErrorStack = solverErrorStack;
save(fullfile(evidenceDir,'summary.mat'),'summary','-v7.3');

fprintf('P6N4_STATUS=%s\n',summary.Status);
fprintf('SOLVER_RETURNED=%d\nEXITFLAG=%g\nGENERATIONS=%g\nFUNCCOUNT=%g\n', ...
    solverReturned,exitflag,output.generations,reportedFEs);
fprintf(['OBJECTIVE_ATTEMPTS=%d\nOBJECTIVE_RETURNS=%d\n' ...
    'SHARED_OBJECTIVE_CALLS=%d\nINFEASIBLE=%d\n'], ...
    objectiveAttempts,objectiveReturns,sharedObjectiveCalls,infeasibleCount);
fprintf(['SIMULATOR_CALLS=%d\nSUCCESSFUL_COSTS=%d\n' ...
    'SIMULATOR_FAILURES=%d\nBUDGET_REJECTIONS=%d\n'], ...
    simulatorCalls,sum(successfulCostMask),failedSimulatorCalls, ...
    budgetRejectsTotal);
fprintf('DISTINCT_PLANS=%d\nPOST_INITIAL_NEW_TRUE_COST=%d\n', ...
    numel(distinctSuccessfulPlans),postInitialNewLegalCandidate);
fprintf('SOLVER_BEST_RAW_X=%s\nSOLVER_BEST_EFFECTIVE_X=%s\nSOLVER_FVAL=%.12g\n', ...
    mat2str(x),mat2str(bestDecoded.effectiveX),fval);
fprintf('LAST_GENERATION_BEST_RAW_X=%s\nLAST_GENERATION_BEST_EFFECTIVE_X=%s\nLAST_GENERATION_BEST_SCORE=%.12g\n', ...
    mat2str(lastGenerationBest.RawX), ...
    mat2str(lastGenerationBest.EffectiveX),lastGenerationBest.Score);
fprintf('HISTORICAL_BEST_RAW_X=%s\nHISTORICAL_BEST_EFFECTIVE_X=%s\nHISTORICAL_BEST_TRUE_COST=%.12g\n', ...
    mat2str(historicalBestObserved.RawX), ...
    mat2str(historicalBestObserved.EffectiveX), ...
    historicalBestObserved.TrueCost);
fprintf('BASELINE_COST_FROM_INITIAL_POPULATION=%.12g\n',baselineCost);
fprintf('CONVERGENCE=%s\n',mat2str(convergenceRows));
fprintf('PATH_RESTORED=%d\nRNG_RESTORED=%d\nPWD_RESTORED=%d\nFIGURES_PRESERVED=%d\n', ...
    outerPathRestored,outerRngRestored,outerPwdRestored,outerFiguresPreserved);
fprintf('SOURCE_COMMIT=%s\nEVIDENCE_DIR=%s\n',cfg.SourceCommit,evidenceDir);

if ~isempty(solverErrorIdentifier)
    save(fullfile(evidenceDir,'error.mat'), ...
        'solverErrorIdentifier','solverErrorMessage','solverErrorStack', ...
        'records','adapterRecords','callbackRecords','-v7.3');
    error(solverErrorIdentifier,'%s',solverErrorMessage);
end
if ~checks.AllRequired
    error('P6N4:AcceptanceFailure', ...
        'One or more requested GA integration checks failed; evidence was saved.');
end

    function value = objectiveWrapper(rawX)
        objectiveAttempts = objectiveAttempts + 1;
        rec = emptyCandidateRecord();
        rec.EvalID = objectiveAttempts;
        rec.RawX = double(rawX(:)');
        started = tic;
        evalPath = path;
        evalRng = rng;
        evalPwd = pwd;
        evalFigures = findall(groot,'Type','figure');
        evalCleanup = onCleanup(@() restoreEnvironment( ...
            evalPath,evalRng,evalPwd,evalFigures));
        fatalError = [];
        value = NaN;

        try
            decoded = decode_section001_v2_candidate(rawX,cfg);
            rec.EffectiveX = decoded.effectiveX;
            rec.Feasible = decoded.feasible;
            rec.ViolationReasons = join(decoded.violationReasons,' | ');
        catch ME
            rec.Status = "ERROR";
            rec.ValueKind = "NO_COST";
            rec.ErrorIdentifier = string(ME.identifier);
            rec.ErrorMessage = string(ME.message);
            fatalError = ME;
            decoded = struct('effectiveX',[],'feasible',false, ...
                'violationReasons',"Decoder error.");
        end

        if isempty(fatalError) && objectiveAttempts > maxObjectiveCalls
            budgetRejected = budgetRejected + 1;
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "BUDGET_REJECTION";
            rec.ErrorIdentifier = "P6N4:ObjectiveEvaluationBudget";
            rec.ErrorMessage = "Objective evaluation hard cap exceeded.";
            fatalError = MException(char(rec.ErrorIdentifier), ...
                char(rec.ErrorMessage));
        elseif isempty(fatalError) && decoded.feasible && ...
                getSimulatorCallCount() >= maxSimulatorCalls
            budgetRejected = budgetRejected + 1;
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "BUDGET_REJECTION";
            rec.ErrorIdentifier = "P6N4:SimulatorCallBudget";
            rec.ErrorMessage = "Real Simulator call hard cap exceeded.";
            fatalError = MException(char(rec.ErrorIdentifier), ...
                char(rec.ErrorMessage));
        elseif isempty(fatalError)
            rec.SharedObjectiveCalled = true;
            sharedObjectiveCalls = sharedObjectiveCalls + 1;
            try
                objectiveCost = sceneObjective(rawX);
                if ~decoded.feasible
                    error('P6N4:InfeasibleCandidateAccepted', ...
                        'Shared ObjectiveFcn accepted a Decoder-infeasible candidate.');
                end
                rec.TrueCost = objectiveCost;
                if objectiveCost >= infeasiblePenalty
                    rec.Status = "ERROR";
                    rec.ValueKind = "TRUE_COST_LIMIT_FAILURE";
                    rec.ErrorIdentifier = "P6N4:TrueCostReachedPenalty";
                    rec.ErrorMessage = sprintf( ...
                        'True Cost %.17g is not below the finite penalty %.17g.', ...
                        objectiveCost,infeasiblePenalty);
                    fatalError = MException(char(rec.ErrorIdentifier), ...
                        char(rec.ErrorMessage));
                else
                    value = objectiveCost;
                    rec.ReturnedValue = value;
                    rec.ValueKind = "TRUE_COST";
                    rec.Status = "PASS";
                end
            catch ME
                if strcmp(ME.identifier,'P6N1:InfeasibleCandidate') && ...
                        ~decoded.feasible
                    value = infeasiblePenalty;
                    rec.ReturnedValue = infeasiblePenalty;
                    rec.TrueCost = NaN;
                    rec.ValueKind = "INFEASIBLE_PENALTY";
                    rec.Status = "INFEASIBLE";
                    rec.ErrorIdentifier = string(ME.identifier);
                    rec.ErrorMessage = string(ME.message);
                else
                    value = NaN;
                    if isempty(fatalError)
                        fatalError = ME;
                    end
                    if rec.ValueKind ~= "TRUE_COST_LIMIT_FAILURE"
                        rec.ValueKind = "NO_COST";
                        rec.Status = "ERROR";
                        rec.ErrorIdentifier = string(ME.identifier);
                        rec.ErrorMessage = string(ME.message);
                    end
                end
            end
        end

        clear evalCleanup;
        rec.PathRestored = isequal(path,evalPath);
        rec.RngRestored = isequaln(rng,evalRng);
        rec.PwdRestored = strcmp(pwd,evalPwd);
        rec.FiguresPreserved = figuresMatch(evalFigures);
        rec.SimulatorCallsAfter = getSimulatorCallCount();
        rec.ElapsedSeconds = toc(started);
        if ~(rec.PathRestored && rec.RngRestored && ...
                rec.PwdRestored && rec.FiguresPreserved) && ...
                isempty(fatalError)
            fatalError = MException('P6N4:EnvironmentRestoreFailure', ...
                'Path, RNG, working directory, or figures were not restored.');
            rec.Status = "ERROR";
            rec.ValueKind = "NO_COST";
            rec.ErrorIdentifier = string(fatalError.identifier);
            rec.ErrorMessage = string(fatalError.message);
        end
        if isempty(fatalError)
            objectiveReturns = objectiveReturns + 1;
        end
        records(end+1,1) = rec;
        saveCandidateArtifacts();
        if ~isempty(fatalError)
            rethrow(fatalError);
        end
    end

    function [stateOut,optionsOut,optchanged] = ...
            gaOutputFcn(optionsIn,stateIn,flag)
        % Observe GA-native reuse flags without changing Solver state.
        stateOut = stateIn;
        optionsOut = optionsIn;
        optchanged = false;
        callback = emptyCallbackRecord();
        callback.Flag = string(flag);
        if isfield(stateIn,'Generation')
            callback.Generation = double(stateIn.Generation);
        end
        if isfield(stateIn,'FunEval')
            callback.FunEval = double(stateIn.FunEval);
        end
        if isfield(stateIn,'Best') && ~isempty(stateIn.Best)
            callback.BestHistoryScore = double(stateIn.Best(end));
        end
        if isfield(stateIn,'Score') && ~isempty(stateIn.Score)
            callback.CurrentPopulationBest = min(double(stateIn.Score(:)));
        end
        if isfield(stateIn,'EvalElites')
            callback.EvalElites = double(stateIn.EvalElites);
        end
        if isfield(stateIn,'HaveDuplicates')
            callback.HaveDuplicates = double(stateIn.HaveDuplicates);
        end
        if isfield(stateIn,'Population') && ~isempty(stateIn.Population)
            callback.PopulationCount = size(stateIn.Population,1);
            callback.UniquePopulationCount = ...
                size(unique(stateIn.Population,'rows'),1);
        end
        if isfield(stateIn,'StopFlag')
            callback.StopFlag = string(stateIn.StopFlag);
        end
        callbackRecords(end+1,1) = callback;
        if strcmp(flag,'iter')
            convergenceRows(end+1,:) = [ ...
                callback.Generation,callback.BestHistoryScore, ...
                callback.CurrentPopulationBest,callback.FunEval, ...
                callback.EvalElites,callback.HaveDuplicates, ...
                callback.UniquePopulationCount];
        end
        save(fullfile(evidenceDir,'ga_output_callback.mat'), ...
            'callbackRecords','convergenceRows','-v7.3');
        writeCallbackCsv();
        writeConvergenceCsv();
    end

    function saveCandidateArtifacts()
        adapterSnapshot = getAdapterRecords();
        save(fullfile(evidenceDir,'candidate_records.mat'), ...
            'records','adapterSnapshot','objectiveAttempts','objectiveReturns', ...
            'sharedObjectiveCalls','budgetRejected','infeasiblePenalty','-v7.3');
        writeCandidateCsv();
    end

    function writeCandidateCsv()
        n = numel(records);
        rawMatrix = NaN(n,nvars);
        effectiveMatrix = NaN(n,cfg.PhaseCount);
        for j = 1:n
            if numel(records(j).RawX) == nvars
                rawMatrix(j,:) = double(records(j).RawX(:)');
            end
            if numel(records(j).EffectiveX) == cfg.PhaseCount
                effectiveMatrix(j,:) = double(records(j).EffectiveX(:)');
            end
        end
        if n == 0
            names = {'EvalID','RawX1','RawX2','RawX3', ...
                'EffectiveX1','EffectiveX2','EffectiveX3','EffectiveX4', ...
                'Feasible','ViolationReasons','ReturnedValue','TrueCost', ...
                'ValueKind','Status','SharedObjectiveCalled', ...
                'SimulatorCallsAfter','ElapsedSeconds','PathRestored', ...
                'RngRestored','PwdRestored','FiguresPreserved', ...
                'ErrorIdentifier','ErrorMessage'};
            types = {'double','double','double','double', ...
                'double','double','double','double','logical','string', ...
                'double','double','string','string','logical','double', ...
                'double','logical','logical','logical','logical','string','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            T = table([records.EvalID]', ...
                rawMatrix(:,1),rawMatrix(:,2),rawMatrix(:,3), ...
                effectiveMatrix(:,1),effectiveMatrix(:,2), ...
                effectiveMatrix(:,3),effectiveMatrix(:,4), ...
                [records.Feasible]',string({records.ViolationReasons})', ...
                [records.ReturnedValue]',[records.TrueCost]', ...
                string({records.ValueKind})',string({records.Status})', ...
                [records.SharedObjectiveCalled]', ...
                [records.SimulatorCallsAfter]',[records.ElapsedSeconds]', ...
                [records.PathRestored]',[records.RngRestored]', ...
                [records.PwdRestored]',[records.FiguresPreserved]', ...
                string({records.ErrorIdentifier})', ...
                string({records.ErrorMessage})', ...
                'VariableNames',{'EvalID','RawX1','RawX2','RawX3', ...
                'EffectiveX1','EffectiveX2','EffectiveX3','EffectiveX4', ...
                'Feasible','ViolationReasons','ReturnedValue','TrueCost', ...
                'ValueKind','Status','SharedObjectiveCalled', ...
                'SimulatorCallsAfter','ElapsedSeconds','PathRestored', ...
                'RngRestored','PwdRestored','FiguresPreserved', ...
                'ErrorIdentifier','ErrorMessage'});
        end
        csvPath = fullfile(evidenceDir,'candidate_records.csv');
        writetable(T,csvPath);
        if n > 0
            readback = readtable(csvPath);
            rawBack = [readback.RawX1,readback.RawX2,readback.RawX3];
            effectiveBack = [readback.EffectiveX1,readback.EffectiveX2, ...
                readback.EffectiveX3,readback.EffectiveX4];
            verifyNumericRoundTrip(rawMatrix,rawBack,'rawX');
            verifyNumericRoundTrip(effectiveMatrix,effectiveBack,'effectiveX');
        end
    end

    function writeSimulatorLedger(adapter)
        n = numel(adapter);
        if n == 0
            names = {'Evaluation','RawX','EffectiveX','Feasible', ...
                'SimulatorCallAttempted','SimulatorCallCompleted', ...
                'SimulatorCallIndex','SimulatorCallCount','Cost', ...
                'CompletedVehicles','RemainingActive','SimulationSeconds', ...
                'CycleDurationSeconds','TrafficSeed','VisualizationEnabled', ...
                'Status','ErrorIdentifier','ErrorMessage','PathRestored', ...
                'RngRestored','FiguresPreserved'};
            types = {'double','string','string','logical','logical','logical', ...
                'double','double','double','double','double','double','double', ...
                'double','logical','string','string','string','logical', ...
                'logical','logical'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            rawText = strings(n,1);
            effectiveText = strings(n,1);
            for j = 1:n
                rawText(j) = string(mat2str(adapter(j).RawX,17));
                effectiveText(j) = string(mat2str(adapter(j).EffectiveX,17));
            end
            T = table([adapter.Evaluation]',rawText,effectiveText, ...
                [adapter.Feasible]',[adapter.SimulatorCallAttempted]', ...
                [adapter.SimulatorCallCompleted]', ...
                [adapter.SimulatorCallIndex]',[adapter.SimulatorCallCount]', ...
                [adapter.Cost]',[adapter.CompletedVehicles]', ...
                [adapter.RemainingActive]',[adapter.SimulationSeconds]', ...
                [adapter.CycleDurationSeconds]',[adapter.TrafficSeed]', ...
                [adapter.VisualizationEnabled]',string({adapter.Status})', ...
                string({adapter.ErrorIdentifier})', ...
                string({adapter.ErrorMessage})',[adapter.PathRestored]', ...
                [adapter.RngRestored]',[adapter.FiguresPreserved]', ...
                'VariableNames',{'Evaluation','RawX','EffectiveX','Feasible', ...
                'SimulatorCallAttempted','SimulatorCallCompleted', ...
                'SimulatorCallIndex','SimulatorCallCount','Cost', ...
                'CompletedVehicles','RemainingActive','SimulationSeconds', ...
                'CycleDurationSeconds','TrafficSeed','VisualizationEnabled', ...
                'Status','ErrorIdentifier','ErrorMessage','PathRestored', ...
                'RngRestored','FiguresPreserved'});
        end
        writetable(T,fullfile(evidenceDir,'simulator_call_ledger.csv'));
    end

    function writeCallbackCsv()
        n = numel(callbackRecords);
        if n == 0
            names = {'Flag','Generation','FunEval','BestHistoryScore', ...
                'CurrentPopulationBest','EvalElites','HaveDuplicates', ...
                'PopulationCount','UniquePopulationCount','StopFlag'};
            types = {'string','double','double','double','double', ...
                'double','double','double','double','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            T = table(string({callbackRecords.Flag})', ...
                [callbackRecords.Generation]',[callbackRecords.FunEval]', ...
                [callbackRecords.BestHistoryScore]', ...
                [callbackRecords.CurrentPopulationBest]', ...
                [callbackRecords.EvalElites]', ...
                [callbackRecords.HaveDuplicates]', ...
                [callbackRecords.PopulationCount]', ...
                [callbackRecords.UniquePopulationCount]', ...
                string({callbackRecords.StopFlag})', ...
                'VariableNames',{'Flag','Generation','FunEval', ...
                'BestHistoryScore','CurrentPopulationBest','EvalElites', ...
                'HaveDuplicates','PopulationCount','UniquePopulationCount', ...
                'StopFlag'});
        end
        writetable(T,fullfile(evidenceDir,'ga_output_callback.csv'));
    end

    function writeConvergenceCsv()
        names = {'Generation','BestHistoryScore','CurrentPopulationBest', ...
            'FunEval','EvalElites','HaveDuplicates','UniquePopulationCount'};
        T = array2table(convergenceRows,'VariableNames',names);
        writetable(T,fullfile(evidenceDir,'ga_convergence.csv'));
        save(fullfile(evidenceDir,'ga_convergence.mat'), ...
            'convergenceRows','-v7.3');
    end
end

function record = emptyCandidateRecord()
record = struct( ...
    'EvalID',0, ...
    'RawX',[], ...
    'EffectiveX',[], ...
    'Feasible',false, ...
    'ViolationReasons',"", ...
    'ReturnedValue',NaN, ...
    'TrueCost',NaN, ...
    'ValueKind',"", ...
    'Status',"", ...
    'SharedObjectiveCalled',false, ...
    'SimulatorCallsAfter',0, ...
    'ElapsedSeconds',0, ...
    'ErrorIdentifier',"", ...
    'ErrorMessage',"", ...
    'PathRestored',false, ...
    'RngRestored',false, ...
    'PwdRestored',false, ...
    'FiguresPreserved',false);
end

function record = emptyCallbackRecord()
record = struct( ...
    'Flag',"", ...
    'Generation',NaN, ...
    'FunEval',NaN, ...
    'BestHistoryScore',NaN, ...
    'CurrentPopulationBest',NaN, ...
    'EvalElites',NaN, ...
    'HaveDuplicates',NaN, ...
    'PopulationCount',NaN, ...
    'UniquePopulationCount',NaN, ...
    'StopFlag',"");
end

function idx = findMatchingCandidate(records,rawX,value,cfg,trueCostOnly)
idx = 0;
if isempty(records) || ~isnumeric(rawX) || numel(rawX) ~= cfg.DecisionDimension
    return;
end
targetRaw = double(rawX(:)');
rawTol = 1e-8 * max(1,max(abs(targetRaw)));
valueTol = 1e-9 * max(1,abs(value));
targetDecoded = decode_section001_v2_candidate(targetRaw,cfg);

for k = 1:numel(records)
    if trueCostOnly && records(k).ValueKind ~= "TRUE_COST"
        continue;
    end
    if ~isfinite(records(k).ReturnedValue) || ...
            abs(records(k).ReturnedValue-value) > valueTol
        continue;
    end
    if numel(records(k).RawX) == numel(targetRaw) && ...
            all(abs(double(records(k).RawX(:)')-targetRaw) <= rawTol)
        idx = k;
        return;
    end
end

% GA can copy a score to a near-duplicate genotype. If so, verify against
% the same decoded plan and exact saved returned value, never by rerunning.
if ~targetDecoded.feasible
    return;
end
for k = 1:numel(records)
    if trueCostOnly && records(k).ValueKind ~= "TRUE_COST"
        continue;
    end
    if records(k).ValueKind == "TRUE_COST" && ...
            records(k).Feasible && ...
            isequal(records(k).EffectiveX,targetDecoded.effectiveX) && ...
            isfinite(records(k).ReturnedValue) && ...
            abs(records(k).ReturnedValue-value) <= valueTol
        idx = k;
        return;
    end
end
end

function tf = candidateRawMatches(candidate,reference)
tf = isnumeric(candidate) && isnumeric(reference) && ...
    numel(candidate) == numel(reference);
if ~tf
    return;
end
candidate = double(candidate(:)');
reference = double(reference(:)');
tol = 1e-10 * max(1,max(abs(reference)));
tf = all(abs(candidate-reference) <= tol);
end

function verifyNumericRoundTrip(expected,actual,label)
if ~isequal(size(expected),size(actual)) || ...
        ~isequal(isnan(expected),isnan(actual))
    error('P6N4:CandidateCsvShapeMismatch', ...
        'CSV readback changed the %s dimensions or NaN mask.',label);
end
mask = ~isnan(expected);
tol = 1e-12 .* max(1,abs(expected(mask)));
if any(abs(expected(mask)-actual(mask)) > tol)
    error('P6N4:CandidateCsvPrecisionMismatch', ...
        'CSV readback changed %s beyond the approved numeric tolerance.',label);
end
end

function restoreEnvironment(pathValue,rngValue,pwdValue,figureSet)
currentFigures = findall(groot,'Type','figure');
newFigures = currentFigures(~ismember(currentFigures,figureSet));
for k = 1:numel(newFigures)
    if isgraphics(newFigures(k))
        close(newFigures(k));
    end
end
path(pathValue);
if isfolder(pwdValue)
    cd(pwdValue);
end
rng(rngValue);
end

function tf = figuresMatch(originalFigures)
currentFigures = findall(groot,'Type','figure');
tf = numel(currentFigures) == numel(originalFigures) && ...
    all(ismember(currentFigures,originalFigures));
end

function tf = samePath(firstPath,secondPath)
firstPath = strrep(char(firstPath),'\','/');
secondPath = strrep(char(secondPath),'\','/');
tf = strcmpi(firstPath,secondPath);
end
