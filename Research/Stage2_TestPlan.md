# Stage2 正式研究計畫 S-0～S-9

## 共通原則
範圍為 GA、PSO、SA、GWO、CPO-DE；Branch3（development/stage2-algorithm-stabilization）是唯一正式 Stage2 開發分支，五種演算法共用 Stage2 工作區，不為各 S 項目複製專題。Main、Branch1、Branch2 保留為受保護研究基準。每項測試保留唯一 Test ID、Commit/Tree、設定、輸出、錯誤、退出碼及證據索引；單次狀態為 PASS、FAIL、ERROR、ABORTED。重測建立新 ID 並連結原 ID。S-2～S-5 優先使用低成本、可解析的數學目標函數，再進交通模擬。

研究證據分開識別 Main 歷史回歸、Branch1 舊版路口初步整合、Branch2 Section001V2 初步整合。Branch2 是 Stage2 場景研究起點，但 Stage3 初步結果不是 Stage2 驗收。不同 Cost、需求及模擬時間不可直接比較。正式 Seed、MaxFE、Population、Iteration、容許誤差、重複次數及門檻尚待確認。新單次研究證據使用 Research/LocalEvidence/<Snn>/<TestID>/；每次重測使用新 TestID，單次紀錄與重複實驗統計分開。獨立備份位置及還原驗收仍待確認。

## S-0 研究紀錄與測試管理
目的：建立 Test ID、證據、狀態及研究決策制度。適用五演算法及 COMMON。方法：建立研究目錄、紀錄範本、Evidence Index、共同測試規範及驗收清單。證據：文件、空白 CSV 表頭、制度驗收紀錄。建議驗收：可追溯版本/命令/環境/設定/結果/SHA-256；失敗、錯誤、中止及重測均留存。前置：G0/G1。待決：獨立備份位置/還原驗收及 Notion 同步範圍。狀態：S-0-A、S-0-B 已完成並經審查為 PASS_WITH_LIMITATIONS；S-0-C、S-0-D 均已完成；S-0 已正式結案（PASS_WITH_LIMITATIONS）。
- S-0-A：管理制度、架構規劃及靜態依賴盤點；不搬程式、不執行 MATLAB。
- S-0-B：更新研究指引、Git 規範及審查指出的 S-0-A 文件；已完成並經審查為 PASS_WITH_LIMITATIONS。
- S-0-C：驗收欄位、狀態、ID、保存、SHA、重測規則；輸出逐項結果與缺口。
- S-0-D：依授權處理版本提交/研究紀錄同步，記精確 Commit、差異及同步狀態。

## S-1 既有版本基準封存
目的：封存來源、差異、依賴、固定回歸及既有證據。方法：記分支、Commit、Tree、工作樹、來源 SHA-256、環境與結果；分開 Main/Branch1/Branch2；文字報告不得冒充原始資料。證據：Manifest、雜湊、快照索引、環境/限制。驗收：來源明確、可讀、雜湊可核、證據未覆寫。狀態：已正式結案（PASS_WITH_LIMITATIONS）；歷史限制詳見 S-1 證據。

