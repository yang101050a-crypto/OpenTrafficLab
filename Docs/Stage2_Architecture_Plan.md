# Stage2 架構規劃與靜態依賴盤點

## 範圍
正式 Stage2 工作區以 `$MATLAB_WORKSPACE_ROOT/OpenTrafficLab_Stage2` 表示，分支為 `development/stage2-algorithm-stabilization`（Branch3）。該變數是文件占位符，不是已設定的系統環境變數；執行前須依當前本機環境確認實際工作區、分支、HEAD 及授權。Main、Branch1、Branch2 是受保護研究基準。基準 Commit 09f3ad8a5c2bf03cdeb2ae8602e56a3757e2d53a，Tree 4905cbb16ea32f424155db33374c6f34f9224801。唯讀盤點 183 個追蹤檔案。以下樹為新增文件前的實際追蹤路徑，不含忽略/未追蹤檔。未執行 MATLAB、Quick/Core、Solver、Fixture 或 Simulator；動態路徑、MATLAB path precedence、外部 API 與行為待實測。S-0-A、S-0-B 已完成並經審查為 PASS_WITH_LIMITATIONS；S-0-C 已完成，驗收 PASS_WITH_LIMITATIONS；S-0-D 尚待授權與執行；S-0 尚未正式結案。

## 現有完整追蹤路徑樹
    +drivingBehavior/generatePoissonEntryTimes.m
    +drivingBehavior/gippsDriverModel.m
    +drivingBehavior/intelligentDriverModel.m
    +trafficControl/StopSign.m
    +trafficControl/TrafficController.m
    +trafficControl/TrafficLight.m
    .gitattributes
    .gitignore
    @DrivingStrategy/DrivingStrategy.m
    @Node/Node.m
    @Node/roadDistanceToCenterAndLeft.m
    AGENTS.md
    Docs/Git_Workflow.md
    Docs/Stage2_Return_Handoff_20261206.md
    ExperimentSnapshots/Stage3_Section001/.gitattributes
    ExperimentSnapshots/Stage3_Section001/Evidence_Index.md
    ExperimentSnapshots/Stage3_Section001/P1/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P1/p1_wu_objective.m
    ExperimentSnapshots/Stage3_Section001/P1/run_p1_test_once.m
    ExperimentSnapshots/Stage3_Section001/P3R_repair/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P3R_repair/p3r_append_record.m
    ExperimentSnapshots/Stage3_Section001/P3R_repair/p3r_empty_records.m
    ExperimentSnapshots/Stage3_Section001/P3R_repair/run_p3r_section001_cpo.m
    ExperimentSnapshots/Stage3_Section001/P3R_repair/section001_evaluate.m
    ExperimentSnapshots/Stage3_Section001/P3R_repair/validate_p3r_recording.m
    ExperimentSnapshots/Stage3_Section001/P3_failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P3_failure/run_p3_section001_cpo.m
    ExperimentSnapshots/Stage3_Section001/P3_failure/section001_evaluate.m
    ExperimentSnapshots/Stage3_Section001/P4A_initial_failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4A_initial_failure/p4a_validate_initial_attempt.m
    ExperimentSnapshots/Stage3_Section001/P4A_repair/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4A_repair/p4a_append_record.m
    ExperimentSnapshots/Stage3_Section001/P4A_repair/p4a_assert_budget.m
    ExperimentSnapshots/Stage3_Section001/P4A_repair/p4a_empty_records.m
    ExperimentSnapshots/Stage3_Section001/P4A_repair/p4a_section001_objective.m
    ExperimentSnapshots/Stage3_Section001/P4A_repair/p4a_validate.m
    ExperimentSnapshots/Stage3_Section001/P4BR_offline_recovery/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4BR_offline_recovery/run_p4br_offline_validation.m
    ExperimentSnapshots/Stage3_Section001/P4B_map_failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4B_map_failure/run_p4b_section001_pso_map_path_failure.m
    ExperimentSnapshots/Stage3_Section001/P4B_parse_failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4B_parse_failure/run_p4b_section001_pso_initial_parse_failure.m
    ExperimentSnapshots/Stage3_Section001/P4B_postprocess_failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4B_postprocess_failure/p4b_append_record.m
    ExperimentSnapshots/Stage3_Section001/P4B_postprocess_failure/p4b_empty_records.m
    ExperimentSnapshots/Stage3_Section001/P4B_postprocess_failure/p4b_section001_evaluate.m
    ExperimentSnapshots/Stage3_Section001/P4B_postprocess_failure/run_p4b_section001_pso.m
    ExperimentSnapshots/Stage3_Section001/P4C_B1_RealSection001_PSO_InitialIntegration/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P4C_B1_RealSection001_PSO_InitialIntegration/README.md
    ExperimentSnapshots/Stage3_Section001/P4C_B1_RealSection001_PSO_InitialIntegration/p4cb1_candidates.csv
    ExperimentSnapshots/Stage3_Section001/P4C_B1_RealSection001_PSO_InitialIntegration/p4cb1_convergence.csv
    ExperimentSnapshots/Stage3_Section001/P4C_B1_RealSection001_PSO_InitialIntegration/p4cb1_restore_environment.m
    ExperimentSnapshots/Stage3_Section001/P5B_GA_Fixture_FirstFailure_20261130/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5B_GA_Fixture_FirstFailure_20261130/README.md
    ExperimentSnapshots/Stage3_Section001/P5B_R1_GA_FixtureRepair_20261130/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5B_R1_GA_FixtureRepair_20261130/README.md
    ExperimentSnapshots/Stage3_Section001/P5C_GA_AdapterMock_FirstFailure_20261130/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5C_GA_AdapterMock_FirstFailure_20261130/README.md
    ExperimentSnapshots/Stage3_Section001/P5C_R1_GA_AdapterMock_SecondFailure_20261130/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5C_R1_GA_AdapterMock_SecondFailure_20261130/README.md
    ExperimentSnapshots/Stage3_Section001/P5C_R2_GA_AdapterMock_ThirdFailure_20261130/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5C_R2_GA_AdapterMock_ThirdFailure_20261130/README.md
    ExperimentSnapshots/Stage3_Section001/P5C_R3R1_GA_AdapterMock_PassWithLimitations_20261203/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5C_R3R1_GA_AdapterMock_PassWithLimitations_20261203/README.md
    ExperimentSnapshots/Stage3_Section001/P5C_R3_GA_AdapterMock_RawXTypePreflightFailure_20261130/Manifest.md
    ExperimentSnapshots/Stage3_Section001/P5C_R3_GA_AdapterMock_RawXTypePreflightFailure_20261130/README.md
    ExperimentSnapshots/Stage3_Section001/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/Evidence_Index.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N0_Reuse_Review/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N0_Reuse_Review/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_FirstBatch_FAIL/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_FirstBatch_FAIL/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_FirstBatch_FAIL/decoder_checks.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_SecondBatch_PASS/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_SecondBatch_PASS/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_SecondBatch_PASS/decoder_checks.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N1_SecondBatch_PASS/simulator_evaluations.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N2_CPODE/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N2_CPODE/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N2_CPODE/candidate_records.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N2_CPODE/simulator_call_ledger.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N3_PSO/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N3_PSO/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N3_PSO/candidate_records.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N3_PSO/pso_convergence.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N3_PSO/simulator_call_ledger.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N4_GA/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N4_GA/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N4_GA/candidate_records.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N4_GA/ga_convergence.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N4_GA/ga_output_callback.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N4_GA/simulator_call_ledger.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/candidate_records.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/sa_convergence.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/sa_output_callback.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/sa_proposal_records.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/N5_SA/simulator_call_ledger.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S0_ReadOnly_Precheck/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S0_ReadOnly_Precheck/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S1_Static_Preparation/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S1_Static_Preparation/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S2R_Environment_Failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S2R_Environment_Failure/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S2_AB_Fixture_Failure/Manifest.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/P6_Legacy_SA/P6S2_AB_Fixture_Failure/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/README.md
    ExperimentSnapshots/Stage3_Section001/Section001V2/shared/program_sha256.csv
    ExperimentSnapshots/Stage3_Section001/Section001V2/shared/source_sha256.csv
    LICENSES/CPO-DE-2.0.0-license.xml
    OpenTrafficLabIntroductoryExample.mlx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run001.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run002.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run003.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run003_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run004.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run004_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run005.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run005_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run006.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run006_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run007.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run007_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run008.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run008_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run009.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run009_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run010.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run010_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run011.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run011_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run012.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Convergence_Curve_Run012_Details.mat
    Optimization/CPODE/CPODE_40_Pop20_Run003_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run004_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run005_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run006_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run007_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run008_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run009_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run010_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run011_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPODE_40_Pop20_Run012_Best_Simulation_Data.xlsx
    Optimization/CPODE/CPO_DE_Optimizer.m
    Optimization/CPODE/run_cpo10.m
    Optimization/CPODE/run_cpo11.m
    Optimization/CPODE/run_cpo12.m
    Optimization/GA/run_ga.m
    Optimization/GWO/run_gwo.m
    Optimization/PSO/run_pso.m
    Optimization/SA/run_sa.m
    Optimization/START_HERE2.m
    Optimization/Section001V2/decode_section001_v2_candidate.m
    Optimization/Section001V2/make_section001_v2_objective.m
    Optimization/Section001V2/run_p6n1_minimal_validation.m
    Optimization/Section001V2/run_p6n2_cpode_integration.m
    Optimization/Section001V2/run_p6n3_pso_integration.m
    Optimization/Section001V2/run_p6n4_ga_integration.m
    Optimization/Section001V2/run_p6n5_sa_integration.m
    Optimization/Section001V2/section001_v2_config.m
    Optimization/export_data.m
    Optimization/plot_results.m
    Optimization/run_START_HERE2.m
    README.md
    SECURITY.md
    START_HERE.m
    Testing/T-Junction-with-lights-trimmed.gif
    Testing/createDrivingScenario.m
    Testing/createFourWayJunctionNetwork.m
    Testing/createFourWayJunctionScenario.m
    Testing/createTJunctionNetwork.m
    Testing/createTJunctionScenario.m
    Testing/createVehiclesForFourWayJunction.m
    Testing/createVehiclesForTJunction.m
    Testing/run_smoke_tests.m
    Testing/test.m
    Testing/testFourWayjunction.m
    Testing/testTjunction.m
    initializeOTLScenario.m
    license.txt
    使用說明.md

