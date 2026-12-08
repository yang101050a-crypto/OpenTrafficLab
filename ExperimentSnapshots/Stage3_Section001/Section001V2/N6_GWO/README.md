# P-6-N6-GWO — 新版共同場景初步整合

- Event ID: P-6-N6-R3
- Event date: 2026-12-08
- Status: PASS_WITH_LIMITATIONS
- Branch: experiment/stage3-section001-v2
- Base HEAD during integration: 09f3ad8a5c2bf03cdeb2ae8602e56a3757e2d53a

## Purpose and scope

本次確認同學提供的 GWO 初步整合版本可經 Branch 2 的共用場景介面執行一次受控搜尋。只屬第三階段有限範圍初步整合；不代表第二階段 S-0 至 S-9 穩定性驗證、第三階段正式整合完成，亦不是正式效能比較或演算法排名。

## Source design and contributions

- Read-only source: Sirius170/TwoStageIntersectionSimulation, commit e5a546c367ca72c7f69b3deb4704452f48a95c0f, parent 6e42dee5410ea7913260eb15cd0c345415990655.
- 同學原始 GWO 設計保留三個獨立整數決策座標、合法整數方案初始化、Alpha/Beta/Delta 引導、A/C 係數更新、整數化、最近可行方案 Projection，以及獨立 mt19937ar 隨機流。
- OpenTrafficLab 適配沿用 N1 Config、Decoder、Objective Adapter；加入隔離 Runner 的評估記錄、預算守門、來源雜湊核對、Checkpoint／Summary／CSV 資料契約，以及 path、RNG、工作目錄和 figures 還原檢查。沒有引入 Branch 3 舊版 GWO 核心修正。
- 組員負責新版交通模擬器及初步 GWO 整合來源；本研究端負責 Branch 2 共用場景介面串接、預算與證據驗證。未修改同學 GitHub、原始程式或 Simulator。
- 外部原始 Repository 未提供公開 license，且沒有 LICENSE 檔；使用者已確認同學准許公開提交 OpenTrafficLab 編寫的 GWO 適配 Runner。本歸檔只包含該適配 Runner，不包含同學 GWO 原始碼或 Simulator。

## Shared scene and settings

沿用 N1–N5：Section_001 四實際時相、三個決策變數、各相 10–30 秒、總綠燈固定 60 秒、黃燈每相 3 秒、全紅每相 1.5 秒、週期 78 秒、模擬 120 秒、Traffic Seed=7、Cost=result.totalWaitSeconds、enableVisualization=false。Simulator commit 為 6e42dee5410ea7913260eb15cd0c345415990655。

- PopulationSize=4; MaxIterations=3.
- Optimizer seed=303; GWO random stream=mt19937ar.
- Objective calls hard limit=12; real Simulator calls hard limit=12.
- 21/21 simulator source file SHA-256 entries matched N1's source manifest.
- Decoder/Projection preflight: [15 15 15] decoded to [15 15 15 15]; [50 50 50] projected to [17 17 16 10]. Both were feasible; preflight Simulator calls=0.

## Result

MATLAB R2026a batch completed with Exit Code 0 in 1,145.821 seconds. Three iterations completed. Objective calls=12; real Simulator calls=12; all 12 candidates were feasible and returned true Simulator costs; no budget rejection. All 18 saved summary checks passed, including result-to-ledger agreement, path/RNG/working-directory restoration and figure preservation.

Best observed / returned Alpha: rawX=[21 11 18], effectiveX=[21 11 18 10], true totalWaitSeconds=769.449999999848 (about 769.45 seconds). The matching real candidate is evaluation 10; completed vehicles=28 and remainingActive=15. The value is 63.55 seconds below N1's one-time 833-second baseline observation, but this single probe does not establish a stable improvement.

Iteration Alpha/history-best costs were 769.60/769.60 at FE 4, 782.95/769.60 at FE 8, and 769.45/769.45 at FE 12. Detailed candidate, convergence, Simulator ledger, source verification, summary checks, and Fixture rows are in the adjacent CSV files.

## Failure and repair history retained

The three earlier full-batch attempts remain independent failures before GWO search, with zero Objective and Simulator calls: (1) MATLAB Runner path was absent; (2) CSV header readback failed to resolve SimulatorCalls; (3) automatic CSV delimiter/type inference split vector fields and caused the numeric comparison failure. No failure was rewritten as a success.

P-6-N6-R1 corrected the Runner's CSV contracts using explicit comma delimiter, names/types and strict readback checks across candidate, preflight, ledger, convergence, source hash, checkpoint and summary outputs. The standalone zero-Simulator Fixture ended with 12/12 cases passing, 0 Objective calls and 0 Simulator calls; preceding diagnostic and failed fixture attempts remain in the local evidence root.

P-6-N6-R2 stopped before evaluation because MATLAB lacked required child-process environment variables; 0 Objective/Simulator calls. P-6-N6-R3's first launcher preflight ended before MATLAB because a null Git status was passed to Trim(); the launcher-side null handling was corrected, then the single authorized MATLAB batch passed. These launcher records remain preserved separately.

## Evidence and privacy

The six CSVs in this directory are additive safe copies from the R3 success and final R1 Fixture. Original MAT files, MATLAB logs, launcher/environment records, failure analyses, preferences, TEMP/TMP, and the full Fixture package remain in their original local evidence roots. The local-only aliases and selected source hashes are listed in Manifest.md and Evidence_Index.md; full raw evidence was not moved or altered.
