# OpenTrafficLab 開發與研究指引

本文件是 OpenTrafficLab 的長期研究背景、開發規範及跨對話交接依據，適用於此儲存庫。每次開始工作前，先閱讀本文件及與工作直接相關的程式。使用者當次指示優先；若研究基準、交通安全、合法性、實驗結果或既有架構會受影響，先整理分析與建議，再等使用者確認。

## 專題目標與研究範圍

專題名稱為 **OpenTrafficLab**。研究不同現實道路、路口型態及交通情境下的號誌最佳化，核心問題是在有限運算時間內，依交通情境選擇適當策略，找出符合安全與交通規則的高品質時相方案，降低車輛總等待時間。

目前以車輛為主要研究對象；研究架構應保留行人安全、行人專用時相、多路口控制及其他現實交通需求的擴充空間。未來可在安全、合法限制內研究時相持續時間、順序、數量及合法放行組合，不預設決策變數永遠固定為四維。

長期方向是建立依交通情境選擇最佳化策略的決策支援系統，最終朝即時動態號誌控制發展。這些是研究目標，不得寫成已完成或已部署功能。現有程式以 MATLAB 模擬研究為主；實際道路部署需另經專業交通工程驗證及主管機關核准。

## 階段與目前狀態

第一階段已正式結案，完成個人開發環境、Git／GitHub、研究資料保護及第一階段驗收。第三階段個人初步整合探索已暫時收尾；這不代表第三階段正式整合完成。第二階段正式進行中：S-0 與 S-1 已結案（均為 PASS_WITH_LIMITATIONS）；S-1-R-A 已完成初始目錄重整；S-1-R-A-R1 已完成 helper/路徑缺陷修正及零模擬檢查，待獨立審查；S-1-R-B 動態相容性尚未執行且需另行授權；S-2 至 S-9 尚未開始。第四階段正式實驗尚未開始。

1. **第一階段：個人開發環境與研究資料保護**：已正式結案。
2. **第二階段：演算法穩定化與實驗基礎建置**：正式進行中；依 S-0 至 S-9 驗證 GA、PSO、SA、GWO、CPO-DE。G0 已 PASS；G1 已 PASS_WITH_LIMITATIONS。S-0-A 已完成並經 ChatGPT 全文審查為 PASS_WITH_LIMITATIONS；S-0-B 已完成並經 ChatGPT 審查為 PASS_WITH_LIMITATIONS；S-0-C 已完成，驗收 PASS_WITH_LIMITATIONS；S-0 已正式結案；S-1 已正式結案；S-1-R 仍進行中，S-1-R-A 靜態重整已完成；S-1-R-A-R1 已完成本地實作與零模擬檢查，待獨立審查；S-1-R-B 動態驗收尚未執行；S-2 至 S-9 尚未開始。S-2 至 S-9 尚未正式完成驗收。
3. **第三階段：交通模擬環境初步串接與正式整合**：個人初步探索暫時收尾，正式整合尚未完成。GWO 的 P-6-N6 初步整合由組員負責，尚待其提供證據；不得自行執行 P-6-N6-GWO。外部模擬器仍依下方來源、授權及整合規範管理。
4. **第四階段：正式實驗與研究分析**：尚未開始。

使用者指定的工作順序是先完成少量第三階段個人初步探索，再返回第二階段；此順序不代表第三階段正式整合已成功。所有階段狀態以目前正式 Stage2 工作區的實際證據為準，不以舊工作區紀錄推定目前狀態。

各階段完成時整理交接資料，至少記錄進度、研究共識、程式架構、測試與實驗結果、已知問題及後續工作，讓新對話可依據證據接續。

### 已知程式現況（靜態檢視基準）

