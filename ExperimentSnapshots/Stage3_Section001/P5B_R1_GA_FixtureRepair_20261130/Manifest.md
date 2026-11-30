# P-5B-R1 修復成果 Manifest

## 識別與狀態

- ArchiveID: P5B_R1_GA_FixtureRepair_20261130
- ResearchEventDate: 2026-11-30
- ActualExecutionStatus: PASS_WITH_LIMITATIONS
- PreviousExperiment: P-5B GA Fixture-only, FAIL; preserved separately
- CostType: GA_Fixture_SyntheticCost
- CostUnit: synthetic units, not traffic seconds
- RealSimulatorCalls: 0
- AdapterCalls: 0
- MockSimulatorCalls: 0
- GA calls: 1
- GA Fitness evaluations: 12
- Unique effectiveX count: 10
- NotionRecord: https://app.notion.com/p/428a020471e381c0ac62eb6067bdea1f
- PreviousFailureNotionRecord: https://app.notion.com/p/428a020471e381c9bf7aeaeab5c91f82
- Prior archive commit G3-5-F0: 0cbadc4e6194fcf167e59c22627a1758bf03d94b
- Parent of G3-5-F0: 186a4d193ff94b3b31ae6000ac390a3e4c85a957
- SourceRootAliases: MAIN_ROOT=OpenTrafficLab_Git; P5B_ROOT=OpenTrafficLab_P5_Isolated_20261130; LOCAL_P5B_ROOT=P5B_ROOT/P5B_GA_Fixture_20261130_01; LOCAL_P5BR1_ROOT=P5B_ROOT/P5B_R1_GA_FixtureRepair_20261130_01

## 來源程式 SHA-256

| LOCAL_P5BR1_ROOT relative path | SHA-256 | Git handling |
|---|---|---|
| run_p5b_ga_fixture.m | 5E9C6702FB813BFD401A5678643A72027AED1BF0DE508CD3AF11C5FDAE085288 | Local only; not archived |
| launch_p5b_ga_fixture.ps1 | 3143E142830D686693F598ED8947C317F6019F44CB0B7E37749A857661A8AD95 | Local only; not archived |
| p5b_restore_environment.m | 0FD53A885B43B1086780FE41CE9A23EB6E544401C06E10D93167FA4DC4936506 | Unmodified helper; local only |

Original P-5B Runner SHA-256: F7AB5646FA72362F73296309E5AE765DF07B19F797B28A02DAD4188A09317586. Original P-5B source files and failure evidence remain unchanged. The first-failure archive is P5B_GA_Fixture_FirstFailure_20261130 and remains FAIL.

## GA 設定與實際結果

- MATLAB executable: R2026a installation; batch command recorded without a machine-specific path
- Command: matlab.exe -batch "run_p5b_ga_fixture"
- Verified release: R2026a; the text stdout does not include the Update build string
- Solver: ga; nvars=4
- PopulationSize=6; MaxGenerations=1; Optimizer Seed=12
- InitialPopulationMatrix first row: [15 15 15 15]
- Bounds: [10 10 10 10] to [15 15 15 15]
- Fixture formula: sum((round(rawX)-[12 12 12 12]).^2)
- Initial effectiveX: [15 15 15 15]; SyntheticCost=36
- Best evaluated effectiveX: [10 12 10 11]; fval=9 synthetic units
- exitflag=0; solver stopped because options.MaxGenerations was reached
- output.funccount=12; output.generations=1
- Convergence records: Generation=1, Best=9, FunEval=12
- MATLAB exit code=0; stderr empty
- Distinct effectiveX=10 across 12 successful evaluations; Eval 2/9 and 6/7 are duplicates
- The original solver output MAT is saved and its readback assertions passed in the R1 run. This archive does not independently reopen that MAT file.

## 原始 P-5B FAIL 對照及授權歷程

P-5B remains FAIL: rawX CSV exact comparison failed and MATLAB_PREFDIR_Restored=False. The exact rawX difference and the exact reason for the original environment flag are unresolved. Do not state that CSV precision loss is a proven historical root cause.

The first R1 MATLAB request was rejected because explicit user authorization was absent; MATLAB was not run at that point. The user then explicitly authorized the one-time fixture run, and the formal approval passed. Exactly one R1 MATLAB batch was run; no retry occurred.

## R1 證據 SHA-256

| LOCAL_P5BR1_ROOT relative path | SHA-256 | Bytes | Status |
|---|---|---:|---|
| ga_fixture_solver.mat | 4054CA8DA098753E29D267617AE31EDDD8114198FF5CF368E817CC99659F6F14 | 19072 | Saved; solver fields readback-checked by Runner |
| ga_fixture_candidates.mat | 8C390C9A1236B851154A5A38F26E9426768E4050B4D41AA3C3279B911CA68E20 | 67520 | Saved and readback-checked |
| ga_fixture_candidates.csv | A0168BAC9650750A8C7A2094855876BDEF9190E75C98BB740C078FFE8EAA6414 | 1268 | 12 rows; rawX exact comparison passed |
| ga_fixture_convergence.mat | 598AAF511DE6F11EFC0AD1716E8DAD38EE0EABDA7B5F1DD97385D5E962C09AE0 | 36920 | Saved and readback-checked |
| ga_fixture_convergence.csv | E3D2D81D35D568F7C38E1ABB65DDCD999E1B3BF440104495CB97D1EE98032AB5 | 33 | One iteration row |
| ga_fixture_summary.mat | CD538B18582A697EF6643B10ACB4F93F628ED713700782375B3BFB8891C45FF5 | 36888 | Saved and readback-checked |
| matlab_command.txt | 0D6A0BFE2B8CF7E862C769C3FDE4A7ED31013916C85C415ABCAC1B73E507F61B | 75 | Command record |
| matlab_stdout.txt | B0DEB3F0F02484B2595D17F5E50B99C4BB5ADEF721D3969387B0C27949A4D69E | 539 | Includes GA count, fval, exitflag, generation |
| matlab_stderr.txt | E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855 | 0 | Empty |
| matlab_exit_code.txt | 5FECEB66FFC86F38D952786C6D696C79C2DBC239DD4E91B46729D73A27FB57E9 | 1 | Content: 0 |
| launcher_environment_restore.txt | DF8824F9B56A7F8230C34C4278B852B4D19793EFF432F4C3A418A6AAF51DD7C0 | 69 | Three restore flags True |

## 未納入 Git 的檔案

不提交 Runner、Launcher、helper、MAT、CSV、stdout/stderr、命令、偏好、TEMP、TMP、PROCESS_TEMP、key/certificate、cache、地圖或組員模擬器。完整執行證據留在 LOCAL_P5BR1_ROOT，本地由上述 SHA-256 索引追溯。

## 驗收限制

- P-5B 原始 FAIL 永久保留，R1 不改寫其狀態。
- 第 13 次預算拒絕分支沒有觸發。
- 本次只做單次、一代、固定 Seed 的合成 GA Fixture 測試。
- 尚未呼叫 P-3R adapter、Section_001 Mock 或真實交通模擬器。
- 不形成交通 Cost、交通安全結論或演算法正式效能比較。
- 以上執行資料來自 P-5B-R1 運行及其 Log；Git 歸檔不重新執行 MATLAB。