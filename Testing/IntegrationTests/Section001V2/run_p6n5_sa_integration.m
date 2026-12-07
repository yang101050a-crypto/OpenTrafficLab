function run_p6n5_sa_integration()
%RUN_P6N5_SA_INTEGRATION Preliminary SA integration with Section_001 V2.
% One bounded Stage 3 probe; not formal stability or performance testing.

runDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(fileparts(runDir)));
scenarioFolder = fullfile(repoRoot, 'Scenarios', 'Section001', 'V2');
sourceRoot = getenv('OPENTRAFFICLAB_SIMULATOR_ROOT');
sourceManifest = fullfile(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT'),'source_sha256.csv');
evidenceDir = fullfile(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT'),'OpenTrafficLab_P6N5_SA_Evidence_20261206_01');
pinnedCommit = '6e42dee5410ea7913260eb15cd0c345415990655';

maxObjectiveCalls = 12;
maxSimulatorCalls = 12;
optimizerSeed = 12;
proposalSeed = 101;
initialTemperature = 1500;
reannealInterval = 40;
maxIterations = 10;
maxFunctionEvaluations = 11;
safeStopAtFunEvals = 10;
stepMaxAtInitialTemperature = 15;
stepMinimumCapSeconds = 3;
temperatureFloorRatio = 0.2;

assert(~isempty(getenv('OPENTRAFFICLAB_SIMULATOR_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT')), ...
    'P6N5:MissingPathEnvironment', ...
    'Set OPENTRAFFICLAB_SIMULATOR_ROOT, OPENTRAFFICLAB_N1_EVIDENCE_ROOT, and OPENTRAFFICLAB_EVIDENCE_ROOT before running.');
assert(strcmp(version('-release'),'2026a'), ...
    'P6N5:WrongMatlabRelease','Expected MATLAB R2026a.');
assert(isfolder(evidenceDir),'P6N5:MissingEvidenceDirectory', ...
    'Create the approved independent evidence directory before batch execution.');
assert(isfolder(sourceRoot),'P6N5:MissingSimulatorSource', ...
    'Pinned external Simulator source directory is missing.');
assert(isfile(sourceManifest),'P6N5:MissingSourceManifest', ...
    'P-6-N1 source SHA-256 manifest is missing.');

outputNames = {'configuration.mat','source_sha256.csv', ...
    'candidate_records.mat','candidate_records.csv', ...
    'sa_proposal_records.mat','sa_proposal_records.csv', ...
    'simulator_call_ledger.mat','simulator_call_ledger.csv', ...
    'sa_solver_outputs.mat','sa_output_callback.mat', ...
    'sa_output_callback.csv','sa_convergence.mat', ...
    'sa_convergence.csv','summary.mat','error.mat'};
for k = 1:numel(outputNames)
    assert(~isfile(fullfile(evidenceDir,outputNames{k})), ...
        'P6N5:RefuseOverwrite','Refusing to overwrite evidence file %s.', ...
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
    'P6N5:ConfigPathMismatch','Scene configuration resolved unexpectedly.');
assert(samePath(which('decode_section001_v2_candidate'), ...
    fullfile(scenarioFolder,'decode_section001_v2_candidate.m')), ...
    'P6N5:DecoderPathMismatch','Shared Decoder resolved unexpectedly.');
assert(samePath(which('make_section001_v2_objective'), ...
    fullfile(scenarioFolder,'make_section001_v2_objective.m')), ...
    'P6N5:ObjectivePathMismatch','Shared ObjectiveFcn resolved unexpectedly.');

cfg = section001_v2_config(sourceRoot);
assert(strcmp(cfg.SourceCommit,pinnedCommit), ...
    'P6N5:WrongSimulatorCommit','Scene config does not pin the approved source.');
cfg.MaxSimulatorCalls = maxSimulatorCalls;
nvars = cfg.DecisionDimension;
lb = cfg.PhaseLowerBoundSeconds(1:nvars);
ub = cfg.PhaseUpperBoundSeconds(1:nvars);
x0 = cfg.InitialSignalPlan(1:nvars);
initialDecoded = decode_section001_v2_candidate(x0,cfg);
assert(initialDecoded.feasible, ...
    'P6N5:InvalidInitialPlan','N1 Decoder rejected the approved initial plan.');
assert(isequal(initialDecoded.effectiveX,cfg.InitialSignalPlan), ...
    'P6N5:InitialPlanMismatch', ...
    'Initial candidate did not decode to the N1 initial plan.');
assert(nvars == 3 && numel(lb) == nvars && numel(ub) == nvars, ...
    'P6N5:UnexpectedSearchDimension','Scene did not provide three coordinates.');

proposalStream = RandStream('mt19937ar','Seed',proposalSeed);
options = optimoptions('simulannealbnd', ...
    'InitialTemperature',initialTemperature, ...
    'TemperatureFcn',@temperatureexp, ...
    'AcceptanceFcn',@acceptancesa, ...
    'AnnealingFcn',@integerExchangeNeighbor, ...
    'ReannealInterval',reannealInterval, ...
    'MaxIterations',maxIterations, ...
    'MaxFunctionEvaluations',maxFunctionEvaluations, ...
    'HybridFcn',[], ...
    'PlotFcn',[], ...
    'OutputFcn',@saOutputFcn, ...
    'Display','iter');

settings = struct();
settings.Solver = 'MATLAB simulannealbnd';
settings.MATLABRelease = version('-release');
settings.SourceCommit = cfg.SourceCommit;
settings.SearchDimension = nvars;
settings.LB = lb;
settings.UB = ub;
settings.InitialRawX = x0;settings.InitialEffectivePlan = initialDecoded.effectiveX;
settings.InitialTemperature = initialTemperature;
settings.TemperatureFcn = 'temperatureexp';
settings.AcceptanceFcn = 'acceptancesa';
settings.ReannealInterval = reannealInterval;
settings.MaxIterations = options.MaxIterations;
settings.MaxFunctionEvaluations = options.MaxFunctionEvaluations;
settings.MaxStallIterations = options.MaxStallIterations;
settings.HybridFcn = [];
settings.PlotFcn = [];
settings.Display = options.Display;
settings.OptimizerSeed = optimizerSeed;
settings.ProposalSeed = proposalSeed;
settings.TrafficSeed = cfg.TrafficSeed;
settings.MaxObjectiveCalls = maxObjectiveCalls;
settings.MaxSimulatorCalls = maxSimulatorCalls;
settings.OutputFcnSafeStopAtFunEvals = safeStopAtFunEvals;
settings.ProposalStepMaxAtInitialTemperature = stepMaxAtInitialTemperature;
settings.ProposalStepMinimumCapSeconds = stepMinimumCapSeconds;
settings.ProposalTemperatureFloorRatio = temperatureFloorRatio;
settings.CustomObjectiveCache = false;
settings.FiniteInfeasibilityPenalty = false;
settings.ExtraInitialOrBestEvaluations = false;
settings.ReannealExpectedWithinTenIterations = false;

copyfile(sourceManifest,fullfile(evidenceDir,'source_sha256.csv'));
save(fullfile(evidenceDir,'configuration.mat'), ...
    'cfg','settings','x0','initialDecoded','lb','ub', ...
    'maxObjectiveCalls','maxSimulatorCalls','safeStopAtFunEvals', ...
    'initialTemperature','proposalSeed','optimizerSeed','-v7.3');

[sceneObjective,getAdapterRecords,getSimulatorCallCount] = ...
    make_section001_v2_objective(cfg);
candidateRecords = repmat(emptyCandidateRecord(),0,1);
proposalRecords = repmat(emptyProposalRecord(),0,1);
callbackRecords = repmat(emptyCallbackRecord(),0,1);
objectiveAttempts = 0;
sharedObjectiveCalls = 0;
sharedObjectiveReturns = 0;
budgetRejected = 0;
infeasibleCandidates = 0;
noLegalTransferProposals = 0;
repeatRawProposals = 0;

xBest = [];
fBest = NaN;
exitflag = NaN;
output = struct('iterations',0,'funccount',0,'message','Solver did not return.');
solverReturned = false;
solverErrorIdentifier = '';
solverErrorMessage = '';
solverErrorStack = [];
solverTimer = tic;

rng(optimizerSeed,'twister');
try
    [xBest,fBest,exitflag,output] = simulannealbnd( ...
        @objectiveWrapper,x0,lb,ub,options);
    solverReturned = true;
catch ME
    solverErrorIdentifier = ME.identifier;
    solverErrorMessage = ME.message;
    solverErrorStack = ME.stack;
end
solverElapsedSeconds = toc(solverTimer);

% Save raw Solver outputs immediately after the Solver returns or errors.
save(fullfile(evidenceDir,'sa_solver_outputs.mat'), ...
    'xBest','fBest','exitflag','output','solverReturned', ...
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
saveProposalArtifacts();
writeSimulatorLedger(adapterRecords);
save(fullfile(evidenceDir,'simulator_call_ledger.mat'), ...
    'adapterRecords','simulatorCalls','-v7.3');
save(fullfile(evidenceDir,'sa_output_callback.mat'), ...
    'callbackRecords','-v7.3');
writeCallbackCsv();
writeConvergenceCsv();

reportedFEs = fieldOrNaN(output,'funccount');
if isempty(candidateRecords)
    kinds = strings(0,1);
    statuses = strings(0,1);
    feasibility = false(0,1);
    trueCosts = zeros(0,1);
else
    kinds = string({candidateRecords.ValueKind})';
    statuses = string({candidateRecords.Status})';
    feasibility = logical([candidateRecords.Feasible])';
    trueCosts = double([candidateRecords.TrueCost])';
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
successfulPlans = strings(numel(successfulAdapterRecords),1);for k = 1:numel(successfulAdapterRecords)
    successfulPlans(k) = string(mat2str( ...
        successfulAdapterRecords(k).EffectiveX));
end
distinctSuccessfulPlans = unique(successfulPlans);

infeasibleCandidates = sum(kinds == "INFEASIBLE_NO_COST");
failedSimulatorCalls = sum(simAttempted & adapterStatuses ~= "PASS");
adapterBudgetRejects = sum(adapterStatuses == "BUDGET_REJECTED");
budgetRejectionsTotal = budgetRejected + adapterBudgetRejects;

bestDecoded = struct('effectiveX',[],'feasible',false, ...
    'violationReasons',"Solver returned no candidate.");
bestRecordIndex = 0;
bestMatchesLedger = false;
if solverReturned && isnumeric(xBest) && numel(xBest) == nvars
    bestDecoded = decode_section001_v2_candidate(xBest,cfg);
    if bestDecoded.feasible && isfinite(fBest)
        bestRecordIndex = findTrueCostRecord( ...
            candidateRecords,bestDecoded.effectiveX,fBest);
        bestMatchesLedger = bestRecordIndex > 0;
    end
end

historicalBest = struct('Evaluation',NaN,'RawX',[],'EffectiveX',[], ...
    'TrueCost',NaN,'RecordIndex',0,'IsTrueSimulatorCost',false);
trueCostMask = kinds == "TRUE_COST" & statuses == "PASS" & feasibility & ...
    isfinite(trueCosts) & trueCosts >= 0;
if any(trueCostMask)
    indices = find(trueCostMask);
    [historicalBest.TrueCost,localIndex] = min(trueCosts(indices));
    historicalBest.RecordIndex = indices(localIndex);
    record = candidateRecords(historicalBest.RecordIndex);
    historicalBest.Evaluation = record.Evaluation;
    historicalBest.RawX = record.RawX;
    historicalBest.EffectiveX = record.EffectiveX;
    historicalBest.IsTrueSimulatorCost = true;
end

postInitialNewLegalCost = false;
for k = 1:numel(candidateRecords)
    record = candidateRecords(k);
    if record.Evaluation <= 1 || record.ValueKind ~= "TRUE_COST" || ...
            record.Status ~= "PASS" || ~record.Feasible
        continue;
    end
    if ~isequal(record.EffectiveX,initialDecoded.effectiveX)
        postInitialNewLegalCost = true;
        break;
    end
end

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

iterMask = false(numel(callbackRecords),1);
for k = 1:numel(callbackRecords)
    iterMask(k) = callbackRecords(k).Flag == "iter";
end
iterFEs = double([callbackRecords(iterMask).FunEval])';
convergenceReadable = any(iterMask) && all(isfinite(iterFEs)) && all(iterFEs > 0);
adapterSimulatorAttempts = sum(simAttempted);

checks = struct();
checks.InitialPlanDecodedLegal = initialDecoded.feasible;
checks.SolverReturned = solverReturned;
checks.SearchDimensionIsThree = nvars == 3;
checks.AllRealPlansAreFourPhaseIntegerFixedTotal = allRealPlansLegal;
checks.NoUnexpectedInfeasibleCandidate = infeasibleCandidates == 0;
checks.ObjectiveAttemptsWithinTwelve = objectiveAttempts <= maxObjectiveCalls;
checks.SharedObjectiveCallsWithinTwelve = sharedObjectiveCalls <= maxObjectiveCalls;
checks.SolverFunctionEvaluationsWithinTwelve = ...
    isfinite(reportedFEs) && reportedFEs <= maxObjectiveCalls;
checks.AttemptsMatchSolverFunctionCount = ...
    isfinite(reportedFEs) && objectiveAttempts == reportedFEs;
checks.SharedReturnsMatchTrueCostRecords = ...
    sharedObjectiveReturns == sum(trueCostMask);
checks.AdapterEntriesMatchSharedObjectiveCalls = ...
    numel(adapterRecords) == sharedObjectiveCalls;
checks.SimulatorCountMatchesAdapterAttempts = ...
    simulatorCalls == adapterSimulatorAttempts;
checks.SimulatorCallsWithinTwelve = simulatorCalls <= maxSimulatorCalls;
checks.NoBudgetRejections = budgetRejectionsTotal == 0;
checks.NoSimulatorFailures = failedSimulatorCalls == 0;
checks.AtLeastTwoDistinctLegalPlansHaveTrueCosts = ...
    numel(distinctSuccessfulPlans) >= 2;
checks.NewLegalPlanEvaluatedAfterInitialCost = postInitialNewLegalCost;
checks.SolverBestMatchesTrueCostLedger = bestMatchesLedger;
checks.HistoricalBestIsTrueSimulatorCost = historicalBest.IsTrueSimulatorCost;
checks.ConvergenceRecordReadable = convergenceReadable;
checks.PathRestored = outerPathRestored;
checks.RngRestored = outerRngRestored;
checks.WorkingDirectoryRestored = outerPwdRestored;checks.FiguresPreserved = outerFiguresPreserved;
checks.AllRequired = all(cell2mat(struct2cell(checks)));

referenceBaselineCost = 833;
bestMinusReference = NaN;
if bestMatchesLedger
    bestMinusReference = fBest-referenceBaselineCost;
end
metrics = struct( ...
    'SolverFunctionEvaluations',reportedFEs, ...
    'ObjectiveWrapperAttempts',objectiveAttempts, ...
    'SharedObjectiveCalls',sharedObjectiveCalls, ...
    'SharedObjectiveReturns',sharedObjectiveReturns, ...
    'InfeasibleCandidates',infeasibleCandidates, ...
    'SimulatorCalls',simulatorCalls, ...
    'SuccessfulTrueCosts',sum(successfulCostMask), ...
    'SimulatorFailures',failedSimulatorCalls, ...
    'BudgetRejections',budgetRejectionsTotal, ...
    'DistinctLegalPlansWithCosts',numel(distinctSuccessfulPlans), ...
    'Proposals',numel(proposalRecords), ...
    'NoLegalTransferProposals',noLegalTransferProposals, ...
    'RepeatedRawProposals',repeatRawProposals, ...
    'SafeOutputStopThreshold',safeStopAtFunEvals, ...
    'ReferenceBaselineSeconds',referenceBaselineCost, ...
    'BestMinusReferenceSeconds',bestMinusReference, ...
    'SolverElapsedSeconds',solverElapsedSeconds);

summary = struct();
summary.Status = 'FAIL';
if checks.AllRequired
    summary.Status = 'PASS';
end
summary.Config = cfg;
summary.Settings = settings;
summary.InitialDecodedPlan = initialDecoded;
summary.SolverBestRawX = xBest;
summary.SolverBestEffectiveX = bestDecoded.effectiveX;
summary.SolverBestCost = fBest;
summary.BestRecordIndex = bestRecordIndex;
summary.HistoricalBest = historicalBest;
summary.ExitFlag = exitflag;
summary.Output = output;
summary.CallbackRecords = callbackRecords;
summary.ProposalRecords = proposalRecords;
summary.CandidateRecords = candidateRecords;
summary.AdapterRecords = adapterRecords;
summary.Metrics = metrics;
summary.Checks = checks;
summary.EnvironmentRestored = struct( ...
    'Path',outerPathRestored,'RNG',outerRngRestored, ...
    'WorkingDirectory',outerPwdRestored,'Figures',outerFiguresPreserved);
summary.SolverErrorIdentifier = solverErrorIdentifier;
summary.SolverErrorMessage = solverErrorMessage;
summary.SolverErrorStack = solverErrorStack;
save(fullfile(evidenceDir,'summary.mat'),'summary','-v7.3');

fprintf('P6N5_STATUS=%s\n',summary.Status);
fprintf(['SOLVER_RETURNED=%d\nEXITFLAG=%g\nITERATIONS=%g\n' ...
    'SOLVER_FUNCCOUNT=%g\n'],solverReturned,exitflag, ...
    fieldOrNaN(output,'iterations'),reportedFEs);
fprintf(['OBJECTIVE_ATTEMPTS=%d\nSHARED_OBJECTIVE_CALLS=%d\n' ...
    'SHARED_OBJECTIVE_RETURNS=%d\nINFEASIBLE=%d\n'], ...
    objectiveAttempts,sharedObjectiveCalls,sharedObjectiveReturns, ...
    infeasibleCandidates);
fprintf(['SIMULATOR_CALLS=%d\nSUCCESSFUL_COSTS=%d\n' ...
    'SIMULATOR_FAILURES=%d\nBUDGET_REJECTIONS=%d\n'], ...
    simulatorCalls,sum(successfulCostMask),failedSimulatorCalls, ...
    budgetRejectionsTotal);
fprintf('DISTINCT_PLANS=%d\nPOST_INITIAL_NEW_COST=%d\n', ...
    numel(distinctSuccessfulPlans),postInitialNewLegalCost);
fprintf('BEST_RAW_X=%s\nBEST_EFFECTIVE_X=%s\nBEST_COST=%.12g\n', ...
    mat2str(xBest),mat2str(bestDecoded.effectiveX),fBest);
fprintf('BEST_MINUS_833=%.12g\n',bestMinusReference);
fprintf('HISTORICAL_BEST_EVAL=%g\nHISTORICAL_BEST_COST=%.12g\n', ...
    historicalBest.Evaluation,historicalBest.TrueCost);
fprintf('PROPOSALS=%d\nNO_LEGAL_TRANSFER=%d\nREPEATED_PROPOSALS=%d\n', ...
    numel(proposalRecords),noLegalTransferProposals,repeatRawProposals);
fprintf('CONVERGENCE_ROWS=%d\n',sum(iterMask));
fprintf(['PATH_RESTORED=%d\nRNG_RESTORED=%d\nPWD_RESTORED=%d\n' ...
    'FIGURES_PRESERVED=%d\n'],outerPathRestored,outerRngRestored, ...
    outerPwdRestored,outerFiguresPreserved);
fprintf('SOURCE_COMMIT=%s\nEVIDENCE_DIR=%s\n',cfg.SourceCommit,evidenceDir);
fprintf('SOLVER_MESSAGE=%s\n',fieldString(output,'message'));

if ~isempty(solverErrorIdentifier)
    save(fullfile(evidenceDir,'error.mat'), ...
        'solverErrorIdentifier','solverErrorMessage','solverErrorStack', ...
        'candidateRecords','adapterRecords','callbackRecords', ...
        'proposalRecords','-v7.3');
    error(solverErrorIdentifier,'%s',solverErrorMessage);
end
if ~checks.AllRequired
    error('P6N5:AcceptanceFailure', ...
        'One or more SA integration checks failed; evidence was saved.');
end

    function value = objectiveWrapper(rawX)
        started = tic;
        objectiveAttempts = objectiveAttempts + 1;
        rec = emptyCandidateRecord();
        rec.Evaluation = objectiveAttempts;        rec.RawX = double(rawX(:)');
        evalPath = path;
        evalRng = rng;
        evalPwd = pwd;
        evalFigures = findall(groot,'Type','figure');
        evalCleanup = onCleanup(@() restoreEnvironment( ...
            evalPath,evalRng,evalPwd,evalFigures));
        fatalError = [];
        decoded = struct('effectiveX',[],'feasible',false, ...
            'violationReasons',"Decoder did not return.");

        try
            decoded = decode_section001_v2_candidate(rawX,cfg);
            rec.EffectiveX = decoded.effectiveX;
            rec.Feasible = decoded.feasible;
            rec.ViolationReasons = strjoin(decoded.violationReasons,' | ');
        catch ME
            rec.Status = "ERROR";
            rec.ValueKind = "NO_COST";
            rec.ErrorIdentifier = string(ME.identifier);
            rec.ErrorMessage = string(ME.message);
            fatalError = ME;
        end

        if isempty(fatalError) && objectiveAttempts > maxObjectiveCalls
            budgetRejected = budgetRejected + 1;
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "OBJECTIVE_REQUEST_BLOCKED";
            rec.ErrorIdentifier = "P6N5:ObjectiveBudgetExceeded";
            rec.ErrorMessage = "Request blocked before shared ObjectiveFcn entry.";
            fatalError = MException(char(rec.ErrorIdentifier),char(rec.ErrorMessage));
        elseif isempty(fatalError) && decoded.feasible && ...
                getSimulatorCallCount() >= maxSimulatorCalls
            budgetRejected = budgetRejected + 1;
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "SIMULATOR_REQUEST_BLOCKED";
            rec.ErrorIdentifier = "P6N5:SimulatorBudgetExceeded";
            rec.ErrorMessage = "Candidate blocked before shared ObjectiveFcn entry.";
            fatalError = MException(char(rec.ErrorIdentifier),char(rec.ErrorMessage));
        elseif isempty(fatalError)
            rec.SharedObjectiveCalled = true;
            sharedObjectiveCalls = sharedObjectiveCalls + 1;
            try
                objectiveCost = sceneObjective(rawX);
                if ~decoded.feasible
                    error('P6N5:DecoderObjectiveMismatch', ...
                        'Shared ObjectiveFcn returned a cost for an infeasible candidate.');
                end
                validateattributes(objectiveCost,{'numeric'}, ...
                    {'scalar','real','finite','nonnegative'});
                rec.ReturnedValue = double(objectiveCost);
                rec.TrueCost = double(objectiveCost);
                rec.ValueKind = "TRUE_COST";
                rec.Status = "PASS";
                sharedObjectiveReturns = sharedObjectiveReturns + 1;
            catch ME
                if strcmp(ME.identifier,'P6N1:InfeasibleCandidate') && ...
                        ~decoded.feasible
                    infeasibleCandidates = infeasibleCandidates + 1;
                    rec.ValueKind = "INFEASIBLE_NO_COST";
                    rec.Status = "INFEASIBLE";
                    rec.TrueCost = NaN;
                    rec.ReturnedValue = NaN;
                    rec.ErrorIdentifier = string(ME.identifier);
                    rec.ErrorMessage = string(ME.message);
                    fatalError = MException( ...
                        'P6N5:UnexpectedInfeasibleCandidate', ...
                        'N1 rejected an SA candidate; no penalty was returned.');
                else
                    rec.ValueKind = "NO_COST";
                    rec.Status = "ERROR";
                    rec.ErrorIdentifier = string(ME.identifier);
                    rec.ErrorMessage = string(ME.message);
                    fatalError = ME;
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
            fatalError = MException('P6N5:EnvironmentRestoreFailure', ...
                'Path, RNG, working directory, or figures were not restored.');
            rec.Status = "ERROR";
            rec.ValueKind = "NO_COST";            rec.ErrorIdentifier = string(fatalError.identifier);
            rec.ErrorMessage = string(fatalError.message);
        end
        candidateRecords(end+1,1) = rec;
        saveCandidateArtifacts();
        if ~isempty(fatalError)
            rethrow(fatalError);
        end
        value = rec.ReturnedValue;
    end

    function newX = integerExchangeNeighbor(optimValues,problem)
        currentX = double(round(optimValues.x(:)'));
        proposal = emptyProposalRecord();
        proposal.ProposalID = numel(proposalRecords)+1;
        proposal.Iteration = fieldOrNaN(optimValues,'iteration');
        proposal.CurrentX = currentX;
        proposal.ProposedX = currentX;
        currentDecoded = decode_section001_v2_candidate(currentX,cfg);
        if ~currentDecoded.feasible
            proposal.Event = "INVALID_CURRENT_PLAN";
            proposal.ViolationReasons = strjoin( ...
                currentDecoded.violationReasons,' | ');
            proposalRecords(end+1,1) = proposal;
            saveProposalArtifacts();
            error('P6N5:InvalidCurrentPlan', ...
                'SA current point failed the N1 Decoder.');
        end
        currentPlan = currentDecoded.effectiveX;
        proposal.CurrentPlan = currentPlan;
        proposal.ProposedPlan = currentPlan;
        temperature = double(optimValues.temperature(:)');
        proposal.Temperature = temperature;
        if isempty(temperature) || any(~isfinite(temperature))
            proposal.Event = "INVALID_TEMPERATURE";
            proposalRecords(end+1,1) = proposal;
            saveProposalArtifacts();
            error('P6N5:InvalidTemperature', ...
                'SA supplied an empty or non-finite temperature vector.');
        end
        ratio = min(1,max(temperatureFloorRatio, ...
            mean(temperature)/initialTemperature));
        maxStep = max(stepMinimumCapSeconds, ...
            round(stepMaxAtInitialTemperature*ratio));
        proposal.MaxStepSeconds = maxStep;

        [donors,receivers] = findTransferPairs( ...
            currentPlan,cfg.PhaseLowerBoundSeconds,cfg.PhaseUpperBoundSeconds);
        if isempty(donors)
            noLegalTransferProposals = noLegalTransferProposals + 1;
            proposal.Event = "NO_LEGAL_TRANSFER_SELF_LOOP";
            proposal.IsRepeatedRawX = true;
            repeatRawProposals = repeatRawProposals + 1;
            proposal.Feasible = true;
            newX = currentX;
            proposalRecords(end+1,1) = proposal;
            saveProposalArtifacts();
            return;
        end

        pairIndex = randi(proposalStream,numel(donors));
        donor = donors(pairIndex);
        receiver = receivers(pairIndex);
        availableFromDonor = currentPlan(donor)- ...
            cfg.PhaseLowerBoundSeconds(donor);
        availableAtReceiver = cfg.PhaseUpperBoundSeconds(receiver)- ...
            currentPlan(receiver);
        maxTransfer = min([maxStep,availableFromDonor,availableAtReceiver]);
        if maxTransfer < 1
            proposal.Event = "ZERO_TRANSFER_CAPACITY";
            proposal.DonorPhase = donor;
            proposal.ReceiverPhase = receiver;
            proposalRecords(end+1,1) = proposal;
            saveProposalArtifacts();
            error('P6N5:InvalidTransferCapacity', ...
                'A selected pair has no legal transfer capacity.');
        end
        transfer = randi(proposalStream,[1,maxTransfer]);
        newPlan = currentPlan;
        newPlan(donor) = newPlan(donor)-transfer;
        newPlan(receiver) = newPlan(receiver)+transfer;
        newX = newPlan(1:cfg.DecisionDimension);
        proposal.DonorPhase = donor;
        proposal.ReceiverPhase = receiver;
        proposal.TransferSeconds = transfer;
        proposal.ProposedX = newX;
        proposal.ProposedPlan = newPlan;
        proposal.IsRepeatedRawX = isequal(newX,x0) || ...
            any(arrayfun(@(r) isequal(r.ProposedX,newX),proposalRecords)) || ...
            any(arrayfun(@(r) isequal(r.RawX,newX),candidateRecords));
        if proposal.IsRepeatedRawX
            repeatRawProposals = repeatRawProposals + 1;
            proposal.Event = "REPEATED_PROPOSAL_EVALUATED";
        else
            proposal.Event = "LEGAL_EXCHANGE";
        end
        decodedProposal = decode_section001_v2_candidate(newX,cfg);
        proposal.Feasible = decodedProposal.feasible;
        proposal.ViolationReasons = strjoin( ...
            decodedProposal.violationReasons,' | ');
        if ~decodedProposal.feasible || ...
                ~isequal(decodedProposal.effectiveX,newPlan)
            proposal.Event = "DECODER_REJECTED_PROPOSAL";
            proposalRecords(end+1,1) = proposal;
            saveProposalArtifacts();
            error('P6N5:NeighborDecoderRejected', ...
                'N1 Decoder rejected a donor/receiver proposal.');
        end
        if sum(newPlan) ~= cfg.TotalGreenSeconds || ...
                any(newPlan < cfg.PhaseLowerBoundSeconds) || ...
                any(newPlan > cfg.PhaseUpperBoundSeconds)
            proposal.Event = "NEIGHBOR_CONSTRAINT_FAILURE";
            proposalRecords(end+1,1) = proposal;
            saveProposalArtifacts();
            error('P6N5:NeighborConstraintFailure', ...
                'Integer exchange violated the configured phase constraints.');
        end
        if isequal(newX,currentX)
            proposal.Event = "SELF_LOOP";
        end
        proposalRecords(end+1,1) = proposal;
        saveProposalArtifacts();
    end

    function [stop,optionsOut,optchanged] = ...
            saOutputFcn(optionsIn,optimValues,flag)
        stop = false;
        optionsOut = optionsIn;
        optchanged = false;
        callback = emptyCallbackRecord();
        callback.Flag = string(flag);
        if isfield(optimValues,'iteration')
            callback.Iteration = double(optimValues.iteration);
        end
        if isfield(optimValues,'funccount')
            callback.FunEval = double(optimValues.funccount);
        end
        if isfield(optimValues,'x')
            callback.CurrentRawX = double(optimValues.x(:)');
        end
        if isfield(optimValues,'fval')
            callback.CurrentFval = double(optimValues.fval);
        end
        if isfield(optimValues,'bestx')
            callback.BestRawX = double(optimValues.bestx(:)');
        end
        if isfield(optimValues,'bestfval')
            callback.BestFval = double(optimValues.bestfval);
        end
        if isfield(optimValues,'temperature')
            callback.Temperature = double(optimValues.temperature(:)');
        end
        if strcmp(flag,'iter') && callback.FunEval >= safeStopAtFunEvals
            stop = true;
            callback.StopReason = ...
                "Conservative OutputFcn stop before the hard budget.";
        end
        callback.StopRequested = logical(stop);
        callbackRecords(end+1,1) = callback;
        save(fullfile(evidenceDir,'sa_output_callback.mat'), ...
            'callbackRecords','-v7.3');
        writeCallbackCsv();
        writeConvergenceCsv();
    end

    function saveCandidateArtifacts()
        adapterSnapshot = getAdapterRecords();
        save(fullfile(evidenceDir,'candidate_records.mat'), ...
            'candidateRecords','adapterSnapshot','objectiveAttempts', ...
            'sharedObjectiveCalls','sharedObjectiveReturns','budgetRejected', ...
            'infeasibleCandidates','-v7.3');
        writeCandidateCsv();
        writeSimulatorLedger(adapterSnapshot);
    end

    function saveProposalArtifacts()
        save(fullfile(evidenceDir,'sa_proposal_records.mat'), ...
            'proposalRecords','noLegalTransferProposals', ...
            'repeatRawProposals','-v7.3');
        writeProposalCsv();
    end

    function writeCandidateCsv()
        n = numel(candidateRecords);
        if n == 0
            names = {'Evaluation','RawX','EffectiveX','Feasible', ...
                'ViolationReasons','ReturnedValue','TrueCost','ValueKind', ...
                'Status','SharedObjectiveCalled','SimulatorCallsAfter', ...
                'ElapsedSeconds','PathRestored','RngRestored','PwdRestored', ...
                'FiguresPreserved','ErrorIdentifier','ErrorMessage'};
            types = {'double','string','string','logical','string', ...
                'double','double','string','string','logical','double', ...
                'double','logical','logical','logical','logical','string','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            raw = strings(n,1);
            effective = strings(n,1);
            for j = 1:n
                raw(j) = string(mat2str(candidateRecords(j).RawX,17));
                effective(j) = string(mat2str(candidateRecords(j).EffectiveX,17));
            end
            T = table([candidateRecords.Evaluation]',raw,effective, ...
                [candidateRecords.Feasible]', ...
                string({candidateRecords.ViolationReasons})', ...
                [candidateRecords.ReturnedValue]',[candidateRecords.TrueCost]', ...
                string({candidateRecords.ValueKind})', ...
                string({candidateRecords.Status})', ...
                [candidateRecords.SharedObjectiveCalled]', ...
                [candidateRecords.SimulatorCallsAfter]', ...
                [candidateRecords.ElapsedSeconds]', ...
                [candidateRecords.PathRestored]',[candidateRecords.RngRestored]', ...
                [candidateRecords.PwdRestored]', ...
                [candidateRecords.FiguresPreserved]', ...
                string({candidateRecords.ErrorIdentifier})', ...
                string({candidateRecords.ErrorMessage})', ...
                'VariableNames',{'Evaluation','RawX','EffectiveX','Feasible', ...
                'ViolationReasons','ReturnedValue','TrueCost','ValueKind', ...
                'Status','SharedObjectiveCalled','SimulatorCallsAfter', ...
                'ElapsedSeconds','PathRestored','RngRestored','PwdRestored', ...
                'FiguresPreserved','ErrorIdentifier','ErrorMessage'});
        end
        csvPath = fullfile(evidenceDir,'candidate_records.csv');
        writetable(T,csvPath);
        if n > 0
            readback = readtable(csvPath);
            assert(height(readback) == n, ...
                'P6N5:CandidateCsvReadback','Candidate CSV row count changed.');
        end
    end

    function writeProposalCsv()
        n = numel(proposalRecords);
        names = {'ProposalID','Iteration','CurrentX','CurrentPlan', ...
            'Temperature','MaxStepSeconds','DonorPhase','ReceiverPhase', ...
            'TransferSeconds','ProposedX','ProposedPlan','Feasible', ...
            'IsRepeatedRawX','Event','ViolationReasons'};
        if n == 0
            types = {'double','double','string','string','string','double', ...
                'double','double','double','string','string','logical', ...
                'logical','string','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            currentX = strings(n,1);
            currentPlan = strings(n,1);
            temperature = strings(n,1);
            proposedX = strings(n,1);
            proposedPlan = strings(n,1);
            for j = 1:n
                currentX(j) = string(mat2str(proposalRecords(j).CurrentX,17));
                currentPlan(j) = string(mat2str(proposalRecords(j).CurrentPlan,17));
                temperature(j) = string(mat2str(proposalRecords(j).Temperature,17));
                proposedX(j) = string(mat2str(proposalRecords(j).ProposedX,17));
                proposedPlan(j) = string(mat2str(proposalRecords(j).ProposedPlan,17));
            end
            T = table([proposalRecords.ProposalID]', ...
                [proposalRecords.Iteration]',currentX,currentPlan,temperature, ...
                [proposalRecords.MaxStepSeconds]', ...
                [proposalRecords.DonorPhase]',[proposalRecords.ReceiverPhase]', ...
                [proposalRecords.TransferSeconds]',proposedX,proposedPlan, ...
                [proposalRecords.Feasible]',[proposalRecords.IsRepeatedRawX]', ...
                string({proposalRecords.Event})', ...
                string({proposalRecords.ViolationReasons})', ...
                'VariableNames',names);
        end
        writetable(T,fullfile(evidenceDir,'sa_proposal_records.csv'));
    end

    function writeSimulatorLedger(adapter)
        n = numel(adapter);
        names = {'Evaluation','RawX','EffectiveX','Feasible', ...
            'SimulatorCallAttempted','SimulatorCallCompleted', ...
            'SimulatorCallIndex','SimulatorCallCount','Cost', ...
            'CompletedVehicles','RemainingActive','SimulationSeconds', ...
            'CycleDurationSeconds','TrafficSeed','VisualizationEnabled', ...
            'Status','ErrorIdentifier','ErrorMessage','PathRestored', ...
            'RngRestored','FiguresPreserved','ViolationReasons'};
        if n == 0
            types = {'double','string','string','logical','logical','logical', ...
                'double','double','double','double','double','double','double', ...
                'double','logical','string','string','string','logical', ...
                'logical','logical','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            raw = strings(n,1);            effective = strings(n,1);
            violations = strings(n,1);
            for j = 1:n
                raw(j) = string(mat2str(adapter(j).RawX,17));
                effective(j) = string(mat2str(adapter(j).EffectiveX,17));
                violations(j) = strjoin(adapter(j).ViolationReasons,' | ');
            end
            T = table([adapter.Evaluation]',raw,effective, ...
                [adapter.Feasible]',[adapter.SimulatorCallAttempted]', ...
                [adapter.SimulatorCallCompleted]',[adapter.SimulatorCallIndex]', ...
                [adapter.SimulatorCallCount]',[adapter.Cost]', ...
                [adapter.CompletedVehicles]',[adapter.RemainingActive]', ...
                [adapter.SimulationSeconds]',[adapter.CycleDurationSeconds]', ...
                [adapter.TrafficSeed]',[adapter.VisualizationEnabled]', ...
                string({adapter.Status})', ...
                string({adapter.ErrorIdentifier})', ...
                string({adapter.ErrorMessage})',[adapter.PathRestored]', ...
                [adapter.RngRestored]',[adapter.FiguresPreserved]',violations, ...
                'VariableNames',names);
        end
        writetable(T,fullfile(evidenceDir,'simulator_call_ledger.csv'));
    end

    function writeCallbackCsv()
        n = numel(callbackRecords);
        names = {'Flag','Iteration','FunEval','CurrentRawX','CurrentFval', ...
            'BestRawX','BestFval','Temperature','StopRequested','StopReason'};
        if n == 0
            types = {'string','double','double','string','double', ...
                'string','double','string','logical','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            currentX = strings(n,1);
            bestX = strings(n,1);
            temperature = strings(n,1);
            for j = 1:n
                currentX(j) = string(mat2str(callbackRecords(j).CurrentRawX,17));
                bestX(j) = string(mat2str(callbackRecords(j).BestRawX,17));
                temperature(j) = string(mat2str(callbackRecords(j).Temperature,17));
            end
            T = table(string({callbackRecords.Flag})', ...
                [callbackRecords.Iteration]',[callbackRecords.FunEval]', ...
                currentX,[callbackRecords.CurrentFval]',bestX, ...
                [callbackRecords.BestFval]',temperature, ...
                [callbackRecords.StopRequested]', ...
                string({callbackRecords.StopReason})', ...
                'VariableNames',names);
        end
        csvPath = fullfile(evidenceDir,'sa_output_callback.csv');
        writetable(T,csvPath);
        if n > 0
            readback = readtable(csvPath);
            assert(height(readback) == n, ...
                'P6N5:CallbackCsvReadback','Callback CSV row count changed.');
        end
    end

    function writeConvergenceCsv()
        iterMask = false(numel(callbackRecords),1);
        for j = 1:numel(callbackRecords)
            iterMask(j) = callbackRecords(j).Flag == "iter";
        end
        iterRecords = callbackRecords(iterMask);
        n = numel(iterRecords);
        names = {'Iteration','FunEval','CurrentRawX','CurrentFval', ...
            'BestRawX','BestFval','Temperature'};
        if n == 0
            types = {'double','double','string','double','string','double','string'};
            T = table('Size',[0 numel(names)],'VariableTypes',types, ...
                'VariableNames',names);
        else
            currentX = strings(n,1);
            bestX = strings(n,1);
            temperature = strings(n,1);
            for j = 1:n
                currentX(j) = string(mat2str(iterRecords(j).CurrentRawX,17));
                bestX(j) = string(mat2str(iterRecords(j).BestRawX,17));
                temperature(j) = string(mat2str(iterRecords(j).Temperature,17));
            end
            T = table([iterRecords.Iteration]',[iterRecords.FunEval]', ...
                currentX,[iterRecords.CurrentFval]',bestX, ...
                [iterRecords.BestFval]',temperature,'VariableNames',names);
        end
        writetable(T,fullfile(evidenceDir,'sa_convergence.csv'));
        convergenceRecords = iterRecords;
        save(fullfile(evidenceDir,'sa_convergence.mat'), ...
            'convergenceRecords','-v7.3');
        if n > 0
            readback = readtable(fullfile(evidenceDir,'sa_convergence.csv'));
            assert(height(readback) == n, ...
                'P6N5:ConvergenceCsvReadback','Convergence CSV row count changed.');
        end
    end
end

function [donors,receivers] = findTransferPairs(phasePlan,lb,ub)
donors = zeros(0,1);
receivers = zeros(0,1);
for i = 1:numel(phasePlan)
    if phasePlan(i) <= lb(i)
        continue;
    end
    for j = 1:numel(phasePlan)
        if i ~= j && phasePlan(j) < ub(j)
            donors(end+1,1) = i; %#ok<AGROW>
            receivers(end+1,1) = j; %#ok<AGROW>
        end
    end
end
end

function idx = findTrueCostRecord(records,effectiveX,cost)
idx = 0;
if isempty(records)
    return;
end
tol = 1e-9*max(1,abs(cost));
for k = 1:numel(records)
    if records(k).ValueKind == "TRUE_COST" && ...
            records(k).Status == "PASS" && records(k).Feasible && ...
            isequal(records(k).EffectiveX,effectiveX) && ...
            isfinite(records(k).TrueCost) && ...
            abs(records(k).TrueCost-cost) <= tol
        idx = k;
        return;
    end
end
end

function record = emptyCandidateRecord()
record = struct('Evaluation',0,'RawX',[],'EffectiveX',[], ...
    'Feasible',false,'ViolationReasons',"",'ReturnedValue',NaN, ...
    'TrueCost',NaN,'ValueKind',"",'Status',"NOT_RUN", ...
    'SharedObjectiveCalled',false,'SimulatorCallsAfter',0, ...
    'ElapsedSeconds',NaN,'ErrorIdentifier',"",'ErrorMessage',"", ...
    'PathRestored',false,'RngRestored',false,'PwdRestored',false, ...
    'FiguresPreserved',false);
end

function record = emptyProposalRecord()
record = struct('ProposalID',0,'Iteration',NaN,'CurrentX',[], ...
    'CurrentPlan',[],'Temperature',[],'MaxStepSeconds',NaN, ...
    'DonorPhase',NaN,'ReceiverPhase',NaN,'TransferSeconds',NaN, ...
    'ProposedX',[],'ProposedPlan',[],'Feasible',false, ...
    'IsRepeatedRawX',false,'Event',"",'ViolationReasons',"");
end

function record = emptyCallbackRecord()
record = struct('Flag',"",'Iteration',NaN,'FunEval',NaN, ...
    'CurrentRawX',[],'CurrentFval',NaN,'BestRawX',[], ...
    'BestFval',NaN,'Temperature',[],'StopRequested',false, ...
    'StopReason',"");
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

function value = fieldOrNaN(s,field)
value = NaN;
if isstruct(s) && isfield(s,field) && isnumeric(s.(field)) && ...
        isscalar(s.(field))
    value = double(s.(field));
end
end

function value = fieldString(s,field)
value = '';
if isstruct(s) && isfield(s,field)
    value = char(string(s.(field)));
end
end
