function report = run_smoke_tests(varargin)
%RUN_SMOKE_TESTS Low-cost validation for the OpenTrafficLab workspace.
%   REPORT = RUN_SMOKE_TESTS('quick') checks files, toolbox availability,
%   and MATLAB path resolution without running a traffic simulation.
%   REPORT = RUN_SMOKE_TESTS('core') performs the quick checks and then runs
%   START_HERE2([15 15 15 15]) once against the approved regression baseline.
%
%   The project root is derived from this file's location. MATLAB path and
%   RNG state are restored when this function returns or raises an error.

if nargin ~= 1
    fprintf('FAIL | mode | specify exactly ''quick'' or ''core''.\n');
    fprintf('OVERALL FAIL\n');
    error('OpenTrafficLab:SmokeTestModeRequired', ...
        'Pass exactly one explicit mode: ''quick'' or ''core''.');
end

modeValue = varargin{1};
if isstring(modeValue) && isscalar(modeValue)
    modeValue = char(modeValue);
end
if ~ischar(modeValue) || ~isrow(modeValue)
    fprintf('FAIL | mode | mode must be a character vector or string scalar.\n');
    fprintf('OVERALL FAIL\n');
    error('OpenTrafficLab:InvalidSmokeTestMode', ...
        'Mode must be ''quick'' or ''core''.');
end

mode = lower(strtrim(modeValue));
if ~any(strcmp(mode, {'quick', 'core'}))
    fprintf('FAIL | mode | unknown mode ''%s''.\n', modeValue);
    fprintf('OVERALL FAIL\n');
    error('OpenTrafficLab:InvalidSmokeTestMode', ...
        'Unknown mode ''%s''. Use ''quick'' or ''core''.', modeValue);
end

originalPath = path;
originalRng = rng;
environmentCleanup = onCleanup( ...
    @() restoreTestEnvironment(originalPath, originalRng)); %#ok<NASGU>

checks = struct('Name', {}, 'Passed', {}, 'Detail', {});
fprintf('OpenTrafficLab smoke tests | mode=%s\n', mode);

testingFolder = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testingFolder);
optimizationFolder = fullfile(projectRoot, 'Optimization');
legacySceneFolder = fullfile(projectRoot, 'Scenarios', 'LegacyFourWay');
objectiveFolder = fullfile(legacySceneFolder, 'Objective');
simulationFolder = fullfile(projectRoot, 'Simulation');
expectedSmokeTest = fullfile(testingFolder, 'run_smoke_tests.m');
resolvedSmokeTest = which('run_smoke_tests');
recordCheck('Smoke test location', ...
    ~isempty(resolvedSmokeTest) && strcmpi(resolvedSmokeTest, expectedSmokeTest), ...
    sprintf('resolved=%s; expected=%s', printablePath(resolvedSmokeTest), expectedSmokeTest));

gitMarker = fullfile(projectRoot, '.git');
recordCheck('Project root', ...
    isfolder(projectRoot) && (isfolder(gitMarker) || isfile(gitMarker)), ...
    sprintf('root=%s; Git worktree marker=%d', projectRoot, ...
    isfolder(gitMarker) || isfile(gitMarker)));

requiredRelativeFiles = {
    fullfile('Testing', 'run_smoke_tests.m')
    fullfile('Scenarios', 'LegacyFourWay', 'Objective', 'START_HERE2.m')
    fullfile('Scenarios', 'LegacyFourWay', 'createFourWayJunctionScenario.m')
    fullfile('Scenarios', 'LegacyFourWay', 'createFourWayJunctionNetwork.m')
    fullfile('Scenarios', 'LegacyFourWay', 'createVehiclesForFourWayJunction.m')
    fullfile('Simulation', 'initializeOTLScenario.m')
    fullfile('Simulation', '@Node', 'Node.m')
    fullfile('Simulation', '@Node', 'roadDistanceToCenterAndLeft.m')
    fullfile('Simulation', '@DrivingStrategy', 'DrivingStrategy.m')
    fullfile('Simulation', '+trafficControl', 'TrafficLight.m')
    fullfile('Simulation', '+trafficControl', 'TrafficController.m')
    };
for k = 1:numel(requiredRelativeFiles)
    requiredPath = fullfile(projectRoot, requiredRelativeFiles{k});
    filePresent = isfile(requiredPath);
    recordCheck(['Required source: ' requiredRelativeFiles{k}], filePresent, ...
        sprintf('%s | %s', requiredPath, presentText(filePresent)));
end

% The four-way scenario, road network, and vehicle demand are created by
% MATLAB code. START_HERE2 has no external MAT, CSV, or other data input.
recordCheck('Required external data files', true, ...
    'none; scenario, network, and demand are generated programmatically');

if isfolder(projectRoot)
    addpath(projectRoot);
end
if isfolder(optimizationFolder)
    addpath(optimizationFolder);
end
if isfolder(legacySceneFolder)
    addpath(legacySceneFolder);
end
if isfolder(objectiveFolder)
    addpath(objectiveFolder);
end
if isfolder(simulationFolder)
    addpath(simulationFolder);
end
if isfolder(testingFolder)
    addpath(testingFolder);
