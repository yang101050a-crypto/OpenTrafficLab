function run_p4br_offline_validation()
runDir = fileparts(mfilename('fullpath'));
p4Root = fileparts(runDir);
sourceDir = fullfile(p4Root, 'P4B_Section001_PSO_20261123_01');
prefExpected = fullfile(runDir, 'MATLAB_PREFDIR_P4BR');
assert(strcmpi(strtrim(getenv('MATLAB_PREFDIR')), strtrim(prefExpected)));
assert(strcmpi(strtrim(prefdir), strtrim(prefExpected)));
assert(strcmp(version('-release'), '2026a'));
sourceCsv = fullfile(sourceDir, 'p4b_candidates.csv');
sourceMat = fullfile(sourceDir, 'p4b_candidates.mat');
sourceLog = fullfile(sourceDir, 'matlab_p4b_run02.log');
sourceRunner = fullfile(sourceDir, 'run_p4b_section001_pso.m');
assert(isfile(sourceCsv) && isfile(sourceMat) && isfile(sourceLog) && isfile(sourceRunner));
loaded = load(sourceMat, 'snapshot');
snapshot = loaded.snapshot;
sf = string(fieldnames(snapshot));
required = ["Records","ObjectiveCalls","SimulatorCallsAttempted","SimulatorCallsCompleted","ObjectiveCostReturns"];
assert(all(ismember(required, sf)));
csvRows = readtable(sourceCsv, 'TextType', 'string');
matRows = struct2table(snapshot.Records);
assert(height(csvRows) == 12 && height(matRows) == 12);
assert(snapshot.ObjectiveCalls == 12 && snapshot.SimulatorCallsAttempted == 12 && ...
    snapshot.SimulatorCallsCompleted == 12 && snapshot.ObjectiveCostReturns == 12);
assert(isequal(csvRows.EvalId, matRows.EvalId) && ...
    isequal(string(csvRows.RawX), string(matRows.RawX)) && ...
    isequal(string(csvRows.EffectiveX), string(matRows.EffectiveX)) && ...
    max(abs(csvRows.Cost-matRows.Cost)) < 1e-9);
assert(all(matRows.SimulatorCallCompleted) && all(matRows.CostReturned) && ...
    all(string(matRows.Status) == "PASS"));

solverNames = ["BestRawX","Fval","ExitFlag","Output","Convergence", ...
    "bestRawX","fval","exitflag","output","convergence"];
matHasSolverOutputs = any(ismember(lower(sf), lower(solverNames)));
p4bSummaryExists = isfile(fullfile(sourceDir,'p4b_summary.mat'));
p4bConvergenceExists = isfile(fullfile(sourceDir,'p4b_convergence.csv'));
histLog = fileread(sourceLog);
logHasBest = contains(histLog,'BEST_RAW_X=');
logHasFunccount = contains(histLog,'OUTPUT_FUNCCOUNT=');
logHasConvergence = contains(histLog,'CONVERGENCE=');
[lowestPersistedCost, lowIdx] = min(matRows.Cost);
recoverySummary = struct('SourceRows',height(matRows), ...
    'ObjectiveCalls',snapshot.ObjectiveCalls, ...
    'SimulatorCallsAttempted',snapshot.SimulatorCallsAttempted, ...
    'SimulatorCallsCompleted',snapshot.SimulatorCallsCompleted, ...
    'ObjectiveCostReturns',snapshot.ObjectiveCostReturns, ...
    'LowestPersistedRawX',matRows.RawX(lowIdx), ...
    'LowestPersistedEffectiveX',matRows.EffectiveX(lowIdx), ...
    'LowestPersistedCost',lowestPersistedCost, ...
    'LowestPersistedCandidateIsOriginalSolverReturn',false, ...
    'OriginalBestRawXPresent',matHasSolverOutputs || logHasBest, ...
    'OriginalOutputFunccountPresent',matHasSolverOutputs || logHasFunccount, ...
    'OriginalExitFlagPresent',matHasSolverOutputs, ...
    'OriginalOutputStructPresent',matHasSolverOutputs, ...
    'OriginalConvergencePresent',matHasSolverOutputs || p4bConvergenceExists || logHasConvergence, ...
    'OriginalSummaryMatExists',p4bSummaryExists, ...
    'OriginalConvergenceCsvExists',p4bConvergenceExists);
