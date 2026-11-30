# Manifest: P-5C-R2 Third Failure

- Experiment ID: P5C_R2_GA_AdapterMock_ThirdFailure_20261130
- Research event date: 2026-11-30
- Status: FAIL
- ActualExecutionStatus: FAIL
- Repository: yang101050a-crypto/OpenTrafficLab (origin URL verified as https://github.com/yang101050a-crypto/OpenTrafficLab.git)
- Branch baseline: experiment/stage3-section001
- Local and remote baseline HEAD: 95fae141c6912482a703a94326bed29dc849bbcc
- Main HEAD at preflight: 1769bcd6e5ed93a4a1dd080f39374502f4df9ce0
- Notion record: https://app.notion.com/p/428a020471e381f79f54ed72fc47d1d2
- Local evidence root alias: LOCAL_P5CR2_ROOT=P5_ROOT/P5C_R2_GA_AdapterMock_20261130_01
- CostType: GA_AdapterMock_SyntheticCost
- Evidence level: MATLAB batch stdout/stderr/exit code and 12-row candidate and Mock-call CSVs; MAT hashes recorded but MAT contents not independently read back.
- Archive contents: README.md, Manifest.md, and appended Evidence_Index.md entry only.

## Execution

- Command: C:\Program Files\MATLAB\R2026a\bin\matlab.exe -batch run_p5c_ga_adapter_mock
- MATLAB batch launches: 1
- MATLAB release guard: passed as execution reached GA; MATLAB exit code: 1
- Solver: MATLAB ga; one invocation; PopulationSize=6; MaxGenerations=1; optimizer RNG seed=12
- Initial candidate: [15 15 15 15]; InitialScoreMatrix not set
- Search bounds: [10 10 10 10] to [15 15 15 15]
- UseParallel=false; UseVectorized=false; HybridFcn=[]
- Maximum synthetic evaluation budget: 12
- Synthetic objective: sum((effectiveX - [12 12 12 12]).^2)
- Initial synthetic Cost: 36
- Minimum observed synthetic Cost: 9 at evaluation 12; not solver fval
- Actual calls: ObjectiveFcn 12; P-3R Adapter 12; P-5C-R2 Mock 12; real Section_001 simulator 0; budget rejection 0
- Distinct effectiveX values: 10
- Solver return: none; output.funccount, x, fval, exitflag, output, population, scores unavailable
- Solver outputs MAT: absent
- Summary MAT: absent
- Convergence CSV: header only, no valid convergence row
- Candidates CSV and Mock-call CSV: 12 rows each, row-by-row effectiveX and synthetic Cost matched
- Parent environment: MATLAB_PREFDIR/TEMP/TMP unchanged; MATLAB process not running after batch
- Full Runner path/pwd/figure cleanup verification: not completed
- No MATLAB rerun, simulator execution, Git write, Notion write, or USB operation occurred during archiving.

## Failure cause

The GA OutputFcn constructs convergence records with fields Generation, Best, and FunEval. p5c_convergence_table reads r.Flag from those records. The missing Flag field caused Unrecognized field name "Flag" during checkpoint serialization. Error handling attempted the same checkpoint path and reported the same field error. The restoredefaultpath static-workspace issue was eliminated in R2; that repair does not change the overall FAIL status.

## Source and local evidence SHA-256

All paths below are relative to LOCAL_P5CR2_ROOT. Files remain local and are not copied into Git.

| Relative path | SHA-256 | Type / disposition |
|---|---|---|
| run_p5c_ga_adapter_mock.m | 9FA06261B7D3C3E7D602991CAAC183A1DE45C88D5D1044EE400361E94EC26A0C | R2 Runner; local only |
| p5c_initialize_path.m | 40172EE240D05CA539DA49F1FCE4532754D8ED80D074E7B4443660C11172220D | R2 standalone path helper; local only |
| p5c_restore_environment.m | C159BA18433FC4D18316CF178EBEE29E16A2660117D96C20B6C6D4E2F66F9B67 | Cleanup helper; unchanged from R1; local only |
| launch_p5c_ga_adapter_mock.ps1 | 5B39C7E7376C24A06EACBCB35AEF0F4F2C834DA72D9500B83A3B2FA56A0DF3CD | Launcher; unchanged from R1; local only |
| MockSimulator/runWuProjectV2Simulation.m | BDE75D9979E651A4FADBCA7D24A3A1F21EDDD7CF12FEE0EEFBB20217B49E0FED | Synthetic Mock; unchanged from R1; local only |
| P-3R section001_evaluate.m | 9A3009E5C3FAAE3F7EC18DAE9F5E27AC41CF6CCA88F35D65CFE6F8B2F651CC09 | Adapter source reference; not copied |
| R1 run_p5c_ga_adapter_mock.m | 46D096F3763592498B54951B9211DB2B359D8BC07554A86C59A7807618BC41F4 | Parent source Runner; unchanged; local source reference |
| Original P-5C run_p5c_ga_adapter_mock.m | B66010AB3F2A5A97698CED0449E561E24C40F4BB2D929E19C8B8B5FDEA3EA8E2 | First-failure source Runner; unchanged; local source reference |
| p5c_r2_source_manifest.txt | 922A5A357A871E085B4B594319EF90F67530DE54961D7FDCF9A5E07D6FB9E5EC | R2 provenance; local only |
| p5c_candidates.csv | A59B9EE5DF7F54209B4E25B47B9E4FB68CAA85AFCB818493EC0685C2D093ACB1 | 12 candidate records; local only |
| p5c_candidates.mat | 630ED9438DB75936D84A5B044266499AA75A76F0EAF6BC3E5EA1E9BED86A3DD3 | MAT checkpoint; local only; not read back |
| p5c_mock_calls.csv | F230D1C0E684DB17A966DD55673651361FCCA82B90B35CBB35D471C35FAEDF36 | 12 Mock calls; local only |
| p5c_mock_calls.mat | 6B570BD21DBCA05297D355D0DFD0E1413C3844AB41708DEDBBFCDE3C6E6A590B | MAT checkpoint; local only; not read back |
| p5c_convergence.csv | FC4FF2F1825C2F310602F051A7574F804B349E3BFF356C4F1D800022603315EF | Header only; local only |
| p5c_convergence.mat | 32AAEC89812DDBD99BD4B7DB495EC267EE6923493BF1AAAEEE0B4B53A2630716 | MAT checkpoint; local only; not read back |
| p5c_error.mat | 5816FB76A30083819126F2467202DD87A77CCAD42F88292CF8785DEF20E8B7F1 | Error snapshot; local only; not read back |
| p5c_matlab_command.txt | CA0B44523BA1B73D39F5107BCB228DFB7818ED5A82FE5AF598716BC5E624696B | Command evidence; local only |
| p5c_matlab_stdout.txt | B58CCC43DB772A2E462666B66D369B4BF6457D8492148425CB868946DC938AFB | GA startup output; local only |
| p5c_matlab_stderr.txt | 9A29ADD2EF3175170A9CC65635B4C2A9B299CA85C1DF5F43FDFB0F15E21FD2C4 | Checkpoint failure stack; local only |
| p5c_exit_code.txt | 6B86B273FF34FCE19D6B804EFF5A3F5747ADA4EAA22F1D49C01E52DDB7875B4B | Exit code 1; local only |
| p5c_launcher_environment.txt | E6334D3768FE74C5E8C64CF90EC1687D90A88B13D6846E2330C03C5D12387534 | Parent env/process status; local only |

## Excluded

No Runner, helper, Mock, Launcher, P-3R source, MAT, CSV, stdout/stderr, command, Preferences, TEMP, TMP, PROCESS_TEMP, certificates, credentials, simulator source, map, or user-specific absolute evidence path is included in Git. No historical archive is changed.