end
pathEntries = strsplit(path, pathsep);
recordCheck('Temporary MATLAB path setup', ...
    any(strcmpi(pathEntries, projectRoot)) && ...
    any(strcmpi(pathEntries, optimizationFolder)) && ...
    any(strcmpi(pathEntries, legacySceneFolder)) && ...
    any(strcmpi(pathEntries, objectiveFolder)) && ...
    any(strcmpi(pathEntries, simulationFolder)) && ...
    any(strcmpi(pathEntries, testingFolder)), ...
    'project root, Optimization, LegacyFourWay, Objective, Simulation, and Testing added for this test run');

products = ver;
productNames = {products.Name};
hasAutomatedDrivingToolbox = any(strcmpi(productNames, 'Automated Driving Toolbox'));
if hasAutomatedDrivingToolbox
    toolboxDetail = 'Automated Driving Toolbox is installed';
else
    toolboxDetail = 'Automated Driving Toolbox not found in ver output';
end
recordCheck('MATLAB toolbox: Automated Driving Toolbox', ...
    hasAutomatedDrivingToolbox, toolboxDetail);

% road and actorPoses are dispatched as drivingScenario object methods;
% exist(...,'file') does not reliably report them as standalone functions.
% Core mode exercises these methods through the real simulation call chain.
requiredApis = {'drivingScenario', 'laneMarking', 'lanespec'};
for k = 1:numel(requiredApis)
    apiName = requiredApis{k};
    apiPresent = exist(apiName, 'file') ~= 0 || ...
        exist(apiName, 'builtin') ~= 0 || exist(apiName, 'class') ~= 0;
    recordCheck(['MATLAB API: ' apiName], apiPresent, presentText(apiPresent));
end

dependencySymbols = {
    'START_HERE2'
    'createFourWayJunctionScenario'
    'createFourWayJunctionNetwork'
    'createVehiclesForFourWayJunction'
    'initializeOTLScenario'
    'Node'
    'DrivingStrategy'
    'trafficControl.TrafficLight'
    'trafficControl.TrafficController'
    };
dependencyRelativePaths = {
    fullfile('Scenarios', 'LegacyFourWay', 'Objective', 'START_HERE2.m')
    fullfile('Scenarios', 'LegacyFourWay', 'createFourWayJunctionScenario.m')
    fullfile('Scenarios', 'LegacyFourWay', 'createFourWayJunctionNetwork.m')
    fullfile('Scenarios', 'LegacyFourWay', 'createVehiclesForFourWayJunction.m')
    fullfile('Simulation', 'initializeOTLScenario.m')
    fullfile('Simulation', '@Node', 'Node.m')
    fullfile('Simulation', '@DrivingStrategy', 'DrivingStrategy.m')
    fullfile('Simulation', '+trafficControl', 'TrafficLight.m')
    fullfile('Simulation', '+trafficControl', 'TrafficController.m')
    };
for k = 1:numel(dependencySymbols)
    symbol = dependencySymbols{k};
    resolvedPath = which(symbol);
    expectedPath = fullfile(projectRoot, dependencyRelativePaths{k});
    pointsToWorkspace = ~isempty(resolvedPath) && strcmpi(resolvedPath, expectedPath);
    recordCheck(['Workspace dependency: ' symbol], pointsToWorkspace, ...
        sprintf('resolved=%s; expected=%s', printablePath(resolvedPath), expectedPath));
end

recordCheck('Quick mode avoids simulation', true, ...
    'Quick mode performs path, source, toolbox, and API checks only');

if ~all([checks.Passed])
    report = struct('Mode', mode, 'ProjectRoot', projectRoot, ...
        'Checks', checks, 'ElapsedSeconds', NaN);
    fprintf('OVERALL FAIL | %s\n', upper(mode));
    error('OpenTrafficLab:SmokeTestFailed', ...
        'One or more quick checks failed; core simulation was not run.');
end

if strcmp(mode, 'quick')
    report = struct('Mode', mode, 'ProjectRoot', projectRoot, ...
        'Checks', checks, 'ElapsedSeconds', NaN);
    fprintf('OVERALL PASS | QUICK (simulation not run)\n');
    return
end

phaseSeconds = [15 15 15 15];
recordCheck('Core phase vector', isequal(phaseSeconds, [15 15 15 15]), ...
    mat2str(phaseSeconds));
rngBeforeCall = rng;
simulationTimer = tic;
try
    [cost, details] = START_HERE2(phaseSeconds);
    rngAfterCall = rng;
    elapsedSeconds = toc(simulationTimer);
catch exception
    elapsedSeconds = toc(simulationTimer);
    fprintf('SIMULATION_ELAPSED_SECONDS=%.6f\n', elapsedSeconds);
    recordCheck('Core simulation execution', false, exception.message);
    fprintf('OVERALL FAIL | CORE\n');
    rethrow(exception);
end