## S-1-R 專案目錄重整與相容性驗證
位置：S-1 完成後、S-2 前。S-1-R-A 已依核准逐檔計畫完成目錄搬移、CPODE 歷史資料歸檔及必要靜態路徑修正。Section001V2 位於 Scenarios/Section001/V2；LegacyFourWay、LegacyTJunction 是獨立歷史場景，不代表 Section001/V1。通用演算法仍位於 Optimization；Optimization/Common 未建立，正式共用 API 留待 S-8。模擬 class/package 位於 Simulation，Analysis 工具位於 Analysis。
S-1-R-A 保存 189 個基準檔案的逐檔計畫及前後 Manifest；64 個檔案搬移（含 32 個 CPODE MAT/XLSX），另有 29 個原位或搬移後路徑修正。32 個歷史輸出以公開 Manifest 記錄來源、Git blob、大小及 SHA-256；97 個 Stage3 快照原位保留。可確認的 repo 內 caller 已更新，未保留舊路徑 wrapper。GA/PSO/SA/GWO/CPO-DE 新輸出規劃寫入唯一 LocalEvidence TestID 目錄；CPO-DE Run ID 會掃描歸檔 Manifest、既有本機輸出及 reservation。
狀態：S-1-R-A-R1 已完成 MATLAB Code Analyzer 與合成零模擬 Fixture；helper 格式、Manifest 完整性 fail-closed、識別碰撞、RunID 狀態及兩個獨立 MATLAB 行程配置唯一 RunID 均有實際結果。Code Analyzer 與 Fixture 的限制及原始輸出保存在 S1RAR1 TaskEvidence。未執行 Quick/Core、Decoder、Objective、Simulator、Optimizer、Solver 或正式 runner，亦未完成 class/package dispatch、工具箱或整體行為相容性驗收。S-1-R-B 已完成；S-1-R-B-R4 的 FAIL 及資料保護事故歷程保留，R5 確認事故前索引復原並建議整體 PASS_WITH_LIMITATIONS。依本次正式結案指示，S-1-R 狀態為 PASS_WITH_LIMITATIONS。正式 Stage2 基準 Commit：e5bb5d44dc5d1ec62f46337c253a0ace6a590746；Tree：7204c801a55f4f2918ac676e864b53812713ad2d。S-1-R 不取代 S-8，也不代表 Cost 已完善。

