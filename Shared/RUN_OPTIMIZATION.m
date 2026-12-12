%% OpenTraffic — Shared 最佳化執行入口
% 將本檔放在 Shared 資料夾，修改下方設定後按 Run (F5)。
% 預設為安裝測試；不修改 Simulator 或 Shared 核心程式。

%% 1. 使用者設定區
algorithm = 'GWO';            % CPO-DE / PSO / GA / SA / GWO
maxSimulatorCalls = 3;        % 真實模擬呼叫上限（安裝測試）
optimizerSeed = 12;
proposalSeed = 101;
gwoSeed = 303;
customSimulatorRoot = '';     % 留空：使用專案根目錄的 Simulator/
sharedVersion = 'v3 Shared local'; % 可填入 Shared 版本或標籤
simulatorVersion = '';        % Simulator 無 Git 時作為手動版本標籤
experimentNotes = '';         % 本次實驗備註
customResultsRoot = '';       % 留空：儲存至專案根目錄 Results/

% 各演算法專屬參數（僅使用目前選擇的演算法設定）
cpodeOptions = struct('PopulationSize',4,'MaxFEs',12, ...
    'F',0.5,'CR',0.8);
psoOptions = struct('SwarmSize',12,'MaxIterations',3, ...
    'UseParallel',false,'UseVectorized',false);
gaOptions = struct('PopulationSize',4,'MaxGenerations',2, ...
    'EliteCount',1,'UseParallel',false,'UseVectorized',false);
saOptions = struct('InitialTemperature',1500,'MaxIterations',10, ...
    'MaxFunctionEvaluations',11);
gwoOptions = struct('PopulationSize',4,'MaxIterations',3);

%% 2. 自動載入 Shared、Simulator 路徑及共用設定
sharedRoot = fileparts(mfilename('fullpath'));
if isempty(sharedRoot)
    error('OpenTraffic:ScriptPath','請先儲存本檔，再按 Run 執行完整腳本。');
end
repoRoot = fileparts(sharedRoot);
if ~isfile(fullfile(sharedRoot,'run_optimizer.m'))
    error('OpenTraffic:SharedPath','請將 RUN_OPTIMIZATION.m 放在 Shared 核心程式所在的資料夾。');
end
if isempty(strtrim(char(string(customSimulatorRoot))))
    simulatorRoot = fullfile(repoRoot,'Simulator');
    if ~is_valid_simulator_root(simulatorRoot)
        error('OpenTraffic:SimulatorPath', ...
            ['找不到專案根目錄的 Simulator。請將 Simulator 專案放入 ' ...
             'Simulator/，或在 customSimulatorRoot 指定其根目錄。']);
    end
else
    simulatorRoot = char(string(customSimulatorRoot));
    if ~is_valid_simulator_root(simulatorRoot)
        error('OpenTraffic:SimulatorPath', ...
            'customSimulatorRoot 缺少必要的 Config、Objective 或模擬函數。');
    end
end
if isempty(strtrim(char(string(customResultsRoot))))
    resultsRoot = fullfile(repoRoot,'Results');
else
    resultsRoot = char(string(customResultsRoot));
end
addpath(sharedRoot,'-begin');
cfg = config(simulatorRoot,struct( ...
    'MaxSimulatorCalls',maxSimulatorCalls, ...
    'OptimizerSeed',optimizerSeed,'ProposalSeed',proposalSeed,'GWOSeed',gwoSeed));

%% 3. 選擇一種演算法並執行、保存實驗資料
algorithm = upper(strtrim(algorithm));
switch algorithm
    case 'CPO-DE'
        solverOverrides = cpodeOptions;
    case 'PSO'
        solverOverrides = psoOptions;
    case 'GA'
        solverOverrides = gaOptions;
    case 'SA'
        solverOverrides = saOptions;
    case 'GWO'
        solverOverrides = gwoOptions;
    otherwise
        error('OpenTraffic:Algorithm','請選擇 CPO-DE、PSO、GA、SA 或 GWO。');
end
runOverrides = struct('MaxSimulatorCalls',maxSimulatorCalls);
metadata = struct('SharedVersion',sharedVersion, ...
    'SimulatorVersion',simulatorVersion,'ExperimentNotes',experimentNotes, ...
    'SimulatorRoot',simulatorRoot,'ResultsRoot',resultsRoot, ...
    'RepositoryRoot',repoRoot,'SharedRoot',sharedRoot);
fprintf('\n=== OpenTraffic: %s | Simulator budget: %d ===\n', ...
    algorithm,maxSimulatorCalls);
[optimizationResult,experimentRecord,storedFiles,convergenceFigure] = ...
    run_experiment( ...
    cfg,algorithm,solverOverrides,runOverrides,metadata);

%% 4. 顯示結果及資料儲存位置
fprintf('\n=== Shared optimization result ===\n');
disp(optimizationResult);
fprintf('Experiment ID: %s\n',experimentRecord.ExperimentID);
fprintf('Status: %s | Completed iterations: %d\n', ...
    char(optimizationResult.Status),experimentRecord.IterationsCompleted);
fprintf('Objective evaluations: %d | Validated evaluations: %d\n', ...
    optimizationResult.FunctionEvaluations, ...
    optimizationResult.ValidatedCostEvaluations);
fprintf('Simulator calls: %d / %d | Runtime: %.3f s\n', ...
    optimizationResult.RealSimulatorCalls,maxSimulatorCalls, ...
    optimizationResult.RuntimeSeconds);
if isfinite(experimentRecord.InitialCost)
    fprintf('Initial baseline Cost: %.4f s | Improvement: %.2f%%\n', ...
        experimentRecord.InitialCost,experimentRecord.ImprovementPercent);
else
    fprintf('Initial baseline Cost: 無資料（本次未評估初始基準方案）\n');
end
if ~isempty(optimizationResult.BestPhaseSeconds)
    fprintf('Best phase seconds: %s\n', ...
        mat2str(optimizationResult.BestPhaseSeconds));
    fprintf('Best cost: %.4f s\n',optimizationResult.BestCost);
end
fprintf('Results folder: %s\n',storedFiles.ResultsRoot);
fprintf('Comparison workbook: %s\n',storedFiles.ComparisonWorkbook);
fprintf('Algorithm workbook: %s\n',storedFiles.AlgorithmWorkbook);
fprintf('Raw MAT file: %s | variable: %s\n', ...
    storedFiles.RawDataFile,storedFiles.MATVariable);
if optimizationResult.Status == "BUDGET_EXHAUSTED"
    fprintf('Configured budget reached; this is expected for a small test.\n');
elseif optimizationResult.Status == "ERROR"
    warning('OpenTraffic:OptimizationError','%s', ...
        char(optimizationResult.ErrorMessage));
end

function valid = is_valid_simulator_root(root)
valid = isfolder(root) && ...
    isfile(fullfile(root,'04_評分與計算','getSignalOptimizationConfig.m')) && ...
    isfile(fullfile(root,'04_評分與計算','evaluateSignalPlan.m')) && ...
    isfile(fullfile(root,'02_模擬核心','runWuProjectV2Simulation.m'));
end
