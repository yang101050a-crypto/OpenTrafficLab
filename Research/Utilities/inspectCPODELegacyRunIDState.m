function state = inspectCPODELegacyRunIDState(projectRoot)
%INSPECTCPODELEGACYRUNIDSTATE Read-only validation of formal CPO-DE Run history.
% Manifest paths are project-root-relative. Only the historical archive,
% explicit legacy-output roots, validated LEGACYRUN TaskEvidence roots, and
% the controlled root registry contribute Run IDs. No files are written.

projectRoot = scalarText(projectRoot, 'projectRoot');
if ~isfolder(projectRoot)
    error('OpenTrafficLab:InvalidProjectRoot', ...
        'projectRoot must be an existing OpenTrafficLab worktree.');
end
projectCanonical = canonicalPath(projectRoot);
gitMarker = fullfile(projectCanonical, '.git');
if ~isfile(gitMarker) && ~isfolder(gitMarker)
    error('OpenTrafficLab:InvalidProjectRoot', ...
        'projectRoot does not contain a Git worktree marker.');
end

archivePath = fullfile(projectCanonical, 'ExperimentSnapshots', ...
    'Historical', 'CPODE');
if ~isfolder(archivePath)
    error('OpenTrafficLab:CPODEArchiveManifestMissing', ...
        'The historical CPO-DE archive directory is missing.');
end
archiveCanonical = canonicalPath(archivePath);
assertInsideRoot(archiveCanonical, projectCanonical);
if ~strcmpi(archiveCanonical, archivePath)
    error('OpenTrafficLab:EvidencePathAlias', ...
        'The CPO-DE archive root resolves through a path alias.');
end
if strcmpi(archiveCanonical, projectCanonical)
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'The CPO-DE archive must be distinct from the project root.');
end
manifestPath = fullfile(archiveCanonical, 'Manifest.csv');
if ~isfile(manifestPath)
    error('OpenTrafficLab:CPODEArchiveManifestMissing', ...
        'The historical CPO-DE Manifest.csv is missing.');
end
manifestCanonical = canonicalPath(manifestPath);
assertInsideRoot(manifestCanonical, archiveCanonical);
if ~strcmpi(manifestCanonical, manifestPath)
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'Manifest.csv resolves through an unexpected path alias.');
end

[archiveNumbers, archivePaths, archiveRowCount] = ...
    validateArchive(projectCanonical, archiveCanonical, manifestCanonical);

localEvidenceRoot = fullfile(projectCanonical, 'Research', 'LocalEvidence');
if isfolder(localEvidenceRoot)
    localEvidenceCanonical = canonicalPath(localEvidenceRoot);
    assertInsideRoot(localEvidenceCanonical, projectCanonical);
    if ~strcmpi(localEvidenceCanonical, localEvidenceRoot)
        error('OpenTrafficLab:EvidencePathAlias', ...
            'LocalEvidence resolves through a path alias.');
    end
    [legacyNumbers, legacyRoots] = scanLegacyOutputRoots(localEvidenceCanonical);
    [taskNumbers, taskIDs] = scanFormalLegacyRunTasks(localEvidenceCanonical);
    [rootReserveNumbers, registryNumbers, registryPath] = ...
        scanFormalRegistry(localEvidenceCanonical);
else
    legacyNumbers = zeros(0,1);
    legacyRoots = strings(0,1);
    taskNumbers = zeros(0,1);
    taskIDs = strings(0,1);
    rootReserveNumbers = zeros(0,1);
    registryNumbers = zeros(0,1);
    registryPath = fullfile(localEvidenceRoot, '.CPODE_RunIDRegistry');
end

usedNumbers = unique([archiveNumbers(:); legacyNumbers(:); taskNumbers(:); ...
    rootReserveNumbers(:); registryNumbers(:)]);
if isempty(usedNumbers) || any(~isfinite(usedNumbers)) || ...
        any(usedNumbers < 1 | usedNumbers > 999 | fix(usedNumbers) ~= usedNumbers)
    error('OpenTrafficLab:CPODEArchiveRunIDUnknown', ...
        'Formal CPO-DE Run history contains no valid Run001-Run999 sequence.');
end

