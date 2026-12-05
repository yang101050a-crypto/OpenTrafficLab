# P-6-S2-A/B — Manifest

- Event: 舊版 SA 合成 Solver Fixture 評估超額失敗
- Event date: 2026-12-05
- Status: FAIL
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: A/B 隔離 Fixture 使用 MATLAB simulannealbnd 與合成目標，不呼叫 Adapter、Mock 或交通 Simulator。
- Parameters: 四維；上下界 10–15；初始 [15 15 15 15]；Optimizer Seed=12；Proposal Seed=101；MaxIterations、MaxFunctionEvaluations、MaxStallIterations 均為12。合成成本不是交通等待時間。
- Result: 保存的歷史診斷顯示 ObjectiveAttempts=13、SolverFunctionEvaluations=13，超出設定 12 次的預算；第 13 筆為有效合成成本紀錄，主要診斷識別碼為 P6S2:LedgerMismatch。
- Local evidence alias: LOCAL_P6_S2_AB=OpenTrafficLab_P6_Isolated_20261205/P6S2_AB_SA_SolverFixture_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 這是合成 Fixture 的 FAIL，不是真實交通模擬結果。不可因後續修正而改判；P-6-S2-C 未開始。

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| README.md | 2334 | 73D6B51D6AB2B11E299378F9F021935BEE0821A1EC5F5C9C1881B226A4D8E76C |
| RUN_EVIDENCE/exit_code.txt | 3 | F1B2F662800122BED0FF255693DF89C4487FBDCF453D3524A42D4EC20C3D9C04 |
| RUN_EVIDENCE/p6s2_ab_preflight_report.txt | 242 | B5D53D30684727C5725BCAE8E8DE2A5089AE04AA2E63E26103A852AB6E9C8E10 |
| SYNTHETIC_SA_SOLVER_FIXTURE/p6s2_candidates.csv | 898 | 6CEB4B93B8CB227AE6A55BE2BA0B3A375A321997CC9CFF3B8140FA04368E3C24 |
