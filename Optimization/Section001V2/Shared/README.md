# Section001 V2 Shared 共用最佳化程式

本資料夾是 Branch 2 的唯一共用最佳化程式來源，也是單次團隊交付區塊。它提供目前 Section_001 固定週期情境的 CPO-DE、PSO、GA、SA、GWO 共用入口；不代表演算法穩定性、公平性、交通安全或合法性已完成全面驗收，也不是道路部署系統。

## 目錄內容

- `section001_v2_common_config.m`：從 Simulator 的 `getSignalOptimizationConfig.m` 讀取場景設定，補足最佳化介面欄位；目前交通 Seed 固定為 Simulator 內部的 7。
- `decode_section001_v2_common_candidate.m`：檢查共用設定並委派給完整 Decoder。
- `section001_v2_shared_decode_candidate.m`：保留相位整數化、導出最後相位、相位上下界及固定總綠燈驗證。
- `make_section001_v2_common_objective.m`：以 Simulator 的 `evaluateSignalPlan.m` 為底層 Cost，保留候選、Cost、相位、週期、交通統計、RNG、MATLAB path、figure 及模擬預算驗證。
- `run_section001_v2_optimizer.m`：統一執行五種演算法，回傳最佳方案、Cost、收斂歷程、評估數、真實 Simulator 呼叫數、運算時間及交通統計。
- `section001_v2_common_gwo_search.m`：Branch 2 已驗證的 GWO 搜尋機制。
- `section001_v2_shared_cpode_optimizer.m`：Branch 2 共用入口使用的 CPO-DE 搜尋實作；搜尋公式未改。
- `LICENSE.txt`：隨附專案根目錄的原授權文字，未修改。
- `THIRD_PARTY_NOTICES.md`：外部 Simulator 與 Toolbox 範圍說明。
- `MANIFEST.csv`：除自身外各交付檔案的靜態清單與 SHA-256；只供交付核對，MATLAB 執行不會讀取或強制比對。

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

cfg = section001_v2_common_config(simulatorRoot, ...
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

result = run_section001_v2_optimizer( ...
    cfg, 'PSO', solverOverrides, runOverrides);
```

`algorithm` 可設為 `CPO-DE`、`PSO`、`GA`、`SA` 或 `GWO`。所有呼叫都使用同一 Config、Decoder、Objective 與 Simulator 呼叫預算守門。PSO、GA 不可啟用並行或向量化 Objective 評估，以維持呼叫數可核對；SA 以單一候選呼叫 Objective。

## 參數設定

- `section001_v2_common_config(simulatorRoot, overrides)`：`overrides` 可設定 `MaxSimulatorCalls`、`OptimizerSeed`、`ProposalSeed`、`GWOSeed`。交通場景數值來自同學 Config；覆寫 `TrafficSeed` 或其他場景欄位會被拒絕。
- `solverOverrides`：傳入該演算法的設定。CPO-DE 常用 `PopulationSize`、`MaxFEs`、`F`、`CR`；PSO 常用 `SwarmSize`、`MaxIterations`；GA 常用 `PopulationSize`、`MaxGenerations`；GWO 常用 `PopulationSize`、`MaxIterations`；SA 可傳 MATLAB `optimoptions('simulannealbnd',...)` 設定。
- `runOverrides`：可設定 `MaxSimulatorCalls`、`OptimizerSeed`、`ProposalSeed`、`InfeasiblePenalty`、`InitialRawX` 及 SA 的 `InitialTemperature`、`StepMaxAtInitialTemperature`、`StepMinimumCapSeconds`、`TemperatureFloorRatio`。GWO 的種子透過 Config 的 `GWOSeed` 設定。
- `MaxSimulatorCalls` 是每次執行的真實 Simulator 呼叫上限，與演算法 Function Evaluations 分開。每次有效 Simulator 呼叫前都會檢查額度；非法候選在進入 Simulator 前拒絕，額度用盡的 Objective 嘗試會記為預算拒絕。
- `TrafficSeed` 固定為 7，不能覆寫。Optimizer／proposal 種子可調，與交通 Seed 分開。

設定欄位請使用 MATLAB 對應演算法的有效選項。並行、向量化或會一次批次呼叫 Objective 的設定不支援。

## 回傳值

`result` 為記憶體中的結構，包含 `BestSolution`、`BestPhaseSeconds`、`BestCost`、`ConvergenceHistory`、`FunctionEvaluations`、`RealSimulatorCalls`、`RuntimeSeconds`、`TrafficStatistics`、`EvaluationRecords`、停止狀態及錯誤摘要。程式不會自動建立個人研究紀錄、Evidence、Git 版本鎖定或結果檔；使用者可自行保存回傳資料。

## 研究與保護界線

2026-12-09 MATLAB R2026a 最終回歸在本次集中整理前通過，真實 Simulator 共 25 次（核准上限 28 次）。本次目錄整理另以來源主體比對、MATLAB Code Analyzer、path 與靜態依賴檢查確認；未重跑演算法或呼叫 Simulator。不等於新的演算法排名、跨路口驗證、交通安全／合法性認證或實際道路部署驗收。使用前需自行核對連接的 Simulator 版本及使用權限。授權與來源聲明見 `LICENSE.txt` 和 `THIRD_PARTY_NOTICES.md`。
## CPO-DE license

section001_v2_shared_cpode_optimizer.m preserves and adapts the CPO/DE update strategies from the project source covered by the BSD license in LICENSES/CPO-DE-2.0.0-license.xml. The complete original license text is included as CPO-DE-2.0.0-license.xml. Retain this notice and license when redistributing the Shared package.
