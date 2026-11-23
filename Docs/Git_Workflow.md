# OpenTrafficLab Git 版本管理流程

本文件補充 `AGENTS.md` 的 Git 操作流程。若兩份文件有差異，以 `AGENTS.md` 及使用者當次明確指示為準；本文件不得放寬研究資料、Git 歷史、權限或安全保護規範。

## 1. Git 版本管理定位

- `C:\Users\User\Documents\MATLAB\OpenTrafficLab_Git` 是正式研究程式來源；日常修改只在此工作區內進行。
- GitHub 私人儲存庫用於正式版本同步。同步前後都要確認分支、Commit、差異及資料範圍。
- Notion 用於研究知識、研究歷程、設計決策、實驗分析、問題追蹤及歷史保存；Git 是正式程式版本來源。未經使用者確認不得修改 Notion。
- 原始專題、備份及歷史暫存位置用於保留或追溯，不作為日常修改來源。
- GitHub 同步不是完整獨立備份；重要研究資料仍須依專案規範保存獨立備份及可追溯索引。

## 2. 標準開發流程

依序完成下列工作，並依任務範圍記錄實際結果：

1. 讀取工作區根目錄 `AGENTS.md` 及直接相關文件。
2. 確認目前研究階段、任務需求及授權範圍；不得自行提前啟動後續階段。
3. 檢查工作目錄、分支、HEAD、工作樹及暫存區；未提交檔案視為使用者資料。
4. 閱讀相關程式並分析研究、安全、合法性及架構影響。
5. 提出最小必要修改方案及相應測試方案；重大研究選擇先取得使用者確認。
6. 僅修改當次明確授權的工作區檔案。
7. 依修改範圍執行 MATLAB 測試及除錯；不得擅自執行高成本完整最佳化實驗。
8. 按 `AGENTS.md` 保存完整研究紀錄，不覆寫既有結果；符合重大研究紀錄條件且任務範圍允許時，依第 8 節更新新版 Notion 研究紀錄。
9. 檢查完整 Git 差異、敏感資料及工作樹。
10. 建立 Commit 前取得使用者授權；授權只涵蓋明確指定的範圍。
11. Push 前另行取得使用者授權，並依本文件檢查遠端及推送範圍。
12. 完成後驗證 Git 狀態、測試證據及交接事項，清楚標示已驗證、未驗證及錯誤。

## 3. Git 唯讀檢查

這些命令用於檢查，不會自行授權後續修改或同步操作：

| 命令 | 用途與適用情境 |
| --- | --- |
| `git status --short` | 快速檢查工作樹及暫存區有哪些變更。操作前後都應記錄。 |
| `git log --oneline --decorate --graph` | 檢視 Commit 順序、分支位置及歷史關係。 |
| `git diff` | 檢視尚未暫存的已追蹤檔案差異；新未追蹤檔案不會出現在此差異中。 |
| `git diff --cached` | 檢視已暫存、下一次 Commit 將納入的完整差異。 |
| `git branch -avv` | 檢視本機及已記錄的遠端追蹤分支與其 Commit；不會即時更新遠端資訊。 |
| `git tag --list` | 檢視本機標籤；需要比對目標 Commit 時再使用 `git show-ref --tags` 或 `git rev-parse`。 |
| `git rev-parse HEAD` | 取得目前 HEAD 的完整 Commit 雜湊；也可解析指定分支或標籤。 |
| `git fsck --full` | 唯讀檢查 Git 物件資料庫的連結與完整性；回報實際輸出，不以無輸出推論其他驗證已完成。 |

`git status` 常見狀態：已追蹤且未修改的檔案不列出；已追蹤檔案的工作樹修改屬「未暫存」；已加入索引的變更屬「已暫存」；未納入版本管理的檔案屬「未追蹤」。同一檔案可同時有已暫存與未暫存修改。先確認每項變更的來源與用途，不得因不熟悉而清除或覆寫。

## 4. Commit 標準流程

