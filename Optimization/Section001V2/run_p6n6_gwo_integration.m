function run_p6n6_gwo_integration(mode,fixtureDir)
if nargin > 0
    if nargin == 2 && strcmpi(string(mode),"csv-fixture")
        runCsvContractFixture(fixtureDir);
        return
    end
    error('P6N6:InvalidRunnerMode', ...
        'The only optional mode is csv-fixture with an evidence directory.');
end

%RUN_P6N6_GWO_INTEGRATION Preliminary GWO integration for Section_001 V2.
% Bounded Stage 3 probe; not formal stability or performance testing.

runDir = fileparts(mfilename('fullpath'));
sourceRoot = getenv('OPENTRAFFICLAB_SIMULATOR_ROOT');
n1EvidenceRoot = getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT');
evidenceRoot = getenv('OPENTRAFFICLAB_EVIDENCE_ROOT');
evidenceDir = fullfile(evidenceRoot, ...
    'OpenTrafficLab_P6N6_GWO_Evidence_20261208_02');
sourceManifest = fullfile(n1EvidenceRoot,'source_sha256.csv');
pinnedCommit = '6e42dee5410ea7913260eb15cd0c345415990655';

% Proposed controlled budget: 4 wolves x 3 generations = 12 evaluations.
populationSize = 4;
maxIterations = 3;
maxObjectiveCalls = populationSize * maxIterations;
maxSimulatorCalls = maxObjectiveCalls;
optimizerSeed = 303; % teammate e5a546c GWO-local mt19937ar seed

assert(~isempty(sourceRoot) && ~isempty(n1EvidenceRoot) && ...
    ~isempty(evidenceRoot), 'P6N6:MissingEnvironmentPath', ...
    ['Set OPENTRAFFICLAB_SIMULATOR_ROOT, ', ...
     'OPENTRAFFICLAB_N1_EVIDENCE_ROOT, and OPENTRAFFICLAB_EVIDENCE_ROOT.']);
assert(strcmp(version('-release'),'2026a'), ...
    'P6N6:WrongMatlabRelease','Expected MATLAB R2026a.');
assert(isfolder(sourceRoot),'P6N6:MissingSimulatorSource', ...
    'Pinned external Simulator source directory is missing.');
assert(isfile(sourceManifest),'P6N6:MissingSourceManifest', ...
    'P-6-N1 source SHA-256 manifest is missing.');
assert(~isfolder(evidenceDir),'P6N6:RefuseExistingEvidence', ...
    'Refusing to reuse an existing evidence directory: %s',evidenceDir);
[mkdirStatus,mkdirMessage] = mkdir(evidenceDir);
assert(mkdirStatus,'P6N6:EvidenceDirectoryCreateFailed','%s',mkdirMessage);

outputNames = {'configuration.mat','source_sha256.csv', ...
    'source_hash_verification.mat','source_hash_verification.csv', ...
    'preflight.mat','preflight.csv','candidate_records.mat', ...
    'candidate_records.csv','simulator_call_ledger.mat', ...
    'simulator_call_ledger.csv','gwo_solver_outputs.mat', ...
    'gwo_convergence.mat','gwo_convergence.csv','summary.mat', ...
    'summary_checks.csv','error.mat'};
for k = 1:numel(outputNames)
    assert(~isfile(fullfile(evidenceDir,outputNames{k})), ...
        'P6N6:RefuseOverwrite','Refusing to overwrite evidence file %s.', ...
        outputNames{k});
end

originalPath = path;
originalRng = rng;
originalPwd = pwd;
originalFigures = findall(groot,'Type','figure');
outerCleanup = onCleanup(@() restoreEnvironment( ...
    originalPath,originalRng,originalPwd,originalFigures));

addpath(runDir,'-begin');
assert(samePath(which('section001_v2_config'), ...
    fullfile(runDir,'section001_v2_config.m')), ...
    'P6N6:ConfigPathMismatch','Scene configuration resolved unexpectedly.');
assert(samePath(which('decode_section001_v2_candidate'), ...
    fullfile(runDir,'decode_section001_v2_candidate.m')), ...
    'P6N6:DecoderPathMismatch','Shared Decoder resolved unexpectedly.');
assert(samePath(which('make_section001_v2_objective'), ...
    fullfile(runDir,'make_section001_v2_objective.m')), ...
    'P6N6:ObjectivePathMismatch','Shared ObjectiveFcn resolved unexpectedly.');

cfg = section001_v2_config(sourceRoot);
assert(strcmp(cfg.SourceCommit,pinnedCommit), ...
    'P6N6:WrongSimulatorCommit','Scene config does not pin the approved source.');
assert(strcmpi(cfg.CycleMode,'Fixed') && ...
    cfg.DecisionDimension == cfg.PhaseCount-1, ...
    'P6N6:UnsupportedSceneEncoding', ...
    'Runner expects the N1 fixed-cycle, one-derived-phase interface.');
cfg.MaxSimulatorCalls = maxSimulatorCalls;

% Verify each pinned source file against the N1 21-file SHA-256 manifest.
sourceManifestTable = readCsvBySchema(sourceManifest, ...
    {'RelativePath','SHA256'},{'string','string'},21, ...
    'P6N6:InvalidSourceManifest');
sourceHashVerification = repmat(struct( ...
    'RelativePath',"",'ExpectedSHA256',"",'ActualSHA256',"",'Match',false), ...
    height(sourceManifestTable),1);
for k = 1:height(sourceManifestTable)
    rel = char(sourceManifestTable.RelativePath(k));
    full = fullfile(sourceRoot,rel);
    assert(isfile(full),'P6N6:MissingPinnedSourceFile', ...
        'Pinned source file is missing: %s',rel);
    actualHash = sha256File(full);
    expectedHash = upper(string(sourceManifestTable.SHA256(k)));
    sourceHashVerification(k) = struct('RelativePath',string(rel), ...
        'ExpectedSHA256',expectedHash,'ActualSHA256',actualHash, ...
        'Match',strcmpi(actualHash,expectedHash));
end
assert(all([sourceHashVerification.Match]), ...
    'P6N6:SourceHashMismatch', ...
    'At least one Simulator file differs from the N1 source manifest.');
sourceManifestCopy = fullfile(evidenceDir,'source_sha256.csv');
copyfile(sourceManifest,sourceManifestCopy);
sourceManifestCopyTable = readCsvBySchema(sourceManifestCopy, ...
    {'RelativePath','SHA256'},{'string','string'},21, ...
    'P6N6:CopiedSourceManifest');
assert(isequaln(sourceManifestCopyTable,sourceManifestTable), ...
    'P6N6:CopiedSourceManifestMismatch', ...
    'Copied source SHA-256 manifest differs from the validated source manifest.');
writeSourceHashVerification(sourceHashVerification, ...
    fullfile(evidenceDir,'source_hash_verification.mat'), ...
    fullfile(evidenceDir,'source_hash_verification.csv'));

nvars = cfg.DecisionDimension;
lb = cfg.PhaseLowerBoundSeconds(1:nvars);
ub = cfg.PhaseUpperBoundSeconds(1:nvars);
feasiblePlans = enumerateFeasiblePlans(cfg);
assert(~isempty(feasiblePlans),'P6N6:NoFeasiblePlans', ...
    'Scene bounds and fixed total produced no legal integer plans.');

% Preserve e5a546c legal initialization and independent GWO random stream.
gwoStream = RandStream('mt19937ar','Seed',optimizerSeed);
initialPlanIndices = randi(gwoStream,size(feasiblePlans,1), ...
    populationSize,1);
initialPopulation = feasiblePlans(initialPlanIndices,1:nvars);
initialDecoded = cell(populationSize,1);
for k = 1:populationSize
    initialDecoded{k} = decode_section001_v2_candidate( ...
        initialPopulation(k,:),cfg);
    assert(initialDecoded{k}.feasible && ...
        isequal(initialDecoded{k}.effectiveX, ...
            feasiblePlans(initialPlanIndices(k),:)), ...
        'P6N6:InitialPopulationDecoderMismatch', ...
        'Legal-plan initialization did not survive the shared Decoder.');
end

% Decoder/projection preflight is simulator-free.
decoderProbeRawX = cfg.InitialSignalPlan(1:nvars);
decoderProbe = decode_section001_v2_candidate(decoderProbeRawX,cfg);
projectionProbeRawX = ub + max(1,ub-lb);
projectionProbeX = projectToFeasible( ...
    projectionProbeRawX,feasiblePlans,cfg);
projectionProbeDecoded = decode_section001_v2_candidate( ...
    projectionProbeX,cfg);
assert(decoderProbe.feasible && ...
    isequal(decoderProbe.effectiveX,cfg.InitialSignalPlan), ...
    'P6N6:DecoderPreflightFailed','N1 initial-plan Decoder preflight failed.');
assert(projectionProbeDecoded.feasible, ...
    'P6N6:ProjectionPreflightFailed', ...
    'Nearest-feasible projection failed the shared Decoder.');

settings = struct();
settings.Solver = 'P6-N6 isolated GWO integration runner';
settings.SourceGWOCommit = ...
    'e5a546c367ca72c7f69b3deb4704452f48a95c0f';
settings.SourceGWOFile = 'Optimization/GWO/run_gwo.m';
settings.SourceGWOFileBlobSHA = '5afb03d7b41e08813e491d97b5d50abb628e2993';
settings.SimulatorCommit = cfg.SourceCommit;
settings.SearchDimension = nvars;
settings.PhaseCount = cfg.PhaseCount;
settings.LB = lb;
settings.UB = ub;
settings.PopulationSize = populationSize;
settings.MaxIterations = maxIterations;
settings.ObjectiveHardLimit = maxObjectiveCalls;
settings.SimulatorHardLimit = maxSimulatorCalls;
settings.OptimizerStream = 'mt19937ar';
settings.OptimizerSeed = optimizerSeed;
settings.TrafficSeed = cfg.TrafficSeed;
settings.Initialization = ...
    'Uniform sampling from enumerated feasible plans, with replacement';
