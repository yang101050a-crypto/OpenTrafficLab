function [runNum, runID, updateStatus] = ...
    reserveCPODELegacyRunID(projectRoot, taskEvidenceID, eventStartTime, runSettings)
%RESERVECPODELEGACYRUNID Allocate a non-reusable CPO-DE Run ID.
% A shared read-only inspector validates formal history before any write.
% A persistent registry marker consumes each number; status is never deleted.

if nargin ~= 4 || ~isstruct(runSettings)
    error('OpenTrafficLab:CPODERunIDArguments', ...
        'Expected projectRoot, taskEvidenceID, eventStartTime, and a settings struct.');
end
projectRoot = scalarText(projectRoot, 'projectRoot');
taskEvidenceID = scalarText(taskEvidenceID, 'taskEvidenceID');
if isempty(regexp(taskEvidenceID, ...
        '^S2-TASK-LEGACYRUN-[0-9]{8}-[0-9]{3}$', 'once'))
    error('OpenTrafficLab:CPODETaskEvidenceIDInvalid', ...
        'CPO-DE Run allocation requires a LEGACYRUN TaskEvidenceID.');
end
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

% This same read-only contract is used by preview and by formal allocation.
runIDState = inspectCPODELegacyRunIDState(rootCanonical);
localEvidenceRoot = fullfile(rootCanonical, 'Research', 'LocalEvidence');
ensureSafeDirectory(localEvidenceRoot, rootCanonical);
registryDir = fullfile(localEvidenceRoot, '.CPODE_RunIDRegistry');
ensureSafeDirectory(registryDir, rootCanonical);

runNum = runIDState.NextCandidate;
while runNum <= 999
    runID = sprintf('Run%03d', runNum);
    allocationPath = fullfile(registryDir, [runID '.allocated']);
    markerFile = javaObject('java.io.File', allocationPath);
    if markerFile.createNewFile()
        eventTaipei = eventStartTime;
        eventTaipei.TimeZone = 'Asia/Taipei';
        eventTaipei.Format = 'yyyy-MM-dd HH:mm:ss.SSS';
        eventText = char(eventTaipei);
        writeTextFile(allocationPath, sprintf([ ...
            'RunID=%s\nTaskEvidenceID=%s\nAllocationStatus=ALLOCATED\n' ...
            'EventStartTime=%s\nEventTimeZone=Asia/Taipei\nSettings=%s\n'], ...
            runID, taskEvidenceID, eventText, jsonencode(runSettings)));
        statusPath = fullfile(registryDir, [runID '.status.txt']);
        statusCurrent = 'ALLOCATED';
        writeStatus(statusPath, runID, taskEvidenceID, statusCurrent, ...
            eventText, runSettings);
        updateStatus = @setStatus;
        return;
    end
    runNum = runNum + 1;
end

error('OpenTrafficLab:CPODERunSequenceExhausted', ...
    'No non-conflicting CPO-DE Run number remains below 1000.');

    function setStatus(newStatus)
        if isstring(newStatus) && isscalar(newStatus)
            newStatus = char(newStatus);
        end
        if strcmp(newStatus, 'UNKNOWN_IF_ALLOCATED')
            if strcmp(statusCurrent, 'ALLOCATED')
                writeStatus(statusPath, runID, taskEvidenceID, 'UNKNOWN', ...
                    eventText, runSettings);
                statusCurrent = 'UNKNOWN';
            end
            return;
        end
        if ~ischar(newStatus) || ~ismember(newStatus, ...
                {'SAVED','ERROR','ABORTED','UNKNOWN'})
            error('OpenTrafficLab:CPODEStatusInvalid', ...
                'Run status must be SAVED, ERROR, ABORTED, or UNKNOWN.');
        end
        if ~strcmp(statusCurrent, 'ALLOCATED')
            error('OpenTrafficLab:CPODEStatusTerminal', ...
                'Run ID %s already has terminal status %s.', runID, statusCurrent);
        end
        writeStatus(statusPath, runID, taskEvidenceID, newStatus, ...
            eventText, runSettings);
        statusCurrent = newStatus;
    end
end

function writeStatus(statusPath, runID, taskEvidenceID, statusValue, ...
        eventText, runSettings)
temporaryPath = [statusPath '.tmp'];
fileID = fopen(temporaryPath, 'w');
if fileID < 0
    error('OpenTrafficLab:CPODEStatusWriteFailed', ...
        'Could not write Run ID status metadata.');
end
cleanup = onCleanup(@() fclose(fileID));
fprintf(fileID, ['RunID=%s\nTaskEvidenceID=%s\nStatus=%s\n' ...
    'EventStartTime=%s\nEventTimeZone=Asia/Taipei\nSettings=%s\n'], ...
    runID, taskEvidenceID, statusValue, eventText, jsonencode(runSettings));
clear cleanup;
[ok, message] = movefile(temporaryPath, statusPath, 'f');
if ~ok
    error('OpenTrafficLab:CPODEStatusWriteFailed', ...
        'Could not atomically update Run ID status: %s', message);
end
end

function writeTextFile(filePath, textValue)
fileID = fopen(filePath, 'w');
if fileID < 0
    error('OpenTrafficLab:CPODEStatusWriteFailed', ...
        'Could not write Run ID allocation metadata.');
end
cleanup = onCleanup(@() fclose(fileID));
count = fprintf(fileID, '%s', textValue);
if count < numel(textValue)
    error('OpenTrafficLab:CPODEStatusWriteFailed', ...
        'Run ID allocation metadata was written incompletely.');
end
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
