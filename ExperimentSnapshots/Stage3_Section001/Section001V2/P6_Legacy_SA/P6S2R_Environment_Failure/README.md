# 舊版 SA 預算修復後環境隔離預檢失敗

- Event ID: P-6-S2-R
- Event date: 2026-12-05
- Status: FAIL

## Method and scope

隔離程序保留先前 13 次評估診斷及合成預算守門元件測試；預定先通過環境預檢再執行合成 Solver Fixture。

## Recorded result

RUN_EVIDENCE 顯示 P6S2R:EnvironmentIsolationInvalid，Gate A=0、Gate B=0、SolverSearches=0、Simulator=0；環境還原標記為1。

## Settings

預定 12 次預算、Optimizer Seed=12、Proposal Seed=101；沒有進入 Solver 搜尋。

## Evidence and limits

Local evidence alias: LOCAL_P6_S2_R=OpenTrafficLab_P6_Isolated_20261205/P6S2R_SA_EvalBudgetRepair_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

整體工作維持 FAIL。保留既有診斷與元件測試，不續修 P-6-S2-R，也不開始 P-6-S2-C。Preferences 內含金鑰／憑證，不複製。