settings.Integerization = 'round each independent GWO position';
settings.Projection = ...
    'nearest feasible full phase plan by squared Euclidean distance';
settings.CsvStringEncoding = csvStringEncoding();
settings.LeaderSelection = 'Alpha/Beta/Delta sorted by current generation cost';
settings.UpdateRule = ...
    'linear a; standard A/C/D and X1/X2/X3 mean update';
settings.CachedDuplicateFitness = false;
settings.ExtraInitialOrBestEvaluations = false;
settings.N1Decoder = 'decode_section001_v2_candidate';
settings.N1ObjectiveAdapter = 'make_section001_v2_objective';
settings.SceneConfig = cfg;

preflight = struct();
preflight.InitialPlanRawX = decoderProbeRawX;
preflight.InitialPlanEffectiveX = decoderProbe.effectiveX;
preflight.InitialPlanFeasible = decoderProbe.feasible;
preflight.InitialPopulation = initialPopulation;
preflight.InitialEffectivePlans = cellfun( ...
    @(d)d.effectiveX,initialDecoded,'UniformOutput',false);
preflight.AllInitialPlansFeasible = all(cellfun( ...
    @(d)d.feasible,initialDecoded));
preflight.FeasiblePlanCount = size(feasiblePlans,1);
preflight.ProjectionProbeRawX = projectionProbeRawX;
preflight.ProjectionProbeX = projectionProbeX;
preflight.ProjectionProbeEffectiveX = projectionProbeDecoded.effectiveX;
preflight.ProjectionProbeFeasible = projectionProbeDecoded.feasible;
preflight.SimulatorCallsBeforeSolver = 0;
preflight.Purpose = ...
    'Decoder and projection checks only; no Simulator or ObjectiveFcn call.';
gwoStreamStateAfterInitialization = gwoStream.State;
save(fullfile(evidenceDir,'configuration.mat'), ...
    'cfg','settings','initialPopulation','initialPlanIndices', ...
    'initialDecoded','feasiblePlans','gwoStreamStateAfterInitialization', ...
    '-v7.3');
save(fullfile(evidenceDir,'preflight.mat'),'preflight','-v7.3');
writePreflightCsv(preflight,fullfile(evidenceDir,'preflight.csv'));

[sceneObjective,getAdapterRecords,getSimulatorCallCount] = ...
    make_section001_v2_objective(cfg);
candidateRecords = repmat(emptyCandidateRecord(),0,1);
objectiveAttempts = 0;
sharedObjectiveCalls = 0;
objectiveReturns = 0;
infeasibleCandidates = 0;
runnerBudgetRejections = 0;
solverFunctionEvaluations = 0;xBest = [];
fBest = NaN;
gwoHistory = zeros(0,2);
gwoConvergenceRecords = repmat(emptyConvergenceRecord(),0,1);
solverOutput = struct('IterationsCompleted',0,'FunctionEvaluations',0, ...
    'PopulationSize',populationSize,'MaxIterations',maxIterations, ...
    'Message',"GWO did not return.");
solverReturned = false;
solverErrorIdentifier = '';
solverErrorMessage = '';
solverErrorStack = [];
solverTimer = tic;

try
    [xBest,fBest,gwoHistory,gwoConvergenceRecords,solverOutput] = ...
        gwoSearch(populationSize,maxIterations,initialPopulation, ...
        gwoStream,feasiblePlans,cfg,@objectiveWrapper);
    solverReturned = true;
catch ME
    solverErrorIdentifier = ME.identifier;
    solverErrorMessage = ME.message;
    solverErrorStack = ME.stack;
end
solverElapsedSeconds = toc(solverTimer);
solverOutput.FunctionEvaluations = solverFunctionEvaluations;
solverOutput.ObjectiveAttempts = objectiveAttempts;

% Preserve raw GWO outputs before any derived summary.
save(fullfile(evidenceDir,'gwo_solver_outputs.mat'), ...
    'xBest','fBest','gwoHistory','gwoConvergenceRecords', ...
    'solverOutput','solverReturned','solverErrorIdentifier', ...
    'solverErrorMessage','solverErrorStack','solverElapsedSeconds', ...
    'solverFunctionEvaluations','objectiveAttempts','-v7.3');

clear outerCleanup;
outerPathRestored = isequal(path,originalPath);
outerRngRestored = isequaln(rng,originalRng);
outerPwdRestored = strcmp(pwd,originalPwd);
outerFiguresPreserved = figuresMatch(originalFigures);

adapterRecords = getAdapterRecords();
simulatorCalls = getSimulatorCallCount();
saveCandidateArtifacts(adapterRecords);
writeConvergenceArtifacts(gwoHistory,gwoConvergenceRecords,evidenceDir);
writeSimulatorLedgerMat(fullfile(evidenceDir,'simulator_call_ledger.mat'), ...
    adapterRecords,simulatorCalls);

if isempty(candidateRecords)
    feasibleMask = false(0,1);
    trueCosts = zeros(0,1);
    iterations = zeros(0,1);
    statuses = strings(0,1);
else
    feasibleMask = logical([candidateRecords.Feasible])';
    trueCosts = double([candidateRecords.TrueCost])';
    iterations = double([candidateRecords.Iteration])';
    statuses = string({candidateRecords.Status})';
end
successfulCandidateMask = statuses == "PASS" & feasibleMask & ...
    isfinite(trueCosts);
successfulCandidates = candidateRecords(successfulCandidateMask);
successfulPlans = strings(numel(successfulCandidates),1);
for k = 1:numel(successfulCandidates)
    successfulPlans(k) = string(mat2str( ...
        successfulCandidates(k).EffectiveX));
end
distinctSuccessfulPlans = unique(successfulPlans);

if isempty(adapterRecords)
    adapterStatuses = strings(0,1);
    simulatorAttempted = false(0,1);
    simulatorCompleted = false(0,1);
else
    adapterStatuses = string({adapterRecords.Status})';
    simulatorAttempted = logical([adapterRecords.SimulatorCallAttempted])';
    simulatorCompleted = logical([adapterRecords.SimulatorCallCompleted])';
end
successfulSimulatorCalls = sum(simulatorCompleted & adapterStatuses == "PASS");
failedSimulatorCalls = sum(simulatorAttempted & adapterStatuses ~= "PASS");
adapterBudgetRejections = sum(adapterStatuses == "BUDGET_REJECTED");
budgetRejections = runnerBudgetRejections + adapterBudgetRejections;

bestObservedRecord = emptyCandidateRecord();
bestObservedRecordIndex = 0;
if any(successfulCandidateMask)
    successfulIndices = find(successfulCandidateMask);
    [~,localBest] = min(trueCosts(successfulCandidateMask));
    bestObservedRecordIndex = successfulIndices(localBest);
    bestObservedRecord = candidateRecords(bestObservedRecordIndex);
end
solverAlphaMatchesLedger = false;
if solverReturned && ~isempty(xBest) && isfinite(fBest)
    solverAlphaMatchesLedger = any(arrayfun(@(r) ...
        r.Status == "PASS" && isequal(r.RawX,xBest) && ...
        abs(r.TrueCost-fBest) <= 1e-9*max(1,abs(fBest)), ...
        candidateRecords));
end
postInitialSuccessful = any(successfulCandidateMask & iterations > 1);
allSuccessfulPlansLegal = true;
for k = find(successfulCandidateMask)'
    plan = candidateRecords(k).EffectiveX;
    allSuccessfulPlansLegal = allSuccessfulPlansLegal && ...
        numel(plan) == cfg.PhaseCount && all(plan == round(plan)) && ...
        all(plan >= cfg.PhaseLowerBoundSeconds) && ...
        all(plan <= cfg.PhaseUpperBoundSeconds) && ...
        abs(sum(plan)-cfg.TotalGreenSeconds) <= cfg.ConstraintTolerance;
end

checks = struct();
checks.SolverReturned = solverReturned;
checks.AllInitialPlansFeasible = preflight.AllInitialPlansFeasible;
checks.DecoderPreflightPassed = ...
    preflight.InitialPlanFeasible && preflight.ProjectionProbeFeasible;
checks.SearchDimensionIsThree = nvars == 3;
checks.AllSuccessfulPlansLegal = allSuccessfulPlansLegal;
checks.SolverFunctionEvaluationsWithinLimit = ...
    solverFunctionEvaluations <= maxObjectiveCalls;
checks.ObjectiveCallsWithinHardLimit = ...
    objectiveAttempts <= maxObjectiveCalls && ...
    sharedObjectiveCalls <= maxObjectiveCalls;
checks.SimulatorCallsWithinHardLimit = simulatorCalls <= maxSimulatorCalls;
checks.RealCostPlansAtLeastTwo = numel(distinctSuccessfulPlans) >= 2;
checks.PostInitialGenerationHasRealCost = postInitialSuccessful;
checks.AlphaResultMatchesCandidateLedger = solverAlphaMatchesLedger;
checks.PathRestored = outerPathRestored;
checks.RngRestored = outerRngRestored;
checks.WorkingDirectoryRestored = outerPwdRestored;
checks.FiguresPreserved = outerFiguresPreserved;
checks.NoBudgetRejections = budgetRejections == 0;
checks.FullPlannedBudgetEvaluated = ...
    solverFunctionEvaluations == maxObjectiveCalls && ...
    objectiveReturns == maxObjectiveCalls;
