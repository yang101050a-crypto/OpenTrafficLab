# P-6-N6-R3 — Manifest

- Event: GWO 新版共同場景真實初步整合
- Event date: 2026-12-08
- Status: PASS_WITH_LIMITATIONS
- Branch context: experiment/stage3-section001-v2
- Integration base HEAD: 09f3ad8a5c2bf03cdeb2ae8602e56a3757e2d53a
- MATLAB: R2026a Update 5
- Simulator: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- GWO source reference: commit e5a546c367ca72c7f69b3deb4704452f48a95c0f
- Source verification: 21/21 relative-path SHA-256 entries matched the N1 manifest.
- Parameters: PopulationSize=4; MaxIterations=3; Optimizer seed=303; mt19937ar; Traffic Seed=7; Objective hard limit=12; Simulator hard limit=12.
- Scene: 4 actual phases; 3 independent decisions; each phase 10–30 s; total green=60 s; yellow=3 s/phase; all-red=1.5 s/phase; cycle=78 s; simulation=120 s; Cost=result.totalWaitSeconds; visualization=false.
- Preflight: [15 15 15] -> [15 15 15 15]; [50 50 50] -> [17 17 16 10]; both feasible, 0 Simulator calls.
- Result: Exit Code=0; elapsed=1,145.821 s; 3 iterations; Objective calls=12; Simulator calls=12; feasible true-cost candidates=12; infeasible=0; simulator failures=0; budget rejections=0; saved Summary checks=18/18 passed.
- Best: rawX=[21 11 18]; effectiveX=[21 11 18 10]; true Cost=769.449999999848 s; evaluation=10; completed vehicles=28; remainingActive=15.
- Convergence: FE 4 alpha/best=769.60/769.60; FE 8=782.95/769.60; FE 12=769.45/769.45.
- Runner SHA-256: 2913946BDE14BB3B8C3EDA9C56097BEAFC8048BEEE6415C756510A017125A499; it is included under the user-confirmed permission for public submission of the OpenTrafficLab adapted Runner.
- Public archive payload: Optimization/Section001V2/run_p6n6_gwo_integration.m plus N6_GWO/candidate_records.csv, gwo_convergence.csv, simulator_call_ledger.csv, summary_checks.csv, source_hash_verification.csv, fixture_results.csv, README.md and Manifest.md. CSVs are additive copies; original evidence remains in place.

## Source and contribution boundary

The source repository supplied a GWO integration at e5a546c, based on Simulator commit 6e42dee. Its preserved design uses feasible integer initialization; three independent decision coordinates mapped to four phase times; Alpha/Beta/Delta position updates with linearly decreasing A coefficient; integer rounding; nearest-feasible Projection; and an independently seeded mt19937ar stream. The Branch 2 Runner adapts that search to the N1 Config/Decoder/Objective Adapter and adds call budgets, evidence readback and restoration checks. The collaborator contributed the traffic simulation environment and initial GWO integration; OpenTrafficLab performed the common-interface adapter and controlled evidence capture. No collaborator source or Simulator was modified.

The pinned source repository metadata reports no license and no LICENSE file. On 2026-12-08 the user confirmed the teammate permits public submission of this OpenTrafficLab adapted GWO Runner. This permission covers the adapted Runner only; no original teammate source code or Simulator source is copied. The six public CSVs contain experiment outputs and relative source names/hashes, not third-party implementation code.

## Failure / repair chain (all retained locally)

| Event | Status and observed boundary | Calls |
|---|---|---|
| Initial launch preflight | ERROR: MATLAB Runner path omitted; batch stopped before Runner. | Objective=0; Simulator=0 |
| First CSV readback batch | ERROR: SimulatorCalls header readback failed before objective setup. | Objective=0; Simulator=0 |
| Second CSV readback batch | ERROR: inferred delimiter/type mismatch for vector-containing CSV; line 762 numeric comparison failed before search. | Objective=0; Simulator=0 |
| R1 CSV Fixture attempts | Earlier diagnostic/fixture attempts failed; final Fixture batches 04 and 05 passed all 12 cases with no simulation. | Objective=0; Simulator=0 |
| R2 batch | ERROR: required environment variables absent in MATLAB child process. | Objective=0; Simulator=0 |
| R3 launcher preflight | ERROR before MATLAB: launcher called Trim() on null clean-status output; null-safe launcher handling fixed without Runner edit. | No MATLAB; Objective=0; Simulator=0 |
| R3 authorized integration batch | PASS_WITH_LIMITATIONS; only successful real GWO search batch. | Objective=12; Simulator=12 |

