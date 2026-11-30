# P-5C-R1 GA Adapter Mock 第二次執行失敗

- Experiment ID: P5C_R1_GA_AdapterMock_SecondFailure_20261130
- Research event date: 2026-11-30
- ActualExecutionStatus: FAIL
- Notion record: https://app.notion.com/p/428a020471e381ec9342cd6bca5edaf4
- Local evidence alias: LOCAL_P5CR1_ROOT=P5_ROOT/P5C_R1_GA_AdapterMock_20261130_01

## Scope and result

This run tested the P-5C-R1 repair for the original nested-function global-scope parse failure. The three nested declarations were removed in the isolated R1 Runner; the original P-5C failure archive remains separate and unchanged.

One MATLAB batch was launched with:

"C:\Program Files\MATLAB\R2026a\bin\matlab.exe" -batch "run_p5c_ga_adapter_mock"

MATLAB exited with code 1 before GA setup. Runner line 38 called restoredefaultpath and MATLAB reported:

> Attempt to add "RESTOREDEFAULTPATH_perlPath" to a static workspace.

The stack identified restoredefaultpath line 18 and run_p5c_ga_adapter_mock line 38. The Runner contains nested functions; this runtime failure occurred before the subsequent GA setup and calls. The R1 scope change therefore did not produce a completed GA integration.

## Actual call counts

| Call type | Count |
|---|---:|
| GA | 0 |
| ObjectiveFcn | 0 |
| Adapter | 0 |
| Mock simulator | 0 |
| Real Section_001 simulator | 0 |
| Valid Fitness evaluations / Costs | 0 |

No candidate Cost or best solution was produced. The candidate, convergence, and Mock-call CSV files contain headers only. Partial MAT checkpoints and an error MAT were created by the Runner error path, but this archive records them by local evidence hashes only; their MAT contents were not read back for this archive.

## Environment and limits

The launcher recorded MATLAB_PREFDIR, TEMP, and TMP restored in the parent process, and MATLABProcessStillRunning=False. The Runner did not reach its runtime Mock-path assertion or its in-run MATLAB version check. The saved executable path identifies R2026a; the Update level was not independently recorded during the run.

This record does not claim that the Runner cleanup restored MATLAB RNG, path, working directory, or figures. No solver outputs or Summary MAT exist.

## Evidence handling

Raw Runner, Mock, helper, Launcher, MAT, CSV, stdout, stderr, command, and environment records remain in the local isolated evidence folder. This Git archive contains only research text and hashes. Preferences and generated key/certificate-like files are excluded.

The earlier P-5C first parse failure remains in P5C_GA_AdapterMock_FirstFailure_20261130. This second FAIL is a separate event and does not replace or amend that history.
