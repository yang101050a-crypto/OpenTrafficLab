# Stage2 架構規劃與 S-1-R-A 重整紀錄

## 範圍與目前狀態
本文件記錄 Branch3 的實際目錄架構及 S-1-R-A 已完成的靜態重整。正式 Stage2 分支為 development/stage2-algorithm-stabilization；起始版本為 Commit cd5bf0c4cfbc11ee066bdd689de578551ded17e1、Tree cf02dfdcc5dcc49092efc68edf3ea7849dc9f0a3。本次未建立 Commit，分支 HEAD 與 upstream 關係不變；重整後工作樹為有意保留的未提交差異。

S-0 與 S-1 已結案，均為 PASS_WITH_LIMITATIONS。S-1-R-A 的目錄搬移、32 個歷史輸出歸檔及靜態路徑修正已完成。S-1-R-B 動態驗收尚未執行；S-1-R 仍進行中。S-2～S-9 尚未開始。

## 研究定位與架構原則
交通環境定義研究問題；演算法應透過通用介面適應場景，而不是場景配合個別演算法。Section001/V2 是固定週期優先研究場景之一，不是唯一研究條件。未來仍可能研究 Section001/V1、其他路口、可變週期及不同時相數量；Optimization/Common 的正式 API 留待 S-8。

虛擬排隊、場外等待、延後生成、未服務需求、模擬終點未完成通行、Cost 合理性、懲罰機制、RNG、整數與邊界、公平評估預算及最佳解一致性均保留為研究問題。Section001/V2 的存在或 S-1-R-A 路徑搬移，不代表 Cost 已完善、演算法已通用或動態相容性已驗收。不得因場景切換而忽略虛擬排隊及未服務需求。

## 實際目錄決策
| 領域 | 目前位置及責任 | 狀態與限制 |
|---|---|---|
| 演算法 | Optimization/GA/、PSO/、SA/、GWO/、CPODE/ | 搜尋核心及 runner 保留；未進行 S-2～S-9。Optimization/Common/ 未建立。 |
| Section001 V2 | Scenarios/Section001/V2/ | config、decoder、objective 集中於場景目錄；外部來源檢查與研究設定保持原契約。 |
| Legacy 四向路口 | Scenarios/LegacyFourWay/；目標函式在 Objective/START_HERE2.m | 與 Section001/V1 分開；既有 500 秒虛擬排隊懲罰等 Cost 行為未授權改動。 |
| Legacy T 型路口 | Scenarios/LegacyTJunction/ | 獨立歷史場景；既有 rng(0) 行為保留至 S-4。 |
| Fixture | Scenarios/Fixtures/ | createDrivingScenario.m 為手動示範所用的 drivingScenario fixture。 |
| 模擬支援 | Simulation/ | @Node、@DrivingStrategy、+trafficControl、+drivingBehavior 結構原樣保留；路徑根設在 Simulation 父層。 |
| 測試入口 | Testing/run_smoke_tests.m | Quick/Core 穩定入口保留；本次只改必要路徑及檔案期待，沒有執行。 |
| 整合入口 | Testing/IntegrationTests/Section001V2/ | P6N1～P6N5 檔案移位並更新必要根目錄/場景路徑；未執行。 |
| 手動示範 | Testing/ManualExamples/ | 原腳本移位；GIF 留在 Testing/，README 連結維持有效。 |
| 分析 | Analysis/ | export_data.m 與 plot_results.m 獨立於演算法目錄；新輸出放 LocalEvidence。 |
| 歷史快照 | ExperimentSnapshots/Stage3_Section001/ | 97 個追蹤檔原位保留，不加入 MATLAB path。 |
| CPO-DE 舊輸出 | ExperimentSnapshots/Historical/CPODE/ | 32 個 MAT/XLSX 唯讀歸檔，含公開 Manifest.csv、README.md。 |
| 研究規範與證據 | Research/、Research/LocalEvidence/ | LocalEvidence 是本機證據根目錄；獨立備份位置及還原驗收仍待確認。 |
| 新演算法/任務輸出 | Research/LocalEvidence/<Snn>/<TestID>/ 或 Research/LocalEvidence/<TaskEvidenceID>/ | Research/Utilities/ 輔助函式依 S-0 TestID/TaskEvidenceID 規則原子配置；本次 runner 未執行。 |

完整的實際路徑清單與逐檔結果保存在本任務忽略目錄中的 Post_Migration_Tree.txt、Migration_Result.csv 及 Post_Migration_Manifest.csv。