1. 修改前確認分支、HEAD、`git status --short` 及暫存差異；若狀態與預期不同，先停止並回報。
2. 只對明確核准的檔案執行 `git add -- <指定路徑>`；不得把 `git add .` 或 `git add -A` 當預設作法。
3. 檢查 `git diff --cached --name-status`、`git diff --cached --stat` 及完整 `git diff --cached`，確認沒有其他檔案或未授權內容。
4. 執行 `git diff --cached --check`，處理或回報空白錯誤及換行差異；不得任意改 Git 設定。
5. 提交前再次確認暫存內容、排除敏感資料，並取得使用者對檔案範圍及 Commit 的授權。
6. Commit 後檢查完整 SHA、訊息、父 Commit、實際檔案及差異統計、工作樹狀態；必要時依授權執行 `git fsck --full`。

訊息使用簡短類型前綴，內容描述變更：

| 類型 | 用途 | 專題適用範例 |
| --- | --- | --- |
| `feat` | 新增研究或開發功能 | `feat: add scenario configuration interface` |
| `fix` | 修正已確認的錯誤 | `fix: preserve optimizer seed across evaluations` |
| `refactor` | 不改變預期行為的程式整理 | `refactor: separate phase validation logic` |
| `test` | 新增或調整測試 | `test: add RNG isolation regression check` |
| `docs` | 文件或研究說明 | `docs: document Git workflow` |
| `chore` | 維護性工作 | `chore: add project guidelines and MATLAB smoke tests` |

Commit 以具獨立研究或開發意義的變更為單位。不得為追求乾淨工作樹而擅自提交未完成修改，也不得將不同目的或使用者既有修改混入同一 Commit。

## 5. 遠端 Push 標準流程

Push 會改變遠端狀態，必須在使用者明確授權後進行，並限定分支與範圍：

1. 確認 `origin` 是 OpenTrafficLab 正式私人儲存庫，記錄本機分支、HEAD、工作樹及本機 `origin/main`。
2. 以 `git ls-remote --refs origin` 查詢遠端即時 refs；記錄 main、其他分支及標籤。不得以舊的遠端追蹤資訊代替即時查詢。
3. 比較本機與遠端 Commit，確認沒有非預期變更或分歧。
4. 檢視將推送的 Commit 與完整檔案差異，確認只含授權內容，且不含 Xinsheng_Bade、未授權第三方程式、憑證或私人資料。
5. 對 main 使用限定 refspec 執行 dry-run：`git push --dry-run --no-follow-tags origin refs/heads/main:refs/heads/main`。檢查實際輸出及退出碼。
6. dry-run 範圍正確且授權仍適用時，才執行 `git push --no-follow-tags origin refs/heads/main:refs/heads/main`。
7. 再次查詢遠端 refs，確認 main 指向預期 Commit、其他 refs 未變、本機與遠端同步，並確認工作樹狀態。

禁止未經明確確認的 Force Push、`push --all`、`push --tags`、mirror 推送，或任何超出授權分支及 Commit 範圍的操作。不得用同步操作上傳歷史分支或標籤。

## 6. Fetch、Pull 與版本差異

`git fetch` 取得遠端物件及指定遠端追蹤資訊，但不會把遠端版本整合到目前分支；`git pull` 會先 Fetch，再依設定或指定策略整合到目前分支，因而可能改變工作區及分支歷史。

一般先查詢遠端 refs、Fetch 指定分支，再檢視 `git log`、分支領先／落後數、`git diff HEAD origin/main` 及工作樹；確認內容與影響後，才依使用者授權執行 Pull。預設採用 fast-forward only，例如 `git pull --ff-only --no-tags origin main`，避免產生額外 Merge Commit。

遠端版本非預期、分歧、衝突、工作區有未提交修改或發現敏感資料時，停止整合並回報。不得擅自執行 `reset`、`rebase`、`merge`、`stash`、`revert`，或覆寫使用者資料。依賴快速更新測試的結果，不得誇大為已驗證實際新 Commit 的 fast-forward 或衝突處理能力。

## 7. 歷史資料與內容保護

- 保護 `archive-original`、`legacy-history` 及既有歷史標籤；未經明確授權不得刪除、改寫、移動或推送它們。
- 不得將 `Xinsheng_Bade`、未授權第三方程式、憑證或私人資料提交或上傳遠端。
- 不得任意執行 `git clean`、`git prune` 或刪除 Git 歷史物件；未提交檔案視為使用者資料。
- 保留必要授權聲明及既有研究資料，不覆寫或刪除實驗結果。外部程式依 `AGENTS.md` 的授權、來源封存及整合規範處理。

