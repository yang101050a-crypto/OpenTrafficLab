function run_p6n2_cpode_integration()
%RUN_P6N2_CPODE_INTEGRATION Minimal CPO-DE integration with Section_001 V2.
% This is a bounded Stage 3 integration probe, not an algorithm benchmark.

runDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(fileparts(runDir)));
scenarioFolder = fullfile(repoRoot, 'Scenarios', 'Section001', 'V2');
sourceRoot = getenv('OPENTRAFFICLAB_SIMULATOR_ROOT');
evidenceDir = fullfile(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT'),'OpenTrafficLab_P6N2_CPODE_Evidence_20261205_01');
sourceManifest = fullfile(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT'),'source_sha256.csv');
cpoFile = fullfile(repoRoot,'Optimization','CPODE','CPO_DE_Optimizer.m');

assert(~isempty(getenv('OPENTRAFFICLAB_SIMULATOR_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT')), ...
    'P6N2:MissingPathEnvironment', ...
    'Set OPENTRAFFICLAB_SIMULATOR_ROOT, OPENTRAFFICLAB_N1_EVIDENCE_ROOT, and OPENTRAFFICLAB_EVIDENCE_ROOT before running.');
assert(strcmp(version('-release'),'2026a'), ...
    'P6N2:WrongMatlabRelease','Expected MATLAB R2026a.');
assert(isfolder(evidenceDir),'P6N2:MissingEvidenceDirectory', ...
    'Create the approved, new evidence directory before running this batch.');
assert(isfolder(sourceRoot),'P6N2:MissingSimulatorSource', ...
    'Pinned external Simulator source directory is missing.');
assert(isfile(sourceManifest),'P6N2:MissingSourceManifest', ...
    'P-6-N1 source SHA-256 manifest is missing.');
assert(isfile(cpoFile),'P6N2:MissingCPODECore','CPO-DE core is missing.');

outputNames = {'configuration.mat','raw_solver_result.mat', ...
    'candidate_records.mat','candidate_records.csv', ...
    'simulator_call_ledger.mat','simulator_call_ledger.csv', ...
    'summary.mat','source_sha256.csv'};
for k = 1:numel(outputNames)
    assert(~isfile(fullfile(evidenceDir,outputNames{k})), ...
        'P6N2:RefuseOverwrite','Refusing to overwrite existing evidence: %s', ...
        outputNames{k});
end

originalPath = path;
originalRng = rng;
originalFigures = findall(groot,'Type','figure');
outerCleanup = onCleanup(@restoreOuterEnvironment);

cpoFolder = fullfile(repoRoot,'Optimization','CPODE');
addpath(cpoFolder,scenarioFolder,'-begin');
assert(samePath(which('CPO_DE_Optimizer'),cpoFile), ...
    'P6N2:CPOPathMismatch','CPO-DE resolved to an unexpected file.');
assert(samePath(which('section001_v2_config'), ...
    fullfile(scenarioFolder,'section001_v2_config.m')), ...
    'P6N2:ConfigPathMismatch','Scene configuration resolved unexpectedly.');
assert(samePath(which('decode_section001_v2_candidate'), ...
    fullfile(scenarioFolder,'decode_section001_v2_candidate.m')), ...
    'P6N2:DecoderPathMismatch','Shared Decoder resolved unexpectedly.');
assert(samePath(which('make_section001_v2_objective'), ...
    fullfile(scenarioFolder,'make_section001_v2_objective.m')), ...
    'P6N2:ObjectivePathMismatch','Shared ObjectiveFcn resolved unexpectedly.');

cfg = section001_v2_config(sourceRoot);
assert(strcmp(cfg.SourceCommit,'6e42dee5410ea7913260eb15cd0c345415990655'), ...
    'P6N2:WrongSimulatorCommit','Scene config does not pin the approved source.');
% The N1 config defaults to two calls. Raise only this run's local copy to
% the user-approved hard cap; the shared N1 config file remains untouched.
cfg.MaxSimulatorCalls = 12;

LB = cfg.PhaseLowerBoundSeconds(1:cfg.DecisionDimension);
UB = cfg.PhaseUpperBoundSeconds(1:cfg.DecisionDimension);
initialPopulation = [15 15 15; 14 16 15; 20 10 20; 10 20 10];
preflight = cell(size(initialPopulation,1),1);
for k = 1:size(initialPopulation,1)
    preflight{k} = decode_section001_v2_candidate(initialPopulation(k,:),cfg);
    assert(preflight{k}.feasible,'P6N2:InvalidInitialCandidate', ...
        'Approved initial candidate %d is infeasible: %s',k, ...
        strjoin(preflight{k}.violationReasons,'; '));
end

options = struct();
options.PopulationSize = 4;
options.MaxFEs = 12;
options.F = 0.5;
options.CR = 0.8;
options.Vectorized = false;
options.Display = true;
options.RandomSeed = 12;
options.InitialPopulation = initialPopulation;
options.ProjectionFcn = @(X) round(X);
assert(~isfield(options,'MaxIterations'), ...
    'P6N2:MaxIterationsOverride','MaxIterations must be absent.');

copyfile(sourceManifest,fullfile(evidenceDir,'source_sha256.csv'));
save(fullfile(evidenceDir,'configuration.mat'), ...
    'cfg','LB','UB','options','initialPopulation','preflight','-v7.3');

[sceneObjective,getAdapterRecords,getSimulatorCallCount] = ...
    make_section001_v2_objective(cfg);
objectiveCalls = 0;
evalRecords = repmat(emptyEvaluationRecord(),0,1);

xBest = [];
fBest = NaN;
convergence = [];
info = struct();
solverReturned = false;
solverErrorIdentifier = '';
solverErrorMessage = '';
solverErrorStack = [];
solverTimer = tic;

try
    [xBest,fBest,convergence,info] = ...
        CPO_DE_Optimizer(@objectiveWrapper,LB,UB,options);
    solverReturned = true;
catch ME
    solverErrorIdentifier = ME.identifier;
    solverErrorMessage = ME.message;
    solverErrorStack = ME.stack;
end
solverElapsedSeconds = toc(solverTimer);

% Preserve solver outputs before deriving any summary or acceptance checks.
save(fullfile(evidenceDir,'raw_solver_result.mat'), ...
    'xBest','fBest','convergence','info','solverReturned', ...
    'solverErrorIdentifier','solverErrorMessage','solverErrorStack', ...
    'solverElapsedSeconds','-v7.3');

clear outerCleanup;
pathRestored = isequal(path,originalPath);
rngRestored = isequaln(rng,originalRng);
figuresPreserved = figuresMatch(originalFigures);

adapterRecords = getAdapterRecords();
simulatorCalls = getSimulatorCallCount();
save(fullfile(evidenceDir,'candidate_records.mat'), ...
    'evalRecords','adapterRecords','objectiveCalls','simulatorCalls','-v7.3');
writeCandidateCsv();
writeSimulatorLedger(adapterRecords);
save(fullfile(evidenceDir,'simulator_call_ledger.mat'), ...
    'adapterRecords','simulatorCalls','-v7.3');

reportedFEs = NaN;
if isstruct(info) && isfield(info,'FEs')
    reportedFEs = info.FEs;
end
adapterStatus = string({adapterRecords.Status})';
if isempty(adapterRecords)
    adapterStatus = strings(0,1);
    attempted = false(0,1);
    completed = false(0,1);
    adapterCosts = zeros(0,1);
else
    attempted = logical([adapterRecords.SimulatorCallAttempted])';
    completed = logical([adapterRecords.SimulatorCallCompleted])';
    adapterCosts = double([adapterRecords.Cost])';
end
successfulCostMask = adapterStatus == "PASS" & completed & isfinite(adapterCosts);
successfulRecords = adapterRecords(successfulCostMask);
planLabels = strings(numel(successfulRecords),1);
for k = 1:numel(successfulRecords)
    planLabels(k) = string(mat2str(successfulRecords(k).EffectiveX));
end
distinctSuccessfulPlans = unique(planLabels);
failedSimulatorCalls = sum(attempted & ~completed);
budgetRejections = sum(adapterStatus == "BUDGET_REJECTED");
if isempty(evalRecords)
    infeasibleCount = 0;
    postInitialTrueCost = false;
    objectiveKinds = strings(0,1);
    evaluationStatuses = strings(0,1);
else
    objectiveKinds = string({evalRecords.ValueKind})';
    evaluationStatuses = string({evalRecords.Status})';
    infeasibleCount = sum(objectiveKinds == "INFEASIBLE_PENALTY");
    postInitialTrueCost = any([evalRecords.Evaluation]' > ...
        size(initialPopulation,1) & [evalRecords.Feasible]' & ...
        objectiveKinds == "TRUE_COST" & evaluationStatuses == "PASS");
end

bestDecoded = struct('effectiveX',[],'feasible',false,'violationReasons',"");
bestRecordIndex = 0;
bestRecordMatches = false;
bestIsTrueCost = false;
if solverReturned && isnumeric(xBest) && numel(xBest) == cfg.DecisionDimension
    bestDecoded = decode_section001_v2_candidate(xBest,cfg);
    if bestDecoded.feasible && isfinite(fBest)
        for k = 1:numel(evalRecords)
            if isequal(evalRecords(k).RawX(:)',double(xBest(:)')) && ...
                    evalRecords(k).ValueKind == "TRUE_COST" && ...
                    abs(evalRecords(k).ReturnedValue-fBest) <= 1e-9
                bestRecordIndex = k;
                bestRecordMatches = true;
                bestIsTrueCost = true;
                break;
            end
        end
    end
end
baselineCost = NaN;
for k = 1:numel(successfulRecords)
    if isequal(successfulRecords(k).EffectiveX,cfg.InitialSignalPlan)
        baselineCost = successfulRecords(k).Cost;
        break;
    end
end
convergenceReadable = isnumeric(convergence) && ~isempty(convergence) && ...
    all(~isnan(convergence(:)));

checks = struct();
checks.InitialPopulationDecoderFeasible = all(cellfun(@(x) x.feasible,preflight));
checks.SearchReturned = solverReturned;
checks.SolverFEsEqual12 = reportedFEs == 12;
checks.ObjectiveCallsEqualReportedFEs = objectiveCalls == reportedFEs;
checks.SimulatorCallsAtMost12 = simulatorCalls <= 12;
checks.AtLeastTwoDistinctLegalPlansWithCosts = numel(distinctSuccessfulPlans) >= 2;
checks.PostInitialLegalCandidateEvaluated = postInitialTrueCost;
checks.BestMatchesSavedTrueCost = bestRecordMatches && bestIsTrueCost;
checks.ConvergenceReadable = convergenceReadable;
checks.PathRestored = pathRestored;
checks.RngRestored = rngRestored;
checks.FiguresPreserved = figuresPreserved;
checks.AllRequired = all(struct2array(checks));

metrics = struct( ...
    'SolverFunctionEvaluations',reportedFEs, ...
    'ObjectiveFcnCalls',objectiveCalls, ...
    'InfeasibleCandidates',infeasibleCount, ...
    'RealSimulatorCalls',simulatorCalls, ...
    'SuccessfulReturnedCosts',sum(successfulCostMask), ...
    'FailedSimulatorCalls',failedSimulatorCalls, ...
    'BudgetRejections',budgetRejections, ...
    'DistinctSuccessfulPlans',numel(distinctSuccessfulPlans), ...
    'BaselineCostFromInitialPopulation',baselineCost, ...
    'ReferenceBaselineSeconds',833, ...
    'BestCostMinusReference833',NaN, ...
    'BestRecordIndex',bestRecordIndex, ...
    'SolverElapsedSeconds',solverElapsedSeconds);
if bestIsTrueCost
    metrics.BestCostMinusReference833 = fBest - 833;
end

summary = struct();
summary.Status = 'FAIL';
if checks.AllRequired
    summary.Status = 'PASS';
end
summary.SourceCommit = cfg.SourceCommit;
summary.Config = cfg;
summary.Options = options;
summary.InitialPopulation = initialPopulation;
summary.InitialDecodedPlans = cellfun(@(x) x.effectiveX,preflight,'UniformOutput',false);
summary.xBest = xBest;
summary.bestPhasePlan = bestDecoded.effectiveX;
summary.fBest = fBest;
summary.BestIsTrueSimulatorCost = bestIsTrueCost;
summary.Convergence = convergence;
summary.Info = info;
summary.Metrics = metrics;
summary.Checks = checks;
summary.PathRestored = pathRestored;
summary.RngRestored = rngRestored;
summary.FiguresPreserved = figuresPreserved;
summary.SolverErrorIdentifier = solverErrorIdentifier;
summary.SolverErrorMessage = solverErrorMessage;
summary.SolverErrorStack = solverErrorStack;
save(fullfile(evidenceDir,'summary.mat'),'summary','-v7.3');

fprintf('P6N2_STATUS=%s\n',summary.Status);
fprintf('SOLVER_RETURNED=%d\nSOLVER_FES=%g\nOBJECTIVE_CALLS=%d\n', ...
    solverReturned,reportedFEs,objectiveCalls);
fprintf('INFEASIBLE=%d\nSIMULATOR_CALLS=%d\nSUCCESS_COSTS=%d\n', ...
    infeasibleCount,simulatorCalls,sum(successfulCostMask));
fprintf('FAILED_SIMULATOR_CALLS=%d\nBUDGET_REJECTIONS=%d\n', ...
    failedSimulatorCalls,budgetRejections);
fprintf('DISTINCT_SUCCESSFUL_PLANS=%d\nPOST_INITIAL_TRUE_COST=%d\n', ...
    numel(distinctSuccessfulPlans),postInitialTrueCost);
fprintf('BEST_RAW_X=%s\nBEST_PHASE_PLAN=%s\nBEST_COST=%.12g\n', ...
    mat2str(xBest),mat2str(bestDecoded.effectiveX),fBest);
fprintf('BASELINE_COST_FROM_INITIAL_POPULATION=%.12g\n',baselineCost);
fprintf('CONVERGENCE=%s\n',mat2str(convergence));
fprintf('PATH_RESTORED=%d\nRNG_RESTORED=%d\nFIGURES_PRESERVED=%d\n', ...
    pathRestored,rngRestored,figuresPreserved);
fprintf('SOURCE_COMMIT=%s\n',cfg.SourceCommit);
fprintf('EVIDENCE_DIR=%s\n',evidenceDir);

if ~isempty(solverErrorIdentifier)
    error(solverErrorIdentifier,'%s',solverErrorMessage);
end
if ~checks.AllRequired
    error('P6N2:AcceptanceFailure', ...
        'One or more requested CPO-DE integration checks failed; see saved evidence.');
end

    function value = objectiveWrapper(rawX)
        objectiveCalls = objectiveCalls + 1;
        rec = emptyEvaluationRecord();
        rec.Evaluation = objectiveCalls;
        rec.RawX = rawX;
        started = tic;
        decoded = decode_section001_v2_candidate(rawX,cfg);
        rec.EffectiveX = decoded.effectiveX;
        rec.Feasible = decoded.feasible;
        rec.ViolationReasons = join(decoded.violationReasons,' | ');
        fatalError = [];

        if objectiveCalls > options.MaxFEs
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "BUDGET_REJECTION";
            rec.ErrorIdentifier = "P6N2:SolverEvaluationBudget";
            rec.ErrorMessage = "Objective evaluation hard cap exceeded.";
            rec.ReturnedValue = NaN;
            fatalError = MException(char(rec.ErrorIdentifier), ...
                char(rec.ErrorMessage));
        else
            try
                value = sceneObjective(rawX);
                if ~decoded.feasible
                    error('P6N2:InfeasibleCandidateReturned', ...
                        'Shared ObjectiveFcn accepted a Decoder-infeasible candidate.');
                end
                rec.ReturnedValue = value;
                rec.ValueKind = "TRUE_COST";
                rec.Status = "PASS";
            catch ME
                rec.ErrorIdentifier = string(ME.identifier);
                rec.ErrorMessage = string(ME.message);
                if strcmp(ME.identifier,'P6N1:InfeasibleCandidate') && ...
                        ~decoded.feasible
                    value = Inf;
                    rec.ReturnedValue = Inf;
                    rec.ValueKind = "INFEASIBLE_PENALTY";
                    rec.Status = "INFEASIBLE";
                else
                    value = NaN;
                    rec.ValueKind = "NO_COST";
                    rec.Status = "ERROR";
                    fatalError = ME;
                end
            end
        end
        rec.SimulatorCallCountAfter = getSimulatorCallCount();
        rec.ElapsedSeconds = toc(started);
        evalRecords(end+1,1) = rec;
        adapterSnapshot = getAdapterRecords();
        save(fullfile(evidenceDir,'candidate_records.mat'), ...
            'evalRecords','adapterSnapshot','objectiveCalls','-v7.3');
        writeCandidateCsv();
        if ~isempty(fatalError)
            rethrow(fatalError);
        end
    end

    function writeCandidateCsv()
        n = numel(evalRecords);
        if n == 0, return; end
        rawText = strings(n,1);
        effectiveText = strings(n,1);
        for j = 1:n
            rawText(j) = string(mat2str(evalRecords(j).RawX));
            effectiveText(j) = string(mat2str(evalRecords(j).EffectiveX));
        end
        T = table([evalRecords.Evaluation]',rawText,effectiveText, ...
            [evalRecords.Feasible]',string({evalRecords.ViolationReasons})', ...
            [evalRecords.ReturnedValue]',string({evalRecords.ValueKind})', ...
            string({evalRecords.Status})', ...
            [evalRecords.SimulatorCallCountAfter]', ...
            [evalRecords.ElapsedSeconds]', ...
            string({evalRecords.ErrorIdentifier})', ...
            string({evalRecords.ErrorMessage})', ...
            'VariableNames',{'Evaluation','RawX','EffectiveX','Feasible', ...
            'ViolationReasons','ObjectiveValue','ValueKind','Status', ...
            'SimulatorCallCountAfter','ElapsedSeconds','ErrorIdentifier', ...
            'ErrorMessage'});
        writetable(T,fullfile(evidenceDir,'candidate_records.csv'));
    end

    function writeSimulatorLedger(records)
        n = numel(records);
        if n == 0
            T = table();
        else
            rawText = strings(n,1);
            effectiveText = strings(n,1);
            for j = 1:n
                rawText(j) = string(mat2str(records(j).RawX));
                effectiveText(j) = string(mat2str(records(j).EffectiveX));
            end
            T = table([records.Evaluation]',rawText,effectiveText, ...
                [records.Feasible]',[records.SimulatorCallAttempted]', ...
                [records.SimulatorCallCompleted]',[records.SimulatorCallIndex]', ...
                [records.SimulatorCallCount]',[records.Cost]', ...
                [records.CompletedVehicles]',[records.RemainingActive]', ...
                [records.SimulationSeconds]',[records.CycleDurationSeconds]', ...
                string({records.Status})',string({records.ErrorIdentifier})', ...
                string({records.ErrorMessage})', ...
                'VariableNames',{'Evaluation','RawX','EffectiveX','Feasible', ...
                'SimulatorCallAttempted','SimulatorCallCompleted', ...
                'SimulatorCallIndex','SimulatorCallCount','Cost', ...
                'CompletedVehicles','RemainingActive','SimulationSeconds', ...
                'CycleDurationSeconds','Status','ErrorIdentifier','ErrorMessage'});
        end
        writetable(T,fullfile(evidenceDir,'simulator_call_ledger.csv'));
    end

    function restoreOuterEnvironment()
        currentFigures = findall(groot,'Type','figure');
        newFigures = currentFigures(~ismember(currentFigures,originalFigures));
        for j = 1:numel(newFigures)
            if isgraphics(newFigures(j))
                close(newFigures(j));
            end
        end
        path(originalPath);
        rng(originalRng);
    end
end

function record = emptyEvaluationRecord()
record = struct( ...
    'Evaluation',0, ...
    'RawX',[], ...
    'EffectiveX',[], ...
    'Feasible',false, ...
    'ViolationReasons',"", ...
    'ReturnedValue',NaN, ...
    'ValueKind',"", ...
    'Status',"", ...
    'ErrorIdentifier',"", ...
    'ErrorMessage',"", ...
    'SimulatorCallCountAfter',0, ...
    'ElapsedSeconds',0);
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

