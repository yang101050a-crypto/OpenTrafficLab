# P-5D-2-R4-G0 — Branch 1 Section_001 GA real integration

- Experiment ID: P5D2R4_G0_RealGA_Section001_20261205_01
- Historical status: PASS_WITH_LIMITATIONS
- Branch: experiment/stage3-section001
- MATLAB event date: 2026-12-05, supported by the saved run environment and simulator-call records.
- MATLAB version: R2026a Update 5, as recorded in the prior acceptance report.
- Archive preparation date: 2026-12-06.

## Research scope

This archive preserves one real GA search with the older Branch 1 Section_001 variable-cycle setup. The decision vector has four phase values, each bounded from 10 to 15 seconds. The saved source manifest specifies a 78-second simulation horizon, traffic seed 7, optimizer seed 12, PopulationSize 6, MaxGenerations 1, and initial candidate [15 15 15 15]. The reported objective is Section001_AccumulatedStoppedSeconds, mapped from result.totalWaitSeconds, in seconds.

The 78 seconds is the simulation horizon, not a fixed-cycle constraint. This old variable-cycle run must not be compared directly with Branch 2 fixed-cycle results using a 120-second horizon.

## Saved run evidence

The original candidate CSV has 12 rows and 12 valid Cost returns. The simulator-call ledger has 12 calls, all returned with valid Cost. The saved stdout and MATLAB diary report 12 Objective evaluations, 12 Adapter calls, 12 simulator attempts, 12 simulator returns, 12 valid Costs, and funccount 12. The saved MATLAB exit-code file contains 0.

- Initial candidate: [15 15 15 15], Cost 545.3000000000518 seconds.
- Lowest observed candidate: Evaluation 11; rawX [10.072874812427099, 10.167107138131723, 10.011296167592567, 10.803583765627851]; effectiveX [10 10 10 11]; Cost 305.5500000000352 seconds.
- The convergence CSV contains one row at Generation 1 with Best 305.5500000000352 and FunEval 12.
- GA stopped after exceeding MaxGenerations. One search and one generation do not show mathematical convergence.

The prior report records Gate D PASS and overall PASS_WITH_LIMITATIONS. The raw stdout and diary instead use the marker P5D1_REAL_GA_RUNNER_ACCEPTANCE=PASS_WITH_LIMITATIONS; there is no separate Gate D field in the inspected raw text. This archive preserves both records and does not rejudge the earlier result.

## Historical source-status discrepancy

The original source README describes a prepared package that has not been executed. The original p5d2r4_g0_source_manifest.txt records PREPARED_STATIC_ONLY and NoMATLABOrSimulatorExecution=TRUE. Those source files remain unchanged in the local evidence package. The saved stdout, diary, exit-code file, candidate CSV, convergence CSV, and simulator-call ledger show a later real execution. Both the preparation claim and the saved execution evidence are retained as separate historical records.

## Limits

- This was one preliminary real integration run, not GA stabilization or a formal performance experiment.
- The full runner zero-row Checkpoint readback remains unverified.
- Independent decoding of the Solver MAT and multi-seed formal experiments remain incomplete.
- The traffic Cost is specific to this Branch 1 scenario and horizon. It is not a direct comparison with Branch 2.
- Prior Mock, Fixture, and FAIL events remain separate and unchanged.
- No MATLAB, Solver, Fixture, or Simulator was run for this archival task.

## Archive contents and provenance

This public archive contains only the candidate CSV, convergence CSV, simulator-call ledger, and sanitized summary/index documents. Original MAT files, full logs, command/environment files, Preferences, TEMP/TMP data, and source scripts remain local. The source_evidence_sha256.csv records original filenames, byte sizes, SHA-256 values, and dispositions under relative source aliases; it contains no personal absolute paths or private Notion URL.

The simulator, adapter, map, and source programs are referenced by SHA-256 only and are not copied here. See Manifest.md and the Branch 1 Stage 3 Evidence Index.
