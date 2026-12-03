# P-5C-R3 — RawX CSV Preflight Failure

- Experiment ID: P5C_R3_GA_AdapterMock_RawXTypePreflightFailure_20261130
- Event date: 2026-11-30
- ActualExecutionStatus: FAIL
- CostType: GA_AdapterMock_SyntheticCost (no Fitness value was produced)
- Notion record: https://app.notion.com/p/428a020471e3812ebf04d1cf7d97a134

## Purpose and actual result

This run attempted a zero-call checkpoint contract preflight for the GA → P-3R Adapter → synthetic Mock path. One MATLAB R2026a batch ran and exited with code 1. The one-row candidate CSV source-table type check failed:

`candidate CSV source table.RawX1 expected string, observed cell.`

The error was raised by `p5c_assert_table_types` at Runner line 722, called from `p5c_checkpoint_contract_preflight` at line 613 and the Runner at line 72.

The zero-row case produced partial synthetic preflight artifacts. The one-row case failed during the type assertion before its checkpoint output was written. The three-row case and the later injected-error checkpoint test were not reached. Standard output was empty.

## Calls and outputs

- MATLAB batches: 1; exit code: 1.
- GA: 0.
- ObjectiveFcn: 0.
- P-3R Adapter: 0.
- Mock simulator: 0.
- Real Section_001 simulator: 0.
- Valid Fitness evaluations / Costs: 0.
- Solver outputs MAT and Summary MAT: absent.

This is an independent FAIL record. It does not include later repair results and is not evidence of a successful GA, Adapter, Mock, or real traffic integration.

## Evidence location

Local evidence alias: `LOCAL_P5CR3_ROOT=OpenTrafficLab_P5_Isolated_20261130/P5C_R3_GA_AdapterMock_20261130_01`.

Original source and runtime evidence remain in that isolated directory. Git contains only this summary and SHA-256 index; no MATLAB source, MAT, CSV, runtime log, Preferences, TEMP/TMP, or credential files are copied.