recoveredCsv = fullfile(runDir,'p4br_recovered_real_candidates.csv');
recoveredMat = fullfile(runDir,'p4br_recovered_real_candidates.mat');
writetable(matRows,recoveredCsv);
save(recoveredMat,'matRows','snapshot','recoverySummary','-v7');
manifest = fullfile(runDir,'p4br_recovery_manifest.txt');
fid = fopen(manifest,'w');
assert(fid >= 0);
fprintf(fid,'RECOVERED_ROWS=%d\n',height(matRows));
fprintf(fid,'RECOVERED_SOURCE=P4B candidate CSV and MAT snapshot\n');
fprintf(fid,'ORIGINAL_SOLVER_BEST_RAWX_PERSISTED=0\n');
fprintf(fid,'ORIGINAL_FVAL_PERSISTED=0\n');
fprintf(fid,'ORIGINAL_EXITFLAG_PERSISTED=0\n');
fprintf(fid,'ORIGINAL_OUTPUT_FUNCCOUNT_PERSISTED=0\n');
fprintf(fid,'ORIGINAL_OUTPUT_STRUCT_PERSISTED=0\n');
fprintf(fid,'ORIGINAL_CONVERGENCE_PERSISTED=0\n');
fprintf(fid,'LOWEST_PERSISTED_CANDIDATE_IS_SOLVER_RETURN=0\n');
fprintf(fid,'LOWEST_PERSISTED_CANDIDATE_COST=%.12f\n',lowestPersistedCost);
fclose(fid);
fprintf('RECOVERED_REAL_ROWS=%d\nP4B_CSV_MAT_MATCH=1\n',height(matRows));
fprintf('PERSISTED_ORIGINAL_BEST_RAWX=%d\nPERSISTED_ORIGINAL_FUNCCOUNT=%d\n', ...
    recoverySummary.OriginalBestRawXPresent,recoverySummary.OriginalOutputFunccountPresent);
fprintf('PERSISTED_ORIGINAL_EXITFLAG=%d\nPERSISTED_ORIGINAL_OUTPUT=%d\n', ...
    recoverySummary.OriginalExitFlagPresent,recoverySummary.OriginalOutputStructPresent);
fprintf('PERSISTED_ORIGINAL_CONVERGENCE=%d\n',recoverySummary.OriginalConvergencePresent);
fprintf('LOWEST_PERSISTED_CANDIDATE_COST=%.12f\n',lowestPersistedCost);

% Fixture-only full PSO/post-processing exercise. It has no simulator path.
originalPath = path;
originalRng = rng;
originalFigures = findall(groot,'Type','figure');
outerCleanup = onCleanup(@() p4br_restore_environment(originalPath,originalRng,originalFigures));
LB = [10 10 10 10]; UB = [15 15 15 15]; initialSwarm = [15 15 15 15];
nvars = 4; maxFEs = 12; target = [12 12 12 12];
objectiveCalls = 0; fixtureCalls = 0; costReturns = 0; simulatorCalls = 0;
records = p4br_empty_records();
convergence = zeros(0,3);
candidateCsv = fullfile(runDir,'p4br_fixture_candidates.csv');
candidateMat = fullfile(runDir,'p4br_fixture_candidates.mat');
solverMat = fullfile(runDir,'p4br_fixture_solver_outputs.mat');
summaryMat = fullfile(runDir,'p4br_fixture_summary.mat');
convCsv = fullfile(runDir,'p4br_fixture_convergence.csv');
rng(12,'twister');
options = optimoptions('particleswarm','SwarmSize',6,'MaxIterations',1, ...
    'InitialSwarmMatrix',initialSwarm,'UseParallel',false,'UseVectorized',false, ...
    'HybridFcn',[],'OutputFcn',@fixtureOutputFcn,'Display','off');
solverReturned = false; bestRawX = []; fval = NaN; exitflag = NaN;
output = struct('funccount',NaN,'iterations',NaN,'message','');
solverErrorIdentifier = ''; solverErrorMessage = '';
try
    [bestRawX,fval,exitflag,output] = particleswarm(@fixtureObjectiveFcn,nvars,LB,UB,options);
    solverReturned = true;
catch ME
    solverErrorIdentifier = ME.identifier;
    solverErrorMessage = ME.message;
end

% Save unmodified solver returns before any post-processing.
solverOutputs = struct('SolverReturned',solverReturned,'BestRawX',bestRawX, ...
    'Fval',fval,'ExitFlag',exitflag,'Output',output,'Convergence',convergence, ...
    'ErrorIdentifier',solverErrorIdentifier,'ErrorMessage',solverErrorMessage);
