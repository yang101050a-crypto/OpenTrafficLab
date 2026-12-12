function storedFiles = save_results(experiment,resultsRoot)
%SAVE_RESULTS Append one Shared experiment to Excel and MAT.
% Existing records are never replaced. MAT records use one variable per run.

if nargin < 2 || isempty(resultsRoot)
    error('OpenTraffic:MissingResultsRoot','Pass a Results directory.');
end
if ~isstruct(experiment) || ~isscalar(experiment) || ...
        ~all(isfield(experiment,{'ExperimentID','Algorithm','Settings', ...
        'SceneConfig','Result','IterationHistory'}))
    error('OpenTraffic:InvalidExperimentRecord', ...
        'Experiment record is incomplete.');
end
resultsRoot = char(string(resultsRoot));
if ~isfolder(resultsRoot)
    [ok,message] = mkdir(resultsRoot);
    if ~ok
        error('OpenTraffic:ResultsPath','Could not create Results: %s',message);
    end
end
algorithm = char(string(experiment.Algorithm));
stem = algorithm_stem(algorithm);
rawRoot = fullfile(resultsRoot,'原始實驗資料');
if ~isfolder(rawRoot)
    [ok,message] = mkdir(rawRoot);
    if ~ok
        error('OpenTraffic:RawDataPath','Could not create raw-data folder: %s',message);
    end
end

comparisonPath = fullfile(resultsRoot,'五種演算法比較總表.xlsx');
algorithmPath = fullfile(resultsRoot,[stem '_實驗紀錄.xlsx']);
matPath = fullfile(rawRoot,[stem '_RawData.mat']);
ensure_all_output_files(resultsRoot,rawRoot);
assert_experiment_id_is_new(experiment,comparisonPath,matPath);

variableName = mat_variable_name(experiment.ExperimentID);
append_mat_record(matPath,variableName,experiment);

[settingsHeaders,settingsRow] = settings_excel_row(experiment);
[resultHeaders,resultRow] = result_excel_row(experiment);
[convergenceHeaders,convergenceRows] = convergence_excel_rows(experiment);
[comparisonHeaders,comparisonRow] = comparison_excel_row(experiment);
append_excel_row(algorithmPath,'參數設定',settingsHeaders,settingsRow);
append_excel_row(algorithmPath,'實驗結果',resultHeaders,resultRow);
if ~isempty(convergenceRows)
    append_excel_rows(algorithmPath,'收斂歷程',convergenceHeaders,convergenceRows);
end
append_excel_row(comparisonPath,'比較總表',comparisonHeaders,comparisonRow);

formatSummary = apply_excel_navigation(comparisonPath,{'比較總表'});
formatAlgorithm = apply_excel_navigation(algorithmPath, ...
    {'參數設定','實驗結果','收斂歷程'});
storedFiles = struct();
storedFiles.ResultsRoot = resultsRoot;
storedFiles.ComparisonWorkbook = comparisonPath;
storedFiles.AlgorithmWorkbook = algorithmPath;
storedFiles.RawDataFile = matPath;
storedFiles.MATVariable = variableName;
storedFiles.ExpectedDataFileCount = 11;
storedFiles.ExcelNavigation = struct( ...
    'ComparisonWorkbook',formatSummary, ...
    'AlgorithmWorkbook',formatAlgorithm);
end

function ensure_all_output_files(resultsRoot,rawRoot)
[comparisonHeaders,~] = comparison_excel_headers();
ensure_workbook(fullfile(resultsRoot,'五種演算法比較總表.xlsx'), ...
    {'比較總表',comparisonHeaders});
algorithms = {'CPODE','PSO','GA','SA','GWO'};
for k = 1:numel(algorithms)
    [settingsHeaders,~] = settings_excel_headers();
    [resultHeaders,~] = result_excel_headers();
    [convergenceHeaders,~] = convergence_excel_headers();
    workbook = fullfile(resultsRoot,[algorithms{k} '_實驗紀錄.xlsx']);
    ensure_workbook(workbook,{ ...
        '參數設定',settingsHeaders; ...
        '實驗結果',resultHeaders; ...
        '收斂歷程',convergenceHeaders});
    matFile = fullfile(rawRoot,[algorithms{k} '_RawData.mat']);
    if ~isfile(matFile)
        StoreMetadata = struct('SchemaVersion','1.1', ...
            'Algorithm',algorithms{k},'MATFormat','v7.3', ...
            'CreatedAt',datetime('now','TimeZone','local'));
        save(matFile,'StoreMetadata','-v7.3');
    end