if isempty(candidateRecords)
    sharedObjectiveRecorded = 0;
else
    sharedObjectiveRecorded = sum([candidateRecords.SharedObjectiveCalled]);
end
checks.CandidateAndAdapterCallCountsMatch = ...
    sharedObjectiveCalls == sharedObjectiveRecorded;

summary = struct();
summary.EventID = 'P-6-N6-GWO';
summary.Branch = 'experiment/stage3-section001-v2';
summary.RepositoryHead = '09f3ad8a5c2bf03cdeb2ae8602e56a3757e2d53a';
summary.SourceGWOCommit = settings.SourceGWOCommit;
summary.SourceGWOFileBlobSHA = settings.SourceGWOFileBlobSHA;
summary.SimulatorCommit = cfg.SourceCommit;
summary.SceneConfig = cfg;
summary.Settings = settings;
summary.ObjectiveAttempts = objectiveAttempts;
summary.SharedObjectiveCalls = sharedObjectiveCalls;
summary.ObjectiveReturns = objectiveReturns;
summary.SolverFunctionEvaluations = solverFunctionEvaluations;
summary.InfeasibleCandidates = infeasibleCandidates;
summary.RealSimulatorCalls = simulatorCalls;
summary.SuccessfulSimulatorCalls = successfulSimulatorCalls;
summary.FailedSimulatorCalls = failedSimulatorCalls;
summary.RunnerBudgetRejections = runnerBudgetRejections;
summary.AdapterBudgetRejections = adapterBudgetRejections;
summary.TotalBudgetRejections = budgetRejections;
summary.DistinctSuccessfulPlans = distinctSuccessfulPlans;
summary.SolverAlphaRawX = xBest;
summary.SolverAlphaCost = fBest;
summary.BestObservedRecordIndex = bestObservedRecordIndex;
summary.BestObservedRawX = bestObservedRecord.RawX;
summary.BestObservedEffectiveX = bestObservedRecord.EffectiveX;
summary.BestObservedTrueCost = bestObservedRecord.TrueCost;
summary.SolverOutput = solverOutput;
summary.SolverElapsedSeconds = solverElapsedSeconds;
summary.SourceHashVerification = sourceHashVerification;
summary.EnvironmentRestoration = struct( ...
    'Path',outerPathRestored,'RNG',outerRngRestored, ...
    'WorkingDirectory',outerPwdRestored,'Figures',outerFiguresPreserved);
summary.Checks = checks;
summary.PreliminaryIntegrationOnly = true;
summary.NotFormalStabilityOrPerformanceTest = true;
checkValues = writeSummaryArtifacts(summary,candidateRecords, ...
    adapterRecords,preflight,sourceHashVerification,evidenceDir);

if ~solverReturned || any(~checkValues)
    save(fullfile(evidenceDir,'error.mat'), ...
        'solverErrorIdentifier','solverErrorMessage','solverErrorStack', ...
        'checks','summary','-v7.3');
    fprintf('P6N6_STATUS=FAIL_OR_LIMITED\n');
    fprintf('P6N6_EVIDENCE_DIR=%s\n',evidenceDir);
    error('P6N6:AcceptanceChecksFailed', ...
        'One or more bounded integration checks failed; see saved evidence.');
end

fprintf('P6N6_STATUS=PASS_WITH_LIMITATIONS\n');
fprintf('P6N6_EVIDENCE_DIR=%s\n',evidenceDir);
fprintf('P6N6_OBJECTIVE_CALLS=%d\n',sharedObjectiveCalls);
fprintf('P6N6_SIMULATOR_CALLS=%d\n',simulatorCalls);
fprintf('P6N6_BEST_OBSERVED_COST=%.12g\n', ...
    bestObservedRecord.TrueCost);
fprintf('P6N6_SOLVER_ALPHA_COST=%.12g\n',fBest);

    function cost = objectiveWrapper(rawX,iteration,wolfIndex, ...
            preProjectionRawX,projectedPosition)
        rec = emptyCandidateRecord();
        rec.Evaluation = objectiveAttempts + 1;
        rec.Iteration = iteration;
        rec.WolfIndex = wolfIndex;
        rec.PreProjectionRawX = preProjectionRawX;
        rec.ProjectedPosition = projectedPosition;
        rec.RawX = rawX;
        started = tic;
        objectiveAttempts = objectiveAttempts + 1;

        if objectiveAttempts > maxObjectiveCalls
            runnerBudgetRejections = runnerBudgetRejections + 1;
            rec.ValueKind = "OBJECTIVE_REQUEST_BLOCKED";
            rec.Status = "BUDGET_REJECTED";
            rec.ErrorIdentifier = "P6N6:ObjectiveBudgetExceeded";
            rec.ErrorMessage = ...
                "GWO request blocked before shared ObjectiveFcn entry.";
            rec.ElapsedSeconds = toc(started);
            candidateRecords(end+1,1) = rec;
            saveCandidateArtifacts(getAdapterRecords());
            error(char(rec.ErrorIdentifier),'%s',char(rec.ErrorMessage));
        end

        decoded = decode_section001_v2_candidate(rawX,cfg);
        rec.EffectiveX = decoded.effectiveX;
        rec.Feasible = decoded.feasible;
        rec.ViolationReasons = strjoin(decoded.violationReasons,' | ');
        if ~decoded.feasible
            infeasibleCandidates = infeasibleCandidates + 1;
            rec.ValueKind = "INFEASIBLE_NO_SIMULATOR";
            rec.Status = "INFEASIBLE_NO_SIMULATOR";
            rec.ErrorIdentifier = "P6N6:ProjectedCandidateInfeasible";
            rec.ErrorMessage = char(rec.ViolationReasons);
            rec.ElapsedSeconds = toc(started);
            candidateRecords(end+1,1) = rec;
            saveCandidateArtifacts(getAdapterRecords());
            error(char(rec.ErrorIdentifier), ...
                'GWO projection produced an infeasible candidate: %s', ...
                char(rec.ErrorMessage));
        end

        if getSimulatorCallCount() >= maxSimulatorCalls
            runnerBudgetRejections = runnerBudgetRejections + 1;
            rec.ValueKind = "SIMULATOR_REQUEST_BLOCKED";
            rec.Status = "BUDGET_REJECTED";
            rec.ErrorIdentifier = "P6N6:SimulatorBudgetExceeded";
            rec.ErrorMessage = ...
                "Candidate blocked before shared ObjectiveFcn entry.";
            rec.ElapsedSeconds = toc(started);
            candidateRecords(end+1,1) = rec;
            saveCandidateArtifacts(getAdapterRecords());
            error(char(rec.ErrorIdentifier),'%s',char(rec.ErrorMessage));
        end

        sharedObjectiveCalls = sharedObjectiveCalls + 1;
        rec.SharedObjectiveCalled = true;
        simulatorCallsBefore = getSimulatorCallCount();
        try
            cost = sceneObjective(rawX);
            objectiveReturns = objectiveReturns + 1;
            solverFunctionEvaluations = solverFunctionEvaluations + 1;
            rec.ValueKind = "TRUE_COST";
            rec.TrueCost = double(cost);
            rec.Status = "PASS";
        catch ME
            rec.ValueKind = "NO_COST";
            rec.Status = "ERROR";
            rec.ErrorIdentifier = string(ME.identifier);
            rec.ErrorMessage = string(ME.message);
            rec.ElapsedSeconds = toc(started);
            simulatorCallsAfter = getSimulatorCallCount();
            if simulatorCallsAfter > simulatorCallsBefore
                rec.SimulatorCallIndex = simulatorCallsAfter;
            end
            rec.SimulatorCallsAfter = simulatorCallsAfter;
            candidateRecords(end+1,1) = rec;
            saveCandidateArtifacts(getAdapterRecords());
            rethrow(ME);
        end

        simulatorCallsAfter = getSimulatorCallCount();
        if simulatorCallsAfter > simulatorCallsBefore
            rec.SimulatorCallIndex = simulatorCallsAfter;
        end
        rec.SimulatorCallsAfter = simulatorCallsAfter;
        rec.ElapsedSeconds = toc(started);
        candidateRecords(end+1,1) = rec;
        saveCandidateArtifacts(getAdapterRecords());
    end

    function saveCandidateArtifacts(adapterSnapshot)
        counts = struct('ObjectiveAttempts',objectiveAttempts, ...
            'SharedObjectiveCalls',sharedObjectiveCalls, ...
            'ObjectiveReturns',objectiveReturns, ...
            'SolverFunctionEvaluations',solverFunctionEvaluations, ...
            'InfeasibleCandidates',infeasibleCandidates, ...
            'RunnerBudgetRejections',runnerBudgetRejections);
        writeCandidateCheckpoint( ...
            fullfile(evidenceDir,'candidate_records.mat'), ...
            candidateRecords,adapterSnapshot,counts);
        writeCandidateCsv(candidateRecords, ...
            fullfile(evidenceDir,'candidate_records.csv'));
        writeSimulatorLedger(adapterSnapshot, ...
            fullfile(evidenceDir,'simulator_call_ledger.csv'));
        writeSimulatorLedgerMat( ...
            fullfile(evidenceDir,'simulator_call_ledger.mat'), ...
            adapterSnapshot,getSimulatorCallCount());
    end
end

function plans = enumerateFeasiblePlans(cfg)
nvars = cfg.DecisionDimension;
nphases = cfg.PhaseCount;
assert(nvars == nphases-1, ...
    'P6N6:InvalidDimensions','Expected one derived final phase.');
