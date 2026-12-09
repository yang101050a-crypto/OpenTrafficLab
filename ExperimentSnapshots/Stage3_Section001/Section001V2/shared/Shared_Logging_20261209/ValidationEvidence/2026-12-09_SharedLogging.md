# Branch 2 Shared 實驗紀錄功能驗收

- 事件日期：2026-12-09（Asia/Taipei）
- Branch：`experiment/stage3-section001-v2`
- HEAD：`0a3398e3420f0bf7f16d48970ff6445bc9365ee0`
- 範圍：僅 `Optimization/Section001V2/Shared/`；未修改 Simulator；未 Commit／Push。

## 實作與靜態檢查

- 保留手動加入的 `RUN_OPTIMIZATION.m` 作為入口，保留 GWO、3 次測試預算、Optimizer/Proposal/GWO Seed 及五種演算法參數區；以局部 patch 增加版本/備註/路徑欄位、Simulator 定位、結果儲存、中文輸出與圖表。
- 新增 `section001_v2_run_and_record_experiment.m` 與 `section001_v2_store_experiment.m`。Runner 搜尋邏輯、Decoder、Objective、Simulator 均未修改。
- MATLAB R2026a Code Analyzer：三個變更中的 MATLAB 檔案均為 0 項訊息。`requiredFilesAndProducts` 從 Shared 工作目錄解析到 10 個 MATLAB 依賴，均在 Shared。
- MANIFEST 涵蓋 Shared 交付檔案及本次驗收證據；20 筆 SHA-256 與檔案大小核對通過。

## 儲存測試

- 合成資料（無 Simulator）：CPO-DE、PSO、GA、SA、GWO 各一筆，另追加第二筆 CPO-DE。首次驗證腳本將 Results 根目錄項目數誤判為 6，實際是 6 本 Excel 加 `原始實驗資料` 資料夾共 7 項。修正為只讀檢查後通過；六本工作簿、五個 v7.3 MAT、六筆總表列、數值 Cost、完整工作表及追加 MAT 變數均正確。合成資料留在暫存目錄，不是研究結果。
- 首次真實 Excel COM 格式檢查因 `actxserver` 是 MATLAB builtin，未被舊存在性判斷識別；修正為同時檢查 builtin 後，舊 Range 參數寫法又遇到 COM 簽章錯誤。改用 `A1:<最後欄><最後列>` 範圍字串後，儲存 helper 的合成呼叫成功，並對本次六本 Excel、16 個工作表套用及唯讀確認篩選與凍結首列全部通過。測試遺留的隱藏 Excel 程序已關閉。

## 真實 Simulator 小規模測試

- 僅執行一次 GWO，`MaxSimulatorCalls=3`。結果 `BUDGET_EXHAUSTED` 符合族群 4 大於預算 3 的預期；3 次真實呼叫、3 次有效評估、4 次 Objective 評估、1 次預算拒絕，沒有超額呼叫。運算時間 71.9344 秒，最佳相位 `[22 10 18 10]`，Cost 769.6 秒，RNG 保護通過，收斂圖建立成功；未完成迭代數為 0，沒有誤記為完整迭代。
- 本次沒有評估初始基準號誌，所以初始 Cost 與改善率維持無資料，未增加基準模擬。TrafficSeed 記錄為固定值 7。
- 最終回讀發現 Runner 的交通摘要未帶出兩段式待轉欄位，雖然最佳 `EvaluationRecord` 已保存完成 2 輛、等待 107.05 秒。已在紀錄層依 `BestRecordIndex` 補齊 `TrafficStatistics`，不改評分或 Simulator；以既有最佳紀錄修正本次測試的 MAT 摘要與 Excel 對應欄位，未追加模擬。修改前 MAT、GWO 表與比較總表副本保存在 `Before_TrafficStatsCorrection/`。
- Excel/MAT 最終回讀通過：6 本 Excel、5 個 MAT；3/3 呼叫及 1 次預算拒絕一致；初始 Cost/改善率為空；最佳交通統計為生成 43、完成汽車 19、機車 9、總計 28、剩餘 15、兩段式完成 2、等待 107.05 秒。

## 失敗及修正證據

- 合成資料檔案數測試斷言、讀回浮點完全相等/欄位索引、Excel COM 存在性與 Range 呼叫、交通統計缺欄均已記錄並修正；所有原始實驗輸出及測試前副本均保留。
- 曾有一次由暫存目錄呼叫儲存 helper 回報未重現的 MATLAB 通用呼叫錯誤；新的唯一暫存根目錄重跑時，helper 成功回傳兩本已格式化狀態。
- 初次最終稽核腳本從暫存目錄執行，使用相對檔名造成找不到 Shared 檔案；改用絕對路徑後通過，未影響程式或測試資料。
- 本次新功能的真實執行僅 GWO；CPO-DE、PSO、GA、SA 的搜尋核心沿用先前五演算法回歸證據。本輪沒有對其新輸出回呼再追加真實模擬，因此不把它們記作本輪端到端驗收。

## 證據位置

- MATLAB GWO 原始輸出：`ValidationEvidence/2026-12-09_GWO_3-call.log`
- 本次驗收與錯誤修正紀錄：`ValidationEvidence/2026-12-09_SharedLogging.md`
- 真實使用者實驗資料：`Shared/Results/`（被 Shared `.gitignore` 忽略）
- 原始 GWO 摘要修正前副本：`ValidationEvidence/Before_TrafficStatsCorrection/`