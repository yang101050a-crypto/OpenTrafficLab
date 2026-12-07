# 歷史 CPO-DE 輸出封存

此目錄保存由 S-1-R-A 核准搬移的 32 個 CPO-DE 歷史檔案：12 個收斂 XLSX、10 個 Details MAT、10 個 Best Simulation XLSX。Manifest.csv 以相對路徑逐檔列出原路徑、封存路徑、大小、SHA-256、原始 Git blob、來源 Commit/Tree、可知來源與限制。

## 來源與完整性

來源版本為 Commit cd5bf0c4cfbc11ee066bdd689de578551ded17e1，Tree cf02dfdcc5dcc49092efc68edf3ea7849dc9f0a3。檔案只做原位搬移；沒有開啟後重存、轉換或重新產生。封存檔案應視為唯讀歷史證據，未來新研究輸出不得寫入此目錄。

## Run012 已有記錄

先前 S-1-B-R3 的唯讀檢查報告 Run012 Details MAT 記錄：Algorithm=CPODE、MaxIterations=40、PopulationSize=20、RandomSeed=12、InitialPhases=[15 15 15 15]、InitialCost=7321、BestPhases=[19 17 11 10]、BestCost=4774.05、TotalGeneratedCars=77、EnteredCount=69、VirtualQueueCount=8、NoMotionStrategyCount=0、SimulationSeconds=100、SampleTime=0.05、PenaltyTime=500。

S-1-B-R3 的報告另推導一種 Cost 分解：In-network wait=774.05 秒、Virtual Queue penalty=4000 秒、診斷填值=800 秒；Details 的 RealTotalWaitTime=1574.05 秒包含診斷填值，OptimizerCost=774.05+4000=4774.05 秒。這是依先前保存欄位所作的推導，尚待逐車原始欄位在後續研究中重新核對；本次未執行 MATLAB 或模擬，不能稱為本次驗證。

S-1-B-R3 的既有唯讀報告指出，Run012 Best Simulation XLSX 中的 22 項設定文字與 Details MAT 相符；這是先前證據，不是本次重新解析。Run012 Convergence XLSX 沒有 RunID/RandomSeed 欄位，與 Details MAT 的確切關聯尚未建立。其餘檔案的完整參數與逐檔來源也不得只依檔名推定。歷史輸出不代表現行演算法已通過正確性、穩定性、公平性或效能驗收，也不等同完整原始 Log 或已完成獨立備份。