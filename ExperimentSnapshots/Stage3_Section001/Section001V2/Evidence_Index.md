# Section001V2 — Evidence Index

## Included public CSV evidence

All paths below are relative to this archive. SHA-256 values were computed from the archived copies.

| Archive path | Bytes | SHA-256 |
|---|---:|---|
| N1_FirstBatch_FAIL/decoder_checks.csv | 74 | F312824AEA541849E582D259BF3E8E14C7CE7FCFC7B59B877D0EF346142A79D7 |
| N1_SecondBatch_PASS/decoder_checks.csv | 666 | D4143F0881F81D1A2434E478CF61019EFDD2407D11EF7C6D2B01E31AE465D460 |
| N1_SecondBatch_PASS/simulator_evaluations.csv | 477 | 3625C1ACFCFAA4B419E881EB0C6EA887D131799F4871FAA288C73858BFBB8C3E |
| N2_CPODE/candidate_records.csv | 1217 | 0C1B18594E932A107516964DB74360BB8990544BC3AA211E62D456D244BDE635 |
| N2_CPODE/simulator_call_ledger.csv | 1188 | 89BD831A38BB975C5222DBC2A98153E23976BC70F5622655FD6D2BA6EB98DFD6 |
| N3_PSO/candidate_records.csv | 2195 | 6A6B3A2D1F273DEF0661093DACB0C7E804FD47098170D784E1728B339CE66FDA |
| N3_PSO/pso_convergence.csv | 84 | F11CA21E50BE2B45D0D557C5B110F196BD59BEE8B78F11B3D20119C9B1D2341B |
| N3_PSO/simulator_call_ledger.csv | 1569 | EDFA012BFDD3C213EAC2237ED36AE553F1495611120A8D8C511636CDF7E916A7 |
| N4_GA/candidate_records.csv | 1618 | 79C18592D7B13EAF94FC11F44EB0884CD38E516B9C243A432A5CA7139B3695B6 |
| N4_GA/ga_convergence.csv | 198 | C41B1FBB33D16280898E38FC1F9528E9A19EB38C7C4C96A8944FA75DE06B39B8 |
| N4_GA/ga_output_callback.csv | 351 | FEBBDE23B46EBABE81454F15B59CD5F48042224A0E62A3936979122C27A3E84C |
| N4_GA/simulator_call_ledger.csv | 1342 | CEFE3E8064E5DBD63B8653B6F330F69B63EAE9555BB167E1A88D7CBE5D8D83E2 |
| N5_SA/candidate_records.csv | 1282 | C2303E70A9E26C761FCF6B42836536E2F47766A0B025E49E20C1A0B916B7BE29 |
| N5_SA/sa_convergence.csv | 1119 | 198922DEA736CAB759288F58277287A59FA8E6C32A92149C9E212E90C9653316 |
| N5_SA/sa_output_callback.csv | 1485 | 977471EE0B93EF849EB35786507313715F7A9D8742C833BA00C654214EC85311 |
| N5_SA/sa_proposal_records.csv | 1392 | 8AB1238F0038C3574EB20D02616317D32F55D070D9EC1B5934FFBDA931EA860A |
| N5_SA/simulator_call_ledger.csv | 1188 | F5E3C92188C8DFCD53A4F7069208F24237CABA167361A354E30158398DF3A675 |
| shared/program_sha256.csv | 3252 | DB7578929C8BF5312209AC1BC16E5E0DFF5955C9E04A3A33BE582AE7E88201CC |
| shared/source_sha256.csv | 2189 | EDC5F9160FC248B663C2505F935FD377CFE9AC88EBB13B554B4F64930D027584 |

## Local-only source evidence