## 實際用途及分類
- 根目錄/START_HERE.m：加入根目錄與 Testing path；initializeOTLScenario.m 為模擬初始化支援。README 描述 R2020b，研究指引指定 R2026a，非本機版本驗證。
- Optimization/GA、PSO、SA：各自 run_*.m Solver 入口，呼叫 MATLAB ga、particleswarm、simulannealbnd，依賴相關 Toolbox；GWO runner 使用自訂 GWO_Core local function，不是 MATLAB 內建 Solver。
- Optimization/CPODE：CPO_DE_Optimizer.m 自訂通用核心、run_cpo10/11/12，及 32 個既有 MAT/XLSX 輸出。
- Optimization/START_HERE2.m：Main 歷史四向場景與 Cost；固定需求、100 秒模擬、四相位檢查、停止時間與虛擬排隊懲罰；非通用演算法。
- Optimization/Section001V2：8 個 Stage3 初步整合檔，3 個場景/解碼/Cost，5 個 bounded 入口。
- export_data.m/plot_results.m：歷史匯出/繪圖；依賴 Run012 MAT 或 CWD 相對路徑。
- Testing/create*：四向/T 型幾何、網路、交通需求及場景建構；與測試混放。run_smoke_tests.m 為 Quick/Core；其他 test*.m 含手動示範/舊腳本。
- @Node、@DrivingStrategy、+trafficControl、+drivingBehavior：路網、車輛策略、號誌及駕駛功能；部分 drivingBehavior 未見直接限定呼叫，動態用途未知，保留待查。
- ExperimentSnapshots/Stage3_Section001：97 個 Stage3 快照、失敗/修復/整合紀錄、索引、CSV、SHA；不可改動。
- Docs、README、授權及展示資產：流程、研究/使用文件、授權及示例。