- 主要模擬與最佳化目標函數入口為 `Scenarios/LegacyFourWay/Objective/START_HERE2.m`，目前使用固定四向路口情境、四個時相秒數及車輛總停等時間 Cost。此入口依現有程式設定產生交通需求，模擬 100 秒，並將場外虛擬排隊車以 500 秒懲罰納入 Optimizer Cost。
- GA、PSO、SA、GWO、CPO-DE 各有既有程式或執行入口。這表示程式庫已有五種演算法的研究版本，不代表其核心正確性、穩定性、公平性或跨路口能力已完成驗收。
- `Optimization/CPODE/CPO_DE_Optimizer.m` 已提供帶邊界、初始族群及投影函式的通用最佳化器；整體專案尚未因此具備五種演算法共用且已驗收的最佳化介面。
- 現有時相及模擬程式仍以四向路口為主；不得描述為已支援任意現實路口、動態需求、多路口協同或即時號誌控制。
- `Testing/run_smoke_tests.m` 定義 Quick 與 Core 檢查。Core 的固定回歸預期為 `PhaseSeconds = [15 15 15 15]`、`Cost = 7321` 秒、`TotalGeneratedCars = 77`、`EnteredCount = 64`、`VirtualQueueCount = 13`、`NoMotionStrategyCount = 0`、`RNG Isolation = True`。這是特定固定場景的既有回歸基準，不是通用交通限制或最佳化結果。未實際執行時不得報稱通過。
- README 描述 MATLAB R2020b；本研究目前指定 MATLAB R2026a。使用或更新文件時要保留這個版本差異，不得把 README 的舊描述當成本機環境驗證結果。
- S-0-A 已建立 `Research/README.md`、`Research/Stage2_TestPlan.md`、`Research/Test_Record_Template.md`、`Research/Evidence_Index.csv` 及 `Testing/AlgorithmTests/README.md` 規劃文件；`Docs/Stage2_Architecture_Plan.md` 記錄目錄設計。S-0 已正式結案。Research 與 Testing/AlgorithmTests 已有規範文件，但目錄中尚無 MATLAB 演算法測試程式；不得宣稱測試框架已可執行。

以上是建立本指引時的程式靜態檢視，不是完整演算法驗證或測試報告。新工作應依實際程式與執行證據更新狀態，並清楚區分已完成、研究中及規劃中。

## 分工與外部模擬器

組員負責依現實地圖建立路口與道路幾何、車輛行駛及跟車模型、機車兩段式左轉與待轉格機制、交通模擬動畫。本人負責最佳化演算法合理性與正確性、穩定化及實驗公平性、統一實驗參數與交通評估規格、號誌最佳化與交通限制研究、跨路口與演算法整合，以及大量實驗與策略分析。交通安全、已確認的合法性限制及共同介面由雙方確認。