## S-2 演算法核心正確性
目的：檢查五演算法對已知數學目標的搜尋及 BestSolution/BestCost 一致性。方法：低維、確定性、可解析目標，固定函數預算，再分開測交通 Objective。證據：函數、候選、評估、回傳解/成本及獨立稽核。驗收：符合預先容差；隨機法按核准重複門檻，不宣稱全域最佳。前置：S-1/S-1-R。狀態：S-2 整體進行中。S-2-A 首次執行因 CSV harness 匯入失敗而 ERROR（搜尋 0 次）；S-2-A-R1 已正式結案 PASS_WITH_LIMITATIONS：15/15 搜尋正常返回、15/15 核心一致性通過，Search FE=6066、Audit FE=15、Simulator/Traffic Objective Calls=0。證據索引：Research/LocalEvidence/S2-TASK-ANALYSIS-20261207-002/Evidence_SHA256.csv。S-2-B 已完成問題定位：3/3 搜尋正常返回且輸出一致性 PASS（Search FE=150、Audit FE=3、Simulator Calls=0）；GWO 兩項定向核心邏輯測試 FAIL，確認 Beta/Delta 初始化 leader 未有效更新問題；保留原搜尋及失敗紀錄，TaskEvidenceID=S2-TASK-ANALYSIS-20261207-003，見 Research/LocalEvidence/S2-TASK-ANALYSIS-20261207-003/S2B_Research_Report.md。S-2-C 已正式結案 PASS_WITH_LIMITATIONS：5/5 搜尋、4/4 非法參數拒絕、兩項 CPO-DE ledger 回歸及 GWO 26 代 78 個 leader 狀態均通過；Search FE=950、Audit FE=5、Simulator Calls=0。S2-DEF-01 及 S2-DEF-02 正式結案。TaskEvidenceID=S2-TASK-ANALYSIS-20261207-004，詳見 Research/LocalEvidence/S2-TASK-ANALYSIS-20261207-004/S2C_Research_Report.md。Notion 正式紀錄：[S-2 里程碑](https://app.notion.com/p/42fa020471e381feb90cf70339c8833a)。S-2-D 已完成問題定位，Objective 回傳值契約定向驗收 FAIL；確認 S2-DEF-03（CPO-DE Objective 非法回傳驗證不足）及 S2-DEF-04（GWO 非法 Objective 回傳處理不一致）。S-2-E 已正式結案 PASS_WITH_LIMITATIONS：29/29 測例符合預期，7 項合法搜尋正常返回、20 項非法回傳明確拒絕、2 項原始 Objective 例外完整傳遞；CPO-DE 及 GWO 合法搜尋精確回歸均通過。共 167 次候選評估嘗試、134 次 Objective calls、127 次有效 Cost 評估、20 次非法回傳、2 次 Objective 例外、Audit FE=7；Simulator Calls=0、Traffic Objective Calls=0。另有 9 次零評估 GWO harness 前置失敗，保留原紀錄並於 Attempt-02 完成對應測例；SolverReportedFE 未成功擷取，FE 依 ledger 計算。有限實數 Cost 契約僅適用本次 CPO-DE 與 GWO 核心，不構成對所有問題禁止 +Inf 的通用規則。S2-DEF-03、S2-DEF-04 正式結案，S2-DEF-01 至 S2-DEF-04 均已結案。TaskEvidenceID=S2-TASK-ANALYSIS-20261207-006，證據索引：Research/LocalEvidence/S2-TASK-ANALYSIS-20261207-006/Evidence_SHA256_Final.csv。Notion 正式紀錄：[S-2 里程碑](https://app.notion.com/p/42fa020471e381feb90cf70339c8833a)。S-2 整體仍待正式版本同步及階段結案。

## S-3 整數搜尋與邊界穩定性
目的：檢查維度、LB/UB、端點、越界、NaN/Inf、整數、投影及場景解碼。方法：先純數學，再測場景規則。證據：輸入、轉換、有效性、拒絕理由、評估計數。驗收：合法性符合明確規則，非法候選不誤算為模擬。前置：S-2；邊界政策待確認。未開始。

## S-4 RNG 與可重現性
目的：分離 Optimizer RNG 與 Traffic RNG。方法：先測純數學候選序列，再測交通需求；記錄 Seed、生成器、MATLAB 版本及狀態。證據：種子、狀態、候選/需求摘要、重複比對。驗收：核准同環境條件可重現，兩種 RNG 不互相污染。前置：S-1/S-2；生成器及容差待確認。未開始。

## S-5 公平評估預算
目的：按實際工作量比較搜尋策略。方法：核對 Objective 呼叫、有效/無效候選、Simulator Calls、額外稽核、MaxFE、停止條件、Runtime、Time to Target。證據：評估帳本、計時界線、停止原因。驗收：口徑一致、預算事先核准；相同 Population/Iteration 不代表公平。前置：S-2/S-3；MaxFE/計時範圍待決。未開始。

## S-6 Cost 合理性
目的：檢查等待時間、虛擬排隊懲罰、模擬時間、單位及目標函數。方法：凍結基準後分析 Cost 組成與敏感度，各版本分開標記。證據：公式、單位、輸入輸出、分項結果。驗收：定義可重現且符合研究目的，不為通過而改基準。前置：S-1/S-2；Cost/場景待決。未開始。

## S-7 交通限制與合法性
目的：確認解符合已確認安全、衝突及交通規則。方法：限制與 Cost 分開；測合法組合、相位衝突、黃燈/全紅等已實作規則與違規處理。證據：限制來源、測例、拒絕理由、可行率。驗收：安全/合法條件優先；未實作限制不得宣稱保證。前置：S-6 與交通需求確認。未開始。

## S-8 共同最佳化介面
目的：建立五演算法真正共用且與場景解耦的介面。方法：定義候選、bounds、初始化、Objective、解碼/投影、RNG、預算、停止、回傳及錯誤語意；以 mock/數學函數與場景 adapter 分層驗證。證據：規格、相容矩陣、測試與差異。驗收：五演算法不硬編碼 Section001，且符合各基準。前置：S-2～S-7；API 待審。未開始。

## S-9 既有演算法穩定化總驗收
目的：整合 S-2～S-8 證據，界定成熟度與限制。方法：依核准情境、Seed、預算重複驗證，分述數學核心、場景、可行性、公平性、Runtime。證據：測試摘要、限制、重現索引與版本。驗收：必要項有結果；未完成項標限制/BLOCKED；不宣稱未證明全域最優。前置：S-0～S-8 Gate。未開始。

## 三種歷史參考基準
A. Main START_HERE2 歷史固定預期：PhaseSeconds = [15 15 15 15]；Cost = 7321 秒；TotalGeneratedCars = 77；EnteredCount = 64；VirtualQueueCount = 13；NoMotionStrategyCount = 0；RNG Isolation = True。這是固定場景回歸預期，不是本次實測。
B. Branch1：舊版路口初步整合成果，保留來源版本及限制。
C. Branch2：新版 Section001V2 初步整合成果，是後續場景研究起點，不是 Stage2 正式驗收。
不同 Cost、交通設定及模擬時間不可直接比較；效能結論需先建立可比條件。