分類：A 通用演算法核心：CPO_DE_Optimizer.m 是自訂 CPO-DE；GWO_Core 是 run_gwo.m 內自訂 local function。B Solver/runner：GA 呼叫 MATLAB ga，PSO 呼叫 particleswarm，SA 呼叫 simulannealbnd；GWO runner 呼叫自訂 GWO_Core；CPO-DE runner 使用自訂 CPO_DE_Optimizer。GA/PSO/SA 依賴相關 MATLAB Toolbox；GWO/CPO-DE 使用自訂核心。其他 runner、交通模擬器及環境可能另有 Toolbox 依賴，完整清單待實際驗證，不宣稱 Toolbox 驗收通過。C 場景為 Section001V2 config 及 Testing 路口工廠。D 候選轉換為 decode_section001_v2_candidate.m（維度、rounding、末相位派生及總和檢查）。E Cost 為 START_HERE2.m 及 make_section001_v2_objective.m。F 模擬為 initializeOTLScenario、@Node、@DrivingStrategy、trafficControl、drivingBehavior。G 外部介接為 Section001V2 Objective 的版本檢查/外部呼叫。H 驗收為 run_smoke_tests；P6N1–N5 是 Stage3 初步入口。I 輸出為 export_data、plot_results、CPODE 舊結果與 P6N 報表。J 歷史證據為 snapshots、MAT/XLSX、Manifest。K 待確認為部分 drivingBehavior 與手動腳本用途。