## 原始檔案搬移對照
本次以起始版本的 189 個追蹤檔案作逐檔清冊：109 個 KEEP、16 個 KEEP_AND_PATH_UPDATE、51 個 MOVE、13 個 MOVE_AND_PATH_UPDATE。共 64 個原始檔案搬移；另有 29 個程式或文件依賴需更新路徑。每個來源、目的地、原始 SHA-256、Git blob、呼叫者、必要路徑變更及保護理由均記於忽略目錄的 Migration_Plan.csv；前後大小與雜湊記於前後 Manifest 及 Migration_Result。

| 原始位置 | 實際位置/動作 | 目的 |
|---|---|---|
| Optimization/Section001V2/{section001_v2_config,decode_section001_v2_candidate,make_section001_v2_objective}.m | Scenarios/Section001/V2/ | 場景設定、候選解碼及 objective 按責任集中。 |
| Optimization/Section001V2/run_p6n1...run_p6n5...m | Testing/IntegrationTests/Section001V2/ | 整合入口與場景模型分開。 |
| Optimization/START_HERE2.m | Scenarios/LegacyFourWay/Objective/START_HERE2.m | 保留歷史四向路口 objective 原始責任。 |
| Testing/createFourWayJunction*.m、createVehiclesForFourWayJunction.m | Scenarios/LegacyFourWay/ | 同一 Legacy 場景的建置及需求生成。 |
| Testing/createTJunction*.m、createVehiclesForTJunction.m | Scenarios/LegacyTJunction/ | 同一 Legacy 場景的建置及需求生成。 |
| Testing/createDrivingScenario.m | Scenarios/Fixtures/ | 通用 Driving Scenario fixture；已確認唯一 repo 內呼叫者為手動示範 test.m。 |
| 根目錄 @Node/、@DrivingStrategy/、+trafficControl/、+drivingBehavior/、initializeOTLScenario.m | Simulation/ 下保留相同 class/package 名稱 | MATLAB class/package 專用資料夾層級保留，只把 Simulation 父層作為 path root。 |
| Testing/test*.m、Optimization/run_START_HERE2.m | Testing/ManualExamples/ | 手動演示入口與正式 Quick/Core 分開。 |
| Optimization/export_data.m、plot_results.m | Analysis/ | 分析工具從 optimizer/runner 目錄分離。 |
| Optimization/CPODE/ 下 32 個指定 MAT/XLSX | ExperimentSnapshots/Historical/CPODE/ | 只讀歷史輸出歸檔，檔名及檔案位元內容保留。 |
| Optimization/GA/、PSO/、SA/、GWO/、CPODE/ 演算法程式 | 原位 | 搜尋核心及 runner 保留於 Optimization。 |
| Testing/run_smoke_tests.m、Research 規範、Git/授權文件、97 個快照、根目錄示範文件 | 原位 | 保持穩定入口、研究索引、授權及歷史證據。 |

## MATLAB 路徑、呼叫者與依賴
路徑調整採明確根目錄與最小必要目錄，不使用 repository-wide genpath。演算法 runner 依用途加入 Optimization、LegacyFourWay Objective、Simulation、Research/Utilities 及相應場景目錄，不再把 Testing 當 evidence helper 路徑；Section001V2 入口從新位置推算專案根目錄並明確加入 Section001/V2 與必要 optimizer 路徑。P6N2/P6N3 現在都明確宣告 Scenarios/Section001/V2。Smoke 與手動示範只加入各自所需路徑。ExperimentSnapshots/、Research/LocalEvidence/、其他 Worktree 與外部模擬器未加入新 MATLAB path 設定。

START_HERE.m、移動後的 START_HERE2.m、initializeOTLScenario.m、五演算法 runner、P6N1～P6N5、Quick/Core、手動示範與 Analysis 工具已依逐檔依賴分析更新路徑。S-1-R-A-R1 將兩個 evidence helper 移至 Research/Utilities，舊 Testing 路徑移除；GA/PSO/SA/GWO/CPO-DE 及 Analysis 呼叫者都改為顯式加入該路徑，並在昂貴搜尋/處理之前配置 TaskEvidenceID。P6N2/P6N3 的 scenarioFolder 未宣告缺陷已修正。MATLAB R2026a Code Analyzer 與合成 helper Fixture 已執行；沒有執行正式 runner、Quick/Core、Decoder、Objective、Simulator、Optimizer 或 Solver，故不宣稱完整動態路徑相容性。