The R1 Fixture covers zero/one/multiple rows; exact schema, field names and types; round-trip values and precision; malformed headers/cells; invalid types/data; nonzero Simulator call counts; feasibility flag; and Checkpoint/Summary data contracts. Final fixture_results.csv reports 12/12, 0 failed, 0 Objective and 0 Simulator calls.

## Local-only evidence roots and selected file hashes

Full evidence stays in local MATLAB evidence roots; no raw MAT, full MATLAB log, launcher environment dump, Preferences, TEMP/TMP, cache, or certificate/private-key material is copied to Git.

| Local evidence alias / relative file | Bytes | SHA-256 | Disposition |
|---|---:|---|---|
| LOCAL_N6_PATH_FAIL/matlab_batch.log | 115 | 5267191429318C2F99326B2953A16F5E8CD73BF76DA92D95E49F3C5A254EB3A7 | local only |
| LOCAL_N6_PATH_FAIL/execution_context.txt | 707 | 033ABD13EED032ECBF0125D9869C5A9623E9AE6FE4F46E9C42E9FF814E8EF2EB | local only |
| LOCAL_N6_HEADER_FAIL/matlab_batch.log | 506 | EB61E79E4732A4D21500A74085129A574C407E3254CB91C01830747631FE4753 | local only |
| LOCAL_N6_HEADER_FAIL/failure_analysis.txt | 1107 | 307F343D1CFAEE201972BB2C608FA169CD0CA7C5F78B0ACDBEB7228B677E9FF0 | local only |
| LOCAL_N6_TYPE_FAIL/matlab_batch.log | 493 | F76C4A119A0250D6F15750A9CFE3311293B89B1DA02F5563BC9B83A78073B063 | local only |
| LOCAL_N6_TYPE_FAIL/failure_analysis.txt | 887 | 927CB9FCCE659C2DD431E4F32CE0886C226D031CD40CD5AEB3085AF1815D73A1 | local only |
| LOCAL_N6_R1_FIXTURE/fixture_results.csv | 844 | 9EDE8301417D689225F1A01093C37E99FE33AD39DC671FD14C85D4DF5A0C8063 | local only |
| LOCAL_N6_R1_FIXTURE/fixture_manifest.txt | 408 | E83DF2AEF889919ADA58B509507A4D0511A3DB1A4605DFABF1F78CB81C83D1E6 | local only |
| LOCAL_N6_R1_FIXTURE/R1_evidence_sha256.csv | 22660 | 610F2DA410C71293A3EFD3482AB0C7C89598C30D2D10F102BEA8AC16FF793DD3 | local only |
| LOCAL_N6_R2_ENV_FAIL/R2_matlab_batch_stderr.txt | 350 | AF8BA9A91FF601B4B19288B7A934253D162240F9C364ED59A9388950812B7DE7 | local only |
| LOCAL_N6_R2_ENV_FAIL/R2_matlab_batch_metadata.txt | 769 | 7E1AEAFDCCA0BE8604BEBC32118C29A9C91B9DECCAE5FB8A703973A14829BF5C | local only |
| LOCAL_N6_R3/R3_launcher_setup_error.txt | 342 | 17D9B2EEB7834793DF890C1CD0801F5E9BEFF2B0EB487A09CE771FEF58AB1C7E | local only |
| LOCAL_N6_R3/R3_matlab_batch_stdout.txt | 3345 | D3C0D52840BECCB62B216D8F3896216ED75CEA8B90CDB0531D9155613A787138 | local only |
| LOCAL_N6_R3/R3_matlab_batch_metadata.txt | 1313 | 2BC56040B6B8C850C4273911B450473869E4D58A795FC31ED4C8B23775575B99 | local only |
| LOCAL_N6_R3/candidate_records.csv | 2516 | 55F0A59FBBD7E7D4D4E124E5C12D679ADB7B684BCB821F257E25D4E4663F2417 | local only |
| LOCAL_N6_R3/gwo_solver_outputs.mat | 28392 | 42E4860DB8111EF81368063AF279D19A908C82DDE1A42420CA63EB2C375E3F4C | local only |
| LOCAL_N6_R3/summary.mat | 540728 | 5D72198023EF91226F33D879AC27C42E3C1E2A79DCB2804ECFA34835AFC0673E | local only |

## Limits

This is a single three-iteration, one-seed Stage 3 integration probe. Cost observations are not a formal performance comparison with N1 or other algorithms; no claim of reliable improvement or global optimum is made. It does not complete formal Stage 2 stabilization, formal Stage 3 integration, or Stage 4 experiments.

## Public redistribution

Pinned source metadata has no declared license and no LICENSE file. The user confirmed the teammate permits public submission of the OpenTrafficLab adapted GWO Runner; this does not authorize copying the original GWO or Simulator source. The authorized Branch 2 archive includes the Runner; actual Commit and Push status is recorded in the repository history and final verification.
