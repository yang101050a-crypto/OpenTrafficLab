# P-5C-R3-R1 PASS_WITH_LIMITATIONS — Manifest

## Identity and dates

- Experiment ID: P5C_R3R1_GA_AdapterMock_PassWithLimitations_20261203
- Status: PASS_WITH_LIMITATIONS
- Archive date: 2026-12-03.
- MATLAB event date: Not independently confirmed from the local files inspected here. The source-directory date-like label is not asserted as the runtime date.
- Source evidence alias: LOCAL_P5CR3R1_ROOT=OpenTrafficLab_P5_Isolated_20261130/P5C_R3R1_GA_AdapterMock_20261201_01
- Notion record: https://app.notion.com/p/42ba020471e3817aaf50c725c3267b4a
- Prior P-5C-R3 FAIL archive commit: 06a14d1d9813b9247c5668fe979a7f02b36acf05. The FAIL and this PASS_WITH_LIMITATIONS are separate records.

## Reported execution

- MATLAB R2026a batch: 1; exit code: 0.
- Checkpoint Preflight: PASS for 0, 1, and 3 synthetic records; RawX1–RawX4 string type and high-precision round-trip; primary/secondary exception handling.
- GA runs: 1; PopulationSize=6; MaxGenerations=1; optimizer seed=12; nvars=4; bounds [10 10 10 10]–[15 15 15 15]; first initial candidate [15 15 15 15]; InitialScoreMatrix unset; UseParallel=false; UseVectorized=false; HybridFcn=[].
- GA / ObjectiveFcn returned costs / P-3R Adapter / synthetic Mock: 1 / 12 / 12 / 12.
- Real Section_001 simulator calls: 0.
- CostType: GA_AdapterMock_SyntheticCost.
- Initial synthetic Cost: 36. Minimum observed synthetic Cost: 9. Solver fval: 9.
- exitflag=0; output reports one generation and stopping at MaxGenerations=1. This is not mathematical convergence.
- Distinct effectiveX count: 10 of 12 evaluations.
- 13th-call budget rejection: not dynamically triggered.
- Solver six outputs and MAT/CSV/Summary readback: reported PASS by the accepted dynamic validation record. This archive task verified file existence and hashes only; it did not rerun MATLAB or independently reload MAT files.

## Source and dependency SHA-256

| Local evidence path | SHA-256 | Disposition |
|---|---|---|
| run_p5c_ga_adapter_mock.m | BF41BAFC956DDAA8D7CDAD5A18F5C45306A4455A7E4A4D201352FE8BC3A83C65 | Runner; local only |
| P3_ROOT/P3_Section001_CPODE_20261123_02/section001_evaluate.m | 9A3009E5C3FAAE3F7EC18DAE9F5E27AC41CF6CCA88F35D65CFE6F8B2F651CC09 | P-3R Adapter, original dependency; not copied |
| MockSimulator/runWuProjectV2Simulation.m | BDE75D9979E651A4FADBCA7D24A3A1F21EDDD7CF12FEE0EEFBB20217B49E0FED | Synthetic Mock; local only |
| p5c_restore_environment.m | C159BA18433FC4D18316CF178EBEE29E16A2660117D96C20B6C6D4E2F66F9B67 | Cleanup helper; local only |
| p5c_initialize_path.m | 40172EE240D05CA539DA49F1FCE4532754D8ED80D074E7B4443660C11172220D | Path helper; local only |
| launch_p5c_ga_adapter_mock.ps1 | 5B39C7E7376C24A06EACBCB35AEF0F4F2C834DA72D9500B83A3B2FA56A0DF3CD | Launcher; local only |
| p5c_r3r1_source_manifest.txt | 30A88CD707DEF4A3B8449C73DF0531B6E053838794079BABA19F454AFA6734E6 | Source manifest; local only |
| README.md | B6B997CC289CE5C66339798FADB59C2CC0C7680F04F0D350CBC1FC78CD4264F8 | Preparation note; not runtime evidence |

## Runtime and GA result SHA-256

| Local evidence path | SHA-256 | Observation |
|---|---|---|
| p5c_matlab_command.txt | CA0B44523BA1B73D39F5107BCB228DFB7818ED5A82FE5AF598716BC5E624696B | Batch command |
| p5c_exit_code.txt | 5FECEB66FFC86F38D952786C6D696C79C2DBC239DD4E91B46729D73A27FB57E9 | File content: 0 |
| p5c_matlab_stdout.txt | 86E643D1566F553E3805D311FDA6ECBA3C65A09083C4F52B2BAA291D6D5662CA | GA output and 12 evaluation records |
| p5c_matlab_stderr.txt | E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855 | Empty |
| p5c_solver_outputs.mat | 1DF67DB4214E03BD53B2E836529ABADC970DE313F1EB5FE54C04887B703C6E78 | Solver outputs |
| p5c_candidates.csv | A59B9EE5DF7F54209B4E25B47B9E4FB68CAA85AFCB818493EC0685C2D093ACB1 | 12 candidate rows |
| p5c_candidates.mat | 6BBA461C0701E28DF2BE9439E4868F9EB04B734F7E01C4680F7AE313360A06A5 | Candidate MAT |
| p5c_convergence.csv | E3D2D81D35D568F7C38E1ABB65DDCD999E1B3BF440104495CB97D1EE98032AB5 | Generation, Best, FunEval |
| p5c_convergence.mat | 14FA616178E5CD48AE27F9A2CCEA2ACDB6D90EEA44C769CFC9D5E981EDA85B1C | Convergence MAT |
| p5c_mock_calls.csv | 96CE9114BF267466E4179254F0885FC89C2881F971DB712E4B246EE11AA87230 | 12 Mock call rows |
| p5c_mock_calls.mat | 8CB953595E81FE8386A3E72418548CA19CB7A4E6E363F15CDDD7690282503912 | Mock calls MAT |
| p5c_summary.mat | ECA5141B3881BB09C5262F29E1C498B06DAF0205F776F6EAE1D359596C25C7A0 | Summary MAT |

