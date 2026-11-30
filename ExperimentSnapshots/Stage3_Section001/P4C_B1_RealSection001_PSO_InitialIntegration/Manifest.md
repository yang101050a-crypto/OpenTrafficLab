# P-4C-B1 real Section_001 PSO integration manifest

- Experiment ID: P4CB1_RealSection001_PSO_InitialIntegration
- Research event date: 2026-11-30
- Stage: OpenTrafficLab Stage 3, initial Section_001 integration
- ActualExecutionStatus: PASS_WITH_LIMITATIONS
- MATLAB: R2026a Update 5 (26.1.0.3346908)
- Solver: MATLAB particleswarm
- Cost: Section001_AccumulatedStoppedSeconds = result.totalWaitSeconds; unit: seconds
- Simulator source commit: 89244ed69813172b51ebede62f01b97b69c5da97
- OpenTrafficLab main baseline: 1769bcd6e5ed93a4a1dd080f39374502f4df9ce0
- Experiment branch base before this archive: 2f51377b1b86d62f880be1e8a07a8b408e9e4386

## Settings

PSO: nvars=4; SwarmSize=6; MaxIterations=1; optimizer seed=12; initial swarm first row=[15 15 15 15]; LB=[10 10 10 10]; UB=[15 15 15 15]; UseParallel=false; UseVectorized=false; HybridFcn=[]. effectiveX=round(rawX).

Traffic: simulationSeconds=78; inflow=[300 300 300 300]; turnWeights=[20 60 20]; motorcycleShare=0.35; playbackSpeed=0; showPaths=false; carFollowingModel=Gipps; traffic seed=7 inside simulator. Phase order=[EW_through, EW_protected_left, NS_through, NS_protected_left].

## Observed outcome

- Objective evaluations: 12; valid Cost returns: 12.
- Real simulator attempts/completions: 12/12; output.funccount=12.
- Initial effectiveX=[15 15 15 15], Cost=545.300000000052 seconds.
- Best evaluated row: EvalID=6; BestRawX=[10.0728748124271 10.6860466067804 10.0112961675926 10.8035837656279]; BestEffectiveX=[10 11 10 11]; Fval=319.550000000038 seconds.
- output.iterations=1; exitflag=0; actual OutputFcn convergence CSV has one row: Iteration=1, BestCostSeconds=319.550000000038, FunctionEvaluations=12.
- MATLAB exit code=0. Original run log records Candidates, Solver MAT, Convergence and Summary save/readback as PASS.
- Runtime environment checks recorded path, RNG, working directory and figure restoration as successful.

## Archived files and SHA-256

| File | SHA-256 |
|---|---|
| README.md | FB7D0BC0E90BC48BAFB2BEF9FE6D99B7D3F17E78CE2C4B992FFCFB1B9DED146C |
| Manifest.md | Self-hash recorded in the parent Evidence_Index.md to avoid a circular value |
| p4cb1_candidates.csv | 3FA9E252935138B840DF0D63018AAA11110381CD1602DCCDB0419DE5988A9C3C |
| p4cb1_convergence.csv | 10E8654D5EE5E649C73E1F65550FA498E33C38DE8F2903BD8F16765EF94BBDB8 |
| p4cb1_restore_environment.m | 455439D25C723038BEE00BC015EB2892708480F5DFFA258AC883BB2632758AAD |

## Source and local evidence index

Local evidence root alias: LOCAL_P4CB1_REALRUN_ROOT = P4_ROOT/P4C_Section001_PSO_Real01/P4CB1_RealRun_20261130_01. The earlier source_manifest.txt has status PREPARED_NOT_RUN and remains unchanged; it records the preparation state only.

Executed Runner SHA-256: BE01E1A219F5DDF4C06DFC99B9AD81971F84FCE0B0CD5DC5016C5D217ECC63FD. Launcher SHA-256: A22A27B3C700A1F00F9B247B5AD135B12F121A507F85A5DDD73F86E4BC2A8932. The exact Runner and Launcher are not archived because they contain machine-specific absolute paths.

Section_001 adapter SHA-256: 9A3009E5C3FAAE3F7EC18DAE9F5E27AC41CF6CCA88F35D65CFE6F8B2F651CC09 (P3_ROOT/P3_Section001_CPODE_20261123_02/section001_evaluate.m; not copied).
P-1 simulator SHA-256: 18A4902511B4C4E70AB373D1B4504FB712582A55903244910E6E6A4AE142F019 (P1_ROOT/02_模擬核心/runWuProjectV2Simulation.m; not copied).
Map SHA-256: 51B3089356D52CB19041B7AA11265E69A4A1E71739AAC6BA856973901DA98357 (P1_ROOT/04_道路資料/intersectionMap_v3_twoStage_v4.mat; not copied).

Unarchived MAT evidence hashes: candidates 1238C12B749FCDF5E4D07D43ED15D792DAF309B2F2518861E797B1617C7B7747; solver 29EE643BA3E4B8B00CB02CD042F8EE83368D937025B5D6BB6C690BF158D97410; convergence F21B5285CF7BE9FF44D75C2D23D7D4B84EB014B253784E0DA046700963A76AA6; summary 28EE494788058251BFDE7E2A1A0CE4A20A32B50845838E4EC1375DC8376482B3. MAT contents are retained locally, not copied to Git.

Unarchived execution evidence remains under LOCAL_P4CB1_REALRUN_ROOT: p4cb1_exit_code.txt SHA-256 4DB33B9C6AF13BA85CED1E39D590886D9C3AD7047A5E904703B34AAFB74D6952; p4cb1_command.txt 3D126969F8EDA330E2909B45A9C191CB25FFB29EB457E46C75E6088029DAA266; p4cb1_stdout.txt A7A328522BE7A9BD0100DBFE1583EC40397B679DC12B5BD983D064DDFF493ACA; p4cb1_stderr.txt E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855; p4cb1_matlab_diary.txt E69B9F82799A75E496C8844C8B3B9F5FAA417B32E631B63E0D7B3C78F9B2B96F. These full logs and command include environment-specific paths and are not copied.

## Exclusions and limitations

No simulator source, map, visuals, Runner, Launcher, command, MAT, full stdout/stderr/diary, Preferences, TEMP, TMP, cache, key/certificate, token or personal environment data is included. Preferences/TEMP/TMP contents were not inspected for this archival preparation.

Only one PSO iteration and one fixed scenario/seed were tested. Exitflag=0 is the iteration limit, not convergence. The 78-second run ended with active vehicles; the Cost is horizon-limited accumulated stopped time. No safety/legal validation, formal five-algorithm ranking, or direct comparison to START_HERE2 Cost is claimed. P-4B FAIL, P-4B-R offline recovery, P-4C-B1-R3 synthetic Mock and this real run remain separate historical records.