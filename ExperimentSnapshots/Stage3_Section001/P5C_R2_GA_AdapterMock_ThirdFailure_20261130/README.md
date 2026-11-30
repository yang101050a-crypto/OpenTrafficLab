# P-5C-R2 GA Adapter Mock 第三次執行失敗

- Experiment ID: P5C_R2_GA_AdapterMock_ThirdFailure_20261130
- Research event date: 2026-11-30
- ActualExecutionStatus: FAIL
- CostType: GA_AdapterMock_SyntheticCost
- Notion record: https://app.notion.com/p/428a020471e381f79f54ed72fc47d1d2
- Local evidence alias: LOCAL_P5CR2_ROOT=P5_ROOT/P5C_R2_GA_AdapterMock_20261130_01
- Git baseline: experiment/stage3-section001 at 95fae141c6912482a703a94326bed29dc849bbcc

## Scope and result

This isolated run tested MATLAB GA through the P-3R Adapter and the P-5C-R2 synthetic Mock. The restoredefaultpath static-workspace failure from P-5C-R1 was removed by calling it through a standalone path initializer. Runtime passed the path and pre-GA checks and entered GA.

One MATLAB R2026a batch was launched with:

C:\Program Files\MATLAB\R2026a\bin\matlab.exe -batch run_p5c_ga_adapter_mock

MATLAB exited with code 1 during the GA OutputFcn checkpoint. GA was configured with PopulationSize=6, MaxGenerations=1, optimizer seed=12, initial candidate [15 15 15 15], and a maximum of 12 synthetic evaluations.

## Actual calls and synthetic results

| Measure | Actual |
|---|---:|
| GA solver invocations | 1 |
| Objective evaluations with returned synthetic Cost | 12 |
| P-3R Adapter calls | 12 |
| P-5C-R2 Mock calls | 12 |
| Real Section_001 simulator calls | 0 |
| Budget rejections | 0 |
| Distinct effectiveX values | 10 |

All 12 candidate rows and Mock-call rows matched by effectiveX and synthetic Cost. The initial candidate [15 15 15 15] returned synthetic Cost 36. The minimum observed synthetic Cost was 9 at evaluation 12; this is not a Solver fval or a returned best solution. The synthetic objective is the Mock's squared distance from [12 12 12 12], and it is not traffic waiting time.

## Third failure

The GA OutputFcn appends convergence records with Generation, Best, and FunEval. The checkpoint then passes those records to p5c_convergence_table, which reads r.Flag. Since the convergence records do not contain Flag, MATLAB raised Unrecognized field name "Flag" while writing the checkpoint. The error handler encountered the same checkpoint failure while trying to save additional checkpoint outputs.

The GA call did not return. No Solver outputs MAT or Summary MAT was produced. The Convergence CSV contains only its header and no valid convergence record. output.funccount, x, fval, exitflag, output, population, and scores are unavailable. Candidates and Mock-call CSVs preserve 12 returned synthetic evaluations. MAT files are indexed by hash only and were not independently read back during the archive review.

## Environment and limits

The Launcher recorded MATLAB_PREFDIR_Unchanged=True, TEMP_Unchanged=True, TMP_Unchanged=True, and MATLABProcessStillRunning=False. The Runner passed its pre-GA environment checks. Full Runner cleanup verification for MATLAB path, working directory, and figures was not completed after the checkpoint error.

This is a GA-to-Adapter-to-Mock synthetic integration attempt, not a real Section_001 traffic simulation or an algorithm performance result. No solver best or formal convergence claim is made.

## P-5C-R3 follow-up work

Before a future GA run, inspect the data-field contracts across OutputFcn, Checkpoint, MAT/CSV serialization, and Summary. Add a Checkpoint preflight that exercises those field contracts with zero simulator calls before allowing the next GA execution. This is a future plan only; no Runner repair or P-5C-R3 run is included here.

## Evidence handling and history

This Git archive contains only this README, Manifest, and one appended Evidence_Index entry. Raw source, MAT/CSV, stdout/stderr, command and environment evidence remain in the local isolated directory and are indexed by SHA-256 in the Manifest. Preferences, TEMP/TMP/PROCESS_TEMP contents, certificates, credentials, simulator source, and maps are excluded.

P-5C first parse failure and P-5C-R1 restoredefaultpath failure remain separate archived FAIL records. This R2 record does not replace or amend either history.