end
end

function ensure_workbook(filePath,sheets)
for k = 1:size(sheets,1)
    sheetName = sheets{k,1};
    headers = sheets{k,2};
    if ~isfile(filePath)
        writecell(headers,filePath,'Sheet',sheetName);
        continue
    end
    existingSheets = sheetnames(filePath);
    if ~any(strcmpi(cellstr(existingSheets),sheetName))
        writecell(headers,filePath,'Sheet',sheetName);
        continue
    end
    lastColumn = excel_column(numel(headers));
    existingHeaders = readcell(filePath,'Sheet',sheetName, ...
        'Range',['A1:' lastColumn '1']);
    existingHeaders = string(existingHeaders(:)');
    expectedHeaders = string(headers(:)');
    if numel(existingHeaders) ~= numel(expectedHeaders) || ...
            any(existingHeaders ~= expectedHeaders)
        error('OpenTraffic:WorkbookSchemaMismatch', ...
            ['Existing workbook sheet %s has different columns. ' ...
             'It was left unchanged: %s'],sheetName,filePath);
    end
end
end

function assert_experiment_id_is_new(experiment,comparisonPath,matPath)
experimentId = string(experiment.ExperimentID);
summaryCells = readcell(comparisonPath,'Sheet','比較總表','Range','A:A');
if any(string(summaryCells(:)) == experimentId)
    error('OpenTraffic:DuplicateExperimentID', ...
        'Experiment ID already exists in the comparison workbook: %s', ...
        char(experimentId));
end
variableName = mat_variable_name(experimentId);
variables = who('-file',matPath);
if any(strcmp(variables,variableName))
    error('OpenTraffic:DuplicateExperimentID', ...
        'Experiment variable already exists in the MAT file: %s',variableName);
end
end

function append_mat_record(matPath,variableName,experiment)
mat = matfile(matPath,'Writable',true);
variables = who(mat);
if any(strcmp(variables,variableName))
    error('OpenTraffic:DuplicateExperimentID', ...
        'Refusing to replace existing MAT variable %s.',variableName);
end
try
    mat.(variableName) = experiment;
catch ME
    error('OpenTraffic:MATAppendFailed', ...
        ['MAT append failed. Existing data was not intentionally rewritten. ' ...
         'File: %s. Cause: %s'],matPath,ME.message);
end
end

function append_excel_row(filePath,sheetName,headers,row)
if numel(headers) ~= numel(row)
    error('OpenTraffic:ExcelRowWidth', ...
        'Column count mismatch for %s.',sheetName);
end
writecell(row,filePath,'Sheet',sheetName,'WriteMode','append');
end

function append_excel_rows(filePath,sheetName,headers,rows)
if isempty(rows)
    return
end
if size(rows,2) ~= numel(headers)
    error('OpenTraffic:ExcelRowWidth', ...
        'Column count mismatch for %s.',sheetName);
end
writecell(rows,filePath,'Sheet',sheetName,'WriteMode','append');
end

function [headers,row] = settings_excel_row(experiment)
[headers,~] = settings_excel_headers();
cfg = experiment.SceneConfig;
settings = experiment.Settings;
result = experiment.Result;
solver = settings.SolverOverrides;
run = settings.RunOverrides;
inflow = numeric_vector(cfg.Inflow,4);
turns = numeric_vector(cfg.TurnWeights,3);
phaseMin = numeric_vector(cfg.PhaseLowerBoundSeconds,4);
phaseMax = numeric_vector(cfg.PhaseUpperBoundSeconds,4);
initial = numeric_vector(cfg.InitialSignalPlan,4);
population = option_number(solver,'PopulationSize',NaN);
if ~isfinite(population)
    population = option_number(solver,'SwarmSize',NaN);
end
maxIterations = option_number(solver,'MaxIterations',NaN);
if ~isfinite(maxIterations)
    maxIterations = option_number(solver,'MaxGenerations',NaN);
end
maxFEs = option_number(solver,'MaxFEs',NaN);
if ~isfinite(maxFEs)
    maxFEs = option_number(solver,'MaxFunctionEvaluations',NaN);
end
initialTemperature = option_number(run,'InitialTemperature',NaN);
if ~isfinite(initialTemperature)
    initialTemperature = option_number(solver,'InitialTemperature',NaN);
end
phaseCount = double(cfg.PhaseCount);
row = {char(string(experiment.ExperimentID)), ...
    format_datetime(settings.StartedAt),char(string(experiment.Algorithm)), ...
    settings.SharedVersion,settings.SimulatorVersion,settings.SimulatorVersionLabel, ...
    settings.GitBranch,settings.GitCommitSHA,settings.GitWorktreeStatus, ...
    settings.SimulatorGitCommitSHA,settings.SharedSourceSHA256, ...
    settings.SimulatorSourceSHA256,settings.SourceIntegrityStatus, ...
    settings.ExperimentNotes, ...
    excel_number(population),excel_number(maxIterations),excel_number(maxFEs), ...
    excel_number(result.MaxSimulatorCalls), ...
    excel_number(option_number(solver,'F',NaN)), ...
    excel_number(option_number(solver,'CR',NaN)), ...
    excel_number(initialTemperature),excel_number(settings.OptimizerSeed), ...
    excel_number(settings.ProposalSeed),excel_number(settings.GWOSeed), ...
    excel_number(settings.TrafficSeed), ...
    excel_number(inflow(1)),excel_number(inflow(2)), ...
    excel_number(inflow(3)),excel_number(inflow(4)), ...
    excel_number(turns(1)),excel_number(turns(2)),excel_number(turns(3)), ...
    excel_number(cfg.MotorcycleShare),char(string(cfg.CarFollowingModel)), ...
    excel_number(cfg.SimulationSeconds),excel_number(cfg.CycleSeconds), ...
    excel_number(cfg.TotalGreenSeconds), ...
    excel_number(cfg.YellowSecondsPerPhase), ...
    excel_number(cfg.AllRedSecondsPerPhase), ...
    excel_number(cfg.YellowSecondsPerPhase*phaseCount), ...
    excel_number(cfg.AllRedSecondsPerPhase*phaseCount), ...
    excel_number(phaseMin(1)),excel_number(phaseMin(2)), ...
    excel_number(phaseMin(3)),excel_number(phaseMin(4)), ...
    excel_number(phaseMax(1)),excel_number(phaseMax(2)), ...
    excel_number(phaseMax(3)),excel_number(phaseMax(4)), ...
    excel_number(initial(1)),excel_number(initial(2)), ...
    excel_number(initial(3)),excel_number(initial(4)), ...
    logical(cfg.ShowPaths),logical(cfg.EnableVisualization), ...
    json_text(solver),json_text(run)};
end

function [headers,row] = result_excel_row(experiment)
[headers,~] = result_excel_headers();
result = experiment.Result;
stats = result.TrafficStatistics;
phases = numeric_vector(result.BestPhaseSeconds,4);
reason = char(string(result.Message));
if isfield(result,'ErrorMessage') && strlength(string(result.ErrorMessage)) > 0
    reason = strjoin({reason,char(string(result.ErrorMessage))},' | ');
end
row = {char(string(experiment.ExperimentID)), ...
    format_datetime(experiment.Settings.StartedAt), ...
    char(string(experiment.Algorithm)),experiment.Settings.SharedVersion, ...
    experiment.Settings.SimulatorVersion,experiment.Settings.SimulatorVersionLabel, ...
    experiment.Settings.GitBranch,experiment.Settings.GitCommitSHA, ...
    experiment.Settings.GitWorktreeStatus, ...
    experiment.Settings.SimulatorGitCommitSHA, ...
    experiment.Settings.SharedSourceSHA256, ...
    experiment.Settings.SimulatorSourceSHA256, ...
    experiment.Settings.SourceIntegrityStatus, ...
    excel_number(experiment.InitialCost),excel_number(result.BestCost), ...
    excel_number(experiment.ImprovementPercent), ...
    excel_number(phases(1)),excel_number(phases(2)), ...
    excel_number(phases(3)),excel_number(phases(4)), ...
    excel_number(result.RuntimeSeconds), ...
    excel_number(experiment.IterationsCompleted), ...
    excel_number(result.FunctionEvaluations), ...
    excel_number(result.RealSimulatorCalls), ...
    excel_number(result.ValidatedCostEvaluations), ...
    stat_number(stats,'ArrivalsScheduled'), ...
    stat_number(stats,'ArrivalsSpawned'), ...
    stat_number(stats,'CompletedCars'), ...
    stat_number(stats,'CompletedMotorcycles'), ...
    stat_number(stats,'CompletedVehicles'), ...
    stat_number(stats,'RemainingActive'), ...
    stat_number(stats,'TwoStageCompleted'), ...
    stat_number(stats,'TwoStageWaitSeconds'), ...
    char(string(result.Status)),reason,experiment.Settings.ExperimentNotes};
end

function [headers,rows] = convergence_excel_rows(experiment)
[headers,~] = convergence_excel_headers();
history = experiment.IterationHistory;
rows = cell(numel(history),numel(headers));
for k = 1:numel(history)
    phases = numeric_vector(history(k).BestPhaseSeconds,4);
    rows(k,:) = {char(string(experiment.ExperimentID)), ...
        format_datetime(experiment.Settings.StartedAt), ...
        char(string(experiment.Algorithm)), ...
        excel_number(history(k).Iteration), ...
        excel_number(history(k).FunctionEvaluations), ...
        excel_number(history(k).SimulatorCalls), ...
        excel_number(phases(1)),excel_number(phases(2)), ...
        excel_number(phases(3)),excel_number(phases(4)), ...
        excel_number(history(k).BestCost), ...
        excel_number(history(k).NativeBestCost), ...
        char(string(history(k).Source))};
end
end

function [headers,row] = comparison_excel_row(experiment)
[headers,~] = comparison_excel_headers();
[~,resultRow] = result_excel_row(experiment);
row = resultRow;
end

function [headers,unused] = settings_excel_headers()
headers = {'實驗編號','日期時間','演算法','Shared 版本','Simulator 版本', ...
    'Simulator 版本備註', ...
    'Git Branch','Git Commit SHA','Git 工作樹狀態', ...
    'Simulator Git Commit SHA','Shared Source SHA-256','Simulator Source SHA-256', ...
    '原始碼完整性驗證','實驗備註','族群／粒子數','最大迭代／世代數','最大函數評估數', ...
    'Simulator 呼叫預算','F','CR','SA 初始溫度','Optimizer Seed', ...
    'Proposal Seed','GWO Seed','Traffic Seed（固定）', ...
    '方向1進流量','方向2進流量','方向3進流量','方向4進流量', ...
    '轉向比例1（依 Config 順序）','轉向比例2（依 Config 順序）', ...
    '轉向比例3（依 Config 順序）','機車比例','跟車模型','模擬秒數', ...
    '號誌週期秒','總綠燈秒','每相位黃燈秒','每相位全紅秒', ...
    '總黃燈秒','總全紅秒','相位1下限秒','相位2下限秒', ...
    '相位3下限秒','相位4下限秒','相位1上限秒','相位2上限秒', ...
    '相位3上限秒','相位4上限秒','初始相位1秒','初始相位2秒', ...
    '初始相位3秒','初始相位4秒','顯示路徑','顯示模擬動畫', ...
    '演算法參數 JSON','執行參數 JSON'};
unused = [];
end

function [headers,unused] = result_excel_headers()
headers = {'實驗編號','日期時間','演算法','Shared 版本','Simulator 版本', ...
    'Simulator 版本備註', ...
    'Git Branch','Git Commit SHA','Git 工作樹狀態', ...
    'Simulator Git Commit SHA','Shared Source SHA-256','Simulator Source SHA-256', ...
    '原始碼完整性驗證', ...
    '初始 Cost 秒','最佳 Cost 秒','改善百分比','最佳相位1秒', ...
    '最佳相位2秒','最佳相位3秒','最佳相位4秒','程式運算秒', ...
    '實際完成迭代次數','Objective 評估次數','Simulator 呼叫次數', ...
    '有效評估次數','排定車輛數','生成車輛數','完成汽車數', ...
    '完成機車數','完成總車輛數','剩餘車輛數', ...
    '兩段式待轉完成數','兩段式待轉等待秒','停止狀態','停止原因', ...
    '實驗備註'};
unused = [];
end

function [headers,unused] = convergence_excel_headers()
headers = {'實驗編號','日期時間','演算法','迭代次數', ...
    '累積 Objective 評估次數','累積 Simulator 呼叫次數', ...
    '歷史最佳相位1秒','歷史最佳相位2秒','歷史最佳相位3秒', ...
    '歷史最佳相位4秒','歷史最佳 Cost 秒','演算法原生最佳 Cost 秒', ...
    '資料來源'};
unused = [];
end

function [headers,unused] = comparison_excel_headers()
[headers,unused] = result_excel_headers();
end

function value = excel_number(value)
if ~(isnumeric(value) || islogical(value)) || ~isscalar(value) || ...
        ~isreal(value) || ~isfinite(double(value))
    value = [];
else
    value = double(value);
end
end

function values = numeric_vector(value,count)
values = NaN(1,count);
if isnumeric(value) && isvector(value)
    value = double(value(:)');
    values(1:min(count,numel(value))) = value(1:min(count,numel(value)));
end
end

function value = stat_number(stats,name)
if isstruct(stats) && isfield(stats,name)
    value = excel_number(stats.(name));
else
    value = [];
end
end

function value = option_number(options,name,defaultValue)
value = defaultValue;
if isstruct(options) && isfield(options,name) && ...
        isnumeric(options.(name)) && isscalar(options.(name)) && ...
        isreal(options.(name)) && isfinite(options.(name))
    value = double(options.(name));
end
end

function value = json_text(value)
try
    value = jsonencode(json_safe(value));
catch
    value = evalc('disp(value)');
end
value = char(string(value));
end

function value = json_safe(value)
if isa(value,'function_handle')
    value = func2str(value);
elseif isstruct(value)
    names = fieldnames(value);
    for item = 1:numel(value)
        for k = 1:numel(names)
            value(item).(names{k}) = json_safe(value(item).(names{k}));
        end
    end
elseif iscell(value)
    for k = 1:numel(value)
        value{k} = json_safe(value{k});
    end
elseif isdatetime(value) || isduration(value)
    value = char(string(value));
elseif iscategorical(value)
    value = string(value);
end
end

function value = format_datetime(value)
if isdatetime(value) && isscalar(value)
    value.Format = 'yyyy-MM-dd HH:mm:ss.SSS';
    value = char(value);
else
    value = char(string(value));
end
end

function value = metadata_value(experiment,name)
value = '';
if isfield(experiment.Settings,name) && ...
        ~isempty(experiment.Settings.(name))
    value = char(string(experiment.Settings.(name)));
end
end

function value = algorithm_stem(algorithm)
switch upper(algorithm)
    case 'CPO-DE'
        value = 'CPODE';
    case {'PSO','GA','SA','GWO'}
        value = upper(algorithm);
    otherwise
        error('OpenTraffic:InvalidAlgorithm','Unsupported algorithm: %s',algorithm);
end
end

function value = mat_variable_name(experimentId)
value = ['Exp_' regexprep(char(string(experimentId)),'[^A-Za-z0-9_]','_')];
if numel(value) > namelengthmax
    value = value(1:namelengthmax);
end
value = matlab.lang.makeValidName(value);
end

function text = excel_column(number)
text = '';
while number > 0
    remainder = mod(number-1,26);
    text = [char('A'+remainder) text]; %#ok<AGROW>
    number = floor((number-1)/26);
end
end

function formatted = apply_excel_navigation(filePath,sheetNames)
formatted = false;
if ~ispc || (exist('actxserver','file') == 0 && ...
        exist('actxserver','builtin') == 0)
    return
end
excel = [];
workbook = [];
try
    excel = actxserver('Excel.Application');
    excel.Visible = false;
    excel.DisplayAlerts = false;
    workbook = excel.Workbooks.Open(filePath);
    for k = 1:numel(sheetNames)
        sheet = workbook.Worksheets.Item(sheetNames{k});
        sheet.Activate();
        used = sheet.UsedRange;
        lastRow = used.Rows.Count;
        lastColumn = used.Columns.Count;
        if lastRow >= 1 && lastColumn >= 1
            if sheet.AutoFilterMode
                sheet.AutoFilterMode = false;
            end
            lastColumnName = excel_column(lastColumn);
            filterRange = sheet.Range(['A1:' lastColumnName num2str(lastRow)]);
            invoke(filterRange,'AutoFilter');
            excel.ActiveWindow.FreezePanes = false;
            excel.ActiveWindow.SplitRow = 1;
            excel.ActiveWindow.FreezePanes = true;
        end
    end
    workbook.Save();
    formatted = true;
catch ME
    warning('OpenTraffic:ExcelNavigationUnavailable', ...
        'Excel 資料已寫入，但凍結表頭／篩選設定未套用：%s',ME.message);
end
try
    if ~isempty(workbook)
        workbook.Close(false);
    end
catch
end
try
    if ~isempty(excel)
        excel.Quit();
        delete(excel);
    end
catch
end
end
