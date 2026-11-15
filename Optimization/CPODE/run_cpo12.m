function run_cpo12()
% run_cpo.m
% CPO-DE 最佳化、收斂曲線與最佳解逐車資料保存
clc;

% 1. 動態路徑設定
currentFolder = fileparts(mfilename('fullpath'));
parentFolder = fileparts(currentFolder);
addpath(parentFolder);

% 2. 邊界與演算法設定
LB = [10, 10, 10, 10];
UB = [60, 60, 60, 60];
maxIter = 40;
popSize = 20;
paramTag = ['_Pop', num2str(popSize)];
randomSeed = 12;

% 最佳化期間記錄真正被評估到的最佳方案及其逐車資料
runRecord = struct();
runRecord.bestCost = Inf;
runRecord.bestPhases = [];
runRecord.bestDetails = [];

Options = struct();
Options.PopulationSize = popSize;
Options.MaxIterations = maxIter;
Options.Display = false;
Options.ProgressFcn = @cpoOutput;
Options.RandomSeed = randomSeed;

% 將原始基準方案放入初始族群，確保初始最佳值至少包含基準方案
Options.InitialPopulation = [15 15 15 15];

% 號誌相位使用整數秒；最佳化器在每次評分前投影並保存整數候選解
Options.ProjectionFcn = @(X) round(X);

ObjectiveFcn = @captureObjective;

disp('開始執行 CPO-DE 最佳化，請稍候...');
totalTimer = tic;
[optimizerBestPhases, optimizerBestCost, convergence, info] = ...
    CPO_DE_Optimizer(ObjectiveFcn, LB, UB, Options);

bestPhases = min(max(round(optimizerBestPhases), LB), UB);
bestCost = optimizerBestCost;

if ~isempty(runRecord.bestPhases) && ...
        (abs(runRecord.bestCost - bestCost) > 1e-9 || ...
         any(runRecord.bestPhases ~= bestPhases))
    warning('run_cpo:BestRecordMismatch', ...
        '最佳評估紀錄與最佳化器回傳結果不一致，請檢查目標函數與投影流程。');
end

initialPhases = [15, 15, 15, 15];
initialCost = START_HERE2(initialPhases);
totalElapsed = toc(totalTimer);

disp('============= 最佳化完成 =============');
disp(['最佳紅綠燈秒數組合: ', num2str(bestPhases)]);
disp(['該組合的總停等時間 (Cost): ', num2str(bestCost), ' 秒']);
disp(['RandomSeed: ', num2str(randomSeed)]);
disp('----------------------------------------');
disp(['基準方案 [15 15 15 15] 總停等時間: ', num2str(initialCost), ' 秒']);
if abs(initialCost) > eps
    improvement = ((initialCost - bestCost) / initialCost) * 100;
else
    improvement = NaN;
end
disp(['總停等時間改善比例: ', num2str(improvement, '%.2f'), ' %']);
disp(['總模擬時長: ', num2str(totalElapsed, '%.2f'), ' 秒']);
disp('========================================');

% 3. 建立不覆蓋既有檔案的 Run 編號
baseName = ['CPODE_', num2str(maxIter), paramTag, '_Convergence_Curve'];
runNum = 1;
reservePath = '';

while true
    runTag = sprintf('_Run%03d', runNum);
    convergenceFile = [baseName, runTag, '.xlsx'];
    detailsFile = [baseName, runTag, '_Details.mat'];
    convergencePath = fullfile(currentFolder, convergenceFile);
    detailsPath = fullfile(currentFolder, detailsFile);
    reservePath = fullfile(currentFolder, [baseName, runTag, '.reserve']);

    if ~exist(convergencePath, 'file') && ...
       ~exist(detailsPath, 'file') && ~exist(reservePath, 'file')
        reserveFile = javaObject('java.io.File', reservePath);
        if reserveFile.createNewFile()
            break;
        end
    end
    runNum = runNum + 1;
end

runID = sprintf('Run%03d', runNum);
fprintf('本次模擬編號：%s\n', runID);

% 4. 匯出收斂曲線
convergence = convergence(:);
Iteration = (1:length(convergence))';
cpoTable = table(Iteration, convergence, ...
    repmat(totalElapsed, length(convergence), 1), ...
    'VariableNames', {'Iteration', 'BestCost', 'TotalElapsedSeconds'});

% 5. 儲存逐車資料與 Run 中繼資料
runData = struct();
runData.Algorithm = 'CPODE';
runData.RunID = runID;
runData.MaxIterations = maxIter;
runData.PopulationSize = popSize;
runData.ParameterTag = paramTag;
runData.RandomSeed = randomSeed;
runData.BestPhases = bestPhases;
runData.BestCost = bestCost;
runData.InitialPhases = initialPhases;
runData.InitialCost = initialCost;
runData.TotalElapsedSeconds = totalElapsed;
runData.Convergence = convergence;
runData.OptimizerInfo = info;
runData.BestDetails = runRecord.bestDetails;
runData.RecordDescription = ...
    'BestDetails captured from the actual objective evaluation during this optimization run; no post-optimization best-phase re-simulation was used.';

try
    save(detailsPath, 'runData', '-v7.3');
    writetable(cpoTable, convergencePath);
    disp(['逐車原始資料已保存至：', detailsPath]);
    disp(['收斂曲線已保存至：', convergencePath]);
    disp('提醒：請保留 MAT 檔；export_data.m 會從此檔讀取，不會重新模擬。');
catch ME
    if exist(reservePath, 'file')
        delete(reservePath);
    end
    rethrow(ME);
end

if exist(reservePath, 'file')
    delete(reservePath);
end

    function cost = captureObjective(x)
        % Optimizer 已完成整數投影，這裡直接評估該候選解
        phaseEval = min(max(x(:)', LB), UB);
        [cost, details] = START_HERE2(phaseEval);

        if cost < runRecord.bestCost
            runRecord.bestCost = cost;
            runRecord.bestPhases = phaseEval;
            runRecord.bestDetails = details;
        end
    end

    function cpoOutput(iter, MaxIter, fBest, FEs, MaxFEs) %#ok<INUSD>
        fprintf('代數 (Iteration): %2d | 目前最佳總停等時間: %7.2f 秒\n', ...
            iter, fBest);
    end
end