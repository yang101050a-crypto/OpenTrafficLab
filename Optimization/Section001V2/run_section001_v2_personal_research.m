function [result,evidenceDir] = run_section001_v2_personal_research( ...
    simulatorRoot,algorithm,solverOverrides,sharedRunOverrides,personalOptions)
%RUN_SECTION001_V2_PERSONAL_RESEARCH Run Shared optimization with personal evidence.
% This personal entry owns version checks and research evidence only. All
% configuration and optimization work is delegated to the Branch 2 Shared
% Config and run_section001_v2_optimizer. Use this entry for new runs; P6N1-P6N6 remain historical validation/reproduction records.
%
% Required personalOptions fields:
%   EvidenceRoot             Existing directory outside this Git worktree.
%   ExpectedBranch2Commit    Full 40-character commit SHA to lock this run.
% Optional personalOptions fields:
%   RunID                    Unique folder-safe label; otherwise timestamped.
%   ConfigOverrides          Allowed Shared Config overrides.
%
% The Branch 2 worktree and pinned Simulator checkout must both be clean.
% Results are saved in a new, non-overwriting evidence folder.

if nargin < 2
    error('P6PERSONAL:NotEnoughInputs', ...
        'Pass simulatorRoot and algorithm (CPO-DE, PSO, GA, SA, or GWO).');
end
if nargin < 3 || isempty(solverOverrides)
    solverOverrides = struct();
end
if nargin < 4 || isempty(sharedRunOverrides)
    sharedRunOverrides = struct();
end
if nargin < 5
    error('P6PERSONAL:MissingOptions', ...
        'Pass personalOptions with EvidenceRoot and ExpectedBranch2Commit.');
end
if ~isstruct(sharedRunOverrides) || ~isscalar(sharedRunOverrides)
    error('P6PERSONAL:InvalidRunOverrides', ...
        'sharedRunOverrides must be a scalar struct.');
end
if ~(ischar(algorithm) || (isstring(algorithm) && isscalar(algorithm)))
    error('P6PERSONAL:InvalidAlgorithm', ...
        'algorithm must be a text scalar.');
end

repoRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
adapterDir = fileparts(mfilename('fullpath'));
sharedDir = fullfile(adapterDir,'Shared');
personalOptions = validate_personal_options(personalOptions);
algorithmLabel = regexprep(char(string(algorithm)),'[^A-Za-z0-9-]','');
if isempty(algorithmLabel)
    algorithmLabel = 'Unknown';
end
if strlength(personalOptions.RunID) == 0
    personalOptions.RunID = string(datetime('now', ...
        'Format','yyyyMMdd_HHmmss_SSS'));
end
if isempty(regexp(char(personalOptions.RunID), ...
        '^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$','once'))
    error('P6PERSONAL:InvalidRunID', ...
        'RunID must use 1-64 letters, digits, underscore, or hyphen.');
end

evidenceRoot = canonical_existing_directory(personalOptions.EvidenceRoot);
evidenceDir = fullfile(evidenceRoot, ...
    sprintf('Section001V2_%s_%s',algorithmLabel,char(personalOptions.RunID)));
if path_is_within(evidenceDir,repoRoot)
    error('P6PERSONAL:EvidenceInsideRepository', ...
        'EvidenceRoot must place run evidence outside the Branch 2 repository.');
end
if isfolder(evidenceDir) || isfile(evidenceDir)
    error('P6PERSONAL:RefuseOverwrite', ...
        'Refusing to reuse an existing evidence path: %s',evidenceDir);
end
[created,message] = mkdir(evidenceDir);
if ~created
    error('P6PERSONAL:EvidenceDirectoryCreateFailed','%s',message);
end

inputSettings = struct( ...
    'StartedAt',datetime('now'), ...
    'Branch2Root',string(repoRoot), ...
    'SimulatorRoot',string(simulatorRoot), ...
    'Algorithm',string(algorithm), ...
    'SolverOverrides',describe_solver_overrides(solverOverrides), ...
    'SharedRunOverrides',sharedRunOverrides, ...
    'PersonalOptions',personalOptions, ...
    'MatlabRelease',string(version('-release')));
