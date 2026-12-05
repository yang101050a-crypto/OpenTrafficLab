# P-5D-2-R4-G0 — Manifest

- Experiment ID: P5D2R4_G0_RealGA_Section001_20261205_01
- Historical status: PASS_WITH_LIMITATIONS, according to the prior acceptance report and saved runner marker.
- Research branch: experiment/stage3-section001
- Research event date: 2026-12-05, based on saved run records.
- Archive preparation date: 2026-12-06.
- Local source alias: LOCAL_P5D2R4_G0_ROOT=OpenTrafficLab_P5_Isolated_20261130/P5D2R4_G0_RealGA_Section001_20261205_01
- MATLAB: R2026a Update 5, per prior acceptance report; this archival task did not run MATLAB.
- Solver: MATLAB ga; one search; nvars=4; bounds [10 10 10 10] to [15 15 15 15]; PopulationSize=6; MaxGenerations=1; optimizer seed=12; initial candidate [15 15 15 15]; parallel/vectorized execution disabled.
- Traffic: simulation horizon 78 seconds; traffic seed 7; variable-cycle Branch 1 scenario.
- Objective: Section001_AccumulatedStoppedSeconds, mapped from result.totalWaitSeconds; unit: seconds.

## Observed execution evidence

- Candidate evaluations: 12; valid Cost returns: 12.
- Adapter calls: 12; real simulator attempts: 12; simulator returns: 12; valid simulator Costs: 12.
- Solver funccount: 12; convergence CSV rows: 1 (Generation 1).
- MATLAB batch exit code: 0.
- Initial effectiveX=[15 15 15 15], Cost=545.3000000000518 seconds.
- Lowest observed row: EvalID=11; rawX=[10.072874812427099 10.167107138131723 10.011296167592567 10.803583765627851]; effectiveX=[10 10 10 11]; Cost=305.5500000000352 seconds.
- Solver stopped after exceeding MaxGenerations. This is the configured limit, not a convergence result.
- Prior report: Gate D PASS; overall PASS_WITH_LIMITATIONS. Inspected raw logs do not expose a separate Gate D field; they record P5D1_REAL_GA_RUNNER_ACCEPTANCE=PASS_WITH_LIMITATIONS. The historical labels are preserved without re-evaluation.

## Preparation/run record discrepancy

The original README and p5d2r4_g0_source_manifest.txt claim PREPARED_STATIC_ONLY and NoMATLABOrSimulatorExecution=TRUE. Saved stdout, diary, exit-code, candidate, convergence, and simulator-call files document a real execution. The original preparation files are unchanged locally; this manifest records the conflict rather than replacing the original account.

## Included files and SHA-256

| Archive file | SHA-256 |
|---|---|
| README.md | 9EC7C5E070725C2467C4F574B94BA89FF4E94CF25ED87E4D716AF7CD45DCA215 |
| p5d2r4_candidates.csv | 6249DBF27E98B1CA0A3540F85460466AA091478E22350E6DC81222729285F0AC |
| p5d2r4_convergence.csv | 14E67BF4BFA8866252FE91D4F6247F215F4989220D86BE6269D06232D6BF7F3A |
| p5d2r4_simulator_calls.csv | 9FCE698F2571051A00A6B17E24D0E8C928FE64C588E1717D16180F48A2FB74C0 |
| source_evidence_sha256.csv | EECD71685EA2D4CFA22950965C360602C62F5115D72FF3F8590F56EB6A219919 |
| Manifest.md | Recorded in the parent Evidence_Index.md after creation |

## Exclusions and limits

The MAT files, full stdout/stderr/diary, command/environment files, original static-preparation README and source manifest, Preferences, PROCESS_TEMP, TEMP, TMP, runner scripts, adapter, simulator, and map are not copied into the public repository. Their relevant original hashes are indexed in source_evidence_sha256.csv. Machine-specific paths are represented only by relative aliases. No private Notion URL is included.

The full runner zero-row Checkpoint readback is not verified. Solver MAT independent decoding and multi-seed formal experiments remain incomplete. This record does not claim GA stabilization or compare Branch 1 Cost with Branch 2 fixed-cycle results.