save(solverMat,'solverOutputs','-v7');

outputFEs = NaN;
if isstruct(output) && isfield(output,'funccount'), outputFEs = output.funccount; end
rawMatrix = zeros(0,4); effectiveMatrix = zeros(0,4); costs = zeros(0,1);
validRows = false(0,1); initialEvaluated = false; initialWasFirst = false;
initialCost = NaN; bestEffectiveX = []; bestRawWasEvaluated = false; bestEffectiveWasEvaluated = false;
if ~isempty(records)
    rawMatrix = [[records.Raw1]' [records.Raw2]' [records.Raw3]' [records.Raw4]'];
    effectiveMatrix = [[records.Effective1]' [records.Effective2]' [records.Effective3]' [records.Effective4]'];
    costs = [records.FixtureCost]';
    validRows = arrayfun(@(r) r.CostReturned && r.Status == "PASS" && r.IsFixture, records);
    initialRows = all(abs(rawMatrix-initialSwarm)<1e-12,2) & validRows;
    initialEvaluated = any(initialRows);
    initialWasFirst = initialEvaluated && find(initialRows,1,'first') == 1;
    if initialEvaluated, initialCost = costs(find(initialRows,1,'first')); end
    if ~isempty(bestRawX) && all(isfinite(bestRawX)) && isfinite(fval)
        bestEffectiveX = round(bestRawX);
        bestRawWasEvaluated = any(all(abs(rawMatrix-bestRawX)<1e-12,2) & abs(costs-fval)<=1e-9 & validRows);
        bestEffectiveWasEvaluated = any(all(effectiveMatrix==bestEffectiveX,2) & abs(costs-fval)<=1e-9 & validRows);
    end
end
allFixture = ~isempty(records) && all([records.IsFixture]) && simulatorCalls == 0 && ...
    all(~[records.SimulatorCallAttempted]) && all(~[records.SimulatorCallCompleted]);
allReturned = ~isempty(records) && all([records.CostReturned]);
candidateTable = struct2table(records);
writetable(candidateTable,candidateCsv);
candidateSnapshot = struct('Records',records,'ObjectiveCalls',objectiveCalls, ...
    'FixtureCalls',fixtureCalls,'CostReturns',costReturns,'SimulatorCalls',simulatorCalls);
save(candidateMat,'candidateSnapshot','-v7');
candidateBack = readtable(candidateCsv,'TextType','string');
candidateMatBack = load(candidateMat,'candidateSnapshot');
candidateCsvOk = height(candidateBack)==objectiveCalls && ...
    isequal(candidateBack.EvalId,candidateTable.EvalId) && ...
    max(abs(candidateBack.FixtureCost-candidateTable.FixtureCost))<1e-9;
candidateMatOk = isfield(candidateMatBack,'candidateSnapshot') && ...
    numel(candidateMatBack.candidateSnapshot.Records)==objectiveCalls;
convTable = table(convergence(:,1),convergence(:,2),convergence(:,3), ...
    'VariableNames',{'Iteration','BestFixtureCost','FunctionEvaluations'});
writetable(convTable,convCsv);
convBack = readtable(convCsv);
convCsvOk = height(convBack)==size(convergence,1) && ~isempty(convergence);
solverBack = load(solverMat,'solverOutputs');
solverSavedOk = solverBack.solverOutputs.SolverReturned && ...
    isequaln(solverBack.solverOutputs.BestRawX,bestRawX) && ...
    abs(solverBack.solverOutputs.Fval-fval)<1e-12 && ...
    isequaln(solverBack.solverOutputs.ExitFlag,exitflag) && ...
    isequaln(solverBack.solverOutputs.Output,output);
clear outerCleanup;
outerPathOk = isequal(path,originalPath);
outerRngOk = isequaln(rng,originalRng);
figuresNow = findall(groot,'Type','figure');
outerFiguresOk = numel(figuresNow)==numel(originalFigures) && all(ismember(figuresNow,originalFigures));
evalPathOk = all([records.PathRestored]); evalRngOk = all([records.RngRestored]);
evalFiguresOk = all([records.FiguresPreserved]);
distinctEffective = size(unique(effectiveMatrix(validRows,:),'rows'),1);
acceptance = solverReturned && outputFEs==objectiveCalls && objectiveCalls<=maxFEs && ...
    fixtureCalls==objectiveCalls && costReturns==objectiveCalls && simulatorCalls==0 && ...
    allFixture && allReturned && initialEvaluated && initialWasFirst && distinctEffective>=2 && ...
    bestRawWasEvaluated && bestEffectiveWasEvaluated && solverSavedOk && ...
    candidateCsvOk && candidateMatOk && convCsvOk && outerPathOk && outerRngOk && outerFiguresOk && ...
    evalPathOk && evalRngOk && evalFiguresOk;
