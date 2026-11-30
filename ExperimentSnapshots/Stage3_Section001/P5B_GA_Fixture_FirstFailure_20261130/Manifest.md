# P-5B 歷史失敗 Manifest

## 識別與狀態

- ArchiveID: P5B_GA_Fixture_FirstFailure_20261130
- ResearchEventDate: 2026-11-30
- ActualExecutionStatus: FAIL
- CostType: GA_Fixture_SyntheticCost
- CostUnit: synthetic, not traffic seconds
- RealSimulatorCalls: 0
- AdapterCalls: 0
- MockSimulatorCalls: 0
- GA fitness evaluations recorded: 12
- GA generations reported: 1
- NotionRecord: https://app.notion.com/p/428a020471e381c9bf7aeaeab5c91f82
- SourceRootAliases: MAIN_ROOT=OpenTrafficLab_Git; P5B_ROOT=OpenTrafficLab_P5_Isolated_20261130; LOCAL_P5B_ROOT=P5B_ROOT/P5B_GA_Fixture_20261130_01

## 來源與版本

| 來源 | SHA-256 | 處理 |
|---|---|---|
| MAIN_ROOT/Optimization/GA/run_ga.m | A5F044C1DEC5C2156AC650FFE556FFAA8103FFB59FE8F3DCAEAE9F688D8FC15C | 唯讀來源；未複製 |
| LOCAL_P5B_ROOT/run_p5b_ga_fixture.m | F7AB5646FA72362F73296309E5AE765DF07B19F797B28A02DAD4188A09317586 | 本機原始 Runner；未納入 Git |
| LOCAL_P5B_ROOT/p5b_restore_environment.m | 0FD53A885B43B1086780FE41CE9A23EB6E544401C06E10D93167FA4DC4936506 | 本機原始 helper；未納入 Git |
| LOCAL_P5B_ROOT/launch_p5b_ga_fixture.ps1 | 78010D6A779350D1263344F13124CA3E7884B0D6FF73599DE8E46BF525EF7426 | 本機原始 Launcher；未納入 Git |

## 執行事實與證據層級

- GA 參數：nvars=4；PopulationSize=6；MaxGenerations=1；Optimizer seed=12；InitialPopulationMatrix 首列 [15 15 15 15]；無 InitialScoreMatrix；UseParallel=false；UseVectorized=false；HybridFcn=[]；界限 [10 10 10 10] 至 [15 15 15 15]。
- Fixture 公式：sum((round(rawX)-[12 12 12 12]).^2)。此值為合成 Cost，不代表 Section_001 交通停等資料。
- MATLAB stdout 顯示一代、Func-count=12、最佳合成值 9，且因達到 MaxGenerations 停止。
- 初始候選 [15 15 15 15] 出現在 Candidates CSV，合成 Cost=36。
- Runner 執行順序顯示 Solver MAT 保存與立即讀回檢查已通過；後續 Candidates CSV rawX 的 isequaln 驗收失敗，因此 output.funccount 對帳、Convergence 主流程讀回及 Summary 產生未完成。
- MATLAB_PREFDIR_Restored=False；原值未保存，原因尚未查明。
- MATLAB 退出碼 1。真實 Section_001 呼叫 0；adapter、Mock simulator、particleswarm 呼叫 0。
- 這是既有執行證據摘要，並非重新執行或重新解析 MAT 的結果。

## 原始成果檔完整性

下列 SHA-256 用於本機追溯。檔案未複製至 Git；不得覆寫原件。

| LOCAL_P5B_ROOT 相對路徑 | SHA-256 | 狀態 |
|---|---|---|
| run_p5b_ga_fixture.m | F7AB5646FA72362F73296309E5AE765DF07B19F797B28A02DAD4188A09317586 | 原始 |
| p5b_restore_environment.m | 0FD53A885B43B1086780FE41CE9A23EB6E544401C06E10D93167FA4DC4936506 | 原始 |
| launch_p5b_ga_fixture.ps1 | 78010D6A779350D1263344F13124CA3E7884B0D6FF73599DE8E46BF525EF7426 | 原始 |
| ga_fixture_solver.mat | CCB1174FB71341ED9AAA0A25459A957386989CF26D07C856573402EC6518A379 | 已保存 |
| ga_fixture_candidates.mat | 877CD864EDCDEFE3A94BDD5D35B2D787C85C2F8C9B4543FB964C52E6F3DE8847 | 已保存 |
| ga_fixture_candidates.csv | 0E3F384B97C911AB3077269BB5E42FB1B63234C59C58211881D5992BCC210FEF | 已保存；rawX 讀回驗收失敗 |
| ga_fixture_convergence.mat | D37BB96AF4DC07158FD3CD45768141FE6B6ECFAEC6E6FC0725F8EA769983D449 | callback checkpoint 已保存；主流程讀回未完成 |
| ga_fixture_convergence.csv | E3D2D81D35D568F7C38E1ABB65DDCD999E1B3BF440104495CB97D1EE98032AB5 | callback checkpoint 已保存；主流程讀回未完成 |
| ga_fixture_error.mat | 4AE247C07E27D9D7F6C5CF3A99041CFD4B5F8747453764328152E47A1B2A969E | 錯誤現場 |
| matlab_stdout.txt | 3A76F63E5E7FACB77CEF12BDDD4B8681726F53D7FE195C68E38CE12AE9AD9F42 | 原始 stdout |
| matlab_stderr.txt | 67B64D7B0A2EF6230B6403A8A0E8F5203ADF4504A2845AA242FAFC4D1446BB34 | 原始 stderr |
| matlab_command.txt | 28E2ADD4475718DEB26AEB93EB94A7F32B7CBCFDE12C7B588B0A3040DA4EA953 | 執行命令 |
| matlab_exit_code.txt | F1B2F662800122BED0FF255693DF89C4487FBDCF453D3524A42D4EC20C3D9C04 | 退出碼 1 |
| launcher_environment_restore.txt | 75AC5C9DE376F42DA4F2D44C705C7EF2BAD3CC0590219F4983FB7AB356E9497B | 含 MATLAB_PREFDIR 還原 false |
| ga_fixture_summary.mat | — | 不存在；未產生 |

Preferences、TEMP、TMP 未檢查其內容，亦不納入歸檔。

## 歷史保護

- 只新增失敗文字索引，不把 P-5B 改寫為通過。
- 原始執行檔案保留在 LOCAL_P5B_ROOT；本次不修改或重建。
- 不含組員模擬器、地圖、偏好、暫存、MAT、CSV、Log、憑證或 Token。
- 本 Manifest 記錄事件日期；Git Commit 日期須為實際歸檔時間。
- 本檔案本身不是 P-5B-R1，也不授權後續測試。