state = struct( ...
    'ProjectRoot', string(projectCanonical), ...
    'ArchiveRoot', string(archiveCanonical), ...
    'ManifestPath', string(manifestCanonical), ...
    'ManifestRows', archiveRowCount, ...
    'ArchivePaths', archivePaths, ...
    'ArchiveRunNumbers', unique(archiveNumbers(:))', ...
    'LegacyOutputRunNumbers', unique(legacyNumbers(:))', ...
    'LegacyOutputRoots', legacyRoots, ...
    'FormalTaskRunNumbers', unique(taskNumbers(:))', ...
    'FormalTaskEvidenceIDs', taskIDs, ...
    'RootReserveRunNumbers', unique(rootReserveNumbers(:))', ...
    'RegistryRunNumbers', unique(registryNumbers(:))', ...
    'RegistryPath', string(registryPath), ...
    'UsedRunNumbers', usedNumbers(:)', ...
    'NextCandidate', max(usedNumbers) + 1);
end

function [numbers, normalizedPaths, rowCount] = ...
        validateArchive(projectCanonical, archiveCanonical, manifestPath)
requiredColumns = {'OriginalRelativePath','ArchivedRelativePath','FileName', ...
    'FileSizeBytes','SHA256','OriginalGitBlobSHA','SourceCommit','SourceTree', ...
    'EvidenceType','KnownProvenance','Limitations'};
try
    archiveRows = readtable(manifestPath, 'TextType', 'string');
catch ME
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'Could not parse CPO-DE Manifest.csv: %s', ME.message);
end
rowCount = height(archiveRows);
if ~all(ismember(requiredColumns, archiveRows.Properties.VariableNames)) || ...
        rowCount ~= 32
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'Manifest must contain all required columns and exactly 32 rows.');
end
for k = 1:numel(requiredColumns)
    values = string(archiveRows.(requiredColumns{k}));
    if any(ismissing(values) | strlength(strtrim(values)) == 0)
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'Manifest column %s contains missing values.', requiredColumns{k});
    end
end