Analysis/export_data.m 指向已封存 Run012 Details MAT，仍以已保存資料作匯出，不重跑模擬；輸出位置為新的本機證據目錄。Analysis/plot_results.m 保留原腳本呼叫方式與繪圖用途，改用專案根目錄定位五個具名歷史 XLSX；若缺檔會列出缺失路徑並停止，不替換不同 Run 或設定，也不重跑補資料。原程式預期的五個歷史 20-iteration 輸入均不存在。若輸入齊備，衍生圖檔規劃寫入唯一本機 ANALYSIS TaskEvidenceID 目錄，不寫入歷史歸檔。

repo 內靜態 caller 可更新，故本次不新增舊路徑 wrapper。外部呼叫者是否依賴舊路徑未知；相對 MATLAB path、class/package dispatch、工具箱、工作目錄和外部環境仍需 S-1-R-B 驗證。未見直接 run() 呼叫不等於已驗證所有 MATLAB 動態依賴。

## 輸出及歷史資料保護
CPO-DE 的 32 個歷史輸出按 S-1-A Manifest 原位元搬移；公開 Manifest 記錄原始/封存相對路徑、原始檔名、大小、SHA-256、Git blob、來源 Commit、證據類型、已知來源及限制。公開 README 將其列為唯讀歷史資料；不代表目前演算法正式驗收。Run012 收斂 XLSX 缺少 RunID/RandomSeed 關聯欄位，不宣稱來源已完整證實。Run012 的 774.05 秒進場停等、4000 秒虛擬排隊懲罰及 800 秒診斷填值是依現有資料推導，仍須逐車原始欄位核對，不能視為已完成的新驗證。

分析工具不把新輸出寫回歷史目錄。CPO-DE RunID allocator 先驗證必要 Manifest 欄、32 列與資料檔清單、大小、SHA-256、Run001～Run012；再掃描 LocalEvidence 中既有 CPO-DE Run 檔及持久 registry marker，以原子 createNewFile 配置下一號。Status metadata 保留 ALLOCATED/SAVED/ERROR/ABORTED/UNKNOWN，不刪除已配置編號。TestID/TaskEvidenceID 以事件開始時間及 Asia/Taipei 日期建立，原子 marker 防碰撞，路徑 canonical check 避免離開 worktree。這些行為已由合成 Fixture（含負向 Manifest、碰撞及兩個獨立 MATLAB 行程）驗證；正式 CPO-DE runner 與真實歸檔 allocator 路徑尚未執行。

## S-1-R 靜態完成條件與動態待驗
本次靜態範圍包括：189 個來源逐檔去向；64 個搬移檔案；必要程式路徑差異；32 個歷史輸出大小/SHA/Git blob；97 個 Stage3 快照；21 個外部來源檔案；四 Worktree、受保護 refs、Stage2 未暫存差異；新舊路徑與未追蹤檔案檢查。詳細逐項結果以本機 S-1-R-A TaskEvidence 為準。

仍待另行授權的 S-1-R-B 動態驗收至少包括：Quick 29/29；Core 一次且固定候選 Cost 7321、PhaseSeconds [15 15 15 15]、77/64/13/0、RNG isolation、進場停等 821 秒、虛擬排隊懲罰 6500 秒；Decoder 八項；P6N1 兩個固定候選與相同外部版本；歸檔 Run012 三檔讀取及逐車 Cost 欄位核對；MATLAB path、class/package dispatch、入口及 shadowing；P6N2～P6N5 新路徑與輸出；輸出防覆寫的隔離 fixture。Core/P6N1 比較仍使用 1e-9 秒絕對容差、整數與相位精確比較；Runtime 只觀察。建議正式交通模擬總數最多三次（Core 1、P6N1 2），不是本次授權。真正 Solver/Simulator 工作另需單獨預算與授權。

## 尚待確認的架構決策與限制
- Optimization/Common 的正式 API、五演算法 adapters 與 S-8 驗收。
- MATLAB 執行環境與 Toolbox 的動態可用性、class/package dispatch、path precedence、CWD 還原及外部 caller。
- 外部模擬器使用/再散布授權、介面相容性；本次未讀取或執行外部程式。
- 獨立證據備份位置與還原驗收。
- 正式研究的 Seed、MaxFE、Population、Iteration、容差、重複數，以及 Section001 Cost/限制版本。
- 歷史收斂檔缺少來源關聯；Run012 Cost 分解仍待逐車欄位核對。
- 本次不更新 Research/Evidence_Index.csv，不改歷史 Stage3 文件；完整重整前後清單、差異及證據雜湊保存在忽略的 TaskEvidence 目錄。

S-1-R-A 不執行 MATLAB、Quick/Core、Decoder、Objective、Simulator、Optimizer、Solver、Fixture 或 P6N runner；不 staging、不建立 Commit、不 Push、不 Fetch/Pull、不開始 S-2。靜態搬移完成不代表動態相容性驗收成功。