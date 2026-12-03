# P-5C-R3-R1 — Checkpoint Preflight and GA Adapter Mock

- Experiment ID: P5C_R3R1_GA_AdapterMock_PassWithLimitations_20261203
- Status: PASS_WITH_LIMITATIONS
- Archive date: 2026-12-03
- MATLAB event date: Not independently established from the local files checked for this archive. The source-directory label is not treated as an execution date.
- Notion record: https://app.notion.com/p/42ba020471e3817aaf50c725c3267b4a
- Prior independent P-5C-R3 FAIL commit: 06a14d1d9813b9247c5668fe979a7f02b36acf05

## Scope and execution

This was a GA interface validation through the P-3R adapter and a synthetic simulator Mock. It was not a real Section_001 traffic optimization result.

One MATLAB R2026a batch ran and exited with code 0. The Checkpoint Preflight passed according to the accepted dynamic validation record. It covered 0, 1, and 3 synthetic records; RawX1–RawX4 string typing and high-precision round-trip; and preservation of a primary exception when a secondary checkpoint write error was injected. Preflight artifacts were isolated under `SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT`.

The GA run used PopulationSize=6, MaxGenerations=1, optimizer seed=12, four variables with bounds 10–15, and initial candidate `[15 15 15 15]`. InitialScoreMatrix was not set; UseParallel=false, UseVectorized=false, HybridFcn=[].

## Evaluations

GA completed one search. ObjectiveFcn returned 12 costs; the P-3R adapter and synthetic Mock were each called 12 times. The real Section_001 simulator was called 0 times.

CostType: `GA_AdapterMock_SyntheticCost`. These are synthetic values, not traffic waiting seconds.

| Eval | effectiveX | SyntheticCost |
|---:|---|---:|
| 1 | [15 15 15 15] | 36 |
| 2 | [11 15 11 13] | 12 |
| 3 | [14 15 13 13] | 15 |
| 4 | [11 10 15 12] | 14 |
| 5 | [13 15 14 14] | 18 |
| 6 | [10 11 10 11] | 10 |
| 7 | [10 11 10 11] | 10 |
| 8 | [15 15 13 15] | 28 |
| 9 | [11 15 11 13] | 12 |
| 10 | [13 15 14 13] | 15 |
| 11 | [10 10 10 11] | 13 |
| 12 | [10 12 10 11] | 9 |

There were 10 distinct effectiveX values among 12 evaluations. Initial synthetic Cost was 36. The minimum observed synthetic Cost and solver fval were both 9. Solver output reported exitflag=0 and one generation because MaxGenerations=1 was reached; this is not evidence of mathematical convergence. The 13th-call budget rejection branch was not dynamically triggered.

Solver outputs, Candidates, Convergence, Mock calls, Summary, and Preflight readback were reported as passing in the accepted run record. This archive step verified original file hashes only; it did not rerun MATLAB or load MAT files.

## Limitations and evidence

This is synthetic adapter integration evidence only. It does not establish real Section_001 behavior, traffic performance, formal algorithm ranking, or convergence. The original P-5C-R3 RawX type FAIL remains a separate preserved event.

Original sources and runtime artifacts remain in the local isolated evidence directory. Git receives only Markdown summaries and the Evidence Index item; no MATLAB source, MAT/CSV, logs, Preferences, TEMP/TMP, or credential files are copied.
