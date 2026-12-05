# P-6-N4-GA — Manifest

- Event: GA 新版共同場景初步整合
- Event date: 2026-12-05
- Status: PASS_WITH_LIMITATIONS
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 重用 MATLAB ga、原生菁英保留、重複個體 Fitness 重用，以及 N1 共用介面；沒有修改 GA 核心或 N1–N3 檔案。
- Parameters: PopulationSize=4；MaxGenerations=2；EliteCount=1；Optimizer Seed=12；初始族群沿用 N2／N3；不修改 Solver 狀態。
- Result: Objective calls=11；真實 Simulator=9；不可行候選=2；Exit Code=0；GA 到達 MaxGenerations 正常停止。最佳 rawX=[20 10 20]，effectiveX=[20 10 20 10]，真實 Cost=800.80 秒，且最佳方案已在初始族群中。
- Local evidence alias: LOCAL_N4=OpenTrafficLab_P6N4_GA_Evidence_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 只代表新版共同介面初步串接；不代表 GA 性能或跨場景穩定性。Elapsed=222.442 seconds.

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| matlab_batch.log | 3656 | C7D99A62FB33DD0EC1483919861D3A890F41C6FD410052037A670DC2EE8D0CD4 |
| ga_solver_outputs.mat | 18944 | C0270DD831D877A88058861B2CC95FAA591F767F79C06178BDD740AE2D4A5745 |
| candidate_records.csv | 1618 | 79C18592D7B13EAF94FC11F44EB0884CD38E516B9C243A432A5CA7139B3695B6 |
| ga_convergence.csv | 198 | C41B1FBB33D16280898E38FC1F9528E9A19EB38C7C4C96A8944FA75DE06B39B8 |
| ga_output_callback.csv | 351 | FEBBDE23B46EBABE81454F15B59CD5F48042224A0E62A3936979122C27A3E84C |
| simulator_call_ledger.csv | 1342 | CEFE3E8064E5DBD63B8653B6F330F69B63EAE9555BB167E1A88D7CBE5D8D83E2 |
| source_sha256.csv | 2189 | EDC5F9160FC248B663C2505F935FD377CFE9AC88EBB13B554B4F64930D027584 |