## 架構混雜證據
1. Optimization 混有通用 optimizer、Main 四向 Cost、Section001 adapter、輸出工具及歷史結果。
2. Section001V2 的 3 個場景/解碼/Cost 與 5 個整合入口均放在 Optimization。
3. Testing 混有場景工廠、交通生成、展示腳本與 Quick/Core。
4. CPODE 混放核心、runner 及 32 個輸出。
5. plot_results.m 以 CWD 下演算法相對路徑讀檔，runner 輸出在 Optimization 子目錄，存在路徑不一致風險；未執行驗證。
6. run_smoke_tests.m 約 45–92、134–148 行檢查路徑，178 行 Core 呼叫 START_HERE2；搬動依賴會影響驗收。
7. Section001V2 使用 mfilename/fileparts、addpath、which、環境變數及外部路徑；搬移改目錄層數及證據輸出。
8. 僅發現 section001_evaluate.m 在 P3_failure/P3R_repair 兩快照同名；repo-wide genpath 可能 shadowing，不將 snapshots 加入 MATLAB path。
9. 搜尋涵蓋 addpath、genpath、rmpath、cd、pwd、mfilename、fileparts、fullfile、run、load、save、fopen、readtable、writetable、exist、isfile、isfolder、which；未見直接 run()。動態依賴可能漏查。

