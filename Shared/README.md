# OpenTrafficLab Shared 共用最佳化程式

本資料夾是 OpenTrafficLab 共用最佳化程式來源，也是單次團隊交付區塊。目前提供 Section 001 固定週期情境的 CPO-DE、PSO、GA、SA、GWO 共用入口；不代表演算法穩定性、公平性、交通安全或合法性已完成全面驗收，也不是道路部署系統。

## v3 主機目錄

- `Shared/`：Git 管理的共用最佳化程式；`RUN_OPTIMIZATION.m` 是使用者唯一操作入口。
- `Simulator/`：主機本機連接的 Simulator 專案，不加入 Git。可使用資料夾或目錄連結；也可在入口設定 `customSimulatorRoot`。
- `Results/`：主機本機實驗輸出，不加入 Git。可在入口設定 `customResultsRoot`。

非 Git 環境仍可執行 Shared。Git 或 Simulator 的版本資訊無法取得時會記錄為不可用，不會以乾淨工作樹或指定 Commit 作為執行門檻。

## 目錄內容

- RUN_OPTIMIZATION.m：繁體中文 Editor 操作入口，每次執行一種演算法並保存實驗結果。
- run_optimizer.m：統一執行 CPO-DE、PSO、GA、SA、GWO，回傳最佳解、Cost、收斂歷程、評估與 Simulator 呼叫統計、運算時間及交通統計。
- config.m：從 Simulator 的 getSignalOptimizationConfig.m 讀取場景設定並補足最佳化欄位；交通 Seed 目前由 Simulator 固定為 7。
- decode_candidate.m、decode_signal_plan.m：候選驗證與完整號誌解碼。
- make_objective.m：呼叫 Simulator evaluateSignalPlan.m 評分，保留候選、Cost、相位、週期、交通統計、RNG、MATLAB path、figure 及呼叫預算驗證。
- cpode_optimizer.m、gwo_optimizer.m：CPO-DE 與 GWO 搜尋實作；PSO、GA、SA 使用 MATLAB Global Optimization Toolbox。
- run_experiment.m、save_results.m：實驗執行、Excel/MAT 追加保存及收斂曲線。
- docs/：專案授權、第三方聲明及交付清單。MANIFEST 僅供檔案核對，不是執行期版本鎖定。
## 必要環境與相依

- MATLAB R2026a。
- **Global Optimization Toolbox**：PSO 使用 `particleswarm`，GA 使用 `ga`，SA 使用 `simulannealbnd`。`matlab.codetools.requiredFilesAndProducts` 也確認共用 Runner 使用的 `optimoptions` 需要 **Optimization Toolbox**，因此五演算法完整入口需同時具備這兩個 Toolbox。
- CPO-DE 與 GWO 搜尋程式在本資料夾內；不需要額外演算法套件。
- 另行取得並連接有權使用的 Wu V4 Simulator 資料夾。本交付不包含或修改 Simulator。下列函數須由該 Simulator 提供：
  - `04_評分與計算/getSignalOptimizationConfig.m`
  - `04_評分與計算/evaluateSignalPlan.m`
  - `02_模擬核心/runWuProjectV2Simulation.m`
- Simulator 自身若要求其他 MATLAB 元件，依 Simulator 專案文件處理。

目前情境由同學 Config 設定為四相位固定 78 秒週期、120 秒模擬；行人等待尚未納入 Cost。Simulator 在 `runWuProjectV2Simulation.m` 內固定 `rng(7,'twister')`，所以 `TrafficSeed` 是說明欄位而非可調參數。這些設定不代表已支援可變週期、多路口、行人最佳化或安全／合法性完整保證。

## 快速使用

解壓後將 `Shared` 資料夾加入 MATLAB path，並傳入同學 Simulator 根目錄：

```matlab
sharedRoot = 'C:\path\to\Shared';
simulatorRoot = 'C:\path\to\TwoStageIntersectionSimulation';
addpath(genpath(sharedRoot));

cfg = config(simulatorRoot, ...
    struct('MaxSimulatorCalls', 100));

% 範例：PSO 小型設定。solverOverrides 欄位依演算法而不同。
solverOverrides = struct( ...
    'SwarmSize', 12, ...
    'MaxIterations', 3, ...
    'UseParallel', false, ...
    'UseVectorized', false);
runOverrides = struct( ...
    'MaxSimulatorCalls', 100, ...
    'OptimizerSeed', 12, ...
    'ProposalSeed', 101);

result = run_optimizer( ...
    cfg, 'PSO', solverOverrides, runOverrides);
```

`algorithm` 可設為 `CPO-DE`、`PSO`、`GA`、`SA` 或 `GWO`。所有呼叫都使用同一 Config、Decoder、Objective 與 Simulator 呼叫預算守門。PSO、GA 不可啟用並行或向量化 Objective 評估，以維持呼叫數可核對；SA 以單一候選呼叫 Objective。

## 參數設定

