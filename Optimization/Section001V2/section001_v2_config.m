function cfg = section001_v2_config(simulatorRoot,overrides)
%SECTION001_V2_CONFIG Personal Branch 2 adapter for the Shared scene Config.
% Scene values come from the teammate Config through Shared. Personal source
% pin metadata stays here for the N1-N6 research/evidence runners.

if nargin < 2 || isempty(overrides)
    overrides = struct();
end
if nargin > 2
    error('P6N1:TooManyConfigInputs', ...
        'Expected simulatorRoot and optional optimizer overrides.');
end

sharedDir = fullfile(fileparts(mfilename('fullpath')),'Shared');
sharedConfigFile = fullfile(sharedDir,'section001_v2_common_config.m');
if ~isfile(sharedConfigFile)
    error('P6N1:MissingSharedConfig', ...
        'Shared Config was not found: %s',sharedConfigFile);
end

originalPath = path;
pathCleanup = onCleanup(@() path(originalPath));
addpath(sharedDir,'-begin');
resolvedConfig = which('section001_v2_common_config');
if isempty(resolvedConfig) || ~same_path(resolvedConfig,sharedConfigFile)
    error('P6N1:SharedConfigPathMismatch', ...
        'MATLAB resolved Shared Config to an unexpected file.');
end

cfg = section001_v2_common_config(simulatorRoot,overrides);
clear pathCleanup;
if ~isequal(path,originalPath)
    error('P6N1:ConfigPathNotRestored', ...
        'Personal Config adapter did not restore the MATLAB path.');
end

% Keep the existing personal research source pin and its evidence fields.
cfg.RepositoryURL = ...
    'https://github.com/Sirius170/TwoStageIntersectionSimulation.git';
cfg.SourceCommit = ...
    '6e42dee5410ea7913260eb15cd0c345415990655';
end

function tf = same_path(firstPath,secondPath)
tf = strcmpi(strrep(char(firstPath),'\','/'), ...
    strrep(char(secondPath),'\','/'));
end