archivePrefix = 'ExperimentSnapshots/Historical/CPODE/';
archiveRootPrefix = [archiveCanonical filesep];
listedPaths = strings(rowCount,1);
normalizedPaths = strings(rowCount,1);
numbers = zeros(rowCount,1);
for k = 1:rowCount
    relativePath = replace(strtrim(string(archiveRows.ArchivedRelativePath(k))), '\', '/');
    if startsWith(relativePath, '/') || contains(relativePath, ':') || ...
            ~isempty(regexp(char(relativePath), '(^|/)\.\.?(/|$)', 'once'))
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'Manifest contains an unsafe project-relative path.');
    end
    parts = split(relativePath, '/');
    if any(strlength(parts) == 0) || ...
            ~startsWith(relativePath, archivePrefix, 'IgnoreCase', true)
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'ArchivedRelativePath must be project-root-relative under the CPO-DE archive.');
    end
    fileName = strtrim(string(archiveRows.FileName(k)));
    if ~strcmpi(parts(end), fileName)
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'Manifest FileName does not match ArchivedRelativePath.');
    end

    projectFile = fullfile(projectCanonical, ...
        strrep(char(relativePath), '/', filesep));
    projectFileCanonical = canonicalPath(projectFile);
    assertInsideRoot(projectFileCanonical, archiveCanonical);
    if ~strcmpi(projectFileCanonical, projectFile)
        error('OpenTrafficLab:EvidencePathAlias', ...
            'A Manifest-listed archive file resolves through a path alias.');
    end
    if ~isfile(projectFileCanonical)
        error('OpenTrafficLab:CPODEArchiveFileMissing', ...
            'A Manifest-listed historical file is missing: %s', relativePath);
    end
    expectedBytes = str2double(string(archiveRows.FileSizeBytes(k)));
    actualInfo = dir(projectFileCanonical);
    expectedHash = lower(char(string(archiveRows.SHA256(k))));
    if ~isscalar(expectedBytes) || ~isfinite(expectedBytes) || ...
            expectedBytes ~= actualInfo.bytes || ...
            isempty(regexp(expectedHash, '^[0-9a-f]{64}$', 'once')) || ...
            ~strcmpi(sha256File(projectFileCanonical), expectedHash)
        error('OpenTrafficLab:CPODEArchiveIntegrityFailure', ...
            'Historical archive size or SHA-256 differs from Manifest.csv: %s', ...
            relativePath);
    end

    runToken = regexp(char(fileName), '_Run([0-9]{3})(?=_|\.|$)', ...
        'tokens', 'once');
    if isempty(runToken)
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'A historical file has no valid _RunNNN token: %s', fileName);
    end
    numbers(k) = str2double(runToken{1});
    if numbers(k) < 1 || numbers(k) > 999
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'Historical Run IDs must be between Run001 and Run999.');
    end

    if ~startsWith(projectFileCanonical, archiveRootPrefix, 'IgnoreCase', true)
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'Manifest path does not resolve below the canonical archive root.');
    end
    normalizedPaths(k) = string(strrep( ...
        projectFileCanonical(numel(archiveRootPrefix)+1:end), '\', '/'));
    listedPaths(k) = lower(normalizedPaths(k));
end
if numel(unique(listedPaths)) ~= rowCount
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'Manifest contains duplicate ArchivedRelativePath values.');
end
if ~isequal(unique(numbers(:))', 1:12)
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'Historical Run IDs must cover Run001 through Run012 exactly.');
end

archiveFiles = listFilesRecursive(archiveCanonical, archiveCanonical);
actualPaths = strings(0,1);
for k = 1:numel(archiveFiles)
    [~, name, ext] = fileparts(archiveFiles{k});
    leaf = [name ext];
    if strcmpi(leaf, 'Manifest.csv') || strcmpi(leaf, 'README.md')
        continue;
    end
    if ~startsWith(archiveFiles{k}, archiveRootPrefix, 'IgnoreCase', true)
        error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
            'An archive file resolves outside the canonical archive root.');
    end
    actualPaths(end+1,1) = lower(string(strrep( ...
        archiveFiles{k}(numel(archiveRootPrefix)+1:end), '\', '/'))); %#ok<AGROW>
end
if numel(actualPaths) ~= 32 || numel(unique(actualPaths)) ~= 32 || ...
        ~isequal(sort(actualPaths), sort(listedPaths))
    error('OpenTrafficLab:CPODEArchiveManifestInvalid', ...
        'Archive data files do not exactly match the 32 Manifest paths.');
end
end

function [numbers, roots] = scanLegacyOutputRoots(localEvidenceRoot)
numbers = zeros(0,1);
roots = strings(0,1);
entries = dir(localEvidenceRoot);
for k = 1:numel(entries)
    name = entries(k).name;
    if strcmp(name,'.') || strcmp(name,'..') || ...
            ~startsWith(name, 'S2-S02-CPODE-', 'IgnoreCase', true)
        continue;
    end
    candidate = fullfile(localEvidenceRoot, name);
    if ~entries(k).isdir
        error('OpenTrafficLab:CPODELocalRunIDMalformed', ...
            'An explicit legacy CPO-DE output root is not a directory: %s', name);
    end
    canonicalRoot = canonicalPath(candidate);
    assertInsideRoot(canonicalRoot, localEvidenceRoot);
    if ~strcmpi(canonicalRoot, candidate)
        error('OpenTrafficLab:EvidencePathAlias', ...
            'A legacy CPO-DE output root resolves through a path alias.');
    end
    roots(end+1,1) = string(canonicalRoot); %#ok<AGROW>
    files = dir(canonicalRoot);
    for j = 1:numel(files)
        fileName = files(j).name;
        if files(j).isdir || ~startsWith(fileName,'CPODE_','IgnoreCase',true) || ...
                ~contains(fileName,'_Run','IgnoreCase',true)
            continue;
        end
        numbers(end+1,1) = parseRunNumber(fileName); %#ok<AGROW>
    end
end
end

function [numbers, taskIDs] = scanFormalLegacyRunTasks(localEvidenceRoot)
numbers = zeros(0,1);
taskIDs = strings(0,1);
entries = dir(localEvidenceRoot);
prefix = 'S2-TASK-LEGACYRUN-';
for k = 1:numel(entries)
    name = entries(k).name;
    if strcmp(name,'.') || strcmp(name,'..') || ...
            ~startsWith(name,prefix,'IgnoreCase',true)
        continue;
    end
    taskRoot = fullfile(localEvidenceRoot,name);
    if ~entries(k).isdir || ...
            isempty(regexp(name, '^S2-TASK-LEGACYRUN-[0-9]{8}-[0-9]{3}$', 'once'))
        error('OpenTrafficLab:CPODEFormalTaskIdentityInvalid', ...
            'Malformed formal LEGACYRUN TaskEvidence root: %s', name);
    end
    canonicalTaskRoot = canonicalPath(taskRoot);
    assertInsideRoot(canonicalTaskRoot, localEvidenceRoot);
    if ~strcmpi(canonicalTaskRoot, taskRoot)
        error('OpenTrafficLab:EvidencePathAlias', ...
            'A formal LEGACYRUN task root resolves through a path alias.');
    end
    identityPath = fullfile(canonicalTaskRoot, 'Identity.csv');
    if ~isfile(identityPath)
        error('OpenTrafficLab:CPODEFormalTaskIdentityInvalid', ...
            'Formal LEGACYRUN TaskEvidence root is missing Identity.csv: %s', name);
    end
    identityCanonical = canonicalPath(identityPath);
    assertInsideRoot(identityCanonical, canonicalTaskRoot);
    if ~strcmpi(identityCanonical, identityPath)
        error('OpenTrafficLab:EvidencePathAlias', ...
            'Identity.csv resolves through a path alias.');
    end
    validateFormalIdentity(identityCanonical, name);
    taskIDs(end+1,1) = string(name); %#ok<AGROW>

    files = listFilesRecursive(canonicalTaskRoot, localEvidenceRoot);
    for j = 1:numel(files)
        [~, stem, ext] = fileparts(files{j});
        fileName = [stem ext];
        if contains(fileName,'CPODE','IgnoreCase',true) && ...
                contains(fileName,'_Run','IgnoreCase',true)
            numbers(end+1,1) = parseRunNumber(fileName); %#ok<AGROW>
        end
    end
end
end

function validateFormalIdentity(identityPath, expectedID)
try
    identity = readtable(identityPath, 'TextType', 'string');
catch ME
    error('OpenTrafficLab:CPODEFormalTaskIdentityInvalid', ...
        'Could not parse formal LEGACYRUN Identity.csv: %s', ME.message);
end
required = {'IdentityID','IdentityType','ResearchItem','Algorithm','Purpose'};
if height(identity) ~= 1 || ...
        ~all(ismember(required, identity.Properties.VariableNames))
    error('OpenTrafficLab:CPODEFormalTaskIdentityInvalid', ...
        'Formal LEGACYRUN Identity.csv has an unexpected schema.');
end
values = strings(numel(required),1);
for k = 1:numel(required)
    columnValues = identity.(required{k});
    values(k) = strtrim(string(columnValues(1)));
end
if any(ismissing(values)) || ...
        ~strcmpi(values(1), expectedID) || ...
        ~strcmpi(values(2), 'TASK') || ...
        ~strcmpi(values(3), 'LEGACYRUN') || ...
        ~strcmpi(values(4), 'CPODE') || ...
        ~strcmpi(values(5), 'LEGACYRUN')
    error('OpenTrafficLab:CPODEFormalTaskIdentityInvalid', ...
        'Formal LEGACYRUN Identity.csv does not identify a CPO-DE LEGACYRUN task.');
end
end

function [rootReserveNumbers, registryNumbers, registryDir] = ...
        scanFormalRegistry(localEvidenceRoot)
rootReserveNumbers = zeros(0,1);
registryNumbers = zeros(0,1);
entries = dir(localEvidenceRoot);
for k = 1:numel(entries)
    name = entries(k).name;
    if entries(k).isdir || ...
            ~startsWith(name, 'CPODE_Run', 'IgnoreCase', true) || ...
            ~endsWith(name, '.reserve', 'IgnoreCase', true)
        continue;
    end
    rootReserveNumbers(end+1,1) = parseRegistryNumber( ...
        name, '^CPODE_Run([0-9]{3})\.reserve$'); %#ok<AGROW>
end

registryDir = fullfile(localEvidenceRoot, '.CPODE_RunIDRegistry');
if ~isfolder(registryDir)
    return;
end
canonicalRegistry = canonicalPath(registryDir);
assertInsideRoot(canonicalRegistry, localEvidenceRoot);
if ~strcmpi(canonicalRegistry, registryDir)
    error('OpenTrafficLab:EvidencePathAlias', ...
        'The formal RunID registry resolves through a path alias.');
end
entries = dir(canonicalRegistry);
for k = 1:numel(entries)
    name = entries(k).name;
    if entries(k).isdir || ~startsWith(name, 'Run', 'IgnoreCase', true)
        continue;
    end
    relevant = endsWith(name,'.allocated','IgnoreCase',true) || ...
        endsWith(name,'.reserve','IgnoreCase',true) || ...
        endsWith(name,'.status.txt','IgnoreCase',true);
    if ~relevant
        continue;
    end
    registryNumbers(end+1,1) = parseRegistryNumber( ...
        name, '^Run([0-9]{3})\.(allocated|reserve|status\.txt)$'); %#ok<AGROW>
end
end

function number = parseRunNumber(fileName)
token = regexp(fileName, '_Run([0-9]{3})(?=_|\.|$)', 'tokens', 'once');
if isempty(token)
    error('OpenTrafficLab:CPODELocalRunIDMalformed', ...
        'Found a malformed CPO-DE Run filename in a formal output scope: %s', fileName);
end
number = str2double(token{1});
if number < 1 || number > 999
    error('OpenTrafficLab:CPODELocalRunIDMalformed', ...
        'CPO-DE Run filename is outside Run001-Run999: %s', fileName);
end
end

function number = parseRegistryNumber(fileName, expression)
token = regexp(fileName, expression, 'tokens', 'once');
if isempty(token)
    error('OpenTrafficLab:CPODERegistryMalformed', ...
        'Found a malformed CPO-DE Run reservation marker: %s', fileName);
end
number = str2double(token{1});
if number < 1 || number > 999
    error('OpenTrafficLab:CPODERegistryMalformed', ...
        'CPO-DE Run reservation marker is outside Run001-Run999: %s', fileName);
end
end

function files = listFilesRecursive(folderPath, containmentRoot)
folderCanonical = canonicalPath(folderPath);
rootCanonical = canonicalPath(containmentRoot);
assertInsideRoot(folderCanonical, rootCanonical);
[files, ~] = walkFiles(folderCanonical, rootCanonical, strings(0,1));
end

function [files, visited] = walkFiles(folderPath, containmentRoot, visited)
folderCanonical = canonicalPath(folderPath);
assertInsideRoot(folderCanonical, containmentRoot);
key = lower(string(folderCanonical));
if any(visited == key)
    error('OpenTrafficLab:EvidencePathAlias', ...
        'A directory alias or cycle was found during a bounded evidence scan.');
end
visited(end+1,1) = key;
entries = dir(folderCanonical);
files = cell(0,1);
for k = 1:numel(entries)
    name = entries(k).name;
    if strcmp(name,'.') || strcmp(name,'..')
        continue;
    end
    childPath = fullfile(folderCanonical, name);
    childCanonical = canonicalPath(childPath);
    assertInsideRoot(childCanonical, containmentRoot);
    if ~strcmpi(childCanonical, childPath)
        error('OpenTrafficLab:EvidencePathAlias', ...
            'A directory or file alias was found during a bounded evidence scan.');
    end
    if entries(k).isdir
        [childFiles, visited] = walkFiles(childCanonical, containmentRoot, visited);
        files = [files; childFiles]; %#ok<AGROW>
    else
        files{end+1,1} = childCanonical; %#ok<AGROW>
    end
end
end

function hashValue = sha256File(filePath)
fileID = fopen(filePath, 'rb');
if fileID < 0
    error('OpenTrafficLab:CPODEArchiveReadFailed', ...
        'Could not read a Manifest-listed file: %s', filePath);
end
cleanup = onCleanup(@() fclose(fileID));
digest = java.security.MessageDigest.getInstance('SHA-256');
while true
    bytes = fread(fileID, 1024*1024, '*uint8');
    if isempty(bytes)
        break;
    end
    digest.update(typecast(bytes, 'int8'));
end
hashBytes = typecast(digest.digest(), 'uint8');
hashValue = lower(reshape(dec2hex(hashBytes, 2).', 1, []));
clear cleanup;
end

function value = scalarText(value, argumentName)
if isstring(value) && isscalar(value)
    value = char(value);
end
if ~ischar(value) || ~isrow(value) || isempty(strtrim(value))
    error('OpenTrafficLab:InvalidEvidenceArgument', ...
        '%s must be a nonempty character vector or string scalar.', argumentName);
end
value = strtrim(value);
end

function assertInsideRoot(candidatePath, rootCanonical)
prefix = [rootCanonical filesep];
if ~strcmpi(candidatePath, rootCanonical) && ...
        ~startsWith(candidatePath, prefix, 'IgnoreCase', true)
    error('OpenTrafficLab:EvidencePathEscapesProject', ...
        'Evidence path resolves outside its authorized canonical root.');
end
end

function pathValue = canonicalPath(pathValue)
try
    pathValue = char(javaObject('java.io.File', pathValue).getCanonicalPath());
catch ME
    error('OpenTrafficLab:CanonicalPathFailed', ...
        'Could not verify a canonical evidence path: %s', ME.message);
end
end
