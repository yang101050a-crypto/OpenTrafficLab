function varargout = CPO_DE_Optimizer(varargin)
%CPO_DE_OPTIMIZER Compatibility entry point forwarding to the Shared implementation.
% Keeps the original Optimization/CPODE path used by archived research runners.
sharedDir = fullfile(fileparts(mfilename('fullpath')),'..','Section001V2','Shared');
sharedFile = fullfile(sharedDir,'section001_v2_shared_cpode_optimizer.m');
if ~isfile(sharedFile)
    error('CPO_DE_Optimizer:MissingSharedImplementation', ...
        'The shared CPO-DE implementation was not found: %s',sharedFile);
end
originalPath = path;
pathCleanup = onCleanup(@() path(originalPath));
resolved = which('section001_v2_shared_cpode_optimizer');
if isempty(resolved)
    addpath(sharedDir,'-begin');
    resolved = which('section001_v2_shared_cpode_optimizer');
end
if isempty(resolved) || ~same_path(resolved,sharedFile)
    error('CPO_DE_Optimizer:SharedPathMismatch', ...
        'MATLAB resolved the shared CPO-DE implementation to an unexpected file.');
end
if nargout == 0
    section001_v2_shared_cpode_optimizer(varargin{:});
else
    [varargout{1:nargout}] = section001_v2_shared_cpode_optimizer(varargin{:});
end
end

function tf = same_path(firstPath,secondPath)
tf = strcmpi(strrep(char(firstPath),'\','/'), ...
    strrep(char(secondPath),'\','/'));
end
