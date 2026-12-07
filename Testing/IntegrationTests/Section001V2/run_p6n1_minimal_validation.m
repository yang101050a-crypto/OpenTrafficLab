%RUN_P6N1_MINIMAL_VALIDATION Decoder checks plus exactly two plans at most.
% No optimizer or solver is invoked. Baseline failure stops before plan two.

originalPath = path;
originalRng = rng;
originalFigures = findall(groot,'Type','figure');
outerCleanup = onCleanup(@() restore_environment(originalPath,originalRng));
batchTimer = tic;
runnerFolder = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(fileparts(runnerFolder)));
scenarioFolder = fullfile(repoRoot, 'Scenarios', 'Section001', 'V2');
addpath(scenarioFolder);

sourceRoot = getenv('OTL_SECTION001_V2_SOURCE_ROOT');
evidenceDir = getenv('OTL_P6N1_EVIDENCE_DIR');
if isempty(sourceRoot) || isempty(evidenceDir)
    error('P6N1:MissingEnvironmentPaths', ...
        'Set OTL_SECTION001_V2_SOURCE_ROOT and OTL_P6N1_EVIDENCE_DIR.');
end
if ~isfolder(evidenceDir)
    error('P6N1:EvidenceDirectoryMissing', ...
        'Evidence directory must exist before batch execution: %s',evidenceDir);
end

resultMatPath = fullfile(evidenceDir,'p6n1_results.mat');
summaryPath = fullfile(evidenceDir,'p6n1_summary.txt');
decoderCsvPath = fullfile(evidenceDir,'decoder_checks.csv');
evaluationCsvPath = fullfile(evidenceDir,'simulator_evaluations.csv');
for outputPath = {resultMatPath,summaryPath,decoderCsvPath,evaluationCsvPath}
    if isfile(outputPath{1})
        error('P6N1:RefuseOverwrite', ...
            'Refusing to overwrite existing evidence: %s',outputPath{1});
    end
end

releaseName = version('-release');
if ~strcmpi(releaseName,'2026a')
    error('P6N1:WrongMatlabRelease', ...
        'Expected MATLAB R2026a; running %s.',releaseName);
end

cfg = section001_v2_config(sourceRoot);
verify_pinned_source(cfg);

checks = repmat(decoder_case('',[],false,[],cfg),0,1);
records = empty_records_for_validation();
objectiveFcn = [];
getRecords = [];
getCallCount = [];
baselineCost = NaN;
alternateCost = NaN;
solverCalls = 0;
status = "PASS";
errorIdentifier = "";
errorMessage = "";
caughtError = [];

try
    [row,passed] = decoder_case('baseline decode',[15 15 15], ...
        true,[15 15 15 15],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderBaselineFailed', ...
        'Baseline decoder case failed.');

    [row,passed] = decoder_case('alternate decode',[14 16 15], ...
        true,[14 16 15 15],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderAlternateFailed', ...
        'Alternate decoder case failed.');

    [row,passed] = decoder_case('derived phase outside bounds',[30 30 30], ...
        false,[30 30 30 -30],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderBoundFailure', ...
        'Out-of-bounds derived phase was not rejected.');

    [row,passed] = decoder_case('wrong dimension',[15 15], ...
        false,[],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderDimensionFailure', ...
        'Wrong candidate dimension was not rejected.');

    [row,passed] = decoder_case('NaN input',[NaN 15 15], ...
        false,[],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderNaNFailure', ...
        'NaN candidate was not rejected.');

    [row,passed] = decoder_case('Inf input',[Inf 15 15], ...
        false,[],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderInfFailure', ...
        'Inf candidate was not rejected.');

    [row,passed] = decoder_case('fractional candidate',[14.5 15 15], ...
        true,[15 15 15 15],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderIntegerizationFailure', ...
        'Fractional candidate did not follow the declared integerization rule.');

    [row,passed] = decoder_case('complex input',[15+1i 15 15], ...
        false,[],cfg);
    checks(end+1,1) = row;
    assert(passed,'P6N1:DecoderRealInputFailure', ...
        'Complex candidate was not rejected.');

    assert(all([checks.Passed]),'P6N1:DecoderChecksFailed', ...
        'One or more pure Decoder checks failed.');

    [objectiveFcn,getRecords,getCallCount] = ...
        make_section001_v2_objective(cfg);
    assert(getCallCount() == 0,'P6N1:UnexpectedPreflightCall', ...
        'Decoder checks must not call the Simulator.');

    baselineCost = objectiveFcn([15 15 15]);
    records = getRecords();
    assert(getCallCount() == 1 && numel(records) == 1, ...
        'P6N1:BaselineCallCount', ...
        'Baseline evaluation must use exactly one Simulator call.');
    assert(records(1).Status == "PASS" && ...
        records(1).Feasible && ...
        isequal(records(1).EffectiveX,[15 15 15 15]) && ...
        isfinite(baselineCost) && baselineCost >= 0, ...
        'P6N1:BaselineInvalid', ...
        'Baseline result was invalid; alternate plan was not run.');
    assert(records(1).RngRestored && records(1).PathRestored && ...
        records(1).FiguresPreserved, ...
        'P6N1:BaselineEnvironmentFailure', ...
        'Baseline did not restore MATLAB state.');

    alternateCost = objectiveFcn([14 16 15]);
    records = getRecords();
    assert(getCallCount() == 2 && numel(records) == 2, ...
        'P6N1:TotalCallCount', ...
        'The two-plan validation must use exactly two Simulator calls.');
    assert(records(2).Status == "PASS" && ...
        records(2).Feasible && ...
        isequal(records(2).EffectiveX,[14 16 15 15]) && ...
        isfinite(alternateCost) && alternateCost >= 0, ...
        'P6N1:AlternateInvalid', ...
        'Alternate plan result was invalid.');
    assert(records(2).RngRestored && records(2).PathRestored && ...
        records(2).FiguresPreserved, ...
        'P6N1:AlternateEnvironmentFailure', ...
        'Alternate evaluation did not restore MATLAB state.');