save(fullfile(evidenceDir,'invocation.mat'),'inputSettings','-v7.3');

result = [];
record = struct( ...
    'RunID',personalOptions.RunID, ...
    'EvidenceDirectory',string(evidenceDir), ...
    'Status',"PREFLIGHT_STARTED", ...
    'StartedAt',inputSettings.StartedAt, ...
    'FinishedAt',NaT, ...
    'Branch2Snapshot',struct(), ...
    'Branch2SourceManifest',struct([]), ...
    'SimulatorSnapshot',struct(), ...
    'SimulatorSourceManifest',struct([]), ...
    'PostBranch2Snapshot',struct(), ...
    'PostBranch2SourceManifest',struct([]), ...
    'PostSimulatorSnapshot',struct(), ...
    'PostSimulatorSourceManifest',struct([]), ...
    'EnvironmentRestored',false, ...
    'SharedResult',[], ...
    'ErrorIdentifier',"", ...
    'ErrorMessage',"", ...
    'ErrorStack',[]);
save(fullfile(evidenceDir,'preflight_started.mat'),'record','-v7.3');

originalPath = path;
originalRng = rng;
originalPwd = pwd;
environmentCleanup = onCleanup(@() restore_environment( ...
    originalPath,originalRng,originalPwd));

personalFailure = false;
try
    addpath(adapterDir,'-begin');
    addpath(sharedDir,'-begin');
    verify_shared_resolution(adapterDir,sharedDir);

    branchBefore = git_snapshot(repoRoot);
    record.Branch2Snapshot = branchBefore;
    branchManifestBefore = section001_source_manifest(repoRoot);
    record.Branch2SourceManifest = branchManifestBefore;
    require_branch2_snapshot(branchBefore,personalOptions.ExpectedBranch2Commit);

    cfg = section001_v2_config(simulatorRoot, ...
        personalOptions.ConfigOverrides);
    simulatorBefore = git_snapshot(cfg.SourceRoot);
    record.SimulatorSnapshot = simulatorBefore;
    simulatorManifestBefore = simulator_source_manifest(cfg);
    record.SimulatorSourceManifest = simulatorManifestBefore;
    require_simulator_snapshot(simulatorBefore,cfg.SourceCommit);

    record.Branch2Snapshot = branchBefore;
    record.Branch2SourceManifest = branchManifestBefore;
    record.SimulatorSnapshot = simulatorBefore;
    record.SimulatorSourceManifest = simulatorManifestBefore;
    record.Status = "RUNNING";
    save(fullfile(evidenceDir,'preflight.mat'),'record','cfg','-v7.3');

    result = run_section001_v2_optimizer( ...
        cfg,algorithm,solverOverrides,sharedRunOverrides);

    branchAfter = git_snapshot(repoRoot);
    branchManifestAfter = section001_source_manifest(repoRoot);
    simulatorAfter = git_snapshot(cfg.SourceRoot);
    simulatorManifestAfter = simulator_source_manifest(cfg);
    require_unchanged_snapshot(branchBefore,branchAfter, ...
        branchManifestBefore,branchManifestAfter,'Branch 2');
    require_unchanged_snapshot(simulatorBefore,simulatorAfter, ...
        simulatorManifestBefore,simulatorManifestAfter,'Simulator');

    record.PostBranch2Snapshot = branchAfter;
    record.PostBranch2SourceManifest = branchManifestAfter;
    record.PostSimulatorSnapshot = simulatorAfter;
    record.PostSimulatorSourceManifest = simulatorManifestAfter;
    record.SharedResult = result;
    record.Status = string(result.Status);
    if isfield(result,'Message')
        record.ErrorMessage = string(result.Message);
    end
catch ME
    personalFailure = true;
    record.Status = "PERSONAL_ERROR";
    record.ErrorIdentifier = string(ME.identifier);
    record.ErrorMessage = string(ME.message);
    record.ErrorStack = ME.stack;
    if isempty(result)
        result = struct( ...
            'Algorithm',string(algorithm), ...
            'Status',"PERSONAL_ERROR", ...
            'Message',string(ME.message), ...
            'ErrorIdentifier',string(ME.identifier), ...
            'ErrorMessage',string(ME.message), ...
            'ErrorStack',ME.stack, ...
            'RealSimulatorCalls',NaN);
    end
    record.SharedResult = result;
