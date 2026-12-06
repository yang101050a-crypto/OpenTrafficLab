# OpenTrafficLab 第二階段研究管理

## 目的與範圍
第二階段依 S-0 至 S-9 穩定化 GA、PSO、SA、GWO、CPO-DE，建立可追溯且公平的數學測試、交通評估與研究證據。研究須區分演算法核心、特定場景、模擬器、Cost 與測試管理；研究目標不代表演算法已通過正確性或效能驗收。

五種演算法共用唯一正式工作區 OpenTrafficLab_Stage2，分支 development/stage2-algorithm-stabilization。不得為各 S 項目複製完整專題。確有隔離環境需要時，須事前記錄用途、來源 Commit、隔離位置、輸入輸出、責任及保留期限；不得整理既有歷史隔離資料夾。

## 版本與資料分工
- Git 是正式程式來源；測試前記錄完整 Commit、Tree、分支及工作樹。
- 本機保存完整命令、輸出、錯誤、退出碼、設定、結果檔及必要快照。
- 獨立備份保存可重建的大型原始資料；索引記錄受控路徑及 SHA-256。
- Notion 用於重要研究事件、決策、限制、摘要及本機證據索引，不取代 Git 或大型原始 Log。
- 歷史文字報告標為歷史文字報告，不得稱為原始 Log、完整重現資料或實際重跑結果。

Stage2-G0 已驗收 PASS，完成本機獨立分支及 Worktree 建立。Stage2-G1 已驗收 PASS_WITH_LIMITATIONS，完成指定遠端分支同步及 upstream 設定。G1 首次失敗 dry-run 紀錄缺少精確時間戳，須保留此限制，不得補造時間。S-0-A 六份文件經 ChatGPT 全文審查為 PASS_WITH_LIMITATIONS；本次依審查作局部修訂，不重新執行 S-0-A。S-0-B 已完成並經審查為 PASS_WITH_LIMITATIONS；S-0-C 已完成，驗收 PASS_WITH_LIMITATIONS；S-0-D 尚待授權與執行，S-0 整體尚未正式結案。本次不修改 Notion。

## Test ID 與狀態
每項獨立測試使用唯一 Test ID，建議格式：

    S2-S02-CPODE-YYYYMMDD-001

共同測試可用 COMMON。日期採研究事件當地日期，並記含時區開始、結束時間。重測一律建立新 Test ID，連結原始 ID 並記錄重測原因，不覆寫原紀錄。

單次測試狀態為 PASS、FAIL、ERROR、ABORTED。研究任務/里程碑可用 PASS_WITH_LIMITATIONS、BLOCKED。不得混淆單次測試與研究 Gate。中止、錯誤及失敗都須保存。

## 證據保存
1. 執行前記錄目的、預期、版本、設定、命令及驗收條件。
2. 執行後保存 stdout、stderr、退出碼、時間、結果與原因分析，不只保存最佳結果。
3. 原則不覆寫、刪除或任意移動既有實驗證據；只有使用者明確核准的特定歷史資料整理，且保存來源、檔名、內容、SHA-256 及完整搬移索引時，才可依核准範圍搬移。此例外只涵蓋 S-1-R 規劃的 CPODE 32 個歷史輸出，不授權移動其他證據。修正或重測另建 ID 及新檔名。
4. 大型 MAT、CSV、Log 或快照保留於核准的本機及獨立備份；索引記路徑、檔案資訊與 SHA-256。
5. 快照說明來源 Commit、未提交差異及重建方式。只有 SHA 不代表內容已備份。
6. 不因單一 S 項目複製完整專題；隔離環境需先說明用途、管理與保留方式。

## 本機原始證據保存
未來新 Stage2 單次測試的本機原始證據，按需保存於 `Research/LocalEvidence/<研究項目>/<TestID>/`。S-1 等非單次測試任務使用唯一 TaskEvidenceID，格式為 `S2-TASK-<StageItem>-YYYYMMDD-NNN`，保存於 `Research/LocalEvidence/<TaskEvidenceID>/`。ID 與資料夾不得重複；建立前檢查是否存在，禁止覆寫既有證據。

只有實際研究產生證據時才建立對應目錄及檔案，不預建空白 LocalEvidence 目錄、不建立虛構測試或結果。依實際需要保存 `Test_Record.md`、`stdout.log`、`stderr.log`、`Manifest.csv`、`Result.mat`、候選解/收斂資料、程式差異或可重建快照；不要求每次產生所有種類。

未提交程式需保存可重建差異或快照，記錄基底 Commit/Tree、檔案清單、差異/快照引用、SHA-256 及重建步驟；只有雜湊不足以重建。每份原始證據在索引登錄時計算 SHA-256；驗收、移轉或獨立備份還原時重新計算並與索引比對；若不一致，停止使用並記錄差異。Evidence Index 可為同一 TestID 建立多列，每列一個唯一 EvidenceID，並以受控相對路徑或引用連結本機證據。索引不得包含個人、私人或認證資料。大型證據另行獨立備份；GitHub 同步不是完整備份。

上述保存位置只適用未來新研究證據，不授權搬移之前的隔離測試資料或其他歷史證據。CPODE 32 個歷史輸出仍依 S-1-R 的獨立核准與 Manifest 規劃處理。本次不建立 LocalEvidence 目錄或測試檔案。

單次測試回答一個明確檢查是否成功；研究 Gate 彙整測試、證據與限制後判定。S-0-C 為制度驗收，S-0-D 才處理版本提交及研究紀錄同步。未執行項目須明列未執行。