integerLower = ceil(cfg.PhaseLowerBoundSeconds(:)');
integerUpper = floor(cfg.PhaseUpperBoundSeconds(:)');
assert(numel(integerLower)==nphases && numel(integerUpper)==nphases && ...
    all(integerLower<=integerUpper), ...
    'P6N6:InvalidBounds','Scene integer bounds are inconsistent.');
axes = cell(1,nvars);
for k = 1:nvars
    axes{k} = integerLower(k):integerUpper(k);
end
grid = cell(1,nvars);
[grid{:}] = ndgrid(axes{:});
nRows = numel(grid{1});
prefix = zeros(nRows,nvars);
for k = 1:nvars
    prefix(:,k) = grid{k}(:);
end
last = cfg.TotalGreenSeconds-sum(prefix,2);
valid = last>=integerLower(end) & last<=integerUpper(end);
plans = [prefix(valid,:),last(valid)];
assert(~isempty(plans) && all(sum(plans,2)==cfg.TotalGreenSeconds) && ...
    all(plans>=integerLower & plans<=integerUpper,'all'), ...
    'P6N6:PlanEnumerationFailure', ...
    'Enumerated plans failed the fixed-cycle constraints.');
end

function projected = projectToFeasible(rawX,feasiblePlans,cfg)
nvars = cfg.DecisionDimension;
if ~isnumeric(rawX) || ~isreal(rawX) || numel(rawX)~=nvars || ...
        any(~isfinite(rawX(:)))
    error('P6N6:InvalidProjectionInput', ...
        'Projection input must be a finite real vector of scene dimension.');
end
rawX = round(double(rawX(:)'));
rawPlan = [rawX,cfg.TotalGreenSeconds-sum(rawX)];
dist2 = sum((feasiblePlans-rawPlan).^2,2);
[~,idx] = min(dist2);
projected = feasiblePlans(idx,1:nvars);
decoded = decode_section001_v2_candidate(projected,cfg);
if ~decoded.feasible || ...
        ~isequal(decoded.effectiveX,feasiblePlans(idx,:))
    error('P6N6:ProjectionInvariantFailed', ...
        'Nearest-feasible projection did not survive the shared Decoder.');
end
end

function [alphaPosition,alphaScore,history,convergenceRecords,output] = ...
    gwoSearch(populationSize,maxIterations,initialPopulation,gwoStream, ...
    feasiblePlans,cfg,objectiveFcn)
nvars = cfg.DecisionDimension;
positions = initialPopulation;
rawPositions = initialPopulation;
history = zeros(maxIterations,2);
convergenceRecords = repmat(emptyConvergenceRecord(),maxIterations,1);
alphaPosition = [];
alphaScore = NaN;
bestObservedCost = Inf;
functionEvaluations = 0;

for iteration = 1:maxIterations
    fitness = zeros(populationSize,1);
    for wolfIndex = 1:populationSize
        preProjection = rawPositions(wolfIndex,:);
        positions(wolfIndex,:) = projectToFeasible( ...
            preProjection,feasiblePlans,cfg);
        fitness(wolfIndex) = objectiveFcn( ...
            positions(wolfIndex,:),iteration,wolfIndex, ...
            preProjection,positions(wolfIndex,:));
        functionEvaluations = functionEvaluations+1;
        if fitness(wolfIndex) < bestObservedCost
            bestObservedCost = fitness(wolfIndex);
        end
    end

    [sortedFitness,order] = sort(fitness,'ascend');
    alphaScore = sortedFitness(1);
    alphaPosition = positions(order(1),:);
    history(iteration,:) = [iteration,alphaScore];
    convergenceRecords(iteration) = struct( ...
        'Iteration',iteration,'AlphaRawX',alphaPosition, ...
        'AlphaCost',alphaScore,'BestObservedCost',bestObservedCost, ...
        'FunctionEvaluations',functionEvaluations);

    % e5a546c GWO: linear a, standard A/C/D and X1/X2/X3 mean update.
    a = 2-iteration*(2/maxIterations);
    nextRawPositions = zeros(size(positions));
    nextPositions = zeros(size(positions));
    alpha = positions(order(1),:);
    beta = positions(order(min(2,populationSize)),:);
    delta = positions(order(min(3,populationSize)),:);
    for wolfIndex = 1:populationSize
        updated = positions(wolfIndex,:);
        for coordinate = 1:nvars
            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A1 = 2*a*r1-a; C1 = 2*r2;
            DAlpha = abs(C1*alpha(coordinate)- ...
                positions(wolfIndex,coordinate));
            X1 = alpha(coordinate)-A1*DAlpha;

            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A2 = 2*a*r1-a; C2 = 2*r2;
            DBeta = abs(C2*beta(coordinate)- ...
                positions(wolfIndex,coordinate));
            X2 = beta(coordinate)-A2*DBeta;

            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A3 = 2*a*r1-a; C3 = 2*r2;
            DDelta = abs(C3*delta(coordinate)- ...
                positions(wolfIndex,coordinate));
            X3 = delta(coordinate)-A3*DDelta;

            updated(coordinate) = round((X1+X2+X3)/3);
        end
        nextRawPositions(wolfIndex,:) = updated;
        nextPositions(wolfIndex,:) = projectToFeasible( ...
            updated,feasiblePlans,cfg);
    end
    positions = nextPositions;
    rawPositions = nextRawPositions;

    fprintf('GWO iteration %d/%d: generation Alpha %.2f s; best observed %.2f s\n', ...
        iteration,maxIterations,alphaScore,bestObservedCost);
end

output = struct('IterationsCompleted',maxIterations, ...
    'FunctionEvaluations',functionEvaluations, ...
    'PopulationSize',populationSize,'MaxIterations',maxIterations, ...
    'Message',"Reached configured iteration limit.", ...
    'TerminationReason',"Configured iteration limit reached.");
end

function record = emptyCandidateRecord()
record = struct('Evaluation',0,'Iteration',0,'WolfIndex',0, ...
    'PreProjectionRawX',[],'ProjectedPosition',[],'RawX',[], ...
    'EffectiveX',[],'Feasible',false,'ViolationReasons',"", ...
    'SharedObjectiveCalled',false,'ValueKind',"",'TrueCost',NaN, ...
    'Status',"NOT_RUN",'SimulatorCallIndex',0,'SimulatorCallsAfter',0, ...
    'ElapsedSeconds',NaN,'ErrorIdentifier',"",'ErrorMessage',"");
end

function record = emptyConvergenceRecord()
record = struct('Iteration',0,'AlphaRawX',[],'AlphaCost',NaN, ...
    'BestObservedCost',NaN,'FunctionEvaluations',0);
end

function readback = writeCandidateCsv(records,filePath)
names = {'Evaluation','Iteration','WolfIndex','PreProjectionRawX', ...
    'ProjectedPosition','RawX','EffectiveX','Feasible','ViolationReasons', ...
    'SharedObjectiveCalled','ValueKind','TrueCost','Status', ...
    'SimulatorCallIndex','SimulatorCallsAfter','ElapsedSeconds', ...
    'ErrorIdentifier','ErrorMessage'};
if isempty(records)
    types = {'double','double','double','string','string','string','string', ...
        'logical','string','logical','string','double','string','double', ...
        'double','double','string','string'};
    T = table('Size',[0 numel(names)],'VariableTypes',types, ...
        'VariableNames',names);
else
    n = numel(records);
    pre = strings(n,1); projected = strings(n,1);
    raw = strings(n,1); effective = strings(n,1);
    for k = 1:n
        pre(k) = string(mat2str(records(k).PreProjectionRawX,17));
        projected(k) = string(mat2str(records(k).ProjectedPosition,17));
        raw(k) = string(mat2str(records(k).RawX,17));
        effective(k) = string(mat2str(records(k).EffectiveX,17));
    end
    T = table([records.Evaluation]',[records.Iteration]', ...
        [records.WolfIndex]',pre,projected,raw,effective, ...
        [records.Feasible]',string({records.ViolationReasons})', ...
        [records.SharedObjectiveCalled]',string({records.ValueKind})', ...
        [records.TrueCost]',string({records.Status})', ...
        [records.SimulatorCallIndex]',[records.SimulatorCallsAfter]', ...
        [records.ElapsedSeconds]',string({records.ErrorIdentifier})', ...
        string({records.ErrorMessage})','VariableNames',names);
end
readback = writeCsvAndReadback(T,filePath,'CandidateCsv');
end

function readback = writeSimulatorLedger(records,filePath)
names = {'Evaluation','RawX','EffectiveX','Feasible', ...
    'SimulatorCallAttempted','SimulatorCallCompleted','SimulatorCallIndex', ...
    'SimulatorCallCount','Cost','CompletedVehicles','RemainingActive', ...
    'SimulationSeconds','CycleDurationSeconds','TrafficSeed', ...
    'VisualizationEnabled','Status','ErrorIdentifier','ErrorMessage', ...
    'PathRestored','RngRestored','FiguresPreserved'};
if isempty(records)
    types = {'double','string','string','logical','logical','logical', ...
        'double','double','double','double','double','double','double', ...
        'double','logical','string','string','string','logical','logical','logical'};
    T = table('Size',[0 numel(names)],'VariableTypes',types, ...
        'VariableNames',names);
else
    n = numel(records);
    raw = strings(n,1); effective = strings(n,1);
    for k = 1:n
        raw(k) = string(mat2str(records(k).RawX,17));
        effective(k) = string(mat2str(records(k).EffectiveX,17));
    end
    T = table([records.Evaluation]',raw,effective,[records.Feasible]', ...
        [records.SimulatorCallAttempted]',[records.SimulatorCallCompleted]', ...
        [records.SimulatorCallIndex]',[records.SimulatorCallCount]', ...
        [records.Cost]',[records.CompletedVehicles]', ...
        [records.RemainingActive]',[records.SimulationSeconds]', ...
        [records.CycleDurationSeconds]',[records.TrafficSeed]', ...
        [records.VisualizationEnabled]',string({records.Status})', ...
        string({records.ErrorIdentifier})',string({records.ErrorMessage})', ...
        [records.PathRestored]',[records.RngRestored]', ...
        [records.FiguresPreserved]','VariableNames',names);
end
readback = writeCsvAndReadback(T,filePath,'SimulatorLedgerCsv');
end

function readback = writePreflightCsv(preflight,filePath)
probe = table(["initial plan";"projection probe"], ...
    [string(mat2str(preflight.InitialPlanRawX,17)); ...
     string(mat2str(preflight.ProjectionProbeRawX,17))], ...
    [string(mat2str(preflight.InitialPlanEffectiveX,17)); ...
     string(mat2str(preflight.ProjectionProbeEffectiveX,17))], ...
    [preflight.InitialPlanFeasible;preflight.ProjectionProbeFeasible], ...
    repmat(double(preflight.SimulatorCallsBeforeSolver),2,1), ...
    'VariableNames', ...
    {'Case','InputRawX','EffectivePlan','Feasible','SimulatorCalls'});
readback = writeCsvAndReadback(probe,filePath,'PreflightCsv');
validatePreflightCsv(readback,2);
end

function readback = writeConvergenceArtifacts(history,records,evidenceDir)
matPath = fullfile(evidenceDir,'gwo_convergence.mat');
save(matPath,'history','records','-v7.3');
matReadback = load(matPath,'history','records');
assert(isequaln(matReadback.history,history) && ...
    isequaln(matReadback.records,records), ...
    'P6N6:ConvergenceMatReadback','Convergence MAT readback changed.');
if isempty(records)
    T = table(zeros(0,1),strings(0,1),zeros(0,1),zeros(0,1), ...
        zeros(0,1),'VariableNames',{'Iteration','AlphaRawX', ...
        'AlphaCost','BestObservedCost','FunctionEvaluations'});
else
    raw = strings(numel(records),1);
    for k = 1:numel(records)
        raw(k) = string(mat2str(records(k).AlphaRawX,17));
    end
    T = table([records.Iteration]',raw,[records.AlphaCost]', ...
        [records.BestObservedCost]',[records.FunctionEvaluations]', ...
        'VariableNames',{'Iteration','AlphaRawX','AlphaCost', ...
        'BestObservedCost','FunctionEvaluations'});
end
readback = writeCsvAndReadback(T, ...
    fullfile(evidenceDir,'gwo_convergence.csv'),'ConvergenceCsv');
end

function readback = writeSourceHashVerification(records,matPath,csvPath)
save(matPath,'records','-v7.3');
matReadback = load(matPath,'records');
assert(isequaln(matReadback.records,records), ...
    'P6N6:SourceHashMatReadback','Source hash MAT readback changed.');
names = {'RelativePath','ExpectedSHA256','ActualSHA256','Match'};
if isempty(records)
    T = table('Size',[0 numel(names)],'VariableTypes', ...
        {'string','string','string','logical'},'VariableNames',names);
else
    T = table(stringStructFieldColumn(records,'RelativePath'), ...
        stringStructFieldColumn(records,'ExpectedSHA256'), ...
        stringStructFieldColumn(records,'ActualSHA256'), ...
        reshape([records.Match],[],1),'VariableNames',names);
end
readback = writeCsvAndReadback(T,csvPath,'SourceHashVerificationCsv');
end

function values = stringStructFieldColumn(records,fieldName)
values = strings(numel(records),1);
for k = 1:numel(records)
    value = records(k).(fieldName);
    if ~isstring(value) || ~isscalar(value)
        error('P6N6:StructStringFieldTypeInvalid', ...
            'Record field %s must be a scalar string; row %d is %s with size %s.', ...
            fieldName,k,class(value),mat2str(size(value)));
    end
    values(k) = value;
end
end

function hash = sha256File(filePath)
fid = fopen(filePath,'rb');
if fid < 0
    error('P6N6:HashFileOpenFailed','Cannot open file for hashing: %s',filePath);
end
fileCleanup = onCleanup(@() fclose(fid));
bytes = fread(fid,Inf,'*uint8');
digest = java.security.MessageDigest.getInstance('SHA-256');
digest.update(typecast(bytes(:),'int8'));
hashBytes = typecast(digest.digest(),'uint8');
hash = upper(string(reshape(dec2hex(hashBytes,2).',1,[])));
clear fileCleanup;
end

function restoreEnvironment(originalPath,originalRng,originalPwd,originalFigures)
currentFigures = findall(groot,'Type','figure');
newFigures = currentFigures(~ismember(currentFigures,originalFigures));
for k = 1:numel(newFigures)
    if isgraphics(newFigures(k))
        close(newFigures(k));
    end
end
path(originalPath);
if isfolder(originalPwd)
    cd(originalPwd);
end
rng(originalRng);
end

function tf = figuresMatch(originalFigures)
currentFigures = findall(groot,'Type','figure');
tf = numel(currentFigures)==numel(originalFigures) && ...
    all(ismember(currentFigures,originalFigures));
end

function tf = samePath(firstPath,secondPath)
firstPath = strrep(char(firstPath),'\','/');
secondPath = strrep(char(secondPath),'\','/');
tf = strcmpi(firstPath,secondPath);
end

function readback = writeCsvAndReadback(T,filePath,label)
assert(istable(T),'P6N6:CsvSourceNotTable', ...
    'CSV source for %s is not a table.',label);
expectedNames = cellstr(string(T.Properties.VariableNames));
expectedTypes = cellstr(string(T.Properties.VariableTypes));
encodedTable = encodeCsvStringValues(T);
writetable(encodedTable,filePath,'Delimiter',',');
readback = readCsvBySchema(filePath,expectedNames,expectedTypes, ...
    height(T),['P6N6:' label]);
readback = decodeCsvStringValues(readback);
verifyCsvTableValues(T,readback,label);
end

function encoding = csvStringEncoding()
encoding = struct('Prefix',"__P6N6_CSV_STRING_PREFIX__", ...
    'EmptyStringCode',"E",'MissingStringCode',"M",'EscapedValueCode',"V", ...
    'Description',['String columns encode empty, missing, and reserved-prefix ', ...
        'values with explicit reversible tokens before CSV write; readback ', ...
        'decodes tokens before data-contract comparison.']);
end

function T = encodeCsvStringValues(T)
encoding = csvStringEncoding();
prefix = encoding.Prefix;
for k = 1:width(T)
    name = T.Properties.VariableNames{k};
    values = T.(name);
    if ~isstring(values)
        continue
    end
    missingMask = ismissing(values);
    emptyMask = false(size(values));
    presentMask = ~missingMask;
    emptyMask(presentMask) = strlength(values(presentMask))==0;
    escapeMask = false(size(values));
    nonemptyMask = presentMask & ~emptyMask;
    escapeMask(nonemptyMask) = startsWith(values(nonemptyMask),prefix);
    values(missingMask) = prefix + encoding.MissingStringCode;
    values(emptyMask) = prefix + encoding.EmptyStringCode;
    values(escapeMask) = prefix + encoding.EscapedValueCode + ...
        values(escapeMask);
    T.(name) = values;
end
end

function T = decodeCsvStringValues(T)
encoding = csvStringEncoding();
prefix = encoding.Prefix;
emptyToken = prefix + encoding.EmptyStringCode;
missingToken = prefix + encoding.MissingStringCode;
escapedPrefix = prefix + encoding.EscapedValueCode;
missingString = strings(1,1);
missingString(1) = missing;
for k = 1:width(T)
    name = T.Properties.VariableNames{k};
    values = T.(name);
    if ~isstring(values)
        continue
    end
    presentMask = ~ismissing(values);
    isEmptyToken = false(size(values));
    isMissingToken = false(size(values));
    isEscapedValue = false(size(values));
    isEmptyToken(presentMask) = values(presentMask)==emptyToken;
    isMissingToken(presentMask) = values(presentMask)==missingToken;
    isEscapedValue(presentMask) = ...
        startsWith(values(presentMask),escapedPrefix);
    values(isEmptyToken) = "";
    values(isMissingToken) = missingString;
    values(isEscapedValue) = extractAfter( ...
        values(isEscapedValue),strlength(escapedPrefix));
    T.(name) = values;
end
end

function T = readCsvBySchema(filePath,expectedNames,expectedTypes, ...
        expectedRows,errorPrefix)
assert(isfile(filePath),'P6N6:CsvFileMissing', ...
    'Expected CSV file is missing: %s',filePath);
expectedNames = reshape(cellstr(string(expectedNames)),1,[]);
expectedTypes = reshape(cellstr(string(expectedTypes)),1,[]);
assert(numel(expectedNames)==numel(expectedTypes), ...
    'P6N6:CsvContractDefinitionInvalid', ...
    'Expected CSV name and type contracts have different widths.');

% Pin comma parsing and preserve exact header labels. Auto-detection can
% select spaces when vector text contains whitespace and split one CSV row.
opts = detectImportOptions(filePath,'Delimiter',',', ...
    'VariableNamingRule','preserve');
actualNames = reshape(cellstr(string(opts.VariableNames)),1,[]);
if ~isequal(actualNames,expectedNames)
    error('P6N6:CsvVariableNamesMismatch', ...
        '%s expected columns {%s}, observed {%s}.',errorPrefix, ...
        strjoin(expectedNames,', '),strjoin(actualNames,', '));
end
opts = setvartype(opts,expectedNames,expectedTypes);
T = readtable(filePath,opts);
actualNames = reshape(cellstr(string(T.Properties.VariableNames)),1,[]);
actualTypes = cellstr(string(T.Properties.VariableTypes));
if ~isequal(actualNames,expectedNames)
    error('P6N6:CsvVariableNamesMismatch', ...
        '%s readback columns changed after import.',errorPrefix);
end
if ~isequal(reshape(actualTypes,1,[]),expectedTypes)
    error('P6N6:CsvVariableTypesMismatch', ...
        '%s readback types do not match the explicit contract.',errorPrefix);
end
for k = 1:numel(expectedNames)
    observedClass = class(T.(expectedNames{k}));
    if ~strcmp(observedClass,expectedTypes{k})
        error('P6N6:CsvVariableTypesMismatch', ...
            '%s.%s expected class %s, observed %s.',errorPrefix, ...
            expectedNames{k},expectedTypes{k},observedClass);
    end
end
if height(T) ~= expectedRows
    error('P6N6:CsvRowCountMismatch', ...
        '%s expected %d rows, observed %d.', ...
        errorPrefix,expectedRows,height(T));
end
end

function verifyCsvTableValues(expected,actual,label)
if ~isequal(expected.Properties.VariableNames, ...
        actual.Properties.VariableNames) || ...
        height(expected) ~= height(actual)
    error('P6N6:CsvReadbackShapeMismatch', ...
        '%s CSV readback changed its table shape or columns.',label);
end
names = expected.Properties.VariableNames;
for k = 1:numel(names)
    name = names{k};
    left = expected.(name);
    right = actual.(name);
    if isnumeric(left)
        if ~isnumeric(right) || ~isequal(size(left),size(right)) || ...
                ~isequal(isnan(left),isnan(right))
            error('P6N6:CsvNumericShapeMismatch', ...
                '%s.%s changed numeric shape or NaN mask.',label,name);
        end
        infLeft = isinf(left);
        infRight = isinf(right);
        if ~isequal(infLeft,infRight) || ...
                ~isequal(left(infLeft),right(infRight))
            error('P6N6:CsvNumericInfinityMismatch', ...
                '%s.%s changed infinite values.',label,name);
        end
        finiteMask = isfinite(left);
        tolerance = 1e-12 .* max(1,abs(left(finiteMask)));
        if any(abs(left(finiteMask)-right(finiteMask)) > tolerance)
            error('P6N6:CsvNumericPrecisionMismatch', ...
                '%s.%s changed beyond the N4 1e-12 relative/absolute floor.', ...
                label,name);
        end
    elseif islogical(left)
        if ~islogical(right) || ~isequal(left,right)
            error('P6N6:CsvLogicalReadbackMismatch', ...
                '%s.%s logical values changed.',label,name);
        end
    elseif isstring(left)
        if ~isstring(right) || ~isequaln(left,right)
            error('P6N6:CsvStringReadbackMismatch', ...
                '%s.%s string values changed.',label,name);
        end
    else
        error('P6N6:CsvUnsupportedVariableType', ...
            '%s.%s has unsupported CSV contract class %s.', ...
            label,name,class(left));
    end
end
end

function validatePreflightCsv(T,expectedRows)
expectedNames = {'Case','InputRawX','EffectivePlan','Feasible', ...
    'SimulatorCalls'};
expectedTypes = {'string','string','string','logical','double'};
actualNames = reshape(cellstr(string(T.Properties.VariableNames)),1,[]);
actualTypes = reshape(cellstr(string(T.Properties.VariableTypes)),1,[]);
if ~isequal(actualNames,expectedNames) || ...
        ~isequal(actualTypes,expectedTypes) || height(T) ~= expectedRows
    error('P6N6:PreflightCsvSchemaInvalid', ...
        'Preflight CSV schema or row count is invalid.');
end
if ~islogical(T.Feasible) || any(~T.Feasible)
    error('P6N6:PreflightPlanInvalid', ...
        'Preflight CSV contains an infeasible or malformed plan flag.');
end
calls = T.SimulatorCalls;
if ~isa(calls,'double') || any(~isfinite(calls)) || ...
        any(calls < 0) || any(calls ~= fix(calls)) || any(calls ~= 0)
    error('P6N6:PreflightSimulatorCallsInvalid', ...
        'Preflight SimulatorCalls must be finite nonnegative integer zeros.');
end
end

function writeCandidateCheckpoint(filePath,candidateRecords, ...
        adapterSnapshot,counts)
objectiveAttempts = counts.ObjectiveAttempts;
sharedObjectiveCalls = counts.SharedObjectiveCalls;
objectiveReturns = counts.ObjectiveReturns;
solverFunctionEvaluations = counts.SolverFunctionEvaluations;
infeasibleCandidates = counts.InfeasibleCandidates;
runnerBudgetRejections = counts.RunnerBudgetRejections;
save(filePath,'candidateRecords','adapterSnapshot','objectiveAttempts', ...
    'sharedObjectiveCalls','objectiveReturns','solverFunctionEvaluations', ...
    'infeasibleCandidates','runnerBudgetRejections','-v7.3');
readback = load(filePath);
if ~isequaln(readback.candidateRecords,candidateRecords) || ...
        ~isequaln(readback.adapterSnapshot,adapterSnapshot) || ...
        readback.objectiveAttempts ~= objectiveAttempts || ...
        readback.sharedObjectiveCalls ~= sharedObjectiveCalls || ...
        readback.objectiveReturns ~= objectiveReturns || ...
        readback.solverFunctionEvaluations ~= solverFunctionEvaluations || ...
        readback.infeasibleCandidates ~= infeasibleCandidates || ...
        readback.runnerBudgetRejections ~= runnerBudgetRejections
    error('P6N6:CandidateCheckpointReadback', ...
        'Candidate checkpoint MAT readback changed its records or counters.');
end
end

function writeSimulatorLedgerMat(filePath,adapterRecords,simulatorCalls)
save(filePath,'adapterRecords','simulatorCalls','-v7.3');
readback = load(filePath,'adapterRecords','simulatorCalls');
if ~isequaln(readback.adapterRecords,adapterRecords) || ...
        ~isequaln(readback.simulatorCalls,simulatorCalls)
    error('P6N6:SimulatorLedgerMatReadback', ...
        'Simulator ledger MAT readback changed its records or call count.');
end
end

function checkValues = writeSummaryArtifacts(summary,candidateRecords, ...
        adapterRecords,preflight,sourceHashVerification,evidenceDir)
filePath = fullfile(evidenceDir,'summary.mat');
save(filePath,'summary','candidateRecords','adapterRecords','preflight', ...
    'sourceHashVerification','-v7.3');
readback = load(filePath,'summary','candidateRecords','adapterRecords', ...
    'preflight','sourceHashVerification');
if ~isequaln(readback.summary,summary) || ...
        ~isequaln(readback.candidateRecords,candidateRecords) || ...
        ~isequaln(readback.adapterRecords,adapterRecords) || ...
        ~isequaln(readback.preflight,preflight) || ...
        ~isequaln(readback.sourceHashVerification,sourceHashVerification)
    error('P6N6:SummaryMatReadback', ...
        'Summary MAT readback changed its result data.');
end
checkValues = writeSummaryChecks(summary.Checks, ...
    fullfile(evidenceDir,'summary_checks.csv'));
end

function checkValues = writeSummaryChecks(checks,filePath)
checkNames = fieldnames(checks);
checkValues = false(numel(checkNames),1);
for k = 1:numel(checkNames)
    value = checks.(checkNames{k});
    if ~islogical(value) || ~isscalar(value)
        error('P6N6:SummaryCheckTypeInvalid', ...
            'Summary check %s must be a logical scalar.',checkNames{k});
    end
    checkValues(k) = value;
end
T = table(string(checkNames),checkValues, ...
    'VariableNames',{'Check','Passed'});
readback = writeCsvAndReadback(T,filePath,'SummaryChecksCsv');
if ~isequaln(readback.Check,string(checkNames)) || ...
        ~isequaln(readback.Passed,checkValues)
    error('P6N6:SummaryChecksReadback', ...
        'Summary checks CSV values changed.');
end
end

function runCsvContractFixture(fixtureDir)
fixtureDir = char(string(fixtureDir));
assert(~isempty(fixtureDir) && ~isfolder(fixtureDir), ...
    'P6N6:FixtureRefuseExisting', ...
    'CSV Fixture directory must be new; refusing to reuse %s.',fixtureDir);
[ok,message] = mkdir(fixtureDir);
assert(ok,'P6N6:FixtureDirectoryCreateFailed','%s',message);

results = repmat(emptyFixtureResult(),0,1);
rowCounts = [0 1 3];
for n = rowCounts
    testID = sprintf('row_contracts_%d',n);
    results = runFixtureCase(results,testID, ...
        @(caseDir) fixtureRowContracts(caseDir,n),fixtureDir);
end
results = runFixtureCase(results,'preflight_writer_actual_schema', ...
    @fixtureActualPreflightWriter,fixtureDir);
results = runFixtureCase(results,'roundtrip_empty_missing_and_reserved_strings', ...
    @fixtureStringNullRoundTrip,fixtureDir);
results = runFixtureCase(results,'reject_wrong_csv_header', ...
    @fixtureRejectWrongHeader,fixtureDir);
results = runFixtureCase(results,'reject_wrong_simulatorcalls_type', ...
    @fixtureRejectWrongType,fixtureDir);
results = runFixtureCase(results,'reject_nonzero_simulatorcalls', ...
    @fixtureRejectNonzeroSimulatorCalls,fixtureDir);
results = runFixtureCase(results,'reject_false_feasibility', ...
    @fixtureRejectInfeasiblePlan,fixtureDir);
results = runFixtureCase(results,'reject_malformed_simulatorcalls_cell', ...
    @fixtureRejectMalformedSimulatorCalls,fixtureDir);
results = runFixtureCase(results,'reject_numeric_precision_loss', ...
    @fixtureRejectNumericPrecisionLoss,fixtureDir);
results = runFixtureCase(results,'reject_nonscalar_hash_string', ...
    @fixtureRejectNonscalarHashString,fixtureDir);

objectiveCalls = 0;
simulatorCalls = 0;
fixtureOnly = true;
resultsTable = fixtureResultsTable(results);
try
    checkedResults = writeCsvAndReadback(resultsTable, ...
        fullfile(fixtureDir,'fixture_results.csv'),'CsvFixtureResults');
    if ~isequaln(checkedResults.TestID,resultsTable.TestID) || ...
            ~isequaln(checkedResults.Passed,resultsTable.Passed)
        error('P6N6:FixtureResultsReadback', ...
            'Fixture results CSV readback changed test IDs or pass flags.');
    end
catch ME
    results(end+1,1) = fixtureResult( ...
        'fixture_results_readback',false,ME.identifier,ME.message);
end
save(fullfile(fixtureDir,'fixture_summary.mat'),'results', ...
    'objectiveCalls','simulatorCalls','fixtureOnly','fixtureDir','-v7.3');
writeFixtureManifest(fixtureDir,results,objectiveCalls,simulatorCalls);

passed = [results.Passed];
fprintf('P6N6_R1_FIXTURE_CASES=%d\n',numel(results));
fprintf('P6N6_R1_FIXTURE_PASSED=%d\n',sum(passed));
fprintf('P6N6_R1_FIXTURE_FAILED=%d\n',sum(~passed));
fprintf('P6N6_R1_OBJECTIVE_CALLS=%d\n',objectiveCalls);
fprintf('P6N6_R1_SIMULATOR_CALLS=%d\n',simulatorCalls);
fprintf('P6N6_R1_FIXTURE_DIR=%s\n',fixtureDir);
if any(~passed)
    error('P6N6:CsvFixtureFailed', ...
        '%d of %d zero-simulator CSV Fixture cases failed; evidence retained.', ...
        sum(~passed),numel(results));
end
fprintf('P6N6_R1_FIXTURE_STATUS=PASS\n');
end

function results = runFixtureCase(results,testID,testFcn,fixtureDir)
caseDir = fullfile(fixtureDir,sprintf('case_%02d_%s', ...
    numel(results)+1,testID));
[ok,message] = mkdir(caseDir);
if ~ok
    results(end+1,1) = fixtureResult(testID,false, ...
        'P6N6:FixtureCaseDirectoryCreateFailed',message);
    return
end
try
    testFcn(caseDir);
    results(end+1,1) = fixtureResult(testID,true,'',"Passed.");
catch ME
    results(end+1,1) = fixtureResult(testID,false, ...
        ME.identifier,ME.message);
end
end

function fixtureRowContracts(caseDir,rowCount)
candidateRecords = fixtureCandidateRecords(rowCount);
adapterRecords = fixtureAdapterRecords(rowCount);
counts = struct('ObjectiveAttempts',0,'SharedObjectiveCalls',0, ...
    'ObjectiveReturns',0,'SolverFunctionEvaluations',0, ...
    'InfeasibleCandidates',0,'RunnerBudgetRejections',0);

writeCandidateCheckpoint(fullfile(caseDir,'candidate_records.mat'), ...
    candidateRecords,adapterRecords,counts);
candidateTable = writeCandidateCsv(candidateRecords, ...
    fullfile(caseDir,'candidate_records.csv'));
assert(height(candidateTable)==rowCount, ...
    'P6N6:FixtureCandidateRows','Candidate row count changed.');
if rowCount > 0
    expectedRaw = string(mat2str(candidateRecords(1).RawX,17));
    assert(candidateTable.RawX(1)==expectedRaw, ...
        'P6N6:FixtureRawXText','17-digit rawX representation changed.');
end

ledgerTable = writeSimulatorLedger(adapterRecords, ...
    fullfile(caseDir,'simulator_call_ledger.csv'));
writeSimulatorLedgerMat(fullfile(caseDir,'simulator_call_ledger.mat'), ...
    adapterRecords,0);
assert(height(ledgerTable)==rowCount && ...
    all(~ledgerTable.SimulatorCallAttempted) && ...
    all(~ledgerTable.SimulatorCallCompleted) && ...
    all(ledgerTable.SimulatorCallCount==0), ...
    'P6N6:FixtureSimulatorLedger','Fixture ledger reports a Simulator call.');

convergenceRecords = fixtureConvergenceRecords(rowCount);
history = zeros(rowCount,2);
if rowCount > 0
    history(:,1) = (1:rowCount)';
end
convergenceTable = writeConvergenceArtifacts( ...
    history,convergenceRecords,caseDir);
assert(height(convergenceTable)==rowCount, ...
    'P6N6:FixtureConvergenceRows','Convergence row count changed.');

hashRecords = fixtureHashRecords(rowCount);
hashTable = writeSourceHashVerification(hashRecords, ...
    fullfile(caseDir,'source_hash_verification.mat'), ...
    fullfile(caseDir,'source_hash_verification.csv'));
assert(height(hashTable)==rowCount, ...
    'P6N6:FixtureSourceHashRows','Source hash row count changed.');

preflightTable = fixturePreflightTable(rowCount);
preflightPath = fullfile(caseDir,'preflight.csv');
preflightReadback = writeCsvAndReadback( ...
    preflightTable,preflightPath,'PreflightCsvFixture');
validatePreflightCsv(preflightReadback,rowCount);

checks = fixtureSummaryChecks(rowCount);
summary = struct('FixtureOnly',true,'ObjectiveCalls',0, ...
    'SimulatorCalls',0,'Checks',checks);
checkValues = writeSummaryArtifacts(summary,candidateRecords, ...
    adapterRecords,fixturePreflight(),hashRecords,caseDir);
assert(numel(checkValues)==rowCount && all(checkValues), ...
    'P6N6:FixtureSummaryChecks','Summary checks changed or failed.');
summaryReadback = load(fullfile(caseDir,'summary.mat'),'summary', ...
    'candidateRecords','adapterRecords','preflight','sourceHashVerification');
assert(isequaln(summaryReadback.summary,summary) && ...
    isequaln(summaryReadback.candidateRecords,candidateRecords) && ...
    isequaln(summaryReadback.adapterRecords,adapterRecords) && ...
    isequaln(summaryReadback.preflight,fixturePreflight()) && ...
    isequaln(summaryReadback.sourceHashVerification,hashRecords), ...
    'P6N6:FixtureSummaryContract','Summary MAT data contract changed.');
summaryCheckReadback = readCsvBySchema( ...
    fullfile(caseDir,'summary_checks.csv'),{'Check','Passed'}, ...
    {'string','logical'},rowCount,'P6N6:FixtureSummaryChecks');
assert(height(summaryCheckReadback)==rowCount && ...
    all(summaryCheckReadback.Passed), ...
    'P6N6:FixtureSummaryCsvContract','Summary checks CSV contract changed.');
end

function fixtureActualPreflightWriter(caseDir)
preflight = fixturePreflight();
readback = writePreflightCsv(preflight, ...
    fullfile(caseDir,'preflight.csv'));
assert(height(readback)==2 && ...
    all(readback.SimulatorCalls==0) && all(readback.Feasible), ...
    'P6N6:FixtureActualPreflight','Actual preflight writer contract failed.');
end

function fixtureStringNullRoundTrip(caseDir)
encoding = csvStringEncoding();
values = strings(4,1);
values(1) = "";
values(2) = missing;
values(3) = encoding.Prefix + encoding.EmptyStringCode;
values(4) = "comma, and text";
expected = table(values,'VariableNames',{'TextValue'});
actual = writeCsvAndReadback(expected, ...
    fullfile(caseDir,'string_null_roundtrip.csv'),'StringNullRoundTrip');
assert(isequaln(actual.TextValue,expected.TextValue) && ...
    ismissing(actual.TextValue(2)) && actual.TextValue(1)=="" && ...
    actual.TextValue(3)==expected.TextValue(3), ...
    'P6N6:FixtureStringNullRoundTrip', ...
    'Empty, missing, or reserved-prefix string did not round-trip exactly.');
end

function fixtureRejectWrongHeader(caseDir)
T = fixturePreflightTable(1);
T.Properties.VariableNames{5} = 'SimulatorCallCount';
filePath = fullfile(caseDir,'wrong_header.csv');
writetable(T,filePath,'Delimiter',',');
assertFixtureError(@() readCsvBySchema(filePath, ...
    {'Case','InputRawX','EffectivePlan','Feasible','SimulatorCalls'}, ...
    {'string','string','string','logical','double'},1, ...
    'P6N6:FixtureWrongHeader'),'P6N6:CsvVariableNamesMismatch');
end

function fixtureRejectWrongType(~)
T = fixturePreflightTable(1);
T.SimulatorCalls = strings(1,1);
T.SimulatorCalls(1) = "zero";
assertFixtureError(@() validatePreflightCsv(T,1), ...
    'P6N6:PreflightCsvSchemaInvalid');
end

function fixtureRejectNonzeroSimulatorCalls(caseDir)
T = fixturePreflightTable(1);
T.SimulatorCalls(1) = 1;
filePath = fullfile(caseDir,'nonzero_simulator_calls.csv');
checked = writeCsvAndReadback(T,filePath,'NonzeroSimulatorCallsFixture');
assertFixtureError(@() validatePreflightCsv(checked,1), ...
    'P6N6:PreflightSimulatorCallsInvalid');
end

function fixtureRejectInfeasiblePlan(~)
T = fixturePreflightTable(1);
T.Feasible(1) = false;
assertFixtureError(@() validatePreflightCsv(T,1), ...
    'P6N6:PreflightPlanInvalid');
end

function fixtureRejectMalformedSimulatorCalls(caseDir)
filePath = fullfile(caseDir,'malformed_simulator_calls.csv');
fid = fopen(filePath,'wt');
assert(fid >= 0,'P6N6:FixtureCsvOpenFailed', ...
    'Could not create malformed CSV fixture.');
fileCleanup = onCleanup(@() fclose(fid));
fprintf(fid,'Case,InputRawX,EffectivePlan,Feasible,SimulatorCalls\n');
fprintf(fid,'bad numeric cell,"[15 15 15]","[15 15 15 15]",true,not-a-number\n');
clear fileCleanup;
assertFixtureError(@() fixtureReadAndValidatePreflight(filePath), ...
    'ANY');
end

function fixtureReadAndValidatePreflight(filePath)
T = readCsvBySchema(filePath, ...
    {'Case','InputRawX','EffectivePlan','Feasible','SimulatorCalls'}, ...
    {'string','string','string','logical','double'},1, ...
    'P6N6:FixtureMalformedCalls');
validatePreflightCsv(T,1);
end

function fixtureRejectNumericPrecisionLoss(~)
expected = table(0.12345678901234566, ...
    'VariableNames',{'HighPrecision'});
observed = table(0.123456, ...
    'VariableNames',{'HighPrecision'});
assertFixtureError(@() verifyCsvTableValues( ...
    expected,observed,'PrecisionLossFixture'), ...
    'P6N6:CsvNumericPrecisionMismatch');
end

function fixtureRejectNonscalarHashString(~)
records = fixtureHashRecords(1);
records.ExpectedSHA256 = repmat("A",1,64);
assertFixtureError(@() stringStructFieldColumn( ...
    records,'ExpectedSHA256'),'P6N6:StructStringFieldTypeInvalid');
end

function assertFixtureError(testFcn,expectedIdentifier)
try
    testFcn();
catch ME
    if strcmp(expectedIdentifier,'ANY')
        assert(~isempty(ME.identifier), ...
            'P6N6:FixtureErrorIdentifierMissing', ...
            'Rejected malformed data without an error identifier.');
        return
    end
    if strcmp(ME.identifier,expectedIdentifier)
        return
    end
    error('P6N6:FixtureWrongRejection', ...
        'Expected error %s but observed %s: %s', ...
        expectedIdentifier,ME.identifier,ME.message);
end
error('P6N6:FixtureExpectedRejectionMissing', ...
    'Invalid fixture input was accepted; expected %s.',expectedIdentifier);
end

function results = fixtureResultsTable(records)
if isempty(records)
    results = table('Size',[0 4],'VariableTypes', ...
        {'string','logical','string','string'},'VariableNames', ...
        {'TestID','Passed','ErrorIdentifier','ErrorMessage'});
else
    results = table(string({records.TestID})',[records.Passed]', ...
        string({records.ErrorIdentifier})',string({records.ErrorMessage})', ...
        'VariableNames',{'TestID','Passed','ErrorIdentifier','ErrorMessage'});
end
end

function writeFixtureManifest(fixtureDir,results,objectiveCalls,simulatorCalls)
fid = fopen(fullfile(fixtureDir,'fixture_manifest.txt'),'wt');
assert(fid >= 0,'P6N6:FixtureManifestOpenFailed', ...
    'Could not write Fixture manifest.');
fileCleanup = onCleanup(@() fclose(fid));
fprintf(fid,'Purpose=Zero-simulator CSV and MAT data-contract Fixture\n');
fprintf(fid,'MATLAB=%s\n',version);
fprintf(fid,'TestCases=%d\n',numel(results));
fprintf(fid,'Passed=%d\n',sum([results.Passed]));
fprintf(fid,'Failed=%d\n',sum(~[results.Passed]));
fprintf(fid,'ObjectiveCalls=%d\n',objectiveCalls);
fprintf(fid,'SimulatorCalls=%d\n',simulatorCalls);
fprintf(fid,'FixtureOnly=true\n');
encoding = csvStringEncoding();
fprintf(fid,'CsvStringEncodingPrefix=%s\n',char(encoding.Prefix));
fprintf(fid,'CsvEmptyStringToken=%s\n', ...
    char(encoding.Prefix + encoding.EmptyStringCode));
fprintf(fid,'CsvMissingStringToken=%s\n', ...
    char(encoding.Prefix + encoding.MissingStringCode));
fprintf(fid,'CsvReservedValueEscape=%s%s<original-value>\n', ...
    char(encoding.Prefix),char(encoding.EscapedValueCode));
clear fileCleanup;
end

function result = emptyFixtureResult()
result = struct('TestID',"",'Passed',false, ...
    'ErrorIdentifier',"",'ErrorMessage',"");
end

function result = fixtureResult(testID,passed,errorID,errorMessage)
result = struct('TestID',string(testID),'Passed',logical(passed), ...
    'ErrorIdentifier',string(errorID),'ErrorMessage',string(errorMessage));
end

function records = fixtureCandidateRecords(n)
records = repmat(emptyCandidateRecord(),n,1);
for k = 1:n
    rawX = [15.123456789012345,14.987654321098765,15.000000000000002];
    records(k).Evaluation = k;
    records(k).Iteration = k;
    records(k).WolfIndex = k;
    records(k).PreProjectionRawX = rawX;
    records(k).ProjectedPosition = rawX;
    records(k).RawX = rawX;
    records(k).EffectiveX = [15 15 15 15];
    records(k).Feasible = true;
    records(k).ViolationReasons = "fixture, no Simulator call";
    records(k).SharedObjectiveCalled = false;
    records(k).ValueKind = "FIXTURE_ONLY";
    records(k).TrueCost = NaN;
    records(k).Status = "FIXTURE_ONLY";
    records(k).SimulatorCallIndex = 0;
    records(k).SimulatorCallsAfter = 0;
    records(k).ElapsedSeconds = 0.12345678901234566 + k*eps;
    records(k).ErrorIdentifier = "";
    records(k).ErrorMessage = "synthetic CSV text, not a Simulator error";
end
end

function records = fixtureAdapterRecords(n)
template = struct( ...
    'Evaluation',0,'RawX',[],'EffectiveX',[],'Feasible',true, ...
    'SimulatorCallAttempted',false,'SimulatorCallCompleted',false, ...
    'SimulatorCallIndex',0,'SimulatorCallCount',0,'Cost',NaN, ...
    'CompletedVehicles',NaN,'RemainingActive',NaN, ...
    'SimulationSeconds',120,'CycleDurationSeconds',78, ...
    'TrafficSeed',7,'VisualizationEnabled',false, ...
    'Status',"FIXTURE_ONLY",'ErrorIdentifier',"",'ErrorMessage',"", ...
    'PathRestored',true,'RngRestored',true,'FiguresPreserved',true);
records = repmat(template,n,1);
for k = 1:n
    records(k).Evaluation = k;
    records(k).RawX = [15.123456789012345,14.987654321098765,15];
    records(k).EffectiveX = [15 15 15 15];
    records(k).ErrorMessage = "fixture ledger, no Simulator call";
end
end

function records = fixtureConvergenceRecords(n)
records = repmat(emptyConvergenceRecord(),n,1);
for k = 1:n
    records(k).Iteration = k;
    records(k).AlphaRawX = [15.123456789012345,14.987654321098765,15];
    records(k).AlphaCost = NaN;
    records(k).BestObservedCost = NaN;
    records(k).FunctionEvaluations = 0;
end
end

function records = fixtureHashRecords(n)
template = struct('RelativePath',"fixture/synthetic.m", ...
    'ExpectedSHA256',string(repmat('A',1,64)), ...
    'ActualSHA256',string(repmat('A',1,64)),'Match',true);
records = repmat(template,n,1);
for k = 1:n
    records(k).RelativePath = "fixture/synthetic_" + string(k) + ".m";
end
end

function T = fixturePreflightTable(n)
names = {'Case','InputRawX','EffectivePlan','Feasible','SimulatorCalls'};
types = {'string','string','string','logical','double'};
if n == 0
    T = table('Size',[0 numel(names)],'VariableTypes',types, ...
        'VariableNames',names);
else
    caseNames = strings(n,1);
    rawX = strings(n,1);
    plans = strings(n,1);
    for k = 1:n
        caseNames(k) = "fixture row " + string(k);
        rawX(k) = "[15.123456789012345 14.987654321098765 15]";
        plans(k) = "[15 15 15 15]";
    end
    T = table(caseNames,rawX,plans,true(n,1),zeros(n,1), ...
        'VariableNames',names);
end
end

function preflight = fixturePreflight()
preflight = struct();
preflight.InitialPlanRawX = [15 15 15];
preflight.ProjectionProbeRawX = [50 50 50];
preflight.InitialPlanEffectiveX = [15 15 15 15];
preflight.ProjectionProbeEffectiveX = [17 17 16 10];
preflight.InitialPlanFeasible = true;
preflight.ProjectionProbeFeasible = true;
preflight.SimulatorCallsBeforeSolver = 0;
end

function checks = fixtureSummaryChecks(n)
checks = struct();
for k = 1:n
    checks.(sprintf('FixtureCheck%02d',k)) = true;
end
end