end

clear environmentCleanup;
record.EnvironmentRestored = isequal(path,originalPath) && ...
    isequal(rng,originalRng) && strcmp(pwd,originalPwd);
if ~record.EnvironmentRestored
    personalFailure = true;
    record.Status = "PERSONAL_ENVIRONMENT_RESTORE_FAILED";
    if isempty(record.ErrorIdentifier)
        record.ErrorIdentifier = "P6PERSONAL:EnvironmentRestoreFailed";
        record.ErrorMessage = ...
            "MATLAB path, RNG, or working directory was not restored.";
    end
end

if isstruct(result)
    result.PersonalResearch = struct( ...
        'RunID',personalOptions.RunID, ...
        'EvidenceDirectory',string(evidenceDir), ...
        'VersionVerificationStatus', ...
            string(ternary(personalFailure,"FAILED","VERIFIED")));
end
record.SharedResult = result;
record.FinishedAt = datetime('now');
save(fullfile(evidenceDir,'completion.mat'),'record','-v7.3');
write_summary(evidenceDir,record);
end

function options = validate_personal_options(provided)
if ~isstruct(provided) || ~isscalar(provided)
    error('P6PERSONAL:InvalidPersonalOptions', ...
        'personalOptions must be a scalar struct.');
end
allowed = {'EvidenceRoot','ExpectedBranch2Commit','RunID','ConfigOverrides'};
names = fieldnames(provided);
for k = 1:numel(names)
    if ~any(strcmp(names{k},allowed))
        error('P6PERSONAL:UnknownPersonalOption', ...
            'Unsupported personal option: %s',names{k});
    end
end
required = {'EvidenceRoot','ExpectedBranch2Commit'};
for k = 1:numel(required)
    if ~isfield(provided,required{k}) || isempty(provided.(required{k}))
        error('P6PERSONAL:MissingPersonalOption', ...
            'personalOptions.%s is required.',required{k});
    end
end
options = struct( ...
    'EvidenceRoot',string(provided.EvidenceRoot), ...
    'ExpectedBranch2Commit',string(provided.ExpectedBranch2Commit), ...
    'RunID',"", ...
    'ConfigOverrides',struct());
if isfield(provided,'RunID')
    options.RunID = string(provided.RunID);
end
if isfield(provided,'ConfigOverrides')
    options.ConfigOverrides = provided.ConfigOverrides;
end
if ~isstruct(options.ConfigOverrides) || ~isscalar(options.ConfigOverrides)
    error('P6PERSONAL:InvalidConfigOverrides', ...
        'ConfigOverrides must be a scalar struct.');
end
if isempty(regexp(char(options.ExpectedBranch2Commit), ...
        '^[0-9a-fA-F]{40}$','once'))
    error('P6PERSONAL:InvalidCommitLock', ...
        'ExpectedBranch2Commit must be a full 40-character SHA.');
end
end

function verify_shared_resolution(adapterDir,sharedDir)
assert_same_function('section001_v2_config', ...
    fullfile(adapterDir,'section001_v2_config.m'));
assert_same_function('run_section001_v2_optimizer', ...
    fullfile(sharedDir,'run_section001_v2_optimizer.m'));
sharedFunctions = { ...
    'section001_v2_common_config.m', ...
    'decode_section001_v2_common_candidate.m', ...
    'section001_v2_shared_decode_candidate.m', ...
    'make_section001_v2_common_objective.m', ...
    'section001_v2_common_gwo_search.m', ...
    'section001_v2_shared_cpode_optimizer.m'};
for k = 1:numel(sharedFunctions)
    [~,functionName] = fileparts(sharedFunctions{k});
    assert_same_function(functionName,fullfile(sharedDir,sharedFunctions{k}));
end
end

function assert_same_function(functionName,expectedPath)
resolvedPath = which(functionName);
if isempty(resolvedPath) || ~same_path(resolvedPath,expectedPath)
    error('P6PERSONAL:FunctionPathMismatch', ...
        'MATLAB resolved %s outside the expected source: %s', ...
        functionName,expectedPath);
