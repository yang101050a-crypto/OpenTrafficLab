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
popSize = 20;          % 灰狼族群數量 (對齊 PSO / GA / CPO 的 20)
paramTag = ['_Pop', num2str(popSize)]; % 自動參數標籤

global gwo_history;
gwo_history = [];

[taskEvidenceID, evidenceDir] = createStage2EvidenceDirectory(projectRoot, ...
    'TASK', 'LEGACYRUN', 'GWO', eventStartTime);

disp('開始執行 GWO 最佳化，請稍候...');

% 呼叫 GWO 核心函數
[bestCost, bestPhases, gwo_history] = GWO_Core(popSize, maxIter, lb, ub, numVars, @START_HERE2);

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
if ~isempty(gwo_history)
historyTable = table(gwo_history(:,1), gwo_history(:,2), 'VariableNames', {'Iteration', 'BestCost'});

baseName = ['GWO_', num2str(maxIter), paramTag, '_Convergence_Curve'];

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

% =========================================================================
% --- GWO (灰狼最佳化演算法) 核心函數 (含整數秒對齊與獨立亂數流) ---
% =========================================================================
function [Alpha_score, Alpha_pos, Convergence_curve] = GWO_Core(SearchAgents_no, Max_iter, lb, ub, dim, fobj)
if ~(isnumeric(SearchAgents_no) && isreal(SearchAgents_no) && ...
        isscalar(SearchAgents_no) && isfinite(SearchAgents_no) && ...
        SearchAgents_no == floor(SearchAgents_no) && SearchAgents_no >= 3)
    error('GWO_Core:InvalidSearchAgentsNo', ...
        'SearchAgents_no must be a finite real integer greater than or equal to 3.');
end
% 建立獨立亂數流，避免被 START_HERE2 內部的 rng 重置影響
gwoStream = RandStream('mt19937ar', 'Seed', 303);

Alpha_pos = zeros(1, dim);
Alpha_score = inf;

Beta_pos = zeros(1, dim);
Beta_score = inf;

Delta_pos = zeros(1, dim);
Delta_score = inf;

% Event IDs make tied leader ordering stable and prevent one evaluation from filling multiple slots.
Alpha_event_id = inf;
Beta_event_id = inf;
Delta_event_id = inf;
evalEventID = 0;

% 隨機初始化灰狼群體的位置 (落於 lb 與 ub 之間並取整數)
Positions = zeros(SearchAgents_no, dim);
for i = 1:dim
    Positions(:, i) = round(rand(gwoStream, SearchAgents_no, 1) .* (ub(i) - lb(i)) + lb(i));
end

Convergence_curve = zeros(Max_iter, 2);

for iter = 1:Max_iter
    for i = 1:SearchAgents_no
        % 邊界檢查與四捨五入取整數秒
        Positions(i, :) = min(max(round(Positions(i, :)), lb), ub);

        % 計算適應度值 (呼叫 START_HERE2 計算總停等時間)
        fitness = fobj(Positions(i, :));
        invalidReason = objectiveOutputIssue(fitness);
        if ~isempty(invalidReason)
            error('GWO_Core:InvalidObjectiveOutput', ...
                'Objective output invalid at generation %d, agent %d of %d: %s. A finite real numeric scalar is required.', ...
                iter, i, SearchAgents_no, invalidReason);
        end
        evalEventID = evalEventID + 1;

        % 更新 Alpha, Beta, Delta 狼的位置與分數
        % Maintain the stable cumulative top three among finite real scalar evaluations.
        if isnumeric(fitness) && isreal(fitness) && isscalar(fitness) && isfinite(fitness)
            if fitness < Alpha_score || (fitness == Alpha_score && evalEventID < Alpha_event_id)
                Delta_score = Beta_score;
                Delta_pos = Beta_pos;
                Delta_event_id = Beta_event_id;
                Beta_score = Alpha_score;
                Beta_pos = Alpha_pos;
                Beta_event_id = Alpha_event_id;
                Alpha_score = fitness;
                Alpha_pos = Positions(i, :);
                Alpha_event_id = evalEventID;
            elseif fitness < Beta_score || (fitness == Beta_score && evalEventID < Beta_event_id)
                Delta_score = Beta_score;
                Delta_pos = Beta_pos;
                Delta_event_id = Beta_event_id;
                Beta_score = fitness;
                Beta_pos = Positions(i, :);
                Beta_event_id = evalEventID;
            elseif fitness < Delta_score || (fitness == Delta_score && evalEventID < Delta_event_id)
                Delta_score = fitness;
                Delta_pos = Positions(i, :);
                Delta_event_id = evalEventID;
            end
        end
    end

    % Refuse to use missing, non-finite, duplicated, or out-of-bounds leaders.
    leaderEventIDs = [Alpha_event_id, Beta_event_id, Delta_event_id];
    leadersReady = all(isfinite([Alpha_score, Beta_score, Delta_score])) && ...
        all(isfinite(leaderEventIDs)) && numel(unique(leaderEventIDs)) == 3 && ...
        all(isfinite([Alpha_pos, Beta_pos, Delta_pos])) && ...
        all(Alpha_pos >= lb & Alpha_pos <= ub) && ...
        all(Beta_pos >= lb & Beta_pos <= ub) && ...
        all(Delta_pos >= lb & Delta_pos <= ub);
    if ~leadersReady
        error('GWO_Core:InsufficientValidLeaders', ...
            'Three distinct finite evaluated leaders within bounds are required before position update.');
    end

    % 收斂因子 a 從 2 線性遞減到 0
    a = 2 - iter * ((2) / Max_iter);

    % 根據三匹領導狼的位置，更新所有灰狼的位置
    for i = 1:SearchAgents_no
        for j = 1:dim
            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A1 = 2 * a * r1 - a;
            C1 = 2 * r2;
            D_alpha = abs(C1 * Alpha_pos(j) - Positions(i, j));
            X1 = Alpha_pos(j) - A1 * D_alpha;

            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A2 = 2 * a * r1 - a;
            C2 = 2 * r2;
            D_beta = abs(C2 * Beta_pos(j) - Positions(i, j));
            X2 = Beta_pos(j) - A2 * D_beta;

            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A3 = 2 * a * r1 - a;
            C3 = 2 * r2;
            D_delta = abs(C3 * Delta_pos(j) - Positions(i, j));
            X3 = Delta_pos(j) - A3 * D_delta;

            Positions(i, j) = round((X1 + X2 + X3) / 3);
        end
    end

    % 紀錄當代最佳分數並依照統一格式印出
    Convergence_curve(iter, :) = [iter, Alpha_score];
    fprintf('代數 (Iteration): %2d | 目前最佳總停等時間: %7.2f 秒\n', iter, Alpha_score);
end

end
function issue = objectiveOutputIssue(raw)
issue = '';
if ~isnumeric(raw)
    issue = sprintf('non-numeric class %s, size %s', class(raw), mat2str(size(raw)));
elseif ~isreal(raw)
    issue = sprintf('complex output of size %s', mat2str(size(raw)));
elseif ~isscalar(raw)
    issue = sprintf('expected scalar, got size %s', mat2str(size(raw)));
elseif ~isfinite(raw)
    issue = sprintf('non-finite scalar value %s', mat2str(raw));
end
end