catch ME
    status = "ERROR";
    errorIdentifier = string(ME.identifier);
    errorMessage = string(ME.message);
    caughtError = ME;
    if isa(getRecords,'function_handle')
        records = getRecords();
    end
end

if isa(getCallCount,'function_handle')
    simulatorCalls = getCallCount();
else
    simulatorCalls = 0;
end
clear outerCleanup;
outerPathRestored = isequal(path,originalPath);
outerRngRestored = isequaln(rng,originalRng);
outerFiguresPreserved = figures_preserved(originalFigures);
if ~outerPathRestored || ~outerRngRestored || ~outerFiguresPreserved
    if status == "PASS"
        status = "FAIL";
        errorIdentifier = "P6N1:OuterEnvironmentFailure";
        errorMessage = "Outer MATLAB path, RNG, or figure state was not restored.";
        caughtError = MException(char(errorIdentifier),'%s',char(errorMessage));
    end
end

summary = struct( ...
    'Acceptance',status, ...
    'MatlabRelease',string(releaseName), ...
    'SceneID',string(cfg.SceneID), ...
    'Branch2Commit',string(git_head(repoRoot)), ...
    'RepositoryURL',string(cfg.RepositoryURL), ...
    'SimulatorSourceRoot',string(cfg.SourceRoot), ...
    'SimulatorCommit',string(cfg.SourceCommit), ...
    'SimulatorCalls',simulatorCalls, ...
    'SimulatorCallLimit',cfg.MaxSimulatorCalls, ...
    'TotalElapsedSeconds',toc(batchTimer), ...
    'SolverCalls',solverCalls, ...
    'BaselineCost',baselineCost, ...
    'AlternateCost',alternateCost, ...
    'OuterPathRestored',outerPathRestored, ...
    'OuterRngRestored',outerRngRestored, ...
    'OuterFiguresPreserved',outerFiguresPreserved, ...
    'ErrorIdentifier',errorIdentifier, ...
    'ErrorMessage',errorMessage, ...
    'EvidenceDirectory',string(evidenceDir));

save(resultMatPath,'cfg','checks','records','summary','-v7.3');
writetable(struct2table(checks),decoderCsvPath);
write_evaluation_csv(records,evaluationCsvPath);
write_summary(summary,summaryPath);

fprintf('P6N1_STATUS=%s\n',char(summary.Acceptance));
fprintf('SCENE_ID=%s\n',char(summary.SceneID));
fprintf('BASELINE_PHASES=[15 15 15 15]\nBASELINE_COST=%.12g\n',baselineCost);
fprintf('ALTERNATE_PHASES=[14 16 15 15]\nALTERNATE_COST=%.12g\n',alternateCost);
fprintf('SIMULATOR_CALLS=%d\nSIMULATOR_CALL_LIMIT=%d\nSOLVER_CALLS=%d\n', ...
    simulatorCalls,cfg.MaxSimulatorCalls,solverCalls);
fprintf('TOTAL_ELAPSED_SECONDS=%.12g\n',summary.TotalElapsedSeconds);
fprintf('OUTER_PATH_RESTORED=%d\nOUTER_RNG_RESTORED=%d\nOUTER_FIGURES_PRESERVED=%d\n', ...
    outerPathRestored,outerRngRestored,outerFiguresPreserved);
fprintf('EVIDENCE_DIRECTORY=%s\n',evidenceDir);
if strlength(errorIdentifier) > 0
    fprintf('ERROR_IDENTIFIER=%s\nERROR_MESSAGE=%s\n', ...
        char(errorIdentifier),char(errorMessage));
end
if ~isempty(caughtError)
    rethrow(caughtError);
end