end
end

function snapshot = git_snapshot(repositoryPath)
repositoryPath = char(string(repositoryPath));
if contains(repositoryPath,'"')
    error('P6PERSONAL:UnsupportedRepositoryPath', ...
        'Repository paths containing a quote character are unsupported.');
end
[topStatus,topText] = system(sprintf( ...
    'git -C "%s" rev-parse --show-toplevel',repositoryPath));
[branchStatus,branchText] = system(sprintf( ...
    'git -C "%s" branch --show-current',repositoryPath));
[commitStatus,commitText] = system(sprintf( ...
    'git -C "%s" rev-parse HEAD',repositoryPath));
[worktreeStatus,statusText] = system(sprintf( ...
    'git -C "%s" status --porcelain --untracked-files=all',repositoryPath));
if any([topStatus,branchStatus,commitStatus,worktreeStatus] ~= 0)
    error('P6PERSONAL:GitSnapshotFailed', ...
        'Could not read Git state for %s.',repositoryPath);
end
snapshot = struct( ...
    'Root',string(strtrim(topText)), ...
    'Branch',string(strtrim(branchText)), ...
    'Commit',string(strtrim(commitText)), ...
    'StatusText',string(strtrim(statusText)), ...
    'IsClean',isempty(strtrim(statusText)));
end

function require_branch2_snapshot(snapshot,expectedCommit)
if ~strcmp(snapshot.Branch,"experiment/stage3-section001-v2")
    error('P6PERSONAL:WrongBranch', ...
        'Personal research runs are restricted to experiment/stage3-section001-v2.');
end
if ~strcmpi(snapshot.Commit,expectedCommit)
    error('P6PERSONAL:Branch2CommitMismatch', ...
        'Expected Branch 2 commit %s; found %s.', ...
        expectedCommit,snapshot.Commit);
end
if ~snapshot.IsClean
    error('P6PERSONAL:Branch2WorktreeDirty', ...
        'Branch 2 worktree must be clean before a personal research run.');
end
end

function require_simulator_snapshot(snapshot,expectedCommit)
if ~strcmpi(snapshot.Commit,string(expectedCommit))
    error('P6PERSONAL:SimulatorCommitMismatch', ...
        'Expected Simulator commit %s; found %s.', ...
        expectedCommit,snapshot.Commit);
end
if ~snapshot.IsClean
    error('P6PERSONAL:SimulatorWorktreeDirty', ...
        'Pinned Simulator worktree must be clean before a personal run.');
end
end

function require_unchanged_snapshot(before,after,beforeManifest,afterManifest,label)
if before.Commit ~= after.Commit || before.Branch ~= after.Branch || ...
        before.StatusText ~= after.StatusText || ...
        ~isequal({beforeManifest.Path},{afterManifest.Path}) || ...
        ~isequal({beforeManifest.SHA256},{afterManifest.SHA256})
    error('P6PERSONAL:SourceChangedDuringRun', ...
        '%s source or Git state changed during optimization.',label);
end
if ~after.IsClean
    error('P6PERSONAL:WorktreeBecameDirty', ...
        '%s worktree became dirty during optimization.',label);
end
end

function manifest = section001_source_manifest(repoRoot)
sourceRoot = fullfile(repoRoot,'Optimization','Section001V2');
files = recursive_matlab_files(sourceRoot);
manifest = hash_manifest(files,repoRoot);
end

function manifest = simulator_source_manifest(cfg)
files = { ...
    fullfile(cfg.SourceRoot,cfg.TeamConfigRelativePath), ...
    fullfile(cfg.SourceRoot,cfg.ObjectiveRelativePath), ...
    fullfile(cfg.SourceRoot,cfg.SimulatorRelativePath)};
manifest = hash_manifest(files,cfg.SourceRoot);
end

function files = recursive_matlab_files(sourceRoot)
listing = [dir(fullfile(sourceRoot,'*.m')); ...
    dir(fullfile(sourceRoot,'**','*.m'))];
files = cell(0,1);
for k = 1:numel(listing)
    if ~listing(k).isdir
        files{end+1,1} = fullfile(listing(k).folder,listing(k).name); %#ok<AGROW>
    end