- `config(simulatorRoot, overrides)`：`overrides` 可設定 `MaxSimulatorCalls`、`OptimizerSeed`、`ProposalSeed`、`GWOSeed`。交通場景數值來自同學 Config；覆寫 `TrafficSeed` 或其他場景欄位會被拒絕。
- `solverOverrides`：傳入該演算法的設定。CPO-DE 常用 `PopulationSize`、`MaxFEs`、`F`、`CR`；PSO 常用 `SwarmSize`、`MaxIterations`；GA 常用 `PopulationSize`、`MaxGenerations`；GWO 常用 `PopulationSize`、`MaxIterations`；SA 可傳 MATLAB `optimoptions('simulannealbnd',...)` 設定。
- `runOverrides`：可設定 `MaxSimulatorCalls`、`OptimizerSeed`、`ProposalSeed`、`InfeasiblePenalty`、`InitialRawX` 及 SA 的 `InitialTemperature`、`StepMaxAtInitialTemperature`、`StepMinimumCapSeconds`、`TemperatureFloorRatio`。GWO 的種子透過 Config 的 `GWOSeed` 設定。
- `MaxSimulatorCalls` 是每次執行的真實 Simulator 呼叫上限，與演算法 Function Evaluations 分開。每次有效 Simulator 呼叫前都會檢查額度；非法候選在進入 Simulator 前拒絕，額度用盡的 Objective 嘗試會記為預算拒絕。
- `TrafficSeed` 固定為 7，不能覆寫。Optimizer／proposal 種子可調，與交通 Seed 分開。

設定欄位請使用 MATLAB 對應演算法的有效選項。並行、向量化或會一次批次呼叫 Objective 的設定不支援。

## 回傳值

`result` 為記憶體中的結構，包含 `BestSolution`、`BestPhaseSeconds`、`BestCost`、`ConvergenceHistory`、`FunctionEvaluations`、`RealSimulatorCalls`、`RuntimeSeconds`、`TrafficStatistics`、`EvaluationRecords`、停止狀態及錯誤摘要。直接呼叫 Runner 時仍只回傳結果，不自動寫入研究紀錄。

## Editor 入口與一般實驗紀錄

在 MATLAB Editor 開啟 `RUN_OPTIMIZATION.m`，於檔案頂端繁體中文設定區選擇一種演算法、調整該演算法參數與 `maxSimulatorCalls`，再按 Run；每次只執行所選演算法。入口以 Shared 所在根目錄定位 `Simulator/` 與 `Results/`。`customSimulatorRoot` 可指定其他 Simulator 專案根目錄，`customResultsRoot` 可指定其他結果位置。`sharedVersion`、`simulatorVersion` 與 `experimentNotes` 可作為人工補充標記；Git Branch、Commit SHA、工作樹狀態及 Simulator Git Commit 會自動擷取。當 Simulator 沒有 Git 資訊時，才以手動 `simulatorVersion` 標籤作為版本欄位備援。若主機不是 Git 工作樹，仍會繼續執行。

每次執行前後會對 Shared 與 Simulator 的 MATLAB `.m` 原始碼建立 SHA-256 Manifest。逐檔雜湊、前後摘要及完整性狀態保存在該筆 MAT 實驗資料；Excel 的設定與結果工作表記錄摘要及驗證狀態。來源在執行期間改變或無法雜湊時會留下狀態並警告，不會因此阻止非 Git 使用者執行。

每次執行會產生唯一實驗編號，並追加至六份 Excel 與五份 MAT：比較總表一份、每種演算法一份含「參數設定」「實驗結果」「收斂歷程」三個工作表的紀錄簿，以及 `原始實驗資料/` 下每種演算法一份 v7.3 MAT。MAT 以實驗編號對應變數保存完整設定、Runner result、EvaluationRecords、ConvergenceHistory、TrafficStatistics 及演算法原生資料。重複實驗編號或不相容的既有 Excel 表頭會被拒絕，不會覆蓋歷史紀錄。輸出的 Excel 數值欄位為數值；有 Microsoft Excel COM 時會套用凍結首列與篩選，否則保留資料並提示未套用導覽格式。

初始 Cost 只有在本次實際評估過設定中的基準號誌時才會填入；未評估即留空，不會額外呼叫 Simulator。完成後會開啟以累積 Simulator 呼叫次數為橫軸、歷史最佳 Cost 為縱軸的繁體中文收斂圖，不自動輸出圖片。記錄回呼只讀取演算法狀態，不另外評估候選解或抽取亂數。

## 研究與保護界線

Stage 2 的 S-2 修正提交 `974a0f666434992ee07cdcf9de7d22a743bcfca0` 已由 `archive-stage2` 標籤封存。Shared 的 CPO-DE 與 GWO 保留各自既有搜尋更新式，並納入至少三個族群成員及有限實數 Objective 輸出檢查；Shared GWO 每輪排序後取不同索引的前三名，沒有改成舊 GWO 的累積事件 leader 更新法。Stage 2 測試不因此視為 Shared 或 v3 的測試結果。

既有 2026-12-09 MATLAB R2026a 回歸（25 次真實 Simulator 呼叫）及先前 3 次 GWO 安裝測試屬於目錄搬移前的 v2 證據，不直接證明本 v3 版本已通過。v3 變更後仍需按修改範圍完成 MATLAB 靜態／零模擬檢查；未經額外授權不執行真實 Simulator。這些結果也不構成新的演算法排名、跨路口驗證、交通安全／合法性認證或實際道路部署驗收。使用前需核對 Simulator 使用權限。授權與來源聲明見 `docs/LICENSE.txt`、`docs/THIRD_PARTY_NOTICES.md` 及 `docs/CPO-DE-2.0.0-license.xml`。