function [row,passed] = decoder_case(name,rawX,expectedFeasible,expectedEffective,cfg)
decoded = decode_section001_v2_candidate(rawX,cfg);
effectiveMatches = isequal(decoded.effectiveX,expectedEffective);
passed = decoded.feasible == expectedFeasible && effectiveMatches;
if strcmp(name,'derived phase outside bounds')
    passed = passed && ~isempty(decoded.violationReasons);
end
row = struct( ...
    'Case',string(name), ...
    'RawX',string(mat2str(rawX)), ...
    'ExpectedEffectiveX',string(mat2str(expectedEffective)), ...
    'EffectiveX',string(mat2str(decoded.effectiveX)), ...
    'Feasible',decoded.feasible, ...
    'ViolationReasons',strjoin(decoded.violationReasons,'; '), ...
    'Passed',logical(passed));
end

function records = empty_records_for_validation()
records = struct([]);
end

function write_evaluation_csv(records,filePath)
if isempty(records)
    return;
end
n = numel(records);
rawText = strings(n,1);
effectiveText = strings(n,1);
violationText = strings(n,1);
status = strings(n,1);
errorIdentifier = strings(n,1);
errorMessage = strings(n,1);
for k = 1:n
    rawText(k) = string(mat2str(records(k).RawX));
    effectiveText(k) = string(mat2str(records(k).EffectiveX));
    violationText(k) = strjoin(records(k).ViolationReasons,'; ');
    status(k) = records(k).Status;
    errorIdentifier(k) = records(k).ErrorIdentifier;
    errorMessage(k) = records(k).ErrorMessage;
end
evaluation = [records.Evaluation]';
callIndex = [records.SimulatorCallIndex]';
callCount = [records.SimulatorCallCount]';
attempted = [records.SimulatorCallAttempted]';
completed = [records.SimulatorCallCompleted]';
cost = [records.Cost]';
completedCars = [records.CompletedCars]';
completedMotorcycles = [records.CompletedMotorcycles]';
completedVehicles = [records.CompletedVehicles]';
remainingActive = [records.RemainingActive]';
simulationSeconds = [records.SimulationSeconds]';
cycleSeconds = [records.CycleDurationSeconds]';
elapsedSeconds = [records.ElapsedSeconds]';
rngRestored = [records.RngRestored]';
pathRestored = [records.PathRestored]';
figuresPreserved = [records.FiguresPreserved]';
evaluationTable = table(evaluation,rawText,effectiveText, ...
    violationText,status,attempted,completed,callIndex,callCount,cost, ...
    completedCars,completedMotorcycles,completedVehicles,remainingActive, ...
    simulationSeconds,cycleSeconds,elapsedSeconds,rngRestored,pathRestored, ...
    figuresPreserved,errorIdentifier,errorMessage);
writetable(evaluationTable,filePath);
end

function write_summary(summary,filePath)
fid = fopen(filePath,'w');
if fid < 0
    error('P6N1:SummaryWriteFailed','Could not write %s.',filePath);
end
closeFile = onCleanup(@() fclose(fid));
fprintf(fid,'Acceptance: %s\n',char(summary.Acceptance));
fprintf(fid,'MATLAB release: %s\n',char(summary.MatlabRelease));
fprintf(fid,'Scene: %s\n',char(summary.SceneID));
fprintf(fid,'Branch 2 commit: %s\n',char(summary.Branch2Commit));
fprintf(fid,'Simulator repository: %s\n',char(summary.RepositoryURL));
fprintf(fid,'Simulator source root: %s\n',char(summary.SimulatorSourceRoot));
fprintf(fid,'Simulator commit: %s\n',char(summary.SimulatorCommit));
fprintf(fid,'Simulator calls: %d / %d\n', ...
    summary.SimulatorCalls,summary.SimulatorCallLimit);
fprintf(fid,'Total elapsed: %.12g seconds\n',summary.TotalElapsedSeconds);
fprintf(fid,'Solver calls: %d\n',summary.SolverCalls);
fprintf(fid,'Baseline cost: %.12g\n',summary.BaselineCost);
fprintf(fid,'Alternate cost: %.12g\n',summary.AlternateCost);
fprintf(fid,'Outer path restored: %d\n',summary.OuterPathRestored);
fprintf(fid,'Outer RNG restored: %d\n',summary.OuterRngRestored);
fprintf(fid,'Outer figures preserved: %d\n',summary.OuterFiguresPreserved);
fprintf(fid,'Error identifier: %s\n',char(summary.ErrorIdentifier));
fprintf(fid,'Error message: %s\n',char(summary.ErrorMessage));
fprintf(fid,'Evidence directory: %s\n',char(summary.EvidenceDirectory));
clear closeFile;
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

function head = git_head(repoRoot)
[status,headText] = system(sprintf('git -C "%s" rev-parse HEAD',repoRoot));
if status ~= 0
    head = 'UNKNOWN';
else
    head = strtrim(headText);
end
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
