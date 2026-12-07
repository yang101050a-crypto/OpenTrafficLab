function [identityID, outputDir, identityRecord] = ...
    createStage2EvidenceDirectory(projectRoot, identityType, researchItem, algorithm, eventStartTime)
%CREATESTAGE2EVIDENCEDIRECTORY Allocate a unique Stage2 TestID or TaskEvidenceID.
% This helper only allocates local evidence identity and metadata. It does not
% change MATLAB path, current folder, or random-number state.

if nargin ~= 5
    error('OpenTrafficLab:EvidenceArgumentCount', ...
        'Expected projectRoot, identityType, researchItem, algorithm, and eventStartTime.');
end
projectRoot = scalarText(projectRoot, 'projectRoot');
identityType = upper(scalarText(identityType, 'identityType'));
researchItem = upper(scalarText(researchItem, 'researchItem'));
algorithm = upper(scalarText(algorithm, 'algorithm'));

if ~isfolder(projectRoot)
    error('OpenTrafficLab:InvalidProjectRoot', ...
        'projectRoot must be an existing OpenTrafficLab worktree.');
end
rootCanonical = canonicalPath(projectRoot);
gitMarker = fullfile(rootCanonical, '.git');
if ~isfile(gitMarker) && ~isfolder(gitMarker)
    error('OpenTrafficLab:InvalidProjectRoot', ...
        'projectRoot does not contain a Git worktree marker.');
end
if ~isdatetime(eventStartTime) || ~isscalar(eventStartTime) || ...
        isnat(eventStartTime) || isempty(eventStartTime.TimeZone)
    error('OpenTrafficLab:InvalidEventStartTime', ...
        'eventStartTime must be a scalar datetime with an explicit time zone.');
end

algorithmNames = {'GA','PSO','SA','GWO','CPODE','COMMON'};
if ~ismember(algorithm, algorithmNames)
    error('OpenTrafficLab:InvalidEvidenceAlgorithm', ...
        'Unsupported algorithm category: %s', algorithm);
end

switch identityType
    case 'TEST'
        if ~ismember(researchItem, {'S02','S03','S04','S05','S06','S07','S08','S09'})
            error('OpenTrafficLab:InvalidResearchItem', ...
                'TEST identities require a research item from S02 through S09.');
        end
        identityParent = fullfile(rootCanonical, 'Research', ...
            'LocalEvidence', researchItem);
        identityPrefix = sprintf('S2-%s-%s-', researchItem, algorithm);
        purpose = '';
    case 'TASK'
        if ~ismember(researchItem, {'LEGACYRUN','POSTPROCESS','ANALYSIS'})
            error('OpenTrafficLab:InvalidTaskPurpose', ...
                'Unsupported Stage2 task evidence purpose: %s', researchItem);
        end
        if strcmp(researchItem, 'ANALYSIS') && ~strcmp(algorithm, 'COMMON')
            error('OpenTrafficLab:InvalidTaskAlgorithm', ...
                'ANALYSIS identities must use the COMMON category.');
        end
        identityParent = fullfile(rootCanonical, 'Research', 'LocalEvidence');
        identityPrefix = sprintf('S2-TASK-%s-', researchItem);
        purpose = researchItem;
    otherwise
        error('OpenTrafficLab:InvalidIdentityType', ...
            'identityType must be TEST or TASK.');
end

localEvidenceRoot = fullfile(rootCanonical, 'Research', 'LocalEvidence');
ensureSafeDirectory(localEvidenceRoot, rootCanonical);
ensureSafeDirectory(identityParent, rootCanonical);

eventTaipei = eventStartTime;
eventTaipei.TimeZone = 'Asia/Taipei';
eventTaipei.Format = 'yyyyMMdd';
dateTag = char(eventTaipei);
eventTaipei.Format = 'yyyy-MM-dd HH:mm:ss.SSS';
eventText = char(eventTaipei);
eventZone = 'Asia/Taipei';

