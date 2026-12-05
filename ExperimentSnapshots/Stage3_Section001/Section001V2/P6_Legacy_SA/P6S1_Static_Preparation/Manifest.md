# P-6-S1 — Manifest

- Event: 舊版 Section_001 SA 隔離 Runner 靜態準備
- Event date: 2026-12-05
- Status: STATIC_PREPARATION（未執行 MATLAB）
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 隔離 SA Runner、整數鄰域、預算守門及環境保護程式已完成靜態整理；依原始 README，MATLAB、SA、Adapter 及交通 Simulator 均未執行。
- Parameters: InitialTemperature=1500；temperatureexp；acceptancesa；ReannealInterval=40；MaxIterations=12；MaxFunctionEvaluations=12；Traffic Seed=7。這是舊場景準備，不是新版共同場景結果。
- Result: 舊場景以四維時相 [15 15 15 15]、各相 10–15 秒且無固定總綠燈為準；初始設定 12 次 FEs 上限，另有 Proposal Seed 101。
- Local evidence alias: LOCAL_P6_S1=OpenTrafficLab_P6_Isolated_20261205/P6S1_SA_Section001_OldScenario_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 靜態檢視不代表 MATLAB 語法或執行驗證。來源 Runner 和外部模擬器未納入公開 Repository。

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| README.md | 4598 | B2AE3CEAD75B5F17B21F1CB59DDE7CD26DA188385191723912C814F9BC4111BA |
| p6s1_source_manifest.txt | 3224 | 0EC57ED73EE439FEE5A981F0203620B38574E98C050F9F3F094A47B22C3BFF04 |