## MATLAB 路徑與依賴風險
| 來源位置 | 依賴/影響 | 後續 |
|---|---|---|
| START_HERE.m 約 2–3 行 | mfilename/fileparts 推根並加 Testing；移動改根路徑 | 優先更新可安全修改的呼叫者；只有正式程式/回歸測試/必要外部契約實際依賴舊路徑時才留薄 wrapper；核 which/path。 |
| START_HERE2.m 約 12–14 行 | 加根/Testing path，依賴場景程式 | 優先更新可安全修改的呼叫者；只有正式程式/回歸測試/必要外部契約實際依賴舊路徑時才留薄 wrapper。 |
| run_ga.m 約 4–6、27 行 | addpath Optimization，呼叫 ga(@START_HERE2,...) | 核目標查找與 Toolbox。 |
| PSO/SA/GWO runners | PSO/SA 使用 Toolbox Solver；GWO 使用自訂 local GWO_Core；皆須核 RNG/輸出路徑 | 逐入口核 RNG/which/輸出。 |
| CPO_DE_Optimizer.m 約第 2 行 | ObjectiveFcn、LB/UB/options、InitialPopulation、projection、MaxFE | core 保持場景無關。 |
| section001_v2_config.m 約 16–52 行 | 週期/相位、bounds、Traffic Seed、Cost、外部版本 | 保留 Section001/V2 識別。 |
| decode_section001_v2_candidate.m 約 14–67 行 | 維度、rounding、末相位、整數/總和檢查 | 搬後比對規則及邊界。 |
| make_section001_v2_objective.m 約 21–55、63–101、203–220 行 | 預算/候選、外部 genpath、which/feval、Git Commit/dirty check | 只修必要路徑，保留版本檢查。 |
| P6N1 | OTL_SECTION001_V2_SOURCE_ROOT、OTL_P6N1_EVIDENCE_DIR、mfilename 推根 | 搬動影響根層數/證據路徑。 |
| P6N2–N5 | OPENTRAFFICLAB_*、addpath、pwd/cd cleanup、optimizer path；N3/N4/N5 是 PSO/GA/SA | 記變數名稱，不讀秘密值；驗證輸出路徑。 |
| run_smoke_tests.m | required-files/path/which 清單，Core 呼叫 START_HERE2 | 保留入口；S-1-R 才更新/執行。 |
| plot_results.m | CWD 相對路徑與 runner 輸出不同 | 核資料契約後優先更新呼叫者/定位；只有證明正式入口依賴舊路徑時才留薄 wrapper。 |
| export_data.m | mfilename 定位 CPODE、讀 Run012 MAT、Java lock/表格輸出 | 先封存 SHA 再驗。 |
| createVehiclesForFourWayJunction.m | RNG isolation、Poisson helper、DrivingStrategy | S-1-R 比較，S-4 測 RNG。 |
| createVehiclesForTJunction.m | 靜態見 rng(0)，未見恢復 | S-4 調查，不在本次修正。 |

環境變數只列名稱：OTL_SECTION001_V2_SOURCE_ROOT、OTL_P6N1_EVIDENCE_DIR、OPENTRAFFICLAB_*；未讀目前值。外部模擬器由設定注入，參照版本 6e42dee...，本次未進入/執行。可能使用 Global Optimization Toolbox、Automated Driving Toolbox、table/Excel、graphics/exportgraphics/savefig、Java；確切版本待實測。export_data.m 引用 Run012 Details MAT；32 個 CPODE MAT/XLSX 是舊輸出。未見根目錄絕對 Windows 路徑硬編碼是靜態結論，不排除動態依賴。

