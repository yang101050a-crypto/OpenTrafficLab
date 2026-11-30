# Manifest: P-5C-R1 Second Failure

- Experiment ID: P5C_R1_GA_AdapterMock_SecondFailure_20261130
- Research event date: 2026-11-30
- Status: FAIL
- ActualExecutionStatus: FAIL
- Repository: yang101050a-crypto/OpenTrafficLab (private)
- Branch baseline: experiment/stage3-section001
- Local and remote baseline HEAD: 6f0f3df327ad15bc9101c4cd8be442cec234d915
- Main HEAD at preflight: 1769bcd6e5ed93a4a1dd080f39374502f4df9ce0
- Notion record: https://app.notion.com/p/428a020471e381ec9342cd6bca5edaf4
- Local evidence root alias: LOCAL_P5CR1_ROOT=P5_ROOT/P5C_R1_GA_AdapterMock_20261130_01
- CostType: GA_AdapterMock_SyntheticCost
- EvidenceLevel: One MATLAB batch stderr/exit record, source hashes, and zero-row CSV headers. MAT contents were not read back in this archive task.

## Failure

"C:\Program Files\MATLAB\R2026a\bin\matlab.exe" -batch "run_p5c_ga_adapter_mock"
- MATLAB batch launches: 1
- MATLAB exit code: 1
- Failure location: run_p5c_ga_adapter_mock.m line 38, calling restoredefaultpath
- MATLAB message: Attempt to add "RESTOREDEFAULTPATH_perlPath" to a static workspace.
- MATLAB stack: restoredefaultpath line 18; run_p5c_ga_adapter_mock line 38
- The R1 Runner had removed the three nested global declarations that caused the first P-5C parse failure. It entered the main function, then failed at restoredefaultpath before GA setup.
- No automatic fix or rerun followed.

## Actual calls and outputs

| Measure | Actual |
|---|---:|
| GA calls | 0 |
| ObjectiveFcn calls | 0 |
| Adapter calls | 0 |
| Mock simulator calls | 0 |
| Real Section_001 simulator calls | 0 |
| Valid Fitness evaluations | 0 |
| Valid Cost results | 0 |

- Candidate CSV: header only; no candidate rows.
- Convergence CSV: header only; no iteration rows.
- Mock calls CSV: header only; no Mock calls.
- Error MAT and partial candidate/convergence/Mock-call MAT checkpoints exist locally; they were not read back for this archive.
- Solver outputs MAT: absent.
- Summary MAT: absent.
- Mock path guard and budget rejection behavior: not reached.
- Runtime MATLAB version check and in-run prefdir/path assertions: not reached.
- Launcher environment record: MATLAB_PREFDIR_Unchanged=True; TEMP_Unchanged=True; TMP_Unchanged=True; MATLABProcessStillRunning=False.
- Runner cleanup comparisons for RNG, path, pwd, and figures: not established by this run.

## Source and local evidence SHA-256

Paths below are relative to LOCAL_P5CR1_ROOT. These raw files remain local and are not included in Git.

| Relative path | SHA-256 | Disposition |
|---|---|---|
| run_p5c_ga_adapter_mock.m | 46D096F3763592498B54951B9211DB2B359D8BC07554A86C59A7807618BC41F4 | Patched R1 Runner; local only |
| MockSimulator/runWuProjectV2Simulation.m | BDE75D9979E651A4FADBCA7D24A3A1F21EDDD7CF12FEE0EEFBB20217B49E0FED | Synthetic Mock; local only |
| p5c_restore_environment.m | C159BA18433FC4D18316CF178EBEE29E16A2660117D96C20B6C6D4E2F66F9B67 | Helper; local only |
| launch_p5c_ga_adapter_mock.ps1 | 5B39C7E7376C24A06EACBCB35AEF0F4F2C834DA72D9500B83A3B2FA56A0DF3CD | Launcher; local only |
| p5c_r1_source_manifest.txt | 0FCF0D50B03766CC8476EC2829B72E35A1A9EA04F4035A8C434403EB5CF93E65 | Source manifest; local only |
| p5c_matlab_command.txt | CA0B44523BA1B73D39F5107BCB228DFB7818ED5A82FE5AF598716BC5E624696B | Command evidence; local only |
| p5c_matlab_stdout.txt | E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855 | Empty stdout; local only |
| p5c_matlab_stderr.txt | 8F843F182A26815156EFD1491DD4C086887DBA7FE2F7ED9E95E515419A05D5E9 | Runtime error; local only |
| p5c_exit_code.txt | 6B86B273FF34FCE19D6B804EFF5A3F5747ADA4EAA22F1D49C01E52DDB7875B4B | Exit code 1; local only |
| p5c_launcher_environment.txt | E6334D3768FE74C5E8C64CF90EC1687D90A88B13D6846E2330C03C5D12387534 | Parent environment/process status; local only |
| p5c_error.mat | BD8640FE6FF34681B1491F6FA07CB20A6044845818F1D3F6167C0944C8D5870C | Error snapshot; local only, not read back here |
| p5c_candidates.csv | 1C912B83681D081A91469EDE7E1FCAEAD0C3D9BD7137C93B2B582004E484D3CC | Header only; local only |
| p5c_candidates.mat | 5B71B7B28A6906C71FE5C536B84D41D62B1A7D263831D4316460092090BCF5FA | Partial checkpoint; local only, not read back here |
| p5c_convergence.csv | FC4FF2F1825C2F310602F051A7574F804B349E3BFF356C4F1D800022603315EF | Header only; local only |
| p5c_convergence.mat | 05D4AE9576572007213BA132F0D71D838561E50D96A2A17154EF730A3849BA46 | Partial checkpoint; local only, not read back here |
| p5c_mock_calls.csv | 0B33D55A731730D8A67309BB69CE2708012597DE8901896B3079BDD8C4CAB031 | Header only; local only |
| p5c_mock_calls.mat | 9529D01EC72061B604081669217DA0889FEDC528C28800C34E5095AA7516179C | Partial checkpoint; local only, not read back here |

P-3R Adapter source SHA-256, read-only reference: 9A3009E5C3FAAE3F7EC18DAE9F5E27AC41CF6CCA88F35D65CFE6F8B2F651CC09. It was not called.

## Excluded

No Runner, Mock, helper, Launcher, MAT, CSV, stdout/stderr, preferences, TEMP/TMP/PROCESS_TEMP, certificates, credentials, simulator source, or map data is included in this archive. This archive consists of README.md, Manifest.md, and one appended Evidence_Index.md entry only.

## History relationship

P-5C first parse failure remains separately recorded at P5C_GA_AdapterMock_FirstFailure_20261130. This P-5C-R1 runtime failure is a second independent FAIL; neither record supersedes the other.
