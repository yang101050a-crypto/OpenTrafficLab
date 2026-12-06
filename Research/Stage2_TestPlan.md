# Stage2 正式研究計畫 S-0～S-9

## 共通原則
範圍為 GA、PSO、SA、GWO、CPO-DE；Branch3（development/stage2-algorithm-stabilization）是唯一正式 Stage2 開發分支，五種演算法共用 Stage2 工作區，不為各 S 項目複製專題。Main、Branch1、Branch2 保留為受保護研究基準。每項測試保留唯一 Test ID、Commit/Tree、設定、輸出、錯誤、退出碼及證據索引；單次狀態為 PASS、FAIL、ERROR、ABORTED。重測建立新 ID 並連結原 ID。S-2～S-5 優先使用低成本、可解析的數學目標函數，再進交通模擬。

研究證據分開識別 Main 歷史回歸、Branch1 舊版路口初步整合、Branch2 Section001V2 初步整合。Branch2 是 Stage2 場景研究起點，但 Stage3 初步結果不是 Stage2 驗收。不同 Cost、需求及模擬時間不可直接比較。正式 Seed、MaxFE、Population、Iteration、容許誤差、重複次數及門檻尚待確認。未來原始證據使用 `Research/LocalEvidence/<研究項目>/<TestID>/`；每次重測使用新 TestID，單次紀錄與重複實驗統計分開。

## S-0 研究紀錄與測試管理
目的：建立 Test ID、證據、狀態及研究決策制度。適用五演算法及 COMMON。方法：建立研究目錄、紀錄範本、Evidence Index、共同測試規範及驗收清單。證據：文件、空白 CSV 表頭、制度驗收紀錄。建議驗收：可追溯版本/命令/環境/設定/結果/SHA-256；失敗、錯誤、中止及重測均留存。前置：G0/G1。待決：原始證據根目錄、備份及 Notion 同步範圍。狀態：S-0-A、S-0-B 已完成並經審查為 PASS_WITH_LIMITATIONS；S-0-C 已完成，驗收 PASS_WITH_LIMITATIONS；S-0-D 尚待授權，S-0 整體未結案。
- S-0-A：管理制度、架構規劃及靜態依賴盤點；不搬程式、不執行 MATLAB。
- S-0-B：更新研究指引、Git 規範及審查指出的 S-0-A 文件；已完成並經審查為 PASS_WITH_LIMITATIONS。
- S-0-C：驗收欄位、狀態、ID、保存、SHA、重測規則；輸出逐項結果與缺口。
- S-0-D：依授權處理版本提交/研究紀錄同步，記精確 Commit、差異及同步狀態。

## S-1 既有版本基準封存
目的：封存來源、差異、依賴、固定回歸及既有證據。方法：記分支、Commit、Tree、工作樹、來源 SHA-256、環境與結果；分開 Main/Branch1/Branch2；文字報告不得冒充原始資料。證據：Manifest、雜湊、快照索引、環境/限制。驗收：來源明確、可讀、雜湊可核、證據未覆寫。前置：S-0-A～C；S-0-D 按授權完成。待決：封存範圍、MATLAB/Toolbox、證據位置。狀態：未開始。

## S-1-R 專案目錄重整與相容性驗證
位置：S-1 完成後、S-2 前。已確認方向：Section001 場景使用版本子目錄，現行新版為 Scenarios/Section001/V2；若另行核准並有實際研究需求，未來可引入 V1。V1/V2 表示場景模型版本，程式修訂仍由 Git Commit 管理；LegacyFourWay、LegacyTJunction 不視為 Section001/V1。Optimization/Common 是單一共用目錄，正式共同 API 留待 S-8。分析/統計/視覺化程式規劃歸獨立 Analysis 模組，實際路徑在 S-1-R 確認。
S-1-R 須核准逐檔搬移表，保存來源 Commit/Tree/SHA，只改必要路徑，另行授權 Quick/Core 及入口驗證。仍待 S-1-R 決定：必要 wrapper 名單、Legacy 場景具體歸屬、createDrivingScenario 位置、MATLAB class/package 搬移可行性、Analysis 實際子目錄、新實驗輸出定位及外部模擬器相容性；正式實驗參數仍待確認。CPODE 的 12 個 convergence XLSX、10 個 Details MAT、10 個 Best Simulation XLSX 共 32 個歷史輸出，規劃搬至 ExperimentSnapshots/Historical/CPODE/；搬移前建立含原檔名、來源/目標路徑、大小、SHA-256、Git 來源 Commit、可確認研究來源及限制的 Manifest。搬移前後內容與 SHA 必須一致；不修改檔案內容、不補造研究設定、不將缺少原始 Log 的資料稱為完整可重現實驗。核對 export_data.m、plot_results.m 及其他讀取者；歷史結果移出 CPODE 後，檢查 runner 的 Run 編號防覆蓋是否仍辨識舊結果，並制定新輸出定位/識別方式，避免重複編號或覆寫。S-1-R 是否修改 runner 須另列依賴分析與明確授權。
相容入口採最小必要原則：可安全更新呼叫者時優先更新引用；只有既有正式程式、回歸測試或明確外部契約確實依賴舊路徑時才保留薄 wrapper，禁止重複實作、遞迴與 shadowing。保留 Testing/run_smoke_tests.m 穩定入口。START_HERE2 等其他入口是否需要 wrapper，須由 S-1-R 依實際呼叫依賴提出方案。ExperimentSnapshots/Stage3_Section001 的 97 個追蹤檔維持原位及內容不變。驗收：算法核心、場景設定及 Cost 不變；歷史回歸一致；必要入口可用；無非預期 shadowing；32 個輸出 Manifest、內容及 SHA 完整；新輸出編號不衝突；歷史證據未改。前置：S-1 完成及另行授權。狀態：規劃中、未搬移。目錄重整不取代 S-8。

## S-2 演算法核心正確性
目的：檢查五演算法對已知數學目標的搜尋及 BestSolution/BestCost 一致性。方法：低維、確定性、可解析目標，固定函數預算，再分開測交通 Objective。證據：函數、候選、評估、回傳解/成本及獨立稽核。驗收：符合預先容差；隨機法按核准重複門檻，不宣稱全域最佳。前置：S-1/S-1-R。待決：函數組、容差、次數、MaxFE。未開始。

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