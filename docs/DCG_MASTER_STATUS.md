# DCG 專案總整合台帳

> 最後盤點：2027-01-01（台灣時間）
> 目的：把分散在不同 ChatGPT 對話中的需求，統一成一份可追蹤的 DCG 工作清單。
> 原則：免費優先、不擅自啟用付費 API、不破壞現有功能、繁體中文介面、批次處理、資料新增前先去重。
> 狀態定義：**已驗證**＝本次可查到實際資料或測試結果；**歷史紀錄**＝過去對話曾聲稱完成但本次未重測；**待驗證**＝有程式或資料但未完成實際使用者流程測試；**待開發**＝尚未證實已完成。

## 1. 單一事實來源與工作規則

- 程式碼與靜態網站：GitHub `qawsedrftg0966997922-jpg/diecast-custom-garage`。
- 正式網站：`https://qawsedrftg0966997922-jpg.github.io/diecast-custom-garage/home.html`。
- 後端：既有 Supabase 專案（ref：`fevdtmokwtvgqhwrnotu`）。
- 本台帳是跨對話的需求／狀態索引；每次開發仍須以 GitHub、Supabase 和實際測試為準。舊對話中的「已完成」不自動視為目前已驗證。
- 每批工作回報：新增資料數、品牌／車系清單、更新／修正／刪除數、重複檢查、測試與部署狀態、未解問題。
- 不得把已檢查、已修改、已部署、已測試混為一談；不可以示範數字冒充真實成果。

## 2. 目前可驗證的資料基準

| 模組 | 目前資料量 | 本次盤點狀態 |
|---|---:|---|
| 1:64 模型車目錄 | 3,254 筆 approved | 已驗證 |
| 一般汽車規格 | 518 筆 | 已驗證 |
| 商用車規格 | 183 筆 | 已驗證 |
| 全球汽車新聞 | 54 筆、16 個品牌 | 最近讀檔結果；需後續再次確認更新流程 |
| 假日行事曆 | 11 筆，其中 11 筆 published | 歷史查核結果，需重查 |
| 假日任務 | 13 筆 | 歷史查核結果，需重查 |
| 假日投票 | 0 筆 | 歷史查核結果 |
| 會員收藏／作品／貼文／市集 | 各表曾查得 0 筆 | 歷史查核結果，不代表功能不存在 |

### 2.1 模型車品牌分布（approved）

| 品牌 | 筆數 |
|---|---:|
| Tomica Limited Vintage | 1,367 |
| Mini GT | 409 |
| Tomica | 233 |
| Para64 | 215 |
| Tarmac Works | 171 |
| INNO64 | 124 |
| POP RACE | 124 |
| Hobby Japan | 122 |
| Johnny Lightning | 118 |
| AR Box | 114 |
| LCD Models | 101 |
| Kyosho | 79 |
| Bburago | 55 |
| KAIDOHOUSE x MINI GT | 22 |
| **合計** | **3,254** |

- 最近一次重複檢查：approved 目錄中相同 brand + product_number 的重複群組為 0。
- 最近查得模型車目錄只有 6 筆有非空圖片連結；圖片補齊是高優先待辦。
- 7-ELEVEN 關聯資料 18 筆，17 筆標記為聯名／活動限定類別，0 筆有已確認的限量數量。需逐筆審核分類，不能把合作方當製造品牌，也不能猜限量數。

## 3. 最近一批已驗證新增與修正（2027-01-01）

### 3.1 模型車目錄：新增 6 筆 Tomica
- Mitsubishi Delica Mini 災害用高度先行車：No.31。
- Nissan Kicks：No.112。
- Nissan Kicks 初回特別仕様：No.112。
- Subaru Impreza WRX STI：Tomica Premium No.25。
- Deloitte TOM'S GR Supra：Tomica Premium Racing。
- Toyota GR Corolla 波蘭警察塗裝：AEON No.90，標示 AEON 通路限定／特別塗裝。
- 來源採 Takara Tomy 官方 2027 年 1 月新品頁；圖片只連結官方來源並註記使用限制。