optionSummary = struct('SwarmSize',options.SwarmSize,'MaxIterations',options.MaxIterations, ...
    'InitialSwarmMatrix',options.InitialSwarmMatrix,'UseParallel',options.UseParallel, ...
    'UseVectorized',options.UseVectorized,'HybridFcn',options.HybridFcn,'RandomSeed',12);
fixtureSummary = struct('MATLABVersion',version,'MATLABRelease',version('-release'), ...
    'ParticleswarmPath',which('particleswarm'),'Options',optionSummary,'LB',LB,'UB',UB, ...
    'SolverReturned',solverReturned,'BestRawX',bestRawX,'BestEffectiveX',bestEffectiveX, ...
    'Fval',fval,'ExitFlag',exitflag,'OutputFunccount',outputFEs,'OutputIterations',output.iterations, ...
    'ObjectiveCalls',objectiveCalls,'FixtureCalls',fixtureCalls,'CostReturns',costReturns, ...
    'SimulatorCalls',simulatorCalls,'InitialEvaluated',initialEvaluated,'InitialWasFirst',initialWasFirst, ...
    'InitialFixtureCost',initialCost,'BestRawWasEvaluated',bestRawWasEvaluated, ...
    'BestEffectiveWasEvaluated',bestEffectiveWasEvaluated,'DistinctEffective',distinctEffective, ...
    'Convergence',convergence,'SolverSavedBeforeSummary',solverSavedOk, ...
    'CandidateCsvReadback',candidateCsvOk,'CandidateMatReadback',candidateMatOk, ...
    'ConvergenceCsvReadback',convCsvOk,'OuterPathRestored',outerPathOk,'OuterRngRestored',outerRngOk, ...
    'OuterFiguresPreserved',outerFiguresOk,'EvaluationPathRestored',evalPathOk, ...
    'EvaluationRngRestored',evalRngOk,'EvaluationFiguresPreserved',evalFiguresOk,'Acceptance',acceptance);
save(summaryMat,'fixtureSummary','-v7');
fprintf('FIXTURE_SOLVER_RETURNED=%d\nOUTPUT_FUNCCOUNT=%g\nOBJECTIVE_CALLS=%d\n',solverReturned,outputFEs,objectiveCalls);
fprintf('FIXTURE_CALLS=%d\nCOST_RETURNS=%d\nSIMULATOR_CALLS=%d\n',fixtureCalls,costReturns,simulatorCalls);
fprintf('BEST_RAW_X=%s\nBEST_EFFECTIVE_X=%s\nFIXTURE_FVAL=%.12f\n',mat2str(bestRawX),mat2str(bestEffectiveX),fval);
fprintf('INITIAL_COST=%.12f\nINITIAL_WAS_FIRST=%d\nCONVERGENCE=%s\n',initialCost,initialWasFirst,mat2str(convergence));
fprintf('SOLVER_SAVE_FIRST=%d\nCANDIDATE_CSV_MAT_READBACK=%d\nCONVERGENCE_READBACK=%d\n',solverSavedOk,candidateCsvOk&&candidateMatOk,convCsvOk);
fprintf('RNG_PATH_FIGURES_RESTORED=%d\nP4BR_FIXTURE_ACCEPTANCE=%d\n', ...
    outerPathOk&&outerRngOk&&outerFiguresOk&&evalPathOk&&evalRngOk&&evalFiguresOk,acceptance);
