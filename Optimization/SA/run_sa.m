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
initPhases = [15, 15, 15, 15];
maxIter = 20;          % 設定最大代數，將自動應用於運算與檔名
popSize = 20;          % 每代測試 20 次 (對齊 PSO / GA / CPO 運算量)
initTemp = 1500;       % 設定初始溫度 (例如 1000, 1250, 1500)，將自動寫入檔名標籤
reannealInt = 40;      % 重退火間隔
totalFEs = maxIter * popSize;

% 自動產生參數標籤 (例如 '_T1500')
paramTag = ['_T', num2str(initTemp)];

global sa_history;
sa_history = [];
global sa_builtin_stream;
sa_builtin_stream = RandStream('mt19937ar', 'Seed', 101); % 獨立亂數流，不受 START_HERE2 干擾

% 關鍵修正：將 AnnealingFcn 指向下方的 @saIntegerNeighbor，強制每步跨出不同整數秒
options = optimoptions('simulannealbnd', ...
'InitialTemperature', initTemp, ...
'AnnealingFcn', @(optimValues, problem) saIntegerNeighbor(optimValues, problem, initTemp), ...
'ReannealInterval', reannealInt, ...
'MaxIterations', totalFEs, ...
'MaxFunctionEvaluations', totalFEs, ...
'MaxStallIterations', totalFEs, ...
'Display', 'off', ...
'OutputFcn', @(opt, optimValues, flag) saOutput(opt, optimValues, flag, popSize, maxIter));

[taskEvidenceID, evidenceDir] = createStage2EvidenceDirectory(projectRoot, ...
    'TASK', 'LEGACYRUN', 'SA', eventStartTime);

disp('開始執行 SA 最佳化，請稍候...');
[bestPhases, bestCost] = simulannealbnd(@START_HERE2, initPhases, lb, ub, options);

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
if ~isempty(sa_history)
historyTable = table(sa_history(:,1), sa_history(:,2), 'VariableNames', {'Iteration', 'BestCost'});

baseName = ['SA_', num2str(maxIter), paramTag, '_Convergence_Curve'];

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

% --- 自訂整數鄰域產生器 (徹底消除小數點四捨五入造成的重複 Phase) ---
function newx = saIntegerNeighbor(optimValues, problem, initTemp)
global sa_builtin_stream;
current = round(optimValues.x(:)');
lb = problem.lb(:)';
ub = problem.ub(:)';

% 隨溫度動態決定最大跨步 (介於 ±3 秒 至 ±15 秒 之間)
ratio = min(1, max(0.2, mean(optimValues.temperature) / initTemp));
maxStep = max(3, round(15 * ratio));

% 使用獨立亂數流抽取整數步長，確保絕對不會與上一組相同
newx = current;
while isequal(newx, current)
    step = randi(sa_builtin_stream, [-maxStep, maxStep], size(current));
    newx = min(max(current + step, lb), ub);
end

end

% --- 監聽器函數 ---
function [stop, options, optchanged] = saOutput(options, optimValues, flag, popSize, maxIter)
global sa_history;
stop = false;
optchanged = false;
if strcmp(flag, 'iter') && mod(optimValues.funccount, popSize) == 0
currentGen = optimValues.funccount / popSize;
if currentGen <= maxIter && (isempty(sa_history) || sa_history(end, 1) < currentGen)
sa_history = [sa_history; currentGen, optimValues.bestfval];
fprintf('代數 (Iteration): %2d | 目前最佳總停等時間: %7.2f 秒\n', currentGen, optimValues.bestfval);
end
if currentGen >= maxIter
stop = true;
end
end
end