## Checkpoint Preflight evidence SHA-256

| Local evidence path | SHA-256 | Observation |
|---|---|---|
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/preflight_result.mat | 5135EC89D80E69AA4F9340745FFC2DF414F8E410A00EE4DD309C6445BA29C5A8 | Preflight result |
| synthetic_00_candidates.csv | 1C912B83681D081A91469EDE7E1FCAEAD0C3D9BD7137C93B2B582004E484D3CC | 0-row case |
| synthetic_00_candidates.mat | DFCABB0CE0BFF02F2F78DCF7D6E7AD64499BF7D0367469AB1B9846B358C250F8 | 0-row case |
| synthetic_00_checkpoint.mat | D0CA3A5A2064AFC8C137CA872AEF6F4BB46BF796E2710A548644D8E2673CB872 | 0-row case |
| synthetic_00_convergence.csv | 35FCE451E71630908B8563EF769BF6ACB5F8B6F62B72834492AC78FE878A125B | 0-row case |
| synthetic_00_convergence.mat | 523C3BBB2C062F89DA4F49688E27A30F8EB7B562F959092D05970771D8DD69FB | 0-row case |
| synthetic_00_mock_calls.csv | 5010032A953A919B66A34D8D5DEC0AC50DBD7BF410D076EFE3C1D62977A5EF7B | 0-row case |
| synthetic_00_mock_calls.mat | B004FC527D2BE5DB2886221E30DCEDC30EFFEEBEF0451E0591633105E9EC4614 | 0-row case |
| synthetic_01_candidates.csv | F4071F75A02FF96A0101CED4318EC2C8F20597413807F216804753E72E5059D9 | 1-row case |
| synthetic_01_candidates.mat | F2479FC595BBECC4C4B50017B28B4300EA83EC2E528BE7A3E750B4316A521819 | 1-row case |
| synthetic_01_checkpoint.mat | 153166BCB541476A62624749C94544CE0EF045286E604FAA81B86885A0F5D968 | 1-row case |
| synthetic_01_convergence.csv | DFD8A105FD65ADB1C81D7337E6A9AE86E92A82DA5C8FD65A7A5C9B55740FC647 | 1-row case |
| synthetic_01_convergence.mat | DB692B8D98C7F03B9133F46E3B1CBA225EAA0822F6D8344E75DBDD559275FEED | 1-row case |
| synthetic_01_mock_calls.csv | 4E7A4ECA8CF730F0C776B45AD23A5C3CF66D1039F9D8E61BC2B2A3E1E6D9FE73 | 1-row case |
| synthetic_01_mock_calls.mat | 21B153783CF5A24ECC79D6D01A47707DDC46D93C44F36994FBF138BE2E199FCB | 1-row case |
| synthetic_03_candidates.csv | 42A0BA4965876979E1D9C46151F2E46B446FD8EA081F90B6D9E8CFEBC3ADD164 | 3-row case |
| synthetic_03_candidates.mat | 6BBF90C181CACDADC626B937884EAEE807C3D6EB7CF834B59A7211FDC80C6ED5 | 3-row case |
| synthetic_03_checkpoint.mat | 39CF6906C2A44B2CDFDA7B560B54B70682DE45CB4FBDEF55A7A7805135F5945A | 3-row case |
| synthetic_03_convergence.csv | 511AC6B2A591CA7F2521E043B8B0513C05642A27D9F54E83446566ABFB7FDB0A | 3-row case |
| synthetic_03_convergence.mat | 3B5ADE5DE07D5E4DFE3D127F4A644FF14F5E68B2805C4CDCDEFF179192B2D1ED | 3-row case |
| synthetic_03_mock_calls.csv | 55EFFFD0AFDC1AC1347B7FC9D56324F2F801BA3FF0E04C1F83547E1D642A006F | 3-row case |
| synthetic_03_mock_calls.mat | 25267D2B3172457A672B8230A5A45983B7C25C2EA79E993244A4930E69B46BD0 | 3-row case |
| synthetic_error_checkpoint.mat | AB7BF81B7DFE59B87DC8B5AA20F061D20ED2D3A7F0B5F65D8FD422DBED3223ED | Primary exception retained when secondary checkpoint write failed |

## Exclusions

Only these Markdown archive records are intended for Git. The original MATLAB source, MAT/CSV, stdout/stderr, Preferences, TEMP/TMP, certificates, and other credential files remain in their isolated locations and are not copied. No historical source or P-5C-R3 FAIL archive is modified.