## 建議目標目錄樹
這是規劃；本次不建立空目錄或搬程式。Research/LocalEvidence/ 是 .gitignore 排除的未來本機證據位置，只在實際產生新研究證據時按需建立；不在本次建立，也不因此搬移既有隔離或歷史資料。
    OpenTrafficLab_Stage2/
    ├─ Optimization/
    │  ├─ GA/
    │  ├─ PSO/
    │  ├─ SA/
    │  ├─ GWO/
    │  ├─ CPODE/
    │  └─ Common/（單一共用目錄；共同 API 留待 S-8）
    ├─ Scenarios/
    │  ├─ Section001/
    │  │  └─ V2/（目前版本；V1 僅未來核准且有研究需求時才引入）
    │  ├─ LegacyFourWay/（獨立舊場景，不代表 Section001/V1）
    │  ├─ LegacyTJunction/（獨立舊場景）
    │  └─ Fixtures/
    ├─ Simulation/{@Node,@DrivingStrategy,+trafficControl,+drivingBehavior}/
    ├─ Testing/{AlgorithmTests,ScenarioTests,IntegrationTests/Section001V2,ManualExamples}/
    │  └─ run_smoke_tests.m（穩定入口）
    ├─ Research/（研究規範、計畫、紀錄範本、索引；LocalEvidence/ 僅供未來新證據按需建立）
    ├─ Analysis/（統計及視覺化程式；S-1-R 確認路徑）
    ├─ ExperimentSnapshots/
    │  ├─ Stage3_Section001/（既有 97 個追蹤檔原位保護）
    │  └─ Historical/CPODE/（S-1-R 規劃歸檔 32 個輸出；本次不建立）
    ├─ Docs/、LICENSES/、根目錄文件/示例

Optimization 放通用搜尋核心及 adapter，不引用特定路口或 Section001 變數。Scenarios 定義場景模型版本、路口、需求、搜尋維度、解碼/可行性及 Cost。Section001/V2 是現行版本；若未來核准研究舊模型，才建立 V1；V1/V2 是場景模型版本，程式修訂仍由 Git Commit 識別。LegacyFourWay、LegacyTJunction 各自保留來源與用途，不視為 Section001/V1。Simulation 提供路網、車輛、號誌及動態。Testing 驗證算法、場景、整合。Research 管研究規範、計畫、紀錄範本及證據索引；Analysis 管統計與視覺化；ExperimentSnapshots 管歷史來源。依賴方向建議 Testing → Optimization + Scenarios → Simulation；Optimization core 不依賴 Scenarios/Testing。