組員參考儲存庫為 [TwoStageIntersectionSimulation](https://github.com/Sirius170/TwoStageIntersectionSimulation)；`ac5608741c3387f30794ecf82812487f4de3960b` 是早期歷史來源紀錄。目前 Stage2/Section001V2 研究引用的來源版本為 `6e42dee5410ea7913260eb15cd0c345415990655`。Stage2-G0 曾唯讀確認本機來源版本、工作樹狀態及核心檔案存在；該盤點不等於完整介面或整合驗收。外部引擎是獨立程式庫，使用及再散布仍須確認授權；不得因版本被引用而任意複製、下載、合併、覆蓋或修改。

第三階段整合時，先保存來源及原始版本，再獨立驗證並定義共同介面；僅集中整理必要檔案，早期規劃曾提及 `Scenarios/WuV4` 作為候選位置；它不是目前 Section001/V2 架構決策，實際第三階段位置須另行確認。保留道路、車輛、兩段式左轉與動畫等核心成果，統一實驗及最佳化參數，並驗證研究運算模式與動畫展示模式的模擬結果一致。確認使用及再散布權限，並保留既有 OpenTrafficLab 模擬與研究結果的可重現性。外部程式的 GitHub 管理方式留待第三階段討論。

## 架構原則

逐步釐清並解耦路口環境與道路結構、交通需求、號誌時相、安全及合法性限制、交通模擬引擎、Cost 評估、最佳化演算法、實驗管理與分析。不同路口應盡可能經由共同介面使用演算法，避免各路口各自重寫一套演算法；也不得為未確認的長期需求擅自大規模重構。

第二階段已確認的目錄方向：通用演算法放在 Optimization，場景放在 Scenarios，兩者分離；Optimization/Common 是五種演算法共用的單一目錄，正式共同 API 留待 S-8。Scenarios/Section001/V2 是目前新版場景模型；V1 只可在未來有實際研究需求且另經核准後引入，V1/V2 表示模型版本，日常程式修訂以 Git Commit 管理。LegacyFourWay 與 LegacyTJunction 有各自研究來源，不自動代表 Section001/V1。Research 管研究制度文件與證據索引，Analysis 作為統計/視覺化獨立模組。CPODE 的 32 個歷史 MAT/XLSX 已依 S-1-R-A 搬至 ExperimentSnapshots/Historical/CPODE/；公開 Manifest 記錄來源與雜湊。不建立不必要的專題副本或未使用空目錄。舊路徑 wrapper 不預設保留；可安全更新呼叫者時先更新，只有具體必要依賴才留薄 wrapper。

安全及已確認的合法性條件優先於 Cost 最佳化，不得藉降低 Cost 犧牲必要安全限制。架構應保留行人安全、黃燈、全紅清空時間、時相衝突、道路容量等現實限制的擴充能力。不得把尚未實作的限制或功能說成已有保證。

## 第二階段演算法穩定化工作項目

第二階段已正式啟動。S-0-A、S-0-B 已完成並經審查為 PASS_WITH_LIMITATIONS；S-0-C 已完成，驗收 PASS_WITH_LIMITATIONS；S-0 已正式結案；S-1 已正式結案；S-1-R 仍進行中，S-1-R-A 靜態重整已完成；S-1-R-A-R1 已完成本地實作與零模擬檢查，待獨立審查；S-1-R-B 動態驗收尚未執行；S-2 至 S-9 尚未開始。S-2 至 S-9 尚未正式完成驗收。

S-0 子任務：S-0-A 研究管理/架構及靜態依賴盤點；S-0-B 研究指引、Git 規範更新及審查修訂；S-0-C 研究管理制度驗收；S-0-D 版本提交及研究紀錄同步。S-1-R 在 S-1 完成後、S-2 開始前進行；S-1-R-A 已完成核准的檔案重整與初始靜態檢查；S-1-R-A-R1 已完成 helper/路徑修正、MATLAB Code Analyzer 及合成零模擬 Fixture，待獨立審查；S-1-R-B 動態驗收尚未執行並須另行授權。S-1-R 不取代 S-8 共同最佳化介面研究。

以下為 S-0 至 S-9 正式研究規劃：

- **S-0** 研究紀錄與測試管理；**S-1** 既有版本基準封存；**S-2** 演算法核心正確性。
- **S-3** 整數搜尋與邊界穩定性；**S-4** RNG 與可重現性；**S-5** 公平評估預算。
- **S-6** Cost 合理性；**S-7** 交通限制與合法性；**S-8** 共同最佳化介面；**S-9** 既有演算法穩定化總驗收。

外部路口整合及其測試屬第三階段。第二階段應優先穩定 GA、PSO、SA、GWO、CPO-DE，不急著增加演算法數量。研究前先封存原始基準，未經確認不得更改 Cost、交通場景、車輛生成邏輯、亂數種子、相位限制、Population 或 Iteration 等基準設定。

驗證時須區分交通模擬 RNG 與 Optimizer RNG；檢查實際評估的候選解、回傳最佳解及 BestCost 是否一致；比較初始化、評估次數、停止條件及實際運算預算，不得假設相同 Population 或 Iteration 就代表公平。研究整數時相、邊界、虛擬排隊懲罰及模擬時間的合理性；不得為通過測試而降低標準或更改基準。分別呈現模擬車輛總等待時間與程式運算時間。沒有證明時，不得把啟發式演算法的結果宣稱為全域最佳解。

依研究目的規劃記錄 BestCost、Runtime、Function Evaluations、Time to Target、Convergence、Standard Deviation、Feasibility Rate 及 Success Rate。

## 研究紀錄與實驗資料

所有演算法穩定化測試均須保存，包含成功、失敗、錯誤、中止與重測；每次使用獨立 Test ID，不覆寫先前結果。Research/LocalEvidence/ 已確定為本機原始證據根目錄，僅在實際研究產生證據時按需建立。正式 Test ID 為 S2-Snn-<Algorithm>-YYYYMMDD-NNN，目錄 Research/LocalEvidence/<Snn>/<TestID>/；非單次任務 TaskEvidenceID 為 S2-TASK-<Purpose>-YYYYMMDD-NNN，目錄 Research/LocalEvidence/<TaskEvidenceID>/。事件時間由呼叫者於開始時傳入，明確帶時區並記錄 Asia/Taipei 日期/時間；Research/Utilities/ helper 以原子標記避免覆寫，且不得改變 MATLAB path/RNG/CWD。獨立備份位置及還原驗收仍待確認；不授權搬移先前的隔離測試或歷史證據。

每筆測試至少記錄實際日期時間、Git Commit、未提交差異或可重建快照、目的與預期、MATLAB 版本及環境、交通情境與模擬設定、演算法與參數、Traffic Seed 與 Optimizer Seed（適用時）、實際評估次數與運算時間、完整輸出／錯誤訊息／退出碼、結果、`PASS`／`FAIL`／`ERROR`／`ABORTED` 狀態、原因分析及後續方向。不得捏造未執行的結果；只有文字報告的歷史資料須標記為既有報告，不得稱為完整原始 Log。大型原始資料保留獨立備份與可追溯索引。未來單次測試使用 `Research/LocalEvidence/<研究項目>/<TestID>/`；非單次研究任務使用唯一 TaskEvidenceID（`S2-TASK-<StageItem>-YYYYMMDD-NNN`）及 `Research/LocalEvidence/<TaskEvidenceID>/`。Evidence Index 可用多列引用同一 TestID 的多份證據，每列使用唯一 EvidenceID；只記受控相對路徑與必要 SHA-256，不記個人、私人或認證資料。

## 工作區與 MATLAB

正式程式來源及唯一日常開發工作區以 `$MATLAB_WORKSPACE_ROOT/OpenTrafficLab_Stage2` 表示，正式分支為 `development/stage2-algorithm-stabilization`（Branch3）。Main、Branch1、Branch2 是受保護研究基準，不得作為本階段日常修改位置；舊工作區的歷史紀錄不能代表目前工作區狀態。`$MATLAB_WORKSPACE_ROOT` 是文件占位符，不是已設定的系統環境變數；每次操作前須依當前本機環境確認實際工作區。Codex 執行寫入前仍須核實 Git 根目錄、分支、HEAD 及使用者授權。

| 受保護研究基準 | 工作區/分支 | HEAD | Tree |
|---|---|---|---|
| Main | `$MATLAB_WORKSPACE_ROOT/OpenTrafficLab_Git` / `main` | `1769bcd6e5ed93a4a1dd080f39374502f4df9ce0` | `75c234d46496f5ccaac54ff7ed7a8a405babcd3c` |
| Branch1 | `$MATLAB_WORKSPACE_ROOT/OpenTrafficLab_G3_Stage3Worktree_20261125` / `experiment/stage3-section001` | `8a0ae9bafbfff8f50f83187eead2203329164d29` | `4cd5e39a7e5ce375fd404533553f254e16a036e5` |
| Branch2 | `$MATLAB_WORKSPACE_ROOT/OpenTrafficLab_Stage3_Section001_V2` / `experiment/stage3-section001-v2` | `09f3ad8a5c2bf03cdeb2ae8602e56a3757e2d53a` | `4905cbb16ea32f424155db33374c6f34f9224801` |

只修改 Stage2 工作區內經當次任務授權的檔案；不得自行修改原始專題、備份或歷史暫存資料夾。優先使用相對路徑，不任意變更 MATLAB 永久環境設定。

- MATLAB 版本：R2026a。
- MATLAB 執行檔：`<MATLAB_INSTALL_ROOT>/bin/matlab.exe`。`<MATLAB_INSTALL_ROOT>` 是文件占位符，不是已設定的系統環境變數；執行前須確認實際安裝位置。本規範不授權修改 MATLAB 安裝、環境變數或永久 path。
- 需要執行 MATLAB 時使用 `-batch`。目前採用 MATLAB 原生命令列功能，暫不需額外安裝 MATLAB MCP Server。
- `Testing/run_smoke_tests.m` 是既有檢查入口：Quick 檢查檔案、依賴及 MATLAB path，不執行交通模擬；Core 在 Quick 檢查後跑一次固定四向路口回歸模擬。
- 依修改範圍選擇適當檢查。未經使用者同意，不執行高成本完整最佳化實驗。測試與研究紀錄要遵守本文件的保存規範。
- 維持 workspace-write 沙盒及 on-request 核准政策。額外權限須由正式核准流程取得，不得繞過限制。

## Git、資料與權限

Git 相關操作依 `Docs/Git_Workflow.md` 執行，並遵守本文件的資料保護及授權要求。

GitHub 暫時性網路錯誤只在該 Git 操作已獲授權時有限重試：首次失敗後最多額外三次，等待 5、15、30 秒；遵守 Retry-After，逐次記錄時間、命令、錯誤、退出碼、等待及結果。重試不構成新的寫入授權。Push 結果不明先唯讀查遠端；遠端已是預期 SHA 就停止重推；只在遠端仍為預期原始狀態且確認是暫時錯誤時，才能在原授權內重試。認證/權限錯誤、非 fast-forward、非預期 SHA、衝突、雜湊不符或無法確認遠端狀態時停止。不得修改 DNS、代理、認證或 Git 全域設定，也不得繞過 sandbox。MATLAB、Solver、Fixture、Simulator 及研究測試不得自動重跑；重測需另行授權、新 Test ID，並保留原失敗證據。詳情以 Git_Workflow.md 為準。

修改前確認分支、HEAD 與工作樹；修改後檢視完整差異及 `git status --short`。Commit、Push、Pull、分支切換與合併均須使用者確認。不得任意重寫或刪除歷史；保護 `archive-original`、`legacy-history` 及既有歷史標籤，不使用 `push --all`、`push --tags` 或 mirror 同步歷史。

不得提交 Xinsheng_Bade、未授權第三方程式、個人資料或憑證；不得覆寫或刪除既有實驗結果，不任意更改第三方授權聲明。歷史證據原則上不任意移動；只有使用者明確核准特定整理範圍，並保存來源、原始檔名、內容、大小、SHA-256 及完整搬移索引時，才可依核准執行。S-1-R-A 僅依本次明確核准範圍搬移 CPODE 32 個歷史 MAT/XLSX 及列於逐檔計畫的程式；其他歷史資料仍不得搬移。新實驗使用唯一且可追溯的編號或檔名。已有未提交檔案視為使用者資料，未獲明確指示不得覆寫、刪除、移動或重設。

本指引建立時（2026-11-17）觀察到分支 `main`、HEAD `2f5b96b29dbdb4fb03f240c3c11b03ab74d3a7f3`，且以下檔案原已未追蹤，須保留：`Testing/run_smoke_tests.m`、`CODEX_MATLAB_TEST.m`、`CODEX_WRITE_TEST_20261115.txt`。這是建立時的工作樹紀錄，不代表日後狀態。

## Notion

Git 是正式程式版本來源；本機與獨立備份保存完整原始資料、測試 Log 及研究證據。Notion 用於研究歷程、重要進度、設計決策、問題、測試結果及成果報告素材，不保存完整 MATLAB 原始碼或大型 MAT／Log 檔案。

新版研究中心為「OpenTrafficLab｜過程記錄」，研究紀錄使用既有「研究與開發紀錄」資料庫。使用者已確認持續更新此資料庫的研究管理要求；對符合重要紀錄條件且任務範圍允許的工作，應新增或更新相應紀錄。舊 Notion 的 46 頁永久保留為唯讀歷史參考，不得刪除、移動或覆寫。實際 Notion Page ID、Database ID 及 Data Source ID 僅由受控的本機交接資料或已授權連接器取得，不寫入公開儲存庫。

重大功能變更、設計決策、研究問題、錯誤與修正、測試驗收、正式實驗及研究里程碑應留存紀錄；微小排版或程式文字調整不必各自建立紀錄。G0/G1 環境建立與遠端同步規劃合併為一筆里程碑紀錄；S-0 研究制度建置另立一筆紀錄。實際 Notion 同步依後續任務授權執行；不建立第三套 Notion。新增前先查找相符紀錄以避免重複；延續同一事件時更新適當紀錄，並保留重要歷程，不得抹除原有研究證據。研究事件日期須與 Notion 建立時間區分。

紀錄應摘要背景與問題、目的、方法及理由、實際執行、失敗與修正、結果、限制、Git 版本證據、測試或實驗證據索引，以及其成果報告用途。明確區分已完成工作、規劃中工作、歷史文字報告及有實際驗證支持的結論；不得因程式檔案存在就宣稱演算法正確或性能已驗證。完整原始 Log 與大型證據保留在本機及獨立備份，Notion 僅記錄可追溯索引。

使用者已設定的持續更新要求適用於相關重要任務，但不授權超出本研究資料庫的其他 Notion 變更；若當次任務明確限制 Notion 寫入、目標範圍不明或連接器不可用，不得擴大操作或盲目重試，應提供研究紀錄草稿並標示「尚未同步至 Notion」。只有已驗證的重要研究成果才更新對應成果報告素材。Notion 更新不授權 Git Commit、Push 或其他需另行核准的操作。

## 開發流程與回報

先閱讀相關程式及文件，再分析需求與影響，採用符合需求的最小必要修改並保留擴充性。遇到錯誤要追查原因，不移除驗證條件來掩蓋問題。碰到會影響研究結論、安全、合法性或既有架構的重要選擇，先提出證據、影響與建議，取得使用者確認再執行。

回報使用繁體中文，保留技術術語及程式名稱；清楚區分已驗證事實、靜態程式分析、推測、規劃及未測項目。完成工作時列出變更檔案與原因、實際檢查或測試結果、錯誤與修正紀錄、未測項目及 Git 狀態。不得把未執行的測試寫成通過。