rngPreserved = isequaln(rngBeforeCall, rngAfterCall);
fprintf('SIMULATION_ELAPSED_SECONDS=%.6f\n', elapsedSeconds);
fprintf('COST_SECONDS=%s\n', valueText(cost));
fprintf('RNG_ISOLATION=%s\n', logicalText(rngPreserved));
recordCheck('Core simulation execution', true, 'START_HERE2 returned Cost and Details');
recordCheck('RNG state preserved', rngPreserved, logicalText(rngPreserved));

requiredDetailFields = {'TotalGeneratedCars', 'EnteredCount', ...
    'VirtualQueueCount', 'NoMotionStrategyCount', 'OptimizerCost_sec', 'PhaseSeconds'};
detailsAreStruct = isstruct(details) && isscalar(details);
if detailsAreStruct
    fieldPresent = isfield(details, requiredDetailFields);
    missingFields = requiredDetailFields(~fieldPresent);
else
    missingFields = requiredDetailFields;
end
detailsFieldsPresent = detailsAreStruct && isempty(missingFields);
recordCheck('Details required fields', detailsFieldsPresent, ...
    detailsFieldText(missingFields));

if detailsFieldsPresent
    fprintf('TOTAL_GENERATED_CARS=%s\n', valueText(details.TotalGeneratedCars));
    fprintf('ENTERED_COUNT=%s\n', valueText(details.EnteredCount));
    fprintf('VIRTUAL_QUEUE_COUNT=%s\n', valueText(details.VirtualQueueCount));
    fprintf('NO_MOTION_STRATEGY_COUNT=%s\n', valueText(details.NoMotionStrategyCount));

    recordCheck('Cost baseline (seconds)', ...
        isNumericScalarNear(cost, 7321, 1e-9), ...
        sprintf('actual=%s; expected=7321; tolerance=1e-9', valueText(cost)));
    recordCheck('TotalGeneratedCars baseline', ...
        isequal(details.TotalGeneratedCars, 77), ...
        sprintf('actual=%s; expected=77', valueText(details.TotalGeneratedCars)));
    recordCheck('EnteredCount baseline', ...
        isequal(details.EnteredCount, 64), ...
        sprintf('actual=%s; expected=64', valueText(details.EnteredCount)));
    recordCheck('VirtualQueueCount baseline', ...
        isequal(details.VirtualQueueCount, 13), ...
        sprintf('actual=%s; expected=13', valueText(details.VirtualQueueCount)));
    recordCheck('NoMotionStrategyCount baseline', ...
        isequal(details.NoMotionStrategyCount, 0), ...
        sprintf('actual=%s; expected=0', valueText(details.NoMotionStrategyCount)));
    recordCheck('Cost/details consistency', ...
        isNumericScalarNear(cost, details.OptimizerCost_sec, 1e-9), ...
        sprintf('Cost=%s; details.OptimizerCost_sec=%s', ...
        valueText(cost), valueText(details.OptimizerCost_sec)));
    recordCheck('PhaseSeconds used', isequal(details.PhaseSeconds, phaseSeconds), ...
        sprintf('actual=%s; expected=%s', ...
        valueText(details.PhaseSeconds), mat2str(phaseSeconds)));
else
    recordCheck('Cost baseline (seconds)', false, ...
        'cannot verify because Details is missing required fields');
    recordCheck('Vehicle classification baselines', false, ...
        'cannot verify because Details is missing required fields');
end

report = struct('Mode', mode, 'ProjectRoot', projectRoot, ...
    'Checks', checks, 'ElapsedSeconds', elapsedSeconds, ...
    'Cost', cost, 'Details', details, 'RngPreserved', rngPreserved);
if all([checks.Passed])
    fprintf('OVERALL PASS | CORE\n');
else
    fprintf('OVERALL FAIL | CORE\n');
    error('OpenTrafficLab:SmokeTestFailed', ...
        'One or more core regression checks failed.');
end

    function recordCheck(name, passed, detail)
        passed = logical(passed);
        checks(end + 1) = struct( ...
            'Name', char(name), 'Passed', passed, 'Detail', char(detail)); %#ok<AGROW>
        if passed
            resultLabel = 'PASS';
        else
            resultLabel = 'FAIL';
        end
        fprintf('%s | %s | %s\n', resultLabel, char(name), char(detail));
    end
end

function restoreTestEnvironment(originalPath, originalRng)
path(originalPath);
rng(originalRng);
end

function text = presentText(isPresent)
if isPresent
    text = 'present';
else
    text = 'MISSING';
end
end

function text = printablePath(value)
if isempty(value)
    text = '<not resolved>';
else
    text = char(value);
end
end

function text = valueText(value)
if isnumeric(value) || islogical(value)
    text = mat2str(value, 15);
else
    text = char(string(value));
end
end

function text = logicalText(value)
if value
    text = 'True';
else
    text = 'False';
end
end

function result = isNumericScalarNear(actual, expected, tolerance)
result = isnumeric(actual) && isscalar(actual) && isfinite(actual) && ...
    isnumeric(expected) && isscalar(expected) && isfinite(expected) && ...
    abs(double(actual) - double(expected)) <= tolerance;
end

function text = detailsFieldText(missingFields)
if isempty(missingFields)
    text = 'all expected Details fields are present';
else
    text = ['missing: ' strjoin(missingFields, ', ')];
end
end
