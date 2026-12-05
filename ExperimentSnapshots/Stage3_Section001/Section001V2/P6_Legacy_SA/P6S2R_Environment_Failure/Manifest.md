# P-6-S2-R — Manifest

- Event: 舊版 SA 預算修復後環境隔離預檢失敗
- Event date: 2026-12-05
- Status: FAIL
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 隔離程序保留先前 13 次評估診斷及合成預算守門元件測試；預定先通過環境預檢再執行合成 Solver Fixture。
- Parameters: 預定 12 次預算、Optimizer Seed=12、Proposal Seed=101；沒有進入 Solver 搜尋。
- Result: RUN_EVIDENCE 顯示 P6S2R:EnvironmentIsolationInvalid，Gate A=0、Gate B=0、SolverSearches=0、Simulator=0；環境還原標記為1。
- Local evidence alias: LOCAL_P6_S2_R=OpenTrafficLab_P6_Isolated_20261205/P6S2R_SA_EvalBudgetRepair_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 整體工作維持 FAIL。保留既有診斷與元件測試，不續修 P-6-S2-R，也不開始 P-6-S2-C。Preferences 內含金鑰／憑證，不複製。

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| README.md | 2595 | 2792DEED2124F50A2D15229010B746955605DB7885AA8EFAE434FD8FC2C41673 |
| HISTORICAL_DIAGNOSIS/p6s2r_historical_diagnosis.txt | 382 | 79B5AA593EC9354E21883AF03646A87F83BC4543D0693B878BFDEF0C5B235196 |
| RUN_EVIDENCE/exit_code.txt | 3 | F1B2F662800122BED0FF255693DF89C4487FBDCF453D3524A42D4EC20C3D9C04 |
| RUN_EVIDENCE/p6s2r_preflight_report.txt | 365 | 460130DB8EC87ACAB63EA017695B92CB0CD847CC08EB6CEEAF12D552189D46CD |
| SYNTHETIC_BUDGET_TEST/p6s2r_budget_component_tests.txt | 124 | B854700F0FE5A7CB0697AFDDB81328DD15809A24B7F5AF617021020895989D69 |