### 3.2 一般車輛規格：新增 3 筆
- Volkswagen The T-Cross MY2027：230 TSI Life、Tech、Style Design。
- 已記錄動力、變速箱、驅動、尺寸、軸距與編成差異。
- 官方型錄未列明價格的編成，明確標示未公布，不填猜測價格。
- Kia Picanto、Stonic 共 5 個編成重新核對 2027 年 1 月官方價格頁；此為資料核對，不計新增車款。

### 3.3 商用車：新增 1 筆
- CMC ET35 雙廂六人座預告車型。
- 標示預計 2027 年 4 月上市；160 hp、30.6 kgf·m。
- 尚未公布的價格、電池容量、尺寸、驅動配置不臆測；清楚標示為預告車型。

### 3.4 驗證與部署
- 曾有一次驗證因未公布價格欄位格式失敗；修正後最新 `Validate Taiwan vehicle data` 執行成功。
- 最新 `DCG Site Quality Checks` 成功。
- 最新 `Deploy static content to Pages` 成功。
- 以上為 GitHub Actions 執行結果；仍不等同 iPhone 實機逐頁測試或所有互動端到端測試。

## 4. 跨對話功能總表

### A. 1:64 模型車資料庫與收藏
- 目標：品牌／車號／車款／系列／比例／版本／發售日期／價格／圖片來源、收藏狀態、重複車、缺車清單、願望清單、相簿、統計、搜尋篩選、JSON／CSV 備份。
- 優先品牌：Tomica、TLV、Mini GT、Tarmac Works、INNO64、POP RACE、Para64、Hobby Japan、Kyosho、LCD Models、AR Box、Bburago、Johnny Lightning、KAIDOHOUSE x MINI GT。
- 特別規則：7-ELEVEN 與其他品牌聯名、活動限定、贈品、會場限定要收錄，並標記「聯名限量」或「活動限定」；製造商與合作方分欄。
- 現況：目錄資料量與品牌分布已驗證；圖片覆蓋不足；會員收藏資料表曾查得空資料，需實測新增／保存／讀取流程。
- 待辦：擴充品牌目錄、補官方圖片、查核重複、建立完整收藏流程、確認公開／私人收藏權限。

### B. 汽車新聞與車輛規格
- 目標：多品牌、多國家、多車型的新車新聞；台灣上市資訊；官方／傳聞標示；新聞來源與圖片；乘用車、進口／國產分類；引擎／馬達、馬力、扭力、變速箱、驅動、車身尺寸、軸距；卡車／巴士／貨卡獨立分類。
- 現況：一般規格 518、商用車 183、新聞最近讀檔 54 篇／16 品牌。
- 待辦：補兩篇缺圖 Subaru 新聞的可信圖片來源；核實新聞更新工作流程；擴充品牌及車系；檢查台灣販售編成與海外車款的來源日期。
- 過往曾記錄新聞自動更新工作流程、來源擴充與保留舊聞等改良，但舊執行紀錄不等於現在排程持續成功，需重新檢查 Actions。

### C. FAQ、SEO、結構化資料
- 目標：網站 FAQ 問答只涵蓋 DCG 網站功能，答案簡短自然；FAQ 結構化資料；各頁標題、描述、分享資訊、sitemap、搜尋引擎索引。
- 歷史紀錄：Search Console 曾完成驗證、提交 sitemap 與首頁索引申請；之後曾回報首頁已編入索引、開始有曝光。
- 待驗證：目前各頁 FAQ schema 是否正確、Google 是否仍收錄、搜尋結果是否有錯誤；需用 Rich Results／Search Console 重新檢查。
- 待辦：避免把過時年份或固定節日日期寫死；節日日期應依每年官方行事曆更新。

### D. 國定假日／節慶模式
- 目標：每年國定假日、節日專屬模式；過年前提示；節日前幾天提醒；每年日期自動變化；首頁及其他頁面一致。
- 已知資料：資料庫曾查得行事曆 11 筆、任務 13 筆；相關 RLS policy 曾做效能整理。
- 待驗證：手機首頁三條線選單曾消失；其他頁面仍有；首頁選單曾被其他按鈕遮蓋。節慶模式顯示、倒數與提醒日期尚須逐頁及跨年測試。
- 待辦：修首頁行動版選單定位／層級；確認假日資料來源、跨年度規則、節前提醒天數及時區。

