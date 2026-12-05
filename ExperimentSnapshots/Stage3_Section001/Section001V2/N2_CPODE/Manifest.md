# P-6-N2-CPODE — Manifest

- Event: CPO-DE 新版共同場景初步整合
- Event date: 2026-12-05
- Status: PASS_WITH_LIMITATIONS
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 重用 CPO_DE_Optimizer.m 和 N1 共用場景 Decoder／ObjectiveFcn；未修改核心。
- Parameters: PopulationSize=4；MaxFEs=12；F=0.5；CR=0.8；RandomSeed=12；Traffic Seed=7；初始族群四列；不設定 MaxIterations。
- Result: Solver FEs=12；Objective calls=12；真實 Simulator=11；不可行候選=1；Simulator failures=0。最佳 rawX=[20 10 19]，effectiveX=[20 10 19 11]，真實 Cost=799.80 秒。
- Local evidence alias: LOCAL_N2=OpenTrafficLab_P6N2_CPODE_Evidence_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 一次小規模串接，不是正式穩定化或效能結論。文字證據未單獨保存 batch elapsed 數值。

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| matlab_batch.log | 3389 | A3551509538C3437383B78747FD49554A0E4D8718F0707926CF0B07F12A6B3E8 |
| raw_solver_result.mat | 12280 | DE021E130E759953F6671C5526DFEB56994FB962828CAF204FADFD72F560A01A |
| candidate_records.csv | 1217 | 0C1B18594E932A107516964DB74360BB8990544BC3AA211E62D456D244BDE635 |
| simulator_call_ledger.csv | 1188 | 89BD831A38BB975C5222DBC2A98153E23976BC70F5622655FD6D2BA6EB98DFD6 |
| source_sha256.csv | 2189 | EDC5F9160FC248B663C2505F935FD377CFE9AC88EBB13B554B4F64930D027584 |
