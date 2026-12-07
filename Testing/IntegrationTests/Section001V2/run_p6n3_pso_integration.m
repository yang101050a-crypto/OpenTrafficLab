function run_p6n3_pso_integration()
%RUN_P6N3_PSO_INTEGRATION Initial PSO integration with Section_001 V2.
% One bounded Stage 3 probe; not a formal PSO stability or performance study.

runDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(fileparts(runDir)));
scenarioFolder = fullfile(repoRoot, 'Scenarios', 'Section001', 'V2');
sourceRoot = getenv('OPENTRAFFICLAB_SIMULATOR_ROOT');
sourceManifest = fullfile(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT'),'source_sha256.csv');
evidenceDir = fullfile(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT'),'OpenTrafficLab_P6N3_PSO_Evidence_20261205_01');
maxObjectiveCalls = 12;
maxSimulatorCalls = 12;

assert(~isempty(getenv('OPENTRAFFICLAB_SIMULATOR_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_N1_EVIDENCE_ROOT')) && ...
    ~isempty(getenv('OPENTRAFFICLAB_EVIDENCE_ROOT')), ...
    'P6N3:MissingPathEnvironment', ...
    'Set OPENTRAFFICLAB_SIMULATOR_ROOT, OPENTRAFFICLAB_N1_EVIDENCE_ROOT, and OPENTRAFFICLAB_EVIDENCE_ROOT before running.');
assert(strcmp(version('-release'),'2026a'), ...
    'P6N3:WrongMatlabRelease','Expected MATLAB R2026a.');
assert(isfolder(evidenceDir),'P6N3:MissingEvidenceDirectory', ...
    'Create the new approved evidence directory before running this batch.');
assert(isfolder(sourceRoot),'P6N3:MissingSimulatorSource', ...
    'Pinned external Simulator source directory is missing.');
assert(isfile(sourceManifest),'P6N3:MissingSourceManifest', ...
    'P-6-N1 source SHA-256 manifest is missing.');

outputNames = {'configuration.mat','source_sha256.csv', ...
    'candidate_records.mat','candidate_records.csv', ...
    'simulator_call_ledger.mat','simulator_call_ledger.csv', ...
    'solver_raw.mat','pso_convergence.mat','pso_convergence.csv','summary.mat'};
for k = 1:numel(outputNames)
    assert(~isfile(fullfile(evidenceDir,outputNames{k})), ...
        'P6N3:RefuseOverwrite','Refusing to overwrite evidence file %s.',outputNames{k});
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
    'P6N3:ConfigPathMismatch','Scene configuration resolved unexpectedly.');
assert(samePath(which('decode_section001_v2_candidate'), ...
    fullfile(scenarioFolder,'decode_section001_v2_candidate.m')), ...
    'P6N3:DecoderPathMismatch','Shared Decoder resolved unexpectedly.');
assert(samePath(which('make_section001_v2_objective'), ...
    fullfile(scenarioFolder,'make_section001_v2_objective.m')), ...
    'P6N3:ObjectivePathMismatch','Shared ObjectiveFcn resolved unexpectedly.');

cfg = section001_v2_config(sourceRoot);
assert(strcmp(cfg.SourceCommit,'6e42dee5410ea7913260eb15cd0c345415990655'), ...
    'P6N3:WrongSimulatorCommit','Scene config does not pin the approved source.');
% Raise the limit only on this run's copy; the shared N1 scene file is unchanged.
cfg.MaxSimulatorCalls = maxSimulatorCalls;

nvars = cfg.DecisionDimension;
LB = cfg.PhaseLowerBoundSeconds(1:nvars);
UB = cfg.PhaseUpperBoundSeconds(1:nvars);
initialSwarm = [15 15 15; 14 16 15; 20 10 20; 10 20 10];
initialDecoded = cell(size(initialSwarm,1),1);
for k = 1:size(initialSwarm,1)
    initialDecoded{k} = decode_section001_v2_candidate(initialSwarm(k,:),cfg);
    assert(initialDecoded{k}.feasible,'P6N3:InvalidInitialParticle', ...
        'Initial particle %d is infeasible: %s',k, ...
        strjoin(initialDecoded{k}.violationReasons,'; '));
end

options = optimoptions('particleswarm', ...
    'SwarmSize',4, ...
    'MaxIterations',2, ...
    'InitialSwarmMatrix',initialSwarm, ...
    'UseParallel',false, ...
    'UseVectorized',false, ...
    'HybridFcn',[], ...
    'OutputFcn',@psoOutputFcn, ...
    'PlotFcn',[], ...
    'FunValCheck','off', ...
    'Display','iter');

settings = struct();
settings.nvars = nvars;
settings.LB = LB;
settings.UB = UB;
settings.SwarmSize = options.SwarmSize;
settings.MaxIterations = options.MaxIterations;
settings.InitialSwarmMatrix = initialSwarm;
settings.InitialCostsProvided = false;
settings.OptimizerSeed = 12;
settings.TrafficSeed = cfg.TrafficSeed;
settings.UseParallel = options.UseParallel;
settings.UseVectorized = options.UseVectorized;
settings.HybridFcn = [];
settings.PlotFcn = [];
settings.OutputFcn = '@psoOutputFcn';
settings.Display = options.Display;
settings.FunValCheck = options.FunValCheck;
settings.MaxObjectiveCalls = maxObjectiveCalls;
settings.MaxSimulatorCalls = maxSimulatorCalls;
settings.InertiaRange = options.InertiaRange;
settings.SelfAdjustmentWeight = options.SelfAdjustmentWeight;
settings.SocialAdjustmentWeight = options.SocialAdjustmentWeight;
settings.MaxStallIterations = options.MaxStallIterations;
settings.FunctionTolerance = options.FunctionTolerance;
copyfile(sourceManifest,fullfile(evidenceDir,'source_sha256.csv'));
save(fullfile(evidenceDir,'configuration.mat'), ...
    'cfg','settings','initialSwarm','initialDecoded','-v7.3');

[sceneObjective,getAdapterRecords,getSimulatorCallCount] = ...
    make_section001_v2_objective(cfg);
records = repmat(emptyCandidateRecord(),0,1);
convergenceRows = zeros(0,3);
objectiveAttempts = 0;
objectiveReturns = 0;
budgetRejected = 0;

bestRawX = [];
bestCost = NaN;
exitflag = NaN;
output = struct('funccount',0,'iterations',0,'message','');
solverReturned = false;
solverErrorIdentifier = '';
solverErrorMessage = '';
solverErrorStack = [];
solverTimer = tic;

rng(12,'twister');
try
    [bestRawX,bestCost,exitflag,output] = ...
        particleswarm(@objectiveWrapper,nvars,LB,UB,options);
    solverReturned = true;
catch ME
    solverErrorIdentifier = ME.identifier;
    solverErrorMessage = ME.message;
    solverErrorStack = ME.stack;
end
solverElapsedSeconds = toc(solverTimer);

% Preserve the unmodified solver return values before summary calculations.
save(fullfile(evidenceDir,'solver_raw.mat'), ...
    'bestRawX','bestCost','exitflag','output','solverReturned', ...
    'solverErrorIdentifier','solverErrorMessage','solverErrorStack', ...
    'convergenceRows','solverElapsedSeconds','-v7.3');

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
save(fullfile(evidenceDir,'pso_convergence.mat'), ...
    'convergenceRows','-v7.3');
writeConvergenceCsv();

reportedFEs = NaN;
if isstruct(output) && isfield(output,'funccount')
    reportedFEs = output.funccount;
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
adapterStatuses = string({adapterRecords.Status})';
if isempty(adapterRecords)
    simAttempted = false(0,1);
    simCompleted = false(0,1);
    adapterCosts = zeros(0,1);
else
    simAttempted = logical([adapterRecords.SimulatorCallAttempted])';
    simCompleted = logical([adapterRecords.SimulatorCallCompleted])';
    adapterCosts = double([adapterRecords.Cost])';
end
successfulCostMask = adapterStatuses == "PASS" & simCompleted & isfinite(adapterCosts);
successfulAdapterRecords = adapterRecords(successfulCostMask);
successfulPlans = strings(numel(successfulAdapterRecords),1);
for k = 1:numel(successfulAdapterRecords)
    successfulPlans(k) = string(mat2str(successfulAdapterRecords(k).EffectiveX));
end
distinctSuccessfulPlans = unique(successfulPlans);
infeasibleCount = sum(valueKinds == "INFEASIBLE_PENALTY");
% A call is counted as failed unless the adapter validated a usable result.
% This includes returned results that fail the shared result checks.
failedSimulatorCalls = sum(simAttempted & adapterStatuses ~= "PASS");
adapterBudgetRejects = sum(adapterStatuses == "BUDGET_REJECTED");
budgetRejectsTotal = budgetRejected + adapterBudgetRejects;
postInitialTrueCost = false;
if ~isempty(records)
    postInitialTrueCost = any([records.EvalID]' > size(initialSwarm,1) & ...
        valueKinds == "TRUE_COST" & recordStatuses == "PASS" & recordFeasible);
end

initialParticlesEvaluated = false(size(initialSwarm,1),1);
for k = 1:size(initialSwarm,1)
    if numel(records) >= k
        initialParticlesEvaluated(k) = ...
            isequal(records(k).RawX(:)',initialSwarm(k,:)) && ...
            records(k).ValueKind == "TRUE_COST" && records(k).Status == "PASS";
    end
end

bestDecoded = struct('effectiveX',[],'feasible',false,'violationReasons',"");
bestRecordIndex = 0;
bestMatchesLedger = false;
if solverReturned && isnumeric(bestRawX) && numel(bestRawX) == nvars
    bestDecoded = decode_section001_v2_candidate(bestRawX,cfg);
    if bestDecoded.feasible && isfinite(bestCost)
        for k = 1:numel(records)
            if isequal(records(k).RawX(:)',double(bestRawX(:)')) && ...
                    records(k).ValueKind == "TRUE_COST" && ...
                    records(k).Status == "PASS" && ...
                    abs(records(k).TrueCost-bestCost) <= 1e-9
                bestRecordIndex = k;
                bestMatchesLedger = true;
                break;
            end
        end
    end
end

convergenceReadable = isnumeric(convergenceRows) && ...
    size(convergenceRows,2) == 3 && ~isempty(convergenceRows) && ...
    all(~isnan(convergenceRows(:)));
convergenceMatchesOutput = convergenceReadable && isstruct(output) && ...
    isfield(output,'funccount') && ...
    convergenceRows(end,3) == output.funccount;
allRealPlansLegal = true;
for k = 1:numel(successfulAdapterRecords)
    plan = double(successfulAdapterRecords(k).EffectiveX(:)');
    if numel(plan) ~= cfg.PhaseCount || ...
            any(plan ~= round(plan)) || ...
            any(plan < cfg.PhaseLowerBoundSeconds) || ...
            any(plan > cfg.PhaseUpperBoundSeconds) || ...
            abs(sum(plan)-cfg.TotalGreenSeconds) > cfg.ConstraintTolerance
        allRealPlansLegal = false;
        break;
    end
end
checks = struct();
checks.InitialPopulationDecodedFeasible = all(cellfun(@(x) x.feasible,initialDecoded));
checks.AllInitialParticlesEvaluated = all(initialParticlesEvaluated);
checks.RealPlansFourPhaseIntegerFixedTotal = allRealPlansLegal;
checks.SolverReturned = solverReturned;
checks.FunctionEvaluationsWithinCap = reportedFEs <= maxObjectiveCalls;
checks.ObjectiveReturnsMatchFunccount = objectiveReturns == reportedFEs;
checks.ObjectiveAttemptsWithinCap = objectiveAttempts <= maxObjectiveCalls;
checks.SimulatorCallsWithinCap = simulatorCalls <= maxSimulatorCalls;
checks.AtLeastTwoDistinctLegalPlansWithCosts = numel(distinctSuccessfulPlans) >= 2;
checks.PostInitialLegalCandidateEvaluated = postInitialTrueCost;
checks.BestMatchesSavedTrueCost = bestMatchesLedger;
checks.ConvergenceMatchesOutput = convergenceMatchesOutput;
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
metrics = struct( ...
    'SolverFunccount',reportedFEs, ...
    'ObjectiveAttempts',objectiveAttempts, ...
    'ObjectiveReturns',objectiveReturns, ...
    'InfeasibleCandidates',infeasibleCount, ...
    'RealSimulatorCalls',simulatorCalls, ...
    'SuccessfulCosts',sum(successfulCostMask), ...
    'SimulatorFailures',failedSimulatorCalls, ...
    'BudgetRejections',budgetRejectsTotal, ...
    'DistinctSuccessfulPlans',numel(distinctSuccessfulPlans), ...
    'BaselineCostFromInitialSwarm',baselineCost, ...
    'ReferenceBaselineSeconds',833, ...
    'BestCostMinusReference833',NaN, ...
    'BestCandidateRecord',bestRecordIndex, ...
    'SolverElapsedSeconds',solverElapsedSeconds);
if bestMatchesLedger
    metrics.BestCostMinusReference833 = bestCost - 833;
end

summary = struct();
summary.Status = 'FAIL';
if checks.AllRequired
    summary.Status = 'PASS';
end
summary.SourceCommit = cfg.SourceCommit;
summary.Config = cfg;
summary.Settings = settings;
summary.InitialSwarmMatrix = initialSwarm;
summary.InitialDecodedPlans = cellfun(@(x) x.effectiveX, ...
    initialDecoded,'UniformOutput',false);
summary.BestRawX = bestRawX;
summary.BestEffectiveX = bestDecoded.effectiveX;
summary.BestCost = bestCost;
summary.BestIsTrueSimulatorCost = bestMatchesLedger;
summary.ExitFlag = exitflag;
summary.Output = output;
summary.Convergence = convergenceRows;
summary.Metrics = metrics;
summary.Checks = checks;
summary.AdapterRecords = adapterRecords;
summary.CandidateRecords = records;
summary.OuterEnvironmentRestored = struct( ...
    'Path',outerPathRestored,'RNG',outerRngRestored, ...
    'WorkingDirectory',outerPwdRestored,'Figures',outerFiguresPreserved);
summary.SolverErrorIdentifier = solverErrorIdentifier;
summary.SolverErrorMessage = solverErrorMessage;
summary.SolverErrorStack = solverErrorStack;
save(fullfile(evidenceDir,'summary.mat'),'summary','-v7.3');

fprintf('P6N3_STATUS=%s\n',summary.Status);
fprintf('SOLVER_RETURNED=%d\nEXITFLAG=%g\nITERATIONS=%g\nFUNCCOUNT=%g\n', ...
    solverReturned,exitflag,output.iterations,reportedFEs);
fprintf('OBJECTIVE_ATTEMPTS=%d\nOBJECTIVE_RETURNS=%d\nINFEASIBLE=%d\n', ...
    objectiveAttempts,objectiveReturns,infeasibleCount);
fprintf('SIMULATOR_CALLS=%d\nSUCCESSFUL_COSTS=%d\nSIMULATOR_FAILURES=%d\n', ...
    simulatorCalls,sum(successfulCostMask),failedSimulatorCalls);
fprintf('BUDGET_REJECTIONS=%d\nDISTINCT_PLANS=%d\nPOST_INITIAL_TRUE_COST=%d\n', ...
    budgetRejectsTotal,numel(distinctSuccessfulPlans),postInitialTrueCost);
fprintf('BEST_RAW_X=%s\nBEST_EFFECTIVE_X=%s\nBEST_COST=%.12g\n', ...
    mat2str(bestRawX),mat2str(bestDecoded.effectiveX),bestCost);
fprintf('BASELINE_COST_FROM_INITIAL_SWARM=%.12g\n',baselineCost);
fprintf('CONVERGENCE=%s\n',mat2str(convergenceRows));
fprintf('PATH_RESTORED=%d\nRNG_RESTORED=%d\nPWD_RESTORED=%d\nFIGURES_PRESERVED=%d\n', ...
    outerPathRestored,outerRngRestored,outerPwdRestored,outerFiguresPreserved);
fprintf('SOURCE_COMMIT=%s\nEVIDENCE_DIR=%s\n',cfg.SourceCommit,evidenceDir);

if ~isempty(solverErrorIdentifier)
    error(solverErrorIdentifier,'%s',solverErrorMessage);
end
if ~checks.AllRequired
    error('P6N3:AcceptanceFailure', ...
        'One or more requested PSO integration checks failed; saved evidence is available.');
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
        decoded = decode_section001_v2_candidate(rawX,cfg);
        rec.EffectiveX = decoded.effectiveX;
        rec.Feasible = decoded.feasible;
        rec.ViolationReasons = join(decoded.violationReasons,' | ');
        fatalError = [];

        if objectiveAttempts > maxObjectiveCalls
            budgetRejected = budgetRejected + 1;
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "BUDGET_REJECTION";
            rec.ErrorIdentifier = "P6N3:ObjectiveEvaluationBudget";
            rec.ErrorMessage = "Objective evaluation hard cap exceeded.";
            fatalError = MException(char(rec.ErrorIdentifier),char(rec.ErrorMessage));
        elseif decoded.feasible && getSimulatorCallCount() >= maxSimulatorCalls
            budgetRejected = budgetRejected + 1;
            rec.Status = "BUDGET_REJECTED";
            rec.ValueKind = "BUDGET_REJECTION";
            rec.ErrorIdentifier = "P6N3:SimulatorCallBudget";
            rec.ErrorMessage = "Real Simulator call hard cap exceeded.";
            fatalError = MException(char(rec.ErrorIdentifier),char(rec.ErrorMessage));
        else
            try
                value = sceneObjective(rawX);
                if ~decoded.feasible
                    error('P6N3:InfeasibleCandidateReturned', ...
                        'Shared ObjectiveFcn accepted a Decoder-infeasible candidate.');
                end
                rec.TrueCost = value;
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

        clear evalCleanup;
        rec.PathRestored = isequal(path,evalPath);
        rec.RngRestored = isequaln(rng,evalRng);
        rec.PwdRestored = strcmp(pwd,evalPwd);
        rec.FiguresPreserved = figuresMatch(evalFigures);
        rec.SimulatorCallsAfter = getSimulatorCallCount();
        rec.ElapsedSeconds = toc(started);
        if ~(rec.PathRestored && rec.RngRestored && ...
                rec.PwdRestored && rec.FiguresPreserved) && isempty(fatalError)
            fatalError = MException('P6N3:EnvironmentRestoreFailure', ...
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

    function stop = psoOutputFcn(optimValues,state)
        stop = false;
        if strcmp(state,'iter')
            convergenceRows(end+1,:) = ...
                [optimValues.iteration,optimValues.bestfval,optimValues.funccount];
            save(fullfile(evidenceDir,'pso_convergence.mat'), ...
                'convergenceRows','-v7.3');
            writeConvergenceCsv();
        end
    end

    function saveCandidateArtifacts()
        adapterSnapshot = getAdapterRecords();
        save(fullfile(evidenceDir,'candidate_records.mat'), ...
            'records','adapterSnapshot','objectiveAttempts', ...
            'objectiveReturns','budgetRejected','-v7.3');
        writeCandidateCsv();
    end

    function writeCandidateCsv()
        n = numel(records);
        if n == 0
            T = table('Size',[0 17], ...
                'VariableTypes',{'double','string','string','logical','string', ...
                'double','double','string','string','double','double','logical', ...
                'logical','logical','logical','string','string'}, ...
                'VariableNames',{'EvalID','RawX','EffectiveX','Feasible', ...
                'ViolationReasons','TrueCost','ReturnedValue','ValueKind','Status', ...
                'SimulatorCallsAfter','ElapsedSeconds','PathRestored','RngRestored', ...
                'PwdRestored','FiguresPreserved','ErrorIdentifier','ErrorMessage'});
        else
            rawText = strings(n,1);
            effectiveText = strings(n,1);
            for j = 1:n
                rawText(j) = string(mat2str(records(j).RawX));
                effectiveText(j) = string(mat2str(records(j).EffectiveX));
            end
            T = table([records.EvalID]',rawText,effectiveText, ...
                [records.Feasible]',string({records.ViolationReasons})', ...
                [records.TrueCost]',[records.ReturnedValue]', ...
                string({records.ValueKind})',string({records.Status})', ...
                [records.SimulatorCallsAfter]',[records.ElapsedSeconds]', ...
                [records.PathRestored]',[records.RngRestored]', ...
                [records.PwdRestored]',[records.FiguresPreserved]', ...
                string({records.ErrorIdentifier})',string({records.ErrorMessage})', ...
                'VariableNames',{'EvalID','RawX','EffectiveX','Feasible', ...
                'ViolationReasons','TrueCost','ReturnedValue','ValueKind','Status', ...
                'SimulatorCallsAfter','ElapsedSeconds','PathRestored','RngRestored', ...
                'PwdRestored','FiguresPreserved','ErrorIdentifier','ErrorMessage'});
        end
        writetable(T,fullfile(evidenceDir,'candidate_records.csv'));
    end

    function writeSimulatorLedger(adapter)
        n = numel(adapter);
        if n == 0
            return;
        end
        rawText = strings(n,1);
        effectiveText = strings(n,1);
        for j = 1:n
            rawText(j) = string(mat2str(adapter(j).RawX));
            effectiveText(j) = string(mat2str(adapter(j).EffectiveX));
        end
        T = table([adapter.Evaluation]',rawText,effectiveText, ...
            [adapter.Feasible]',[adapter.SimulatorCallAttempted]', ...
            [adapter.SimulatorCallCompleted]',[adapter.SimulatorCallIndex]', ...
            [adapter.SimulatorCallCount]',[adapter.Cost]', ...
            [adapter.CompletedVehicles]',[adapter.RemainingActive]', ...
            [adapter.SimulationSeconds]',[adapter.CycleDurationSeconds]', ...
            string({adapter.Status})',string({adapter.ErrorIdentifier})', ...
            string({adapter.ErrorMessage})', ...
            'VariableNames',{'Evaluation','RawX','EffectiveX','Feasible', ...
            'SimulatorCallAttempted','SimulatorCallCompleted','SimulatorCallIndex', ...
            'SimulatorCallCount','Cost','CompletedVehicles','RemainingActive', ...
            'SimulationSeconds','CycleDurationSeconds','Status', ...
            'ErrorIdentifier','ErrorMessage'});
        writetable(T,fullfile(evidenceDir,'simulator_call_ledger.csv'));
    end

    function writeConvergenceCsv()
        if isempty(convergenceRows)
            return;
        end
        T = array2table(convergenceRows, ...
            'VariableNames',{'Iteration','BestCost','FunctionEvaluations'});
        writetable(T,fullfile(evidenceDir,'pso_convergence.csv'));
    end
end

function record = emptyCandidateRecord()
record = struct( ...
    'EvalID',0, ...
    'RawX',[], ...
    'EffectiveX',[], ...
    'Feasible',false, ...
    'ViolationReasons',"", ...
    'TrueCost',NaN, ...
    'ReturnedValue',NaN, ...
    'ValueKind',"", ...
    'Status',"", ...
    'ErrorIdentifier',"", ...
    'ErrorMessage',"", ...
    'SimulatorCallsAfter',0, ...
    'ElapsedSeconds',0, ...
    'PathRestored',false, ...
    'RngRestored',false, ...
    'PwdRestored',false, ...
    'FiguresPreserved',false);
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