### E. 會員、登入、社群與論壇
- 目標：登入／註冊分開按鈕、Google 登入、Facebook 登入、會員資料、公開／私人收藏；訪客可讀、會員可發文回覆、管理員管理。
- 歷史紀錄：Facebook App、OAuth 回呼與 Supabase Provider 曾被描述為完成；但曾出現 provider is not enabled 的 400 錯誤，後續又有成功 callback／登入紀錄。
- 狀態：不可宣稱整條 Facebook 登入流程已穩定；必須實測登入、登出、重新登入、會員資料持久化與權限。
- 社群入口：Facebook 社團入口、介紹頁、FreeFlarum 論壇整合曾有 GitHub 修改完成的歷史紀錄，需檢查目前線上導覽與連結。
- 待辦：Google／Facebook OAuth 實機測試；會員資料保存；RLS 角色測試；訪客、會員、管理員權限矩陣。

### F. 改裝預算計算器與收據動畫
- 目標：1:64 改裝預算、項目／數量／單價／總額、訂單管理、逼真的熱感收據列印動畫。
- 使用者限制：沒有蝦皮賣場；不需要蝦皮 API、授權金鑰或自動同步；其他訂單管理功能保留；免費優先。
- 待驗證：目前計算、儲存、編輯、刪除、列印動畫是否正常；不得再把蝦皮 API 授權當必要前置條件。
- 待辦：實際測試金額計算、資料保存、收據動畫、手機版版面。

### G. 雙 AI 自動協作中心
- 目標：ChatGPT 與 Gemini 分別研究、互相審查、整合；任務紀錄僅管理員可見；任務失敗可重試、額度保護、模型可替換。
- 使用者限制：免費優先，不替 OpenAI API 儲值，不得在未同意下產生付費 API 成本。
- 歷史紀錄：曾部署 Gemini 免費優先模式（v14），後續另有 v15 部署紀錄；但 Gemini 真正成功執行、雙 AI 互相審查、失敗重試仍未完成端到端驗證。
- 待辦：確認目前 Edge Function 版本與設定；測試 Gemini 免費模型可用性；確認錯誤訊息、額度保護、管理員權限；禁止無額度時偷偷改用付費 OpenAI API。

### H. 手機版與整體視覺
- 目標：黑／深灰／金色品牌風格、繁體中文、精簡清楚、手機優先；首頁頂部不擁擠；導覽可水平滑動；漢堡選單位置固定且不遮擋其他控制。
- 歷史紀錄：曾提出首頁手機導覽、排版、鍵盤焦點、減少動態效果、新聞分享資訊等改善。
- 待驗證：iPhone 實機首頁及所有內頁的選單、彈層、按鈕遮擋、橫向滑動、表單與卡片版面。
- 待辦：建立統一導覽元件與跨頁測試清單，避免只修好內頁卻漏掉首頁。

### I. 網站自動化、資料品質與安全
- 目標：每日約上午 10 點更新新聞；新聞不足時保留 1–2 篇舊聞；夜間海外新聞合理延後；避免重複資料；免費執行。
- 待驗證：GitHub Actions schedule、最近成功時間、資料更新時間與新聞來源品質。
- 安全待辦：重新查 Supabase security advisor；確認 RLS policy；檢查 SECURITY DEFINER functions；檢查密碼外洩防護與 OTP 設定；用 anon／member／admin 真正測試權限。
- 歷史紀錄：假日相關 RLS 效能與重複政策警告曾經修正，後續查詢未再顯示原本警告；但角色權限仍需實測。

## 5. 優先級排序

1. **P0：保護既有網站與資料** — 備份、GitHub Actions、Supabase RLS、安全設定、首頁手機選單。
2. **P1：資料品質與車款擴充** — 模型車圖片、品牌目錄、聯名限定分類、台灣新車規格、商用車。
3. **P1：會員核心流程** — Google／Facebook 登入、登出、資料保存、公開／私人權限。
4. **P1：雙 AI 協作** — 免費模型實際測試、任務紀錄、重試與額度保護。
5. **P2：新聞與 SEO** — 自動更新、來源驗證、缺圖、FAQ schema、索引。
6. **P2：改裝計算器** — 計算正確、資料持久化、收據動畫。
7. **P2：節慶模式** — 官方年度日期、節前提醒、跨頁一致顯示。

