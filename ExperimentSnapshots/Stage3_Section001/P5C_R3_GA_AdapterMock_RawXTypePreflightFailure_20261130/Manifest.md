# P-5C-R3 FAIL — Manifest

## Identity and status

- Experiment ID: P5C_R3_GA_AdapterMock_RawXTypePreflightFailure_20261130
- Event date: 2026-11-30
- Status: FAIL
- Base experiment branch HEAD at archive preparation: 111ec093d01e640fe79e5da9c320eb04a031cb9d
- CostType: GA_AdapterMock_SyntheticCost; no fitness evaluation or cost was produced
- Notion: https://app.notion.com/p/428a020471e3812ebf04d1cf7d97a134
- Local evidence alias: LOCAL_P5CR3_ROOT=OpenTrafficLab_P5_Isolated_20261130/P5C_R3_GA_AdapterMock_20261130_01

## Execution record

One MATLAB R2026a batch ran; `p5c_exit_code.txt` contains 1. The command was `"C:\Program Files\MATLAB\R2026a\bin\matlab.exe" -batch "run_p5c_ga_adapter_mock"`. Standard output was empty. The stderr reports:

`candidate CSV source table.RawX1 expected string, observed cell.`

Stack locations: `p5c_assert_table_types` line 722 → `p5c_checkpoint_contract_preflight` line 613 → Runner line 72.

The zero-row preflight wrote partial synthetic artifacts. The one-row candidate table failed its RawX1 type assertion before its data bundle was written. Three-row preflight and error injection were not reached. GA, ObjectiveFcn, Adapter, Mock, and real simulator calls were all zero. Solver and Summary MAT files were absent.

The existing source README is a preparation-stage note, not execution evidence; its pre-run statement that MATLAB had not yet run is superseded for this event by the command, exit-code, stderr, and partial-output artifacts indexed below.

## Source and dependency SHA-256

| Local evidence path | SHA-256 | Disposition |
|---|---|---|
| run_p5c_ga_adapter_mock.m | 39F76362ACCC85CA2DFF59C849A3A09F7ECCA29E46303AFAF24E375AFFD31845 | Runner, local only |
| MockSimulator/runWuProjectV2Simulation.m | BDE75D9979E651A4FADBCA7D24A3A1F21EDDD7CF12FEE0EEFBB20217B49E0FED | Synthetic Mock, local only |
| p5c_initialize_path.m | 40172EE240D05CA539DA49F1FCE4532754D8ED80D074E7B4443660C11172220D | Helper, local only |
| p5c_restore_environment.m | C159BA18433FC4D18316CF178EBEE29E16A2660117D96C20B6C6D4E2F66F9B67 | Helper, local only |
| launch_p5c_ga_adapter_mock.ps1 | 5B39C7E7376C24A06EACBCB35AEF0F4F2C834DA72D9500B83A3B2FA56A0DF3CD | Launcher, local only |
| p5c_r3_source_manifest.txt | 03B8D36720B2B5E2F718A3914CEF01A84A74B77FB2DF6EA613A1C67FCC62CD45 | Source manifest, local only |
| README.md | EFCC2875488A9635A8A7AA5CF74E014A5C9AB4526B544D3902143A6420BA8F34 | Preparation-stage note, local only |
| P3_ROOT/P3_Section001_CPODE_20261123_02/section001_evaluate.m | 9A3009E5C3FAAE3F7EC18DAE9F5E27AC41CF6CCA88F35D65CFE6F8B2F651CC09 | P-3R dependency reference; not copied |

## Runtime and partial preflight evidence SHA-256

| Local evidence path | SHA-256 | Observation |
|---|---|---|
| p5c_matlab_command.txt | CA0B44523BA1B73D39F5107BCB228DFB7818ED5A82FE5AF598716BC5E624696B | One batch command |
| p5c_exit_code.txt | 6B86B273FF34FCE19D6B804EFF5A3F5747ADA4EAA22F1D49C01E52DDB7875B4B | Content: 1 |
| p5c_matlab_stderr.txt | 9231CE0FB49E666D17D6345CA7E0629B6DAF7F7E16B42E0CBA367C2708A1E6DC | RawX1 type assertion error |
| p5c_matlab_stdout.txt | E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855 | Empty |
| p5c_launcher_environment.txt | E6334D3768FE74C5E8C64CF90EC1687D90A88B13D6846E2330C03C5D12387534 | Parent env unchanged; MATLAB process not remaining |
| p5c_error.mat | ED867CA03221A4AC62EC5AE2017C69F0E910FCC9B0274CFC91227A8310647717 | Error checkpoint, local only |
| p5c_candidates.csv | 1C912B83681D081A91469EDE7E1FCAEAD0C3D9BD7137C93B2B582004E484D3CC | Partial zero-row/schema output, local only |
| p5c_candidates.mat | 78609C0BABC59997CBBFE2D96BADB0909FA55457273EB07FE1DC908E62A8CC53 | Partial checkpoint, local only |
| p5c_checkpoint.mat | EE3349539A6A9140C260CDBEB33580D02B79C1264DC5F326AB57EC0D0628A19E | Partial checkpoint, local only |
| p5c_convergence.csv | 35FCE451E71630908B8563EF769BF6ACB5F8B6F62B72834492AC78FE878A125B | Partial zero-row/schema output, local only |
| p5c_convergence.mat | 83829A2D50773858C06E5DAD90C6CD44E9DB1A07124527E8F23CB2EC9CA6CDC5 | Partial checkpoint, local only |
| p5c_mock_calls.csv | 5010032A953A919B66A34D8D5DEC0AC50DBD7BF410D076EFE3C1D62977A5EF7B | Partial zero-row/schema output, local only |
| p5c_mock_calls.mat | D20548765B6114718EDBEFB2E8D81AA04BEDB4EA06852229FECDC957F082DF8E | Partial checkpoint, local only |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_candidates.csv | 1C912B83681D081A91469EDE7E1FCAEAD0C3D9BD7137C93B2B582004E484D3CC | Zero rows |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_candidates.mat | 2DEEACC824028411BB1FFA795E9BF89E2D35BD9F08807E7AFE2C28D7C13458FB | Zero rows |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_checkpoint.mat | 2FC441CB53F3F9C46499A88068C9802F7DEF86548D66E04294230C1D3D97568A | Zero rows |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_convergence.csv | 35FCE451E71630908B8563EF769BF6ACB5F8B6F62B72834492AC78FE878A125B | Zero rows |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_convergence.mat | 587EDC02EA6F3CFE622698CA3CAE4B758F3CFF283004772CE1C915DFE24F4112 | Zero rows |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_mock_calls.csv | 5010032A953A919B66A34D8D5DEC0AC50DBD7BF410D076EFE3C1D62977A5EF7B | Zero rows |
| SYNTHETIC_PREFLIGHT_NOT_GA_OUTPUT/synthetic_00_mock_calls.mat | 8F7B6CF61291FE0F635B078A9905B42843A7FD9B7432170811E5DD70EAFC9C87 | Zero rows |

- Solver outputs MAT: absent.
- Summary MAT: absent.
- One-row completion files: absent.
- Three-row preflight and error-injection output files: absent.

## Preservation and scope

Only R3 FAIL summary/index files are in this archive. The raw MATLAB source, MAT/CSV data, stdout/stderr, Preferences, TEMP/TMP, and credentials remain local and are not copied. No MATLAB, GA, ObjectiveFcn, Adapter, Mock, or simulator was run during archive preparation.
