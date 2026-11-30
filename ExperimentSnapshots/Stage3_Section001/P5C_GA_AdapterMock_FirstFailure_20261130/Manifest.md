# P-5C GA Adapter Mock 首次 FAIL Manifest

## 識別與狀態

- ArchiveID: P5C_GA_AdapterMock_FirstFailure_20261130
- ResearchEventDate: 2026-11-30
- ActualExecutionStatus: FAIL
- FailureStage: MATLAB parse, before runner body
- CostType: GA_AdapterMock_SyntheticCost
- ActualFitnessEvaluations: 0
- AdapterCalls: 0
- MockSimulatorCalls: 0
- RealSimulatorCalls: 0
- GitHubBaseCommit: dae7f944e6c7b08a3c7e376fa44b66f05ed275ca
- SourceRootAliases: MAIN_ROOT=OpenTrafficLab_Git; P1_ROOT=OpenTrafficLab_P1_Isolated_20261123; P3R_ROOT=OpenTrafficLab_P3_Isolated_20261123/P3_Section001_CPODE_20261123_02; P5_ROOT=OpenTrafficLab_P5_Isolated_20261130; LOCAL_P5C_ROOT=P5_ROOT/P5C_GA_AdapterMock_20261130_01
- NotionRecord: 待同步；本次任務禁止 Notion 更新，未確認 P-5C 專屬紀錄連結。

## 測試設定與結果

原定流程為 MATLAB ga → GA ObjectiveFcn → P-3R Adapter → 合成 Mock Simulator。GA 設定為 PopulationSize=6、MaxGenerations=1、Optimizer Seed=12、四維範圍 10–15，最多 12 次合成評估／對應 Adapter 與 Mock 呼叫嘗試。MATLAB batch 實際啟動一次，退出碼 1，stdout 為空。

MATLAB 在 run_p5c_ga_adapter_mock.m 第 221 行、Column 16 報錯：Global or persistent variables must be declared in the same scope where they are first used. Move the declaration for variable 'P5C_MOCK_STATE' to the outermost function before its first use. 外層函式已宣告 global P5C_MOCK_STATE，巢狀 objectiveFcn 又宣告同一 global，造成解析錯誤。Runner 主體未執行，GA／ObjectiveFcn／Adapter／Mock／真實 simulator 呼叫均為 0；沒有有效 Cost 或最佳解。其他巢狀函式的解析狀態未驗證。

首次核准請求因命令換行格式比對問題，在 MATLAB 啟動前停止；之後經正式核准只啟動一次 MATLAB。失敗後未修補、未重跑。

Launcher 紀錄父程序環境變數 MATLAB_PREFDIR、TEMP、TMP 均未改變，且無 MATLAB 程序殘留。Runner 內部環境清理未執行、未驗證。

Runner provenance: the Runner SHA below identifies the version actually delivered to MATLAB after the pre-run report-output path/content adjustments; it is not an earlier draft.

## 來源版本與 SHA-256

| 來源根別名／相對路徑 | SHA-256 | 性質與處理 |
|---|---|---|
| MAIN_ROOT/Optimization/GA/run_ga.m | A5F044C1DEC5C2156AC650FFE556FFAA8103FFB59FE8F3DCAEAE9F688D8FC15C | 正式 GA 來源，只讀，未複製 |
| P3R_ROOT/section001_evaluate.m | 9A3009E5C3FAAE3F7EC18DAE9F5E27AC41CF6CCA88F35D65CFE6F8B2F651CC09 | P-3R adapter 相依來源，只讀，未複製 |
| P1_ROOT/02_模擬核心/runWuProjectV2Simulation.m | 18A4902511B4C4E70AB373D1B4504FB712582A55903244910E6E6A4AE142F019 | 真實 simulator 相依來源；本次呼叫 0，未複製 |
| LOCAL_P5C_ROOT/run_p5c_ga_adapter_mock.m | B66010AB3F2A5A97698CED0449E561E24C40F4BB2D929E19C8B8B5FDEA3EA8E2 | 實際交付 MATLAB 解析的 Runner；本機保留，未納入 Git |
| LOCAL_P5C_ROOT/MockSimulator/runWuProjectV2Simulation.m | BDE75D9979E651A4FADBCA7D24A3A1F21EDDD7CF12FEE0EEFBB20217B49E0FED | 合成 Mock；本機保留，未納入 Git |
| LOCAL_P5C_ROOT/p5c_restore_environment.m | C159BA18433FC4D18316CF178EBEE29E16A2660117D96C20B6C6D4E2F66F9B67 | cleanup helper；本機保留，未納入 Git |
| LOCAL_P5C_ROOT/launch_p5c_ga_adapter_mock.ps1 | 5B39C7E7376C24A06EACBCB35AEF0F4F2C834DA72D9500B83A3B2FA56A0DF3CD | Launcher；本機保留，未納入 Git |
| LOCAL_P5C_ROOT/p5c_source_manifest.txt | B01C0FA88FE9278A49B1C904E6751A005B8068825146DB99C5BE594DD51B8539 | 執行前來源記錄；本機保留，未納入 Git |

## 原始執行證據 SHA-256

| LOCAL_P5C_ROOT 相對路徑 | SHA-256 | 備註 |
|---|---|---|
| p5c_matlab_command.txt | CA0B44523BA1B73D39F5107BCB228DFB7818ED5A82FE5AF598716BC5E624696B | 實際命令記錄 |
| p5c_matlab_stdout.txt | E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855 | 空檔 |
| p5c_matlab_stderr.txt | D0D8934EBCA4B07FE193E34AEE890A56B5966E11FC83E4998FEB21338F6BFB7D | 解析錯誤與 MATLAB batch 退出訊息 |
| p5c_exit_code.txt | 6B86B273FF34FCE19D6B804EFF5A3F5747ADA4EAA22F1D49C01E52DDB7875B4B | 內容為 1 |
| p5c_launcher_environment.txt | E6334D3768FE74C5E8C64CF90EC1687D90A88B13D6846E2330C03C5D12387534 | 父程序環境變數與 MATLAB 程序狀態 |
| p5c_source_manifest.txt | B01C0FA88FE9278A49B1C904E6751A005B8068825146DB99C5BE594DD51B8539 | 執行前來源記錄 |

## 歸檔範圍與保護

本次 Git 只保存本目錄 README、Manifest 及 Stage3_Section001/Evidence_Index.md 的一筆附加索引。原始 Runner、Mock、Launcher、cleanup helper、MAT／CSV、完整 stdout／stderr／diary、Preferences、TEMP、TMP、PROCESS_TEMP、使用者絕對路徑及任何憑證均不納入 Git。原始 P-5C 檔案保持本機原狀。

本記錄只保存 P-5C 第二階段首次 MATLAB 解析 FAIL。P-5C 第一階段檔案準備的 PASS_WITH_LIMITATIONS 不代表執行成功；不得改寫既有 P-5B FAIL 或 P-5B-R1 PASS_WITH_LIMITATIONS 歷史。