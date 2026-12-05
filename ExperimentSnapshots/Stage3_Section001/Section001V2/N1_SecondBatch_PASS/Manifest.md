# P-6-N1-02 — Manifest

- Event: 共同介面第二次 MATLAB Batch 成功
- Event date: 2026-12-05
- Status: PASS
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 在 decoder_case 回傳簽章修正後，執行一次 MATLAB R2026a batch。
- Parameters: 新版 Simulator commit 6e42dee5410ea7913260eb15cd0c345415990655；固定週期 78 秒、模擬 120 秒；Traffic Seed=7；enableVisualization=false。
- Result: 8 項 Decoder 驗證通過；兩次真實 Simulator 呼叫：基準 [15 15 15 15] Cost=833 秒，替代 [14 16 15 15] Cost=832 秒。Solver calls=0；Exit Code=0；path、RNG、figures 還原旗標為真。
- Local evidence alias: LOCAL_N1_PASS=OpenTrafficLab_P6N1_Evidence_20261205_02
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 僅驗證共同場景介面，不是最佳化結果。Batch wall elapsed=50.803 seconds; internal reported elapsed=42.7302652 seconds.

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| p6n1_summary.txt | 665 | B3EF7718CB4BD27A029B79158FB1B3C5708AC3927BD7F26FE589FF9FFE7D6218 |
| matlab_exit_code.txt | 3 | 13BF7B3039C63BF5A50491FA3CFD8EB4E699D1BA1436315AEF9CBE5711530354 |
| matlab_batch.log | 873 | BC0B4FE1FEFFB4A057DDA1CE7CADF963AB7F8AFCA8853CE1138FBC1EBAA5A8F3 |
| decoder_checks.csv | 666 | D4143F0881F81D1A2434E478CF61019EFDD2407D11EF7C6D2B01E31AE465D460 |
| simulator_evaluations.csv | 477 | 3625C1ACFCFAA4B419E881EB0C6EA887D131799F4871FAA288C73858BFBB8C3E |
| source_sha256.csv | 2189 | EDC5F9160FC248B663C2505F935FD377CFE9AC88EBB13B554B4F64930D027584 |