## 檔案搬移對照規劃
| 現路徑 | 建議目標/動作 | 驗證與限制 |
|---|---|---|
| Optimization/GA/run_ga.m | 原位。 | 核目標函式、Toolbox、which。 |
| Optimization/PSO/run_pso.m | 原位。 | 核 RNG、Toolbox、輸出。 |
| Optimization/SA/run_sa.m | 原位。 | 保留 RNG stream。 |
| Optimization/GWO/run_gwo.m | 原位。 | 保留自訂 local GWO_Core 同檔。 |
| Optimization/CPODE/CPO_DE_Optimizer.m、run_cpo10/11/12.m | 原位。 | core 保持場景無關。 |
| Optimization/CPODE 內 12 個 Convergence XLSX、10 個 Details MAT、10 個 Best Simulation XLSX | S-1-R 規劃移至 ExperimentSnapshots/Historical/CPODE/。 | 搬前建完整 Manifest；比對來源/目標檔名、路徑、大小、SHA-256、來源 Commit、可確認研究來源及限制。內容和 SHA 必須一致，不改 MAT/XLSX、不補造設定、不宣稱缺原始 Log 的資料可完整重現。核對讀取者及輸出編號防覆寫。 |
| Optimization/START_HERE2.m | S-1-R 規劃移至 Scenarios/LegacyFourWay/Objective/；依 caller 更新路徑。 | 優先更新可安全修改的呼叫者；只有正式程式/回歸測試/必要外部契約實際依賴舊路徑時才留薄 wrapper，並驗證不遞迴、不 shadow。 |
| Optimization/run_START_HERE2.m | 確認型態後規劃移至 Testing/ManualExamples/。 | 核 CWD/輸出及可更新的呼叫者；只有找到必要既有依賴才留 wrapper；歷史追溯由 Git branch/history 及搬移索引保存。 |
| Optimization/Section001V2/section001_v2_config.m | Scenarios/Section001/V2/ 同名。 | 保留 V2 來源。 |
| Optimization/Section001V2/decode_section001_v2_candidate.m | Scenarios/Section001/V2/ 同名。 | 比較 bounds、rounding、週期。 |
| Optimization/Section001V2/make_section001_v2_objective.m | Scenarios/Section001/V2/ 同名。 | 保留外部 Commit/dirty、which/feval。 |
| Optimization/Section001V2/run_p6n1_minimal_validation.m | Testing/IntegrationTests/Section001V2。 | 修 root 深度/證據路徑。 |
| Optimization/Section001V2/run_p6n2_cpode_integration.m | Testing/IntegrationTests/Section001V2。 | 修 CPODE path/CWD/budget。 |
| Optimization/Section001V2/run_p6n3_pso_integration.m | Testing/IntegrationTests/Section001V2。 | 核 PSO/Toolbox/cd cleanup。 |
| Optimization/Section001V2/run_p6n4_ga_integration.m | Testing/IntegrationTests/Section001V2。 | 核 GA/Toolbox/root。 |
| Optimization/Section001V2/run_p6n5_sa_integration.m | Testing/IntegrationTests/Section001V2。 | 核 SA/Toolbox/RNG/cleanup。 |
| Testing/createDrivingScenario.m | Scenarios/Fixtures 或 LegacyFourWay，依 caller 確認。 | 優先更新 caller；只有證明必要的舊路徑依賴時才保留薄 wrapper。 |
| Testing/createFourWayJunctionScenario.m、createFourWayJunctionNetwork.m、createVehiclesForFourWayJunction.m | Scenarios/LegacyFourWay。 | 核引用/RNG。 |
| Testing/createTJunctionScenario.m、createTJunctionNetwork.m、createVehiclesForTJunction.m | Scenarios/LegacyTJunction。 | 核引用/rng(0)。 |
| Testing/run_smoke_tests.m | 原位。 | 保留 Quick/Core 及 required-files/which 契約。 |
| Testing/test.m、testFourWayjunction.m、testTjunction.m | Testing/ManualExamples，保留原檔名。 | 先核腳本相依/輸出。 |
| Testing/T-Junction-with-lights-trimmed.gif | ManualExamples 同資產或原位。 | 核 README 連結。 |
| 根 @Node/@DrivingStrategy、+trafficControl/+drivingBehavior、roadDistanceToCenterAndLeft.m | Simulation 對應 class/package。 | 保名稱，核 dispatch/caller。 |
| initializeOTLScenario.m | Simulation/ 同名。 | S-1-R 先更新可安全更新的呼叫者；僅有必要既有依賴時保留根位置 wrapper；核 dispatch/path，避免重複實作。 |
| Optimization/export_data.m、plot_results.m | 獨立 Analysis/ 模組；具體子路徑由 S-1-R 確認。 | Research 專注研究管理文件及索引；Analysis 放統計/視覺化程式。核 CWD、MAT/XLSX 歷史讀取者與輸出位置；只在實際必要時留入口 wrapper。 |
| README/SECURITY/AGENTS/Docs/LICENSES/license/MLX | 原位。 | 保引用與授權。 |
| ExperimentSnapshots/Stage3_Section001 全目錄 | 永久原位。 | 97 項不搬、不改、不加 MATLAB path。 |

