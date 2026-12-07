# Testing/AlgorithmTests 規範

## 範圍
此目錄保存五種演算法共同測試規格及未來測試程式。核心數學測試與交通場景測試分離：純數學目標檢查搜尋核心；場景測試檢查解碼、限制、模擬器與 Cost。Scenario/Integration 不可替代核心正確性測試。

保留 Testing/run_smoke_tests.m 的位置與 Quick/Core 用途。S-0-A 僅建立測試規劃文件，尚未建立 MATLAB 演算法測試程式。

## 共同測試問題
- 搜尋維度通用性：以已知維度數學問題檢查輸入、候選及回傳尺寸，不假設固定四維。
- 邊界與整數：測 LB/UB、端點、越界、投影/解碼、整數合法性及非法值拒絕。
- RNG 隔離：分開記錄 Optimizer Seed 與 Traffic Seed；測重現及互不污染。
- 評估預算：記 Objective 呼叫、有效候選、無效候選、Simulator Calls、額外稽核與停止條件。
- 最佳解一致性：獨立重新評估 BestSolution，核對 BestCost/容差；稽核呼叫另計。
- 無效候選：明定拒絕、修復或懲罰政策並記原因，不計作有效模擬。
- 共用介面：S-8 前測既有入口/核准 adapter；S-8 後測共同 API 相容矩陣。
- 證據：保存版本、環境、命令、設定、完整輸出、錯誤、退出碼及 SHA-256。

相同 Population 或 Iteration 不代表相同評估預算。初始化、每代評估量、重複評估、候選拒絕及停止條件可能不同。公平比較須先核准 MaxFE 或其他明確口徑，並分開呈現模擬等待時間及程式 Runtime。

## 本機原始證據
未來新測試依 Research/README.md 將原始證據存於 Research/LocalEvidence/<Snn>/<TestID>/，只在實際測試產生證據時建立目錄。每個測試使用唯一 Test ID；同一 Test ID 可在 Research/Evidence_Index.csv 有多列，每列對應一個唯一 EvidenceID。Task/Gate 類非單次測試另用唯一 TaskEvidenceID，存於 Research/LocalEvidence/<TaskEvidenceID>/。Research/Utilities/createStage2EvidenceDirectory.m 與 Research/Utilities/reserveCPODELegacyRunID.m 是輸出位置/識別輔助函式，不是測試程式。S-1-R-A-R1 已用獨立 MATLAB checkcode 與合成零模擬 Fixture 驗證 helper；正式演算法測試仍未建立或執行。只記受控相對路徑和必要 SHA-256，不將個人、私人或認證資料寫入索引。大型證據另行獨立備份；不搬移既有隔離測試資料。此規則不代表本目錄已有可執行測試程式。

## Test ID 與依賴
依 Research/README.md 及 Research/Test_Record_Template.md 使用唯一 Test ID。PASS、FAIL、ERROR、ABORTED 均保存；重測新建 ID 並連結原紀錄。保留 stdout/stderr、結果、退出碼、工作樹差異、設定及快照索引；大型檔案記受控路徑與 SHA-256，不覆寫先前證據。

GA 使用 MATLAB ga，PSO 使用 particleswarm，SA 使用 simulannealbnd，三者依賴相關 MATLAB Toolbox。GWO 使用自訂 GWO_Core local function，CPO-DE 使用自訂 CPO_DE_Optimizer；兩者不是 MATLAB 內建 Solver。runner、交通模擬器及環境可能另需 Toolbox，完整依賴清單待實際驗證。靜態盤點不是 MATLAB Toolbox 或相容性驗收。Quick/Core 是既有 smoke 入口，不等同五演算法套件；執行需依當次授權。