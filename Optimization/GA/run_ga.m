%新增區分不同參數設定之數據紀錄功能_10/22

% 1. 動態路徑設定
eventStartTime = datetime('now', 'TimeZone', 'Asia/Taipei');
currentFolder = fileparts(mfilename('fullpath'));
optimizationFolder = fileparts(currentFolder);
projectRoot = fileparts(optimizationFolder);
scenarioRoot = fullfile(projectRoot, 'Scenarios', 'LegacyFourWay');
objectiveFolder = fullfile(scenarioRoot, 'Objective');
simulationFolder = fullfile(projectRoot, 'Simulation');
researchUtilitiesFolder = fullfile(projectRoot, 'Research', 'Utilities');
addpath(currentFolder, optimizationFolder, scenarioRoot, objectiveFolder, ...
    simulationFolder, researchUtilitiesFolder);

% 2. 邊界與代數設定
numVars = 4;

lb = [10, 10, 10, 10];
ub = [60, 60, 60, 60];
maxIter = 20;          % 設定最大代數，將自動應用於運算與檔名
popSize = 20;          % 設定族群大小 (PopulationSize)
paramTag = ['_Pop', num2str(popSize)]; % 自動參數標籤

global ga_history;
ga_history = [];

options = optimoptions('ga', ...
                       'PopulationSize', popSize, ...
                       'MaxGenerations', maxIter, ...
                       'Display', 'off', ...
                       'OutputFcn', @gaOutput);

[taskEvidenceID, evidenceDir] = createStage2EvidenceDirectory(projectRoot, ...
    'TASK', 'LEGACYRUN', 'GA', eventStartTime);

disp('開始執行 GA 最佳化，請稍候...');
[bestPhases, bestCost] = ga(@START_HERE2, numVars, [], [], [], [], lb, ub, [], options);

initialPhases = [15, 15, 15, 15];
initialCost = START_HERE2(initialPhases);

% 3. 最佳化結果顯示
disp('============= 最佳化完成 =============');
disp(['最佳紅綠燈秒數組合: ', num2str(round(bestPhases))]);
disp(['該組合的總停等時間 (Cost): ', num2str(bestCost), ' 秒']);

% 4. 效能比對
disp(newline)
disp('----------------------------------------');
disp(['initialPhases: [15, 15, 15, 15]      總停等時間 : ', num2str(initialCost), ' 秒']);
improvement = ((initialCost - bestCost) / initialCost) * 100;
disp(['總停等時間改善比例: ', num2str(improvement, '%.2f'), ' %']);
disp('========================================');

% 5. 匯出動態命名收斂歷程 (自動區分參數設定 + 防覆蓋安全鎖)
if ~isempty(ga_history)
historyTable = table(ga_history(:,1), ga_history(:,2), 'VariableNames', {'Iteration', 'BestCost'});

baseName = ['GA_', num2str(maxIter), paramTag, '_Convergence_Curve'];

fileName = [baseName, '.xlsx'];
savePath = fullfile(evidenceDir, fileName);

verNum = 2;
while exist(savePath, 'file')
    fileName = [baseName, '_v', num2str(verNum), '.xlsx'];
    savePath = fullfile(evidenceDir, fileName);
    verNum = verNum + 1;
end

if exist(savePath, 'file')
    error('OpenTrafficLab:RefuseOutputOverwrite', ...
        'Refusing to overwrite existing evidence: %s', savePath);
end
writetable(historyTable, savePath);
fprintf('TaskEvidenceID=%s\n', taskEvidenceID);
disp(['收斂曲線已成功匯出至： ', savePath]);

end

% --- 監聽器函數 ---
function [state, options, optchanged] = gaOutput(options, state, flag)
global ga_history;
optchanged = false;
if strcmp(flag, 'iter')
best_score = min(state.Score);
ga_history = [ga_history; state.Generation, best_score];
fprintf('代數 (Iteration): %2d | 目前最佳總停等時間: %7.2f 秒\n', state.Generation, best_score);
end
end