## 6. 下一輪實際執行清單

- [ ] 檢查所有 GitHub Actions workflow 與最近 10 次結果。
- [ ] 盤點網站頁面、導覽連結、重複元件與手機首頁選單。
- [ ] 檢查 Supabase tables、RLS、Edge Functions、Auth provider 與 security advisor。
- [ ] 重新驗證模型車目錄重複、圖片連結與品牌分布。
- [ ] 擴充下一批有官方來源的模型車商品，不虛構商品編號。
- [ ] 擴充台灣新車與商用車規格。
- [ ] 補齊新聞缺圖與來源檢查。
- [ ] 逐一實測會員、雙 AI、假日模式、改裝計算器。
- [ ] 每批更新本台帳的日期、數量、commit、workflow 結果與待辦狀態。

## 7. 不可違反的原則

- 不付費、不新增付費 API、不要求使用者儲值；若功能必須付費，先說明並停在確認前。
- 不把歷史對話的承諾當作已部署事實。
- 不虛構車款、規格、價格、限量數量、圖片或測試結果。
- 不刪除既有功能來換取表面簡化；變更前先檢查相依性。
- 不逐項打斷使用者詢問；能批次查核就批次完成。
- 所有面向使用繁體中文，保持 DCG 黑／灰／金色品牌調性。


## 8. 2027-01-01 第二輪工具盤點（只讀查核）

### 8.1 OpenSEO
- DCG OpenSEO 專案已存在，語系 zh-TW，市場設定台灣；不重複建立專案。
- Search Console 與 Google Analytics 目前尚未連接到此 OpenSEO 專案，因此目前不能用此專案回報實際 Google 點擊、曝光或查詢排名。
- 最近一次完整 Site Audit：31/31 URLs 完成，audit ID：`2fc13e56-a29b-4e81-a997-b8fc88484e00`，未執行 Lighthouse。
- 該次 audit 在 2027-01-01 07:12 完成；其後已有 meta description 修正紀錄，因此 audit 的 10 個缺少描述等問題可能已過時，不能直接視為目前仍存在。需要新一輪 crawl 才能確認。
- 舊 audit 的其他觀察：8 個頁面在純 HTML 擷取下文字量偏少（可能是 JavaScript 動態內容）；feature-center 缺少 H1；orders 曾有兩個 H1。需在重新掃描後再判斷是否仍存在。

### 8.2 Supabase 安全與效能顧問（2027-01-01 15:37 台灣時間）
- Security Advisor：2 個 RLS enabled but no policy 的私有蝦皮 OAuth／憑證資料表。兩表名稱為 `dcg_private_shopee_credentials`、`dcg_private_shopee_oauth_states`，註解標明僅供 Service Role／Edge Functions 使用；無 policy 會使一般 API 角色無法存取，現階段不應為了消除提示而開放。
- Security Advisor：2 個可由 anon 與 authenticated 執行的 SECURITY DEFINER 函式：`dcg_get_holiday_leaderboard(uuid)`、`dcg_get_holiday_vote_results(uuid)`。已讀取函式定義；兩者僅回傳已發布節日的公開排行榜／票數，且 leaderboard 只列公開會員資料。需確認公開顯示是否為預期產品行為，再決定是否收緊 EXECUTE 權限；本輪未修改權限。
- Auth 警告：Email OTP 少於 8 位數、外洩密碼防護未啟用。這兩項需在 Supabase Auth 設定中確認影響後再調整；本輪未變更登入設定。
- Performance Advisor 顯示 53 個未使用索引。網站資料量與流量可能仍低，未使用不代表多餘；本輪不刪索引，避免影響未來查詢。
- Health Advisor：本次未回報項目。
- Edge Functions：`dcg-dual-ai` ACTIVE v15、verify_jwt=true；`shopee-oauth-start` ACTIVE v4；`shopee-oauth-callback` ACTIVE v5；`shopee-token-refresh` ACTIVE v5。雙 AI v15 程式碼已確認免費優先模式會停用 OpenAI 呼叫；但仍需實際請求測試 Gemini、單 AI 備援及管理員權限。
- 收藏資料表 `dcg_collections` 已啟用 RLS，政策允許本人或公開收藏讀取，並限制本人新增／修改／刪除；本輪僅檢查政策定義，未做多角色端到端測試。