assert(acceptance,'P4BR:AcceptanceFailure','Fixture validation failed; no real simulator call was made.');

    function value = fixtureObjectiveFcn(rawX)
        objectiveCalls = objectiveCalls+1; evalId = objectiveCalls;
        rawRow = double(rawX(:)'); effectiveX = NaN(1,4);
        evalPath = path; evalRng = rng; evalFigures = findall(groot,'Type','figure');
        evalCleanup = onCleanup(@() p4br_restore_environment(evalPath,evalRng,evalFigures));
        try
            validateattributes(rawRow,{'numeric'},{'vector','numel',4,'real','finite'});
            assert(all(rawRow>=LB&rawRow<=UB),'P4BR:RawBounds','rawX outside bounds.');
            effectiveX = round(rawRow);
            assert(all(effectiveX>=LB&effectiveX<=UB&effectiveX==round(effectiveX)), ...
                'P4BR:EffectiveBounds','effectiveX outside integer bounds.');
            fixtureCost = sum((effectiveX-target).^2);
            fixtureCalls = fixtureCalls+1;
            clear evalCleanup;
            pathOk = isequal(path,evalPath); rngOk = isequaln(rng,evalRng);
            figs = findall(groot,'Type','figure');
            figuresOk = numel(figs)==numel(evalFigures)&&all(ismember(figs,evalFigures));
            rec = p4br_make_record(evalId,rawRow,effectiveX,fixtureCost,"PASS","",true,pathOk,rngOk,figuresOk);
            records = p4br_append_record(records,rec);
            costReturns = costReturns+1;
            saveFixtureCandidates();
            value = fixtureCost;
        catch ME
            clear evalCleanup;
            pathOk = isequal(path,evalPath); rngOk = isequaln(rng,evalRng);
            figs = findall(groot,'Type','figure');
            figuresOk = numel(figs)==numel(evalFigures)&&all(ismember(figs,evalFigures));
            rec = p4br_make_record(evalId,rawRow,effectiveX,NaN,"ERROR",ME.identifier,false,pathOk,rngOk,figuresOk);
            records = p4br_append_record(records,rec);
            try, saveFixtureCandidates(); catch, end
            rethrow(ME);
        end
    end

    function stop = fixtureOutputFcn(optimValues,state)
        if strcmp(state,'iter')
            convergence(end+1,:) = [optimValues.iteration,optimValues.bestfval,optimValues.funccount];
        end
        stop = false;
    end

    function saveFixtureCandidates()
        candidateSnapshot = struct('Records',records,'ObjectiveCalls',objectiveCalls, ...
            'FixtureCalls',fixtureCalls,'CostReturns',costReturns,'SimulatorCalls',simulatorCalls);
        save(candidateMat,'candidateSnapshot','-v7');
        if ~isempty(records), writetable(struct2table(records),candidateCsv); end
    end
end

function records = p4br_empty_records()
records = struct('EvalId',{},'RawX',{},'Raw1',{},'Raw2',{},'Raw3',{},'Raw4',{}, ...
    'EffectiveX',{},'Effective1',{},'Effective2',{},'Effective3',{},'Effective4',{}, ...
    'FixtureCost',{},'Status',{},'ErrorIdentifier',{},'ErrorMessage',{},'CostReturned',{}, ...
    'IsFixture',{},'SimulatorCallAttempted',{},'SimulatorCallCompleted',{}, ...
    'PathRestored',{},'RngRestored',{},'FiguresPreserved',{},'ElapsedSeconds',{});
end

function records = p4br_append_record(records,rec)
expected = fieldnames(p4br_empty_records());
if ~isequal(fieldnames(records),expected)||~isequal(fieldnames(rec),expected)
    error('P4BR:RecordSchemaMismatch','Fixture record schema mismatch.');
end
records(end+1,1)=rec;
end

function rec = p4br_make_record(evalId,rawX,effectiveX,cost,status,errId,costReturned,pathOk,rngOk,figuresOk)
rec = struct('EvalId',double(evalId),'RawX',string(mat2str(rawX)), ...
    'Raw1',rawX(1),'Raw2',rawX(2),'Raw3',rawX(3),'Raw4',rawX(4), ...
    'EffectiveX',string(mat2str(effectiveX)), ...
    'Effective1',effectiveX(1),'Effective2',effectiveX(2),'Effective3',effectiveX(3),'Effective4',effectiveX(4), ...
    'FixtureCost',double(cost),'Status',string(status),'ErrorIdentifier',string(errId), ...
    'ErrorMessage',"",'CostReturned',logical(costReturned),'IsFixture',true, ...
    'SimulatorCallAttempted',false,'SimulatorCallCompleted',false, ...
    'PathRestored',logical(pathOk),'RngRestored',logical(rngOk), ...
    'FiguresPreserved',logical(figuresOk),'ElapsedSeconds',0);
end

function p4br_restore_environment(pathValue,rngValue,figureSet)
p4br_close_new_figures(figureSet); path(pathValue); rng(rngValue);
end

function p4br_close_new_figures(originalFigures)
figuresNow = findall(groot,'Type','figure');
for k=1:numel(figuresNow)
    f=figuresNow(k);
    if ~any(ismember(f,originalFigures))&&isgraphics(f), close(f); end
end
end