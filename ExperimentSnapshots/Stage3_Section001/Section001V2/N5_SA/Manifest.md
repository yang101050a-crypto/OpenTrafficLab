# P-6-N5-SA — Manifest

- Event: SA 新版共同場景初步整合
- Event date: 2026-12-06
- Status: PASS_WITH_LIMITATIONS
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 使用 simulannealbnd 和合法整數交換鄰域；共用 N1 Decoder／ObjectiveFcn；OutputFcn 在安全門檻停止。
- Parameters: Optimizer Seed=12；Proposal Seed=101；InitialTemperature=1500；TemperatureFcn=temperatureexp；AcceptanceFcn=acceptancesa；ReannealInterval=40；MaxIterations=10；MaxFunctionEvaluations=11；硬上限 12；Traffic Seed=7。
- Result: Objective calls=10；真實 Simulator=10；不可行候選=0；Exit Code=0。最佳 rawX=[24 10 12]，effectiveX=[24 10 12 14]，真實 Cost=746.80 秒，比共同介面基準 833 秒低 86.20 秒。OutputFcn 在 funccount=10 停止；exit message 表示由 output／plot function 停止，不代表數學收斂。
- Local evidence alias: LOCAL_N5=OpenTrafficLab_P6N5_SA_Evidence_20261206_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 安全停止符合預算設計；單次小規模初步整合，不與其他演算法作正式比較。Elapsed=224.710 seconds.

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| matlab_batch.log | 3438 | BEBF625E25847444834F22BFEB930EC72ED52A6733FF568582957268D6B11E83 |
| matlab_run_metadata.txt | 442 | 6B9B65A8A0CE7D4327505FAD0AD2A9136DB2CD7ACC40FD1B2AB423F57FC3BF95 |
| sa_solver_outputs.mat | 18224 | E805EA69A5775828370D6AB05C730D52D0D1F3A032AC3EBCF200C25141A2F600 |
| candidate_records.csv | 1282 | C2303E70A9E26C761FCF6B42836536E2F47766A0B025E49E20C1A0B916B7BE29 |
| sa_convergence.csv | 1119 | 198922DEA736CAB759288F58277287A59FA8E6C32A92149C9E212E90C9653316 |
| sa_output_callback.csv | 1485 | 977471EE0B93EF849EB35786507313715F7A9D8742C833BA00C654214EC85311 |
| sa_proposal_records.csv | 1392 | 8AB1238F0038C3574EB20D02616317D32F55D070D9EC1B5934FFBDA931EA860A |
| simulator_call_ledger.csv | 1188 | F5E3C92188C8DFCD53A4F7069208F24237CABA167361A354E30158398DF3A675 |
| source_sha256.csv | 2189 | EDC5F9160FC248B663C2505F935FD377CFE9AC88EBB13B554B4F64930D027584 |
