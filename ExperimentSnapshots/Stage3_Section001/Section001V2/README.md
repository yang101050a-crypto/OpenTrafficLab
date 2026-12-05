# Section001V2 — Stage 3 limited integration snapshot

This archive records the Branch 2 fixed-cycle Section_001 work and the prior SA preparation/failure history. It is a research snapshot for a limited Stage 3 integration probe.

## Stage position

Stage 1 is closed. Formal Stage 2 work S-0 through S-9 has not started. Stage 3 work here is limited preliminary exploration; formal integration is incomplete. Stage 4 experiments have not started. GWO integration is assigned to a teammate and remains pending evidence and review.

Branch 1 remains an independent experiment branch for the original Section_001 and variable-cycle research. Branch 2 is a parallel experiment branch for the newer Section_001 and fixed-cycle common baseline. This archive does not replace Branch 1.

## Shared scene

- Simulator: Sirius170/TwoStageIntersectionSimulation at commit 6e42dee5410ea7913260eb15cd0c345415990655.
- Four actual phases in order: EW_through, EW_protected_left, NS_through, NS_protected_left.
- Three decision variables decode to four integer green times; each phase is 10–30 seconds and total green is fixed at 60 seconds.
- Yellow time 3 seconds per phase; all-red 1.5 seconds per phase; complete cycle 78 seconds.
- Simulation duration 120 seconds; traffic seed 7; Gipps following model; motorcycle share 0.35.
- Cost is result.totalWaitSeconds; visualization is disabled.
- Common baseline [15 15 15 15], observed cost 833 seconds.

## Initial integration observations

| Algorithm | Best four-phase plan | Best true cost (seconds) | Solver evaluations | Real simulator calls | Infeasible candidates |
|---|---|---:|---:|---:|---:|
| CPO-DE | [20 10 19 11] | 799.80 | 12 | 11 | 1 |
| PSO | [24 10 10 16] | 744.80 | 12 | 7 | 5 |
| GA | [20 10 20 10] | 800.80 | 11 | 9 | 2 |
| SA | [24 10 12 14] | 746.80 | 10 | 10 | 0 |
| GWO | Not yet validated | — | — | — | — |

The four probes total 45 Solver evaluations, 37 real simulator calls, and 8 infeasible candidates. This excludes the two N1 interface validation simulations. These are single, small integration probes with different solver and infeasibility behavior; they are not an algorithm ranking or formal performance comparison. GA's best plan was already in its initial population. SA stopped at its conservative OutputFcn threshold. PSO's Inf infeasibility returns affect its population mean.

## Historical SA record

P-6-S0/S1 and P-6-S2-A/B/R are kept as historical precheck and failure records. The newer SA integration does not erase or revise those results. P-6-S0 is documented as a report-only record because no standalone local artifact was found.

## Public source boundary

The repository is public. No external simulator source, map data, credentials, preferences, raw MAT files, or raw MATLAB logs are included. The simulator is referenced by repository and commit; source hashes are indexed in the shared evidence directory. Runner path settings use environment variables so local user paths are not published.

## Related records

- Research direction and Branch 2 decision: Notion record ID 42da020471e381e2b052d5592fe02abb.
- Four-algorithm integration milestone: Notion record ID 42da020471e38167a43edfca897342e4.
- Private Notion URLs are intentionally omitted. Event identifiers are P-6-N0 through P-6-N5.
