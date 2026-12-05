# 舊版 SA 合成 Solver Fixture 評估超額失敗

- Event ID: P-6-S2-A/B
- Event date: 2026-12-05
- Status: FAIL

## Method and scope

A/B 隔離 Fixture 使用 MATLAB simulannealbnd 與合成目標，不呼叫 Adapter、Mock 或交通 Simulator。

## Recorded result

保存的歷史診斷顯示 ObjectiveAttempts=13、SolverFunctionEvaluations=13，超出設定 12 次的預算；第 13 筆為有效合成成本紀錄，主要診斷識別碼為 P6S2:LedgerMismatch。

## Settings

四維；上下界 10–15；初始 [15 15 15 15]；Optimizer Seed=12；Proposal Seed=101；MaxIterations、MaxFunctionEvaluations、MaxStallIterations 均為12。合成成本不是交通等待時間。

## Evidence and limits

Local evidence alias: LOCAL_P6_S2_AB=OpenTrafficLab_P6_Isolated_20261205/P6S2_AB_SA_SolverFixture_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

這是合成 Fixture 的 FAIL，不是真實交通模擬結果。不可因後續修正而改判；P-6-S2-C 未開始。