### 8.3 本輪變更與限制
- 本輪完成 OpenSEO 專案／SEO audit、Supabase schema／advisor／RLS policy／Edge Function 的只讀盤點。
- 本輪沒有修改網站程式、資料庫結構、權限或 Auth 設定；沒有新增／刪除資料；沒有觸發部署。
- 下一步優先：重新執行一次最新 SEO crawl（先確認 OpenSEO 額度／成本）；接著核實 Auth 安全設定與公開 RPC 的預期權限，再檢查 GitHub Actions 排程及網站頁面導覽。


## 9. 2027-01-01 第三輪查核：新聞資料與首頁導覽（只讀）

### 9.1 最新新聞資料檔核對
- GitHub 最新 `data/car-news.json` 的更新時間欄位為 `2027-01-01 18:43（台灣時間）`，涵蓋 7 天。
- 實際讀檔為 49 篇、16 個品牌、4 個來源網域；相同連結／標題重複筆數為 0。
- 目前 2 篇新聞沒有圖片，皆為 Subaru／CARNEWS：
  - `https://www.carnews.com/feature_story/newcar/959783`（2026-12-31）
  - `https://www.carnews.com/feature_story/newcar/956890`（2026-12-26）
- 本輪搜尋到的 Subaru 原廠圖片頁可作為一般車系圖片參考，但未能確認是上述兩則特定改良消息所使用的實車照片，因此沒有把可能不相符的圖片填入新聞資料。兩筆維持缺圖，等待原文可用圖片或明確授權來源。
- 最新資料檔比上一份歷史基準 54 篇少 5 篇；目前不能只憑數量下降判定錯誤，需檢查新聞更新程式的篩選、保留舊聞及去重規則。

### 9.2 首頁與共用手機導覽程式靜態檢查
- `home.html` 有載入 `dcg-menu.js`，且首頁本身含有 `dcgMenuToggle` 按鈕；共用程式會建立側邊選單及遮罩。
- 共用程式包含 Escape 關閉、焦點回復、Tab 焦點限制、手機導覽水平滑動及 reduced-motion 設定。
- 首頁原始碼中沒有預先寫入 `dcgMenuPanel`，因此共用程式最前方的「若 panel 已存在就 return」判斷，在目前首頁原始碼下不會阻止初次建立選單。
- 以上僅為原始碼靜態檢查，尚未用 iPhone Safari 實際點擊與檢查層級；先前使用者回報首頁選單消失／遮擋問題仍列為待實機驗證，未宣稱已修復。

### 9.3 GitHub Actions 可查性限制
- 已讀取 `.github/workflows/site-check.yml`：push、pull request、workflow_dispatch 會執行網站檢查、CSV 匯入測試、台灣車輛規格驗證及模型品牌一致性驗證。
- 目前連接器提供的 GitHub Actions 介面可查指定 commit 的 workflow runs、job、logs，但沒有提供列出 repository 最近所有 runs 的清單動作；對最新 commit 查詢 push runs 回傳空集合。因此本輪不能據此確認最近 10 次執行，也不能確認新聞排程 workflow 的實際最近執行時間。
- 尚未找到新聞排程 workflow 的確切檔案路徑，本輪沒有猜測檔名或修改排程。

### 9.4 本輪變更與結論
- 本輪完成新聞資料檔、首頁原始碼、共用選單程式及 site-check workflow 的靜態查核。
- 本輪沒有修改網站程式、新聞資料、排程或資料庫；沒有新增／刪除資料；沒有觸發部署。
- 下一步：取得完整 Actions run 清單或透過 GitHub Actions 頁面核對排程；確認新聞 49 篇的保留／篩選原因；補圖只採用與特定新聞內容相符且來源清楚的圖片；再安排 iPhone Safari 實測首頁選單。