| Alias | Source folder relative to the local MATLAB evidence root | Disposition |
|---|---|---|
| LOCAL_N1_FAIL | OpenTrafficLab_P6N1_Evidence_20261205_01 | Keep original FAIL log and MAT locally; copy decoder_checks.csv only. |
| LOCAL_N1_PASS | OpenTrafficLab_P6N1_Evidence_20261205_02 | Keep original log and MAT locally; copy safe decoder, simulator, and shared source hash CSVs. |
| LOCAL_N2 | OpenTrafficLab_P6N2_CPODE_Evidence_20261205_01 | Keep MAT, batch log, path-bearing provenance, and redundant hash indexes locally. |
| LOCAL_N3 | OpenTrafficLab_P6N3_PSO_Evidence_20261205_01 | Keep MAT, batch log, command, and path-bearing provenance locally. |
| LOCAL_N4 | OpenTrafficLab_P6N4_GA_Evidence_20261205_01 | Keep MAT, batch log, Git-state snapshots, commands, and absolute-path hash indexes locally. |
| LOCAL_N5 | OpenTrafficLab_P6N5_SA_Evidence_20261206_01 | Keep MAT, batch log, commands, Git-state snapshots, and local path metadata locally. |
| LOCAL_P6_S1 | OpenTrafficLab_P6_Isolated_20261205/P6S1_SA_Section001_OldScenario_20261205_01 | Preserve original static-preparation package locally. |
| LOCAL_P6_S2_AB | OpenTrafficLab_P6_Isolated_20261205/P6S2_AB_SA_SolverFixture_20261205_01 | Preserve 13-evaluation FAIL fixture and raw diagnostic locally. |
| LOCAL_P6_S2_R | OpenTrafficLab_P6_Isolated_20261205/P6S2R_SA_EvalBudgetRepair_20261205_01 | Preserve environment-isolation FAIL, historical diagnosis, and component-test evidence locally. |
| P-6-S0 | No standalone artifact found in the searched local P6 evidence and Branch 1/2 text files. | Report-only summary; no raw evidence or checksum is claimed. |

## Excluded public material

- External simulator source, maps, visual assets, and nested repository metadata; public redistribution permission remains unconfirmed.
- Raw MAT files, full MATLAB logs, launch commands, environment dumps, local Git-state files, and manifests that expose absolute local paths.
- The isolated P6 Preferences trees, which contain a MATLAB private key file and a PEM certificate, along with TEMP/TMP browser caches.
- Branch 1 P-5D G0 package; it is a separate historical result and needs a separate Branch 1 archive authorization.

Original source evidence remains unchanged in the local evidence folders. The copied CSVs are additive archive copies.

## N6 GWO safe CSV evidence

The following are additive copies; originals remain in their local evidence roots. Hashes are for the archive copies.

| Archive path | Bytes | SHA-256 |
|---|---:|---|
| N6_GWO/candidate_records.csv | 2516 | 55F0A59FBBD7E7D4D4E124E5C12D679ADB7B684BCB821F257E25D4E4663F2417 |
| N6_GWO/gwo_convergence.csv | 219 | D72FE6FBA4622FBF540FBE2AAA31F9AF4F3B6663B068716C842CBB310F65C156 |
| N6_GWO/simulator_call_ledger.csv | 1987 | 4B9B85FE8E673BD55556500E3F3469DF896F47B63017AFD8C0F20904A0E40222 |
| N6_GWO/summary_checks.csv | 513 | 3604E9944E2D30DD2CF754A36C1F549BD9E622C5025254D42D4D937D4FE57454 |
| N6_GWO/source_hash_verification.csv | 3535 | 12A1FD1C6DC2BCDF0768E75C950A360D797CFFC7169C02A5F72923B964F338BC |
| N6_GWO/fixture_results.csv | 844 | 9EDE8301417D689225F1A01093C37E99FE33AD39DC671FD14C85D4DF5A0C8063 |

## N6 local-only evidence chain

| Alias | Local source folder | Disposition |
|---|---|---|
| LOCAL_N6_PATH_FAIL | OpenTrafficLab_P6N6_GWO_PreflightFailure_20261208_01 | MATLAB launch path failure; keep complete source evidence locally. |
| LOCAL_N6_HEADER_FAIL | OpenTrafficLab_P6N6_GWO_Evidence_20261208_01 | CSV header readback failure; keep log, MAT and failure analysis locally. |
| LOCAL_N6_TYPE_FAIL | OpenTrafficLab_P6N6_GWO_Evidence_20261208_02 | CSV inferred delimiter/type failure; keep log, MAT and failure analysis locally. |
| LOCAL_N6_R1_FIXTURE | OpenTrafficLab_P6N6_R1_CSVFixture_20261208_01 | Preserve every diagnostic/failed attempt and the final 12/12 zero-simulation Fixture; no Preferences/TEMP/TMP copied. |
| LOCAL_N6_R2_ENV_FAIL | OpenTrafficLab_P6N6_R2_Evidence_20261208_01 | MATLAB child environment failure; retain all original local evidence. |
| LOCAL_N6_R3 | OpenTrafficLab_P6N6_R3_EvidenceRoot_20261208_01 | Preserve launcher preflight error and final successful R3 evidence, including raw MAT/logs locally. |

## N6 public boundary and excluded material

The OpenTrafficLab GWO adapted Runner is included under user-confirmed permission from the teammate for public submission. No teammate source code, Simulator source, map, raw MAT, complete MATLAB log, environment dump, local path-bearing launcher metadata, preferences, certificates/private keys, TEMP/TMP/cache, or Notion private URLs are included. Selected local-only evidence hashes are recorded in N6_GWO/Manifest.md.