end
files = unique(files,'stable');
files = sort(files);
if isempty(files)
    error('P6PERSONAL:NoSourceFiles','No MATLAB source files found under %s.',sourceRoot);
end
end

function manifest = hash_manifest(files,baseRoot)
manifest = repmat(struct('Path',"",'SHA256',""),numel(files),1);
for k = 1:numel(files)
    if ~isfile(files{k})
        error('P6PERSONAL:MissingHashSource', ...
            'Required source file is missing: %s',files{k});
    end
    relativePath = strrep(files{k},[baseRoot filesep],'');
    manifest(k).Path = string(relativePath);
    manifest(k).SHA256 = string(sha256_file(files{k}));
end
end

function digestText = sha256_file(filePath)
fid = fopen(filePath,'rb');
if fid < 0
    error('P6PERSONAL:HashReadFailed','Cannot read source file: %s',filePath);
end
fileCleanup = onCleanup(@() fclose(fid));
bytes = fread(fid,Inf,'*uint8');
digest = java.security.MessageDigest.getInstance('SHA-256');
if ~isempty(bytes)
    digest.update(typecast(bytes(:),'int8'));
end
digestBytes = typecast(digest.digest(),'uint8');
digestText = lower(reshape(dec2hex(digestBytes,2).',1,[]));
clear fileCleanup;
end

function options = describe_solver_overrides(solverOverrides)
if isstruct(solverOverrides)
    options = solverOverrides;
else
    options = struct( ...
        'Class',string(class(solverOverrides)), ...
        'Display',string(evalc('disp(solverOverrides)')));
end
end

function restore_environment(pathValue,rngValue,pwdValue)
path(pathValue);
rng(rngValue);
cd(pwdValue);
end

function write_summary(evidenceDir,record)
summaryPath = fullfile(evidenceDir,'summary.txt');
fid = fopen(summaryPath,'wt');
if fid < 0
    error('P6PERSONAL:SummaryWriteFailed', ...
        'Could not write evidence summary: %s',summaryPath);
end
fileCleanup = onCleanup(@() fclose(fid));
fprintf(fid,'Run ID: %s\n',char(record.RunID));
fprintf(fid,'Status: %s\n',char(record.Status));
fprintf(fid,'Evidence directory: %s\n',char(record.EvidenceDirectory));
fprintf(fid,'Started: %s\n',char(string(record.StartedAt)));
fprintf(fid,'Finished: %s\n',char(string(record.FinishedAt)));
fprintf(fid,'Branch 2 commit: %s\n',char(field_or_empty(record.Branch2Snapshot,'Commit')));
fprintf(fid,'Simulator commit: %s\n',char(field_or_empty(record.SimulatorSnapshot,'Commit')));
fprintf(fid,'Error: %s\n',char(record.ErrorMessage));
clear fileCleanup;
end

function value = field_or_empty(s,fieldName)
value = "";
if isstruct(s) && isfield(s,fieldName)
    value = string(s.(fieldName));
end
end

function tf = path_is_within(candidate,base)
candidate = lower(strrep(char(candidate),'/','\'));
base = lower(strrep(char(base),'/','\'));
while numel(base) > 3 && base(end) == '\'
    base(end) = [];
end
while numel(candidate) > 3 && candidate(end) == '\'
    candidate(end) = [];
end
tf = strcmp(candidate,base) || startsWith(candidate,[base '\']);
end

function pathValue = canonical_existing_directory(pathValue)
pathValue = char(string(pathValue));
if ~isfolder(pathValue)
    error('P6PERSONAL:EvidenceRootMissing', ...
        'EvidenceRoot must already exist: %s',pathValue);
end
try
    pathValue = char(java.io.File(pathValue).getCanonicalPath());
catch ME
    error('P6PERSONAL:EvidenceRootInvalid', ...
        'Could not resolve EvidenceRoot: %s',ME.message);
end
end

function tf = same_path(firstPath,secondPath)
tf = strcmpi(strrep(char(firstPath),'\','/'), ...
    strrep(char(secondPath),'\','/'));
end

function value = ternary(condition,whenTrue,whenFalse)
if condition
    value = whenTrue;
else
    value = whenFalse;
end
end