## 8. 研究紀錄與 MATLAB 測試

遵守 `AGENTS.md`「研究紀錄與實驗資料」及「工作區與 MATLAB」規範。依修改範圍選擇適當檢查：`Testing/run_smoke_tests.m` 的 Quick 檢查檔案、依賴及 MATLAB path，不跑交通模擬；Core 另執行固定場景回歸模擬。未實際執行不得宣稱通過，未經使用者同意不得執行高成本完整最佳化實驗。

所有正式演算法穩定化測試均須保存成功、失敗、錯誤、中止及重測紀錄，保留獨立 Test ID、環境、Commit／差異、設定、種子、評估次數、耗時、完整輸出／錯誤／退出碼、狀態及分析。只有對話文字報告的歷史資料須標明是既有報告，不能稱為完整原始 Log。`Research` 與 `Testing/AlgorithmTests` 的正式研究紀錄架構及格式留待第二階段 S-0 確認；本流程文件不代表已建立該結構。

### 新版 Notion 研究歷程更新

使用者已確認重要開發持續更新新版「OpenTrafficLab｜過程記錄」中的「研究與開發紀錄」資料庫。重大功能變更、設計決策、研究問題、錯誤與修正、測試驗收、正式實驗及研究里程碑應留下紀錄；微小排版或程式文字調整不必各自建立紀錄。新增前先查找相符項目，避免重複建立；同一事件有新進度時更新適當紀錄並保留可追溯歷程。舊 Notion 46 頁永久保留為唯讀歷史參考。

研究紀錄應包含事件日期、階段與主題、背景／問題、目的、方法及設計理由、實際工作、錯誤與修正、結果、未完成事項及限制、Git Commit 或版本證據、測試／實驗資料索引，以及對成果報告的用途。不得以 Notion 建立時間替代研究事件日期，也不得把計畫或歷史文字報告當成已驗證研究成果。正式程式仍以 Git 為準；完整原始碼、大型 MAT 檔與 Log 保存於本機及獨立備份，Notion 保存摘要與證據索引。

更新時應使用使用者已確認的持續維護要求，並遵守當次任務範圍；該要求只涵蓋相關研究紀錄，不授權其他 Notion 變更。若當次指示禁止 Notion 寫入、目標範圍不明或連接器無法使用，應提供紀錄草稿並標示「尚未同步至 Notion」，不得宣稱已更新或盲目重試。僅在重要研究成果已通過適當驗證後，更新對應成果報告素材。Notion 操作不改變 Git Commit、Push、分支或合併的授權要求。

## 9. 權限及異常處理

維持 `workspace-write` 與 `on-request` 核准政策。需要額外 MATLAB 執行或 GitHub 網路存取權限時，使用正式單次核准流程；不得自行提高永久權限、修改認證設定或繞過限制。遇到錯誤時保留並回報實際指令輸出、錯誤訊息、退出碼、核准及修正結果。若檢查未通過或操作範圍異常，停止可能改變資料的後續步驟。

## 10. 已驗證能力與限制

截至 2026-11-19，依 H-1 至 H-6 的既有實際操作紀錄，已驗證下列能力：

- Git 唯讀狀態、分支、Commit、標籤及差異檢查。
- 限定檔案暫存與完整暫存差異檢查。
- 本機 Commit 及 Commit 內容驗證。
- Push dry-run、正式 main Push 及遠端版本驗證。
- 指定測試分支清理。
- 指定 main 的 Fetch、已同步版本下的 fast-forward only Pull，以及 Commit 差異檢查。
- 操作期間對歷史分支及既有標籤的保護檢查。

以上是特定工作區、版本與執行條件下的歷史驗收結果，不構成所有情況均成功的保證。Fetch 後 Pull 當時回報 Already up to date；尚未實際驗證下載新 Commit 後的 fast-forward 更新、版本分歧或衝突處理。不得把未執行或規劃中的操作宣稱為已驗證。
