# Stage2 單次測試紀錄範本

填寫實際值。未執行、未知或不適用須分別明示，不得以虛構數值或 0 填補。每筆單次測試使用唯一 Test ID；重測建立新 Test ID 並連結原始紀錄。一筆 Test ID 可引用多個 EvidenceID。

## 身分與目的
- Test ID：
- Stage item：
- Algorithm（GA / PSO / SA / GWO / CPO-DE / COMMON）：
- 測試目的與研究問題：
- 預期結果及事先核准的驗收標準：
- 原始 Test ID（重測時）：
- 重測原因：
- 本機原始證據目錄（`Research/LocalEvidence/<研究項目>/<TestID>/`）：

## 時間、版本與環境
- 開始/結束時間（含時區）：
- 研究事件日期：
- Git Branch：
- 完整 Commit SHA：
- Git Tree SHA：
- 工作樹狀態與未提交差異索引：
- 可重建程式快照索引：
- MATLAB 版本：
- Toolbox 及版本：
- OS、硬體及執行環境：
- 執行命令與工作目錄：
- 必要環境變數名稱（不記秘密值）：

## 外部模擬器
- 是否使用：
- 來源位置/受控引用：
- Git Commit、Tree、工作樹狀態：
- 核心介面或版本識別：
- 未使用時原因：

## 演算法及搜尋空間
- 演算法版本/入口：
- 搜尋維度及變數意義：
- LB、UB：
- 整數、投影、解碼與可行性規則：
- 初始解：
- 初始族群及來源：
- Population、Iteration、MaxFE：
- 停止條件：
- 演算法專屬參數：
- Optimizer Seed 及 RNG 生成器：
- Traffic Seed 及 RNG 生成器：

## 交通場景與目標
- 場景及版本：
- 交通需求、模擬時間及設定：
- Cost 定義、公式、單位及版本：
- 安全/合法限制及版本：
- 純數學目標函數定義（適用時）：

## 執行與結果
- Objective 函數呼叫總數：
- 有效候選解數：
- 無效候選解數及拒絕原因：
- Simulator Calls：
- 額外稽核評估次數：
- BestSolution、BestCost：
- BestSolution/BestCost 一致性檢查：
- Runtime 及計時範圍：
- Time to Target 及目標門檻：
- Convergence 證據：
- Feasibility Rate 及分母：
- 停止原因：
- Exit Code：
- 測試狀態（PASS / FAIL / ERROR / ABORTED）：

## 證據、分析及後續
- Evidence Index EvidenceID（可列多筆，一份證據一個 EvidenceID）：
- 完整 stdout/stderr/錯誤索引：
- 結果檔相對路徑/受控引用：
- SHA-256（適用時）：
- 預期與實際差異：
- 原因分析：
- 限制、未測項及重現注意事項：
- 後續工作：
- 正式研究報告價值：
- 記錄者及覆核者：

## 多次重複實驗（適用時）
每次重複均保留獨立 Test ID 與單次結果；本節只記彙總統計，不取代或覆寫單次紀錄。
- 重複次數：
- 成功判定條件：
- Mean、Standard Deviation、Success Rate：
- 各次 Test ID：
- 失敗、錯誤、中止與重測索引：
