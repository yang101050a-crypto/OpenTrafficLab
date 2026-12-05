# P-6-N3-PSO — Manifest

- Event: PSO 新版共同場景初步整合
- Event date: 2026-12-05
- Status: PASS_WITH_LIMITATIONS
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 重用 MATLAB particleswarm 與 N1 共用場景介面；沒有 PSO 核心或 N1／N2 程式修改。
- Parameters: nvars=3；SwarmSize=4；MaxIterations=2；Optimizer Seed=12；UseParallel=false；UseVectorized=false；HybridFcn=[]；Traffic Seed=7。
- Result: Solver funccount=12；真實 Simulator=7；不可行候選=5；至少一個初始族群後的合法候選完成模擬。最佳 rawX 約 [24.3007 10.4099 10.0541]，effectiveX=[24 10 10 16]，真實 Cost=744.80 秒。
- Local evidence alias: LOCAL_N3=OpenTrafficLab_P6N3_PSO_Evidence_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 五個不可行候選以 Inf 表示並消耗 Solver 評估而不呼叫 Simulator；Inf 會影響族群平均統計。一次串接結果，不作排名。Elapsed=167.463 seconds.

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| matlab_batch.log | 2747 | BF3402A31DD685D725FB0F78989C44629D62E46CFACAFDD2290A50C21AB89BB1 |
| solver_raw.mat | 17880 | F112A00C1C533EA5DB0EBBAE5A868D24CDBFBF745001905AF8EC766EF203253E |
| candidate_records.csv | 2195 | 6A6B3A2D1F273DEF0661093DACB0C7E804FD47098170D784E1728B339CE66FDA |
| pso_convergence.csv | 84 | F11CA21E50BE2B45D0D557C5B110F196BD59BEE8B78F11B3D20119C9B1D2341B |
| simulator_call_ledger.csv | 1569 | EDFA012BFDD3C213EAC2237ED36AE553F1495611120A8D8C511636CDF7E916A7 |
| source_sha256.csv | 2189 | EDC5F9160FC248B663C2505F935FD377CFE9AC88EBB13B554B4F64930D027584 |