for sequence = 1:999
    identityID = sprintf('%s%s-%03d', identityPrefix, dateTag, sequence);
    outputDir = fullfile(identityParent, identityID);
    allocationMarker = fullfile(identityParent, ['.' identityID '.allocated']);

    if isfolder(outputDir) || isfile(outputDir) || isfile(allocationMarker)
        continue;
    end

    markerFile = javaObject('java.io.File', allocationMarker);
    if ~markerFile.createNewFile()
        continue;
    end

    % The marker consumes the identity even if later directory/metadata
    % creation fails; no retry may reuse a partially allocated identity.
    writeTextFile(allocationMarker, sprintf([ ...
        'IdentityID=%s\nIdentityType=%s\nResearchItem=%s\n' ...
        'Algorithm=%s\nPurpose=%s\nEventStartTime=%s\nEventTimeZone=%s\n'], ...
        identityID, identityType, researchItem, algorithm, purpose, ...
        eventText, eventZone));

    ensureSafeDirectory(outputDir, rootCanonical);
    metadataPath = fullfile(outputDir, 'Identity.csv');
    if isfile(metadataPath)
        error('OpenTrafficLab:EvidenceMetadataCollision', ...
            'Refusing to overwrite identity metadata: %s', metadataPath);
    end
    metadata = table(string(identityID), string(identityType), ...
        string(researchItem), string(algorithm), string(purpose), ...
        string(eventText), string(eventZone), "ALLOCATED", ...
        'VariableNames', {'IdentityID','IdentityType','ResearchItem', ...
        'Algorithm','Purpose','EventStartTime','EventTimeZone','AllocationStatus'});
    writetable(metadata, metadataPath);

    identityRecord = struct('IdentityID', identityID, ...
        'IdentityType', identityType, 'ResearchItem', researchItem, ...
        'Algorithm', algorithm, 'Purpose', purpose, ...
        'EventStartTime', eventTaipei, 'EventTimeZone', eventZone, ...
        'AllocationStatus', 'ALLOCATED', 'OutputDir', outputDir, ...
        'MetadataPath', metadataPath);
    return;
end

error('OpenTrafficLab:EvidenceIdentitySequenceExhausted', ...
    'No unique evidence identity remains for %s on %s.', identityPrefix, dateTag);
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

function ensureSafeDirectory(directoryPath, rootCanonical)
candidateCanonical = canonicalPath(directoryPath);
assertInsideRoot(candidateCanonical, rootCanonical);
if ~isfolder(directoryPath)
    [created, message] = mkdir(directoryPath);
    if ~created && ~isfolder(directoryPath)
        error('OpenTrafficLab:LocalEvidenceCreateFailed', ...
            'Could not create the approved output directory: %s', message);
    end
end
actualCanonical = canonicalPath(directoryPath);
assertInsideRoot(actualCanonical, rootCanonical);
end

function assertInsideRoot(candidatePath, rootCanonical)
prefix = [rootCanonical filesep];
if ~strcmpi(candidatePath, rootCanonical) && ...
        ~startsWith(candidatePath, prefix, 'IgnoreCase', true)
    error('OpenTrafficLab:EvidencePathEscapesProject', ...
        'Evidence path resolves outside the project worktree.');
end
end

function pathValue = canonicalPath(pathValue)
try
    pathValue = char(javaObject('java.io.File', pathValue).getCanonicalPath());
catch ME
    error('OpenTrafficLab:CanonicalPathFailed', ...
        'Could not verify a canonical worktree path: %s', ME.message);
end
end

function writeTextFile(filePath, textValue)
fileID = fopen(filePath, 'w');
if fileID < 0
    error('OpenTrafficLab:EvidenceMetadataWriteFailed', ...
        'Could not write allocation metadata: %s', filePath);
end
cleanup = onCleanup(@() fclose(fileID));
count = fprintf(fileID, '%s', textValue);
if count < numel(textValue)
    error('OpenTrafficLab:EvidenceMetadataWriteFailed', ...
        'Allocation metadata was written incompletely: %s', filePath);
end
clear cleanup;
end