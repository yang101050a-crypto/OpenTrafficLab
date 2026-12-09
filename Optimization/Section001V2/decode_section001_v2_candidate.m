function decoded = decode_section001_v2_candidate(rawX,cfg)
%DECODE_SECTION001_V2_CANDIDATE Compatibility entry point for archived N1-N6 runners.
% The single maintained decoder implementation is in the sibling Shared folder.
sharedDir = fullfile(fileparts(mfilename('fullpath')),'Shared');
sharedFile = fullfile(sharedDir,'section001_v2_shared_decode_candidate.m');
if ~isfile(sharedFile)
    error('OTL:MissingSharedDecoder', ...
        'The shared candidate Decoder was not found: %s',sharedFile);
end
originalPath = path;
pathCleanup = onCleanup(@() path(originalPath));
resolved = which('section001_v2_shared_decode_candidate');
if isempty(resolved)
    addpath(sharedDir,'-begin');
    resolved = which('section001_v2_shared_decode_candidate');
end
if isempty(resolved) || ~same_path(resolved,sharedFile)
    error('OTL:SharedDecoderPathMismatch', ...
        'MATLAB resolved the shared Decoder to an unexpected file.');
end
decoded = section001_v2_shared_decode_candidate(rawX,cfg);
end

function tf = same_path(firstPath,secondPath)
tf = strcmpi(strrep(char(firstPath),'\','/'), ...
    strrep(char(secondPath),'\','/'));
end
