function run_p1_test_once()
% One controlled fixed-input call through an objective-shaped handle.
testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
originalPath = path;
originalRng = rng;
originalFigures = findall(groot, 'Type', 'figure');
restoreGuard = onCleanup(@restoreEnvironment); %#ok<NASGU>

addpath(genpath(projectRoot));
phaseSeconds = [15 15 15 15];
cfg = struct( ...
    'PhaseSemantics', '[EW_through, EW_protected_left, NS_through, NS_protected_left]', ...
    'SimulationSeconds', 78, ...
    'Inflow', [300 300 300 300], ... % vehicles/hour, order W E N S
    'TurnWeights', [20 60 20], ...   % left / straight / right
    'PlaybackSpeed', 0, ...           % no pacing; core still creates/draws graphics
    'MotorcycleShare', 0.35, ...
    'ShowPaths', false, ...
    'CarFollowingModel', 'Gipps');

fprintf('P1_TEST_ID=P1_Test_20261123_01\n');
fprintf('SIMULATOR_SHA=89244ed69813172b51ebede62f01b97b69c5da97\n');
fprintf('MATLAB_VERSION=%s\n', version);
fprintf('MATLAB_RELEASE=%s\n', version('-release'));
fprintf('PHASE_SECONDS=%s\n', mat2str(phaseSeconds));
fprintf('PHASE_SEMANTICS=%s\n', cfg.PhaseSemantics);
fprintf('PHASE_MAPPING=none; values are supplied directly in Wu semantics\n');
fprintf('SIMULATION_SECONDS=%.2f\n', cfg.SimulationSeconds);
fprintf('INFLOW_ORDER_W_E_N_S=%s\n', mat2str(cfg.Inflow));
fprintf('TURN_WEIGHTS_LEFT_STRAIGHT_RIGHT=%s\n', mat2str(cfg.TurnWeights));
fprintf('MOTORCYCLE_SHARE=%.2f\n', cfg.MotorcycleShare);
fprintf('CAR_FOLLOWING_MODEL=%s\n', cfg.CarFollowingModel);
fprintf('PLAYBACK_SPEED=%.2f (graphics remain enabled)\n', cfg.PlaybackSpeed);
fprintf('TRAFFIC_RNG=simulator resets global RNG to rng(7,''twister''); wrapper restores caller state\n');
fprintf('SCALAR_METRIC=scalarMetric <- result.totalWaitSeconds (temporary Wu metric; not OTL Cost)\n');
fprintf('VIRTUAL_QUEUE_PENALTY=none\n');

% Exercise MATLAB graphics before starting the simulator; leave no probe figure.
probe = figure('Visible','off','Name','P1 graphics preflight');
probeAx = axes('Parent', probe);
plot(probeAx, 0:1, [0 1]);
drawnow;
close(probe);
fprintf('GRAPHICS_PREFLIGHT=PASS\n');

objectiveFcn = makeObjective(cfg);
simulationTimer = tic;
[scalarMetric, result] = objectiveFcn(phaseSeconds);
wallSeconds = toc(simulationTimer);

required = {'totalWaitSeconds','waitingByApproach','twoStageWaitSeconds', ...
    'completedCars','completedMotorcycles','twoStageCompleted','phaseLog', ...
    'arrivalsScheduled','arrivalsSpawned','remainingActive','vehicles'};
assert(isstruct(result) && all(isfield(result,required)), ...
    'P1:MissingResultFields', 'Simulator result is missing required fields.');
assert(isscalar(scalarMetric) && isfinite(scalarMetric) && scalarMetric >= 0, ...
    'P1:InvalidScalarMetric', 'Objective handle did not return a finite scalar.');
assert(result.arrivalsScheduled > 0 && result.arrivalsSpawned > 0, ...
    'P1:NoTrafficSpawned', 'The controlled run produced no spawned vehicles.');
assert(~isempty(result.phaseLog), ...
    'P1:EmptyPhaseLog', 'Simulator returned no phase log.');

observedStates = unique(result.phaseLog(:,2), 'stable')';
requiredStates = [1 5 0 2 3 6 4];
assert(all(ismember(requiredStates, observedStates)), ...
    'P1:IncompleteSignalCycle', 'The run did not observe every documented signal state.');

fprintf('OBJECTIVE_HANDLE_CALL=PASS\n');
fprintf('SIMULATOR_CALLS=1\n');
fprintf('WALL_SECONDS=%.6f\n', wallSeconds);
fprintf('OBJECTIVE_SCALAR_WuAccumulatedStoppedSeconds=%.6f\n', scalarMetric);
fprintf('RESULT_TOTAL_WAIT_SECONDS=%.6f\n', result.totalWaitSeconds);
fprintf('WAITING_BY_APPROACH_W_E_N_S=%s\n', mat2str(result.waitingByApproach(:)'));
fprintf('TWO_STAGE_WAIT_SECONDS=%.6f\n', result.twoStageWaitSeconds);
fprintf('COMPLETED_CARS=%d\n', result.completedCars);
fprintf('COMPLETED_MOTORCYCLES=%d\n', result.completedMotorcycles);
fprintf('TWO_STAGE_COMPLETED=%d\n', result.twoStageCompleted);
fprintf('ARRIVALS_SCHEDULED=%d\n', result.arrivalsScheduled);
fprintf('ARRIVALS_SPAWNED=%d\n', result.arrivalsSpawned);
fprintf('REMAINING_ACTIVE=%d\n', result.remainingActive);
fprintf('PHASE_LOG_ROWS=%d\n', size(result.phaseLog,1));
fprintf('OBSERVED_SIGNAL_STATES=%s\n', mat2str(observedStates));
fprintf('REAL_SIMULATION=PASS\n');

clear restoreGuard; % closes only figures created here and restores path/RNG
pathRestored = isequal(path, originalPath);
rngRestored = isequaln(rng, originalRng);
figuresNow = findall(groot, 'Type', 'figure');
figuresRestored = numel(figuresNow)==numel(originalFigures) && ...
    all(ismember(figuresNow, originalFigures));
fprintf('MATLAB_PATH_RESTORED=%d\n', pathRestored);
fprintf('RNG_RESTORED=%d\n', rngRestored);
fprintf('PREEXISTING_FIGURES_PRESERVED=%d\n', figuresRestored);
assert(pathRestored && rngRestored && figuresRestored, ...
    'P1:EnvironmentNotRestored', 'MATLAB path, RNG, or existing figures were not restored.');
fprintf('ENVIRONMENT_RESTORE=PASS\n');

    function objective = makeObjective(options)
        % Bind fixed simulator settings; the optimizer-shaped call takes x only.
        objective = @evaluateCandidate;
        function [value, details] = evaluateCandidate(candidate)
            [value, details] = p1_wu_objective(candidate, options);
        end
    end

    function restoreEnvironment()
        figuresNow = findall(groot, 'Type', 'figure');
        for k = 1:numel(figuresNow)
            if ~any(figuresNow(k) == originalFigures)
                try
                    close(figuresNow(k));
                catch
                end
            end
        end
        path(originalPath);
        rng(originalRng);
    end
end