表涵蓋主要 MATLAB 程式及全部八個 Section001V2 檔案；是規劃，不是搬移。完整呼叫圖仍須 S-1-R 前核對。
## 保留、外部模擬器及相容性
ExperimentSnapshots/Stage3_Section001 的 97 個追蹤檔原位保留。CPODE 32 個舊輸出是規劃移入 ExperimentSnapshots/Historical/CPODE/的指定歷史資料；只依 S-1-R Manifest 搬移，保留檔名、內容、大小、SHA-256、來源 Commit/研究來源/限制，不修改檔案內容。Section001 是場景，V2 是現行場景模型版本；未來只有核准且有研究需求才引入 V1，不建立空的 V1/V3/Section002/003。LegacyFourWay、LegacyTJunction 各自保留來源及用途，不併入 Section001/V1。
相容入口採最小必要原則：可安全更新呼叫者時直接更新引用；只有正式程式、回歸測試或明確必要外部契約實際依賴舊路徑時才保留薄 wrapper。每個 wrapper 記錄依賴證據並驗證不遞迴、不 shadow、不複製實作。Testing/run_smoke_tests.m 保留為穩定回歸入口。START_HERE2 等其他入口由 S-1-R 根據實際呼叫圖決定是否保留 wrapper；舊入口的歷史追溯由 Branch1、Branch2、Git 歷史及搬移索引負責。
外部模擬器不複製/下載/修改；Section001V2 介接需保留來源 Commit/Tree、dirty check、注入路徑及授權依據。

## S-1、S-1-R、S-8
S-1 封存受保護 worktree 的 branch/Commit/Tree/status/upstream、算法/場景/Cost SHA、refs/tags、環境/Toolbox、三種歷史基準、CPODE 32 個歷史輸出清單/Manifest 及其他既有證據索引；區分歷史文字報告/原始 Log，禁止覆寫。
S-1-R 在 S-1 後、S-2 前：核准逐檔表並留前後 SHA；只改必要 addpath/fullfile/mfilename/CWD/load/save/which/輸出路徑；比對算法、場景、解碼、Cost；先為 32 個 CPODE 輸出建立完整 Manifest，搬至 ExperimentSnapshots/Historical/CPODE/ 後核檔名、大小、SHA、來源 Commit、來源/限制及搬移清單；分析 export_data.m、plot_results.m 和其他讀取者；測 runner Run 編號防覆寫是否仍辨識歸檔檔案並設計新輸出識別，本次 S-0-C 制度驗收不修改 runner。Wrapper 僅限證明有必要的舊呼叫契約；可更新 caller 時不新增 wrapper。保留 Testing/run_smoke_tests 穩定入口，掃描重名/shadowing；另行授權後執行 Quick/Core、固定條件重整前後比較及 P6N1–N5 入口驗收；核 97 個 snapshots/內容、其他歷史 refs/worktrees。Main 基準：PhaseSeconds [15 15 15 15]、Cost 7321 秒、TotalGeneratedCars 77、EnteredCount 64、VirtualQueueCount 13、NoMotionStrategyCount 0、RNG Isolation True。未授權/未執行不可宣稱通過。本次不搬移程式或輸出。
S-1-R 僅整理目錄及必要路徑，不取代 S-8。S-8 才定義 Bounds、候選編碼、Objective contract、初始化、Optimizer RNG、預算、停止、回傳/統計/錯誤語意，以五種 adapter 驗收；核心不依賴 Section001。

## 本次不做、待決與限制
本次只局部修訂授權的研究管理文件與 .gitignore；不搬/改名/建立 LocalEvidence 或其他目標空目錄，不改算法/Cost/交通/測試程式/模擬器，不執行 MATLAB/Quick/Core/Solver/Fixture/Simulator，不改 snapshots、不複製專題。
待決：必要 wrapper 名單及保留期、Legacy 場景具體歸屬、createDrivingScenario 位置、MATLAB class/package 搬移可行性、Analysis 實際子目錄、新實驗輸出定位、CPODE 歷史輸出備份、大型證據獨立備份位置、MATLAB/Toolbox 環境、Seed/MaxFE/Population/Iteration/容差/重複數、Section001 命名及 Cost/限制版本、外部模擬器相容性。
靜態搜尋不能確認 MATLAB path/CWD、隱式 class/package dispatch、handles、eval、Toolbox、MLX 內嵌內容、外部 API/實際輸出。相對路徑問題是風險推論；S-1-R/S-2 須依授權實測。
