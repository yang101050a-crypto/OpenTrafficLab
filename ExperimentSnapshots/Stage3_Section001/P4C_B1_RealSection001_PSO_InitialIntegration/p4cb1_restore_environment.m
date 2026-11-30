function p4cb1_restore_environment(originalPath, originalRng, originalPwd, originalFigs)
% Restore each saved process state independently, then report any cleanup failures.
failures = cell(0,1);
try
    clear section001_evaluate runWuProjectV2Simulation getWuProjectRoot showRoadV4 setRoadLightsV4 roadPoseV4 drawRoadVehicleV4
catch ME
    failures{end+1,1} = format_failure('clear functions', ME);
end
try
    currentFigs = findall(groot, 'Type', 'figure');
    newFigs = currentFigs(~ismember(currentFigs, originalFigs));
    for k = 1:numel(newFigs)
        if isgraphics(newFigs(k))
            try
                close(newFigs(k));
            catch ME
                failures{end+1,1} = format_failure('close new figure', ME);
            end
        end
    end
catch ME
    failures{end+1,1} = format_failure('find/close new figures', ME);
end
try
    path(originalPath);
catch ME
    failures{end+1,1} = format_failure('restore path', ME);
end
try
    rng(originalRng);
catch ME
    failures{end+1,1} = format_failure('restore RNG', ME);
end
try
    if isfolder(originalPwd)
        cd(originalPwd);
    else
        error('P4CB1:OriginalFolderMissing', 'Original working folder no longer exists: %s', originalPwd);
    end
catch ME
    failures{end+1,1} = format_failure('restore working folder', ME);
end
if ~isempty(failures)
    error('P4CB1:EnvironmentRestoreFailed', ...
        'One or more cleanup actions failed: %s', strjoin(failures, ' | '));
end
end

function text = format_failure(action, exception)
text = sprintf('%s [%s]: %s', action, exception.identifier, exception.message);
end