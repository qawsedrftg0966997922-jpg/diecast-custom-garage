# DCG 專案總整合台帳

> 最後盤點：2027-01-02（台灣時間）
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
| 1:64 模型車目錄 | 3,302 筆 approved | 2027-01-02 已重新驗證 |
| 一般汽車規格 | 521 筆 | 2027-01-02 已重新驗證 |
| 商用車規格 | 183 筆 | 已驗證 |
| 全球汽車新聞 | 41 篇、15 個品牌 | 2027-01-02 最新讀檔；更新流程待追查 |
| 假日行事曆 | 11 筆，其中 11 筆 published | 歷史查核結果，需重查 |
| 假日任務 | 13 筆 | 歷史查核結果，需重查 |
| 假日投票 | 0 筆 | 歷史查核結果 |
| 會員收藏／作品／貼文／市集 | 各表曾查得 0 筆 | 歷史查核結果，不代表功能不存在 |

### 2.1 模型車品牌分布（approved）

| 品牌 | 筆數 |
|---|---:|
| Tomica Limited Vintage | 1,381 |
| Mini GT | 410 |
| Tomica | 242 |
| Para64 | 215 |
| Tarmac Works | 178 |
| INNO64 | 124 |
| POP RACE | 139 |
| Hobby Japan | 124 |
| Johnny Lightning | 118 |
| AR Box | 114 |
| LCD Models | 101 |
| Kyosho | 79 |
| Bburago | 55 |
| KAIDOHOUSE x MINI GT | 22 |
| **合計** | **3,302** |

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


## 2027-01-01 第四輪大批次資料品質盤點（模型車目錄）

### 本輪已驗證
- Supabase `public.dcg_model_catalog` 欄位已核對：品牌、品名、產品編號、系列、比例、發售日期、版本色、來源、狀態、圖片網址、聯名合作方、版本類型、限量數量、發售通路、官方來源、圖片授權狀態／說明／檢查時間。
- approved 模型車仍為 **3,254 筆、14 個品牌**；按 brand + product_number 分組的重複群組 **0**。
- 圖片網址非空僅 **6 筆／3,254 筆（0.18%）**。品牌圖片覆蓋：Tomica 6/233；其餘 13 個品牌目前皆為 0：Tomica Limited Vintage 0/1,367、Mini GT 0/409、Para64 0/215、Tarmac Works 0/171、INNO64 0/124、POP RACE 0/124、Hobby Japan 0/122、Johnny Lightning 0/118、AR Box 0/114、LCD Models 0/101、Kyosho 0/79、Bburago 0/55、KAIDOHOUSE x MINI GT 0/22。
- 版本類型目前有資料 233 筆：活動限定 93、通路限定 32、聯名款 29、原廠限量 29、聯名限量 26、特殊版本 22、通路限定／特別塗裝 1、聯名限定 1。後兩種用語與既有分類不一致，後續需審核後統一，不直接批次改寫。
- collaboration_partner 非空 121 筆。需抽查製造品牌與合作方是否分欄正確；不能把合作方計入製造品牌數量。
- image_license_status 為非 verified 的資料共 3,254 筆。這是欄位狀態統計，不代表已確認侵權；後續需建立可核對的圖片授權標記規則。不得直接把官方商品圖片一律視為可自由轉載。
- 目前目錄資料多數已有來源網址，但有來源不等於圖片授權已確認。

### 本輪變更／部署
- 本輪只完成欄位與資料品質查核；**沒有修改模型車資料列、沒有新增車款、沒有替換圖片，也沒有部署網站**。避免將未驗證圖片或版本分類寫入正式目錄。
- GitHub 目錄前端的圖片呈現程式尚未定位到可確定的檔案位置；本輪未做猜測式程式修改。

### 下一批執行優先順序
1. 先處理圖片授權與圖片呈現：建立「原廠可嵌入／授權確認／僅供來源參考／待確認」狀態；只有來源及使用條件清楚的圖片才寫入 image_url。
2. 先為 13 個零圖片品牌挑選可驗證樣本，逐筆確認產品編號與圖片相符，再擴大批次；不要用通用車款圖代替模型車實物圖。
3. 審核 233 筆版本標記及 121 筆合作方欄位，統一「聯名限量／活動限定／通路限定／原廠限量」分類，沒有官方數量證據時 limited_quantity 保持 null。
4. 之後再進行模型車新品新增與規格資料擴充，持續以 brand + product_number 去重。


### 同批次車輛規格／新聞資料靜態品質檢查
- 一般汽車規格：**518 筆、41 個品牌**；必填欄位（品牌、車型、編成、價格、車身、能源、引擎、馬力、扭力、變速箱、驅動、尺寸、軸距、來源）逐筆檢查皆無空值；以 brand + model + trim 組合檢查重複群組為 0。
- 商用車規格：**183 筆、13 個品牌**；同一組必填欄位逐筆檢查皆無空值；brand + model + trim 重複群組為 0。
- 汽車新聞資料檔目前 **49 篇**，缺圖 2 篇，重複連結／標題群組 0；涵蓋 16 個品牌、4 個來源網域。來源網域清單：news.u-car.com.tw、車訊網 CARNEWS、www.lian-car.com、autos.yahoo.com.tw。
- 上述為資料檔靜態檢查，沒有實際執行前端頁面或手機端操作測試，也沒有改動車輛規格與新聞資料檔。


## 2027-01-02 第五輪整合優化（資料更新與部署驗證）

### 5.1 一般汽車規格資料：2027 年式 Mazda CX-30 編成拆分
- 原有 1 筆「CX-30」合併編成紀錄（20S Ace Edition／Premium／Signature／Air Edition），改為 4 筆獨立編成紀錄。
- 新資料：20S Ace Edition（88.8 萬）、20S Premium（98.8 萬）、20S Signature（104.8 萬）、20S Air Edition（108.8 萬）。
- 四筆均沿用官方新聞稿可確認的 1,998 c.c. SKYACTIV-G、165 PS、21.7 kg-m、6 速手自排、前輪驅動、車身尺寸與軸距；價格與編成以台灣馬自達 2027 年式官方新聞稿為準。
- 資料量由 518 筆增加至 521 筆；本次是 1 筆合併紀錄拆成 4 筆獨立編成，淨增加 3 筆，不應誤報為 3 款全新車系。
- 更新檔案：data/car-specs.json；commit：7a2da2b0a715aeafb14fe63df1b1b7c536d71467。
- JSON 靜態檢查：ID 重複 0、核心規格欄位缺漏 0。

### 5.2 1:64 模型車目錄與新商品收錄原則
- Supabase dcg_model_catalog 目前仍為 3,254 筆 approved；相同 brand + 非空 product_number 的重複群組 0。
- 本輪未把尚有比例標示矛盾的新 Tomica REBORN 商品直接列為 approved；需先確認是否符合 1:64 收錄標準，避免錯誤商品污染正式目錄。
- 目前圖片覆蓋率仍為低優先改善項，需依可用官方圖片、授權及品牌來源逐批補齊；不可把未確認授權的官方圖片標記為 verified。

### 5.3 新聞資料檢查
- 最新 data/car-news.json 更新欄位為 2027-01-02 18:29（台灣時間）；實際讀取 41 篇、15 品牌。
- 本輪已對新聞連結、必要欄位與缺圖做重新檢查；需以本輪工具結果為準，不沿用先前 49／54 篇舊基準。
- 新聞更新程式及排程仍待追查；本輪沒有更改新聞資料或排程。

### 5.4 GitHub Actions 與部署
- commit 7a2da2b0a715aeafb14fe63df1b1b7c536d71467 觸發三個 workflow：
  - DCG Site Quality Checks #659：成功。
  - Deploy static content to Pages #1154：成功。
  - Validate Taiwan vehicle data #103：成功。
- 三個 workflow 的 job steps 均回報 success；此結果確認自動檢查及 Pages 部署工作成功，不等同 iPhone 實機逐頁／會員端到端測試。

### 5.5 Supabase 與會員郵件
- 2027-01-02 Supabase Issues 仍回報 2 個公開可執行 SECURITY DEFINER RPC（anon 與 authenticated 角色各有警告）、外洩密碼防護未啟用、Email OTP 少於 8 位數。尚未變更權限或 Auth 安全設定，以免未確認公開節日投票功能需求前造成中斷。
- 使用者在 Supabase Dashboard 回報已完成自訂 SMTP 欄位設定並儲存；本輪無法透過現有 Supabase 工具讀取 SMTP 機密設定，故標示為「使用者回報已儲存，尚未端到端驗證」。
- Confirm sign up 主旨已由使用者回報修改並儲存；Body 內文尚未確認完成，驗證信實際寄送、寄件者顯示及點擊驗證連結仍待測試。

### 5.6 SEO 與手機版
- OpenSEO 專案仍為既有 DCG 專案；Search Console、Google Analytics 尚未連接，不能宣稱已取得實際 Google 曝光／點擊數。
- 本輪已啟動新一輪 50 頁上限的 site crawl，audit ID：9f84419a-e150-479c-91e4-7181f71ea3fa，啟動時仍在 crawling，結果待完成後讀取。
- 手機選單程式已靜態讀取，仍需 iPhone Safari 實際測試首頁及內頁按鈕層級、選單開關與遮擋問題。

### 5.7 本輪變更範圍與下一步
- 已修改並部署：一般汽車規格 JSON（CX-30 編成拆分）。
- 已驗證：JSON 核心欄位、重複 ID、三個 GitHub Actions workflow 成功。
- 尚未修改：模型車目錄、新聞、商用車資料、Supabase schema／RLS／Auth 設定、SMTP Body、手機導覽程式。
- 下一批優先：擴充有官方來源的 1:64 商品與台灣新車規格；檢查 41 篇新聞的保留規則與圖片；完成全站 SEO crawl；逐一檢查收藏、合作賣家、抽獎、社群、改裝計算器、雙 AI、節慶模式與會員流程。


## 2027-01-02 第六輪：2027 年 2 月 Tomica 新品與全站 SEO 盤點

### 6.1 模型車目錄：新增 9 筆官方新品
- Supabase dcg_model_catalog 新增 9 筆 approved，全部引用 Takara Tomy 官方 2027 年 2 月新品頁；品牌維持 Tomica，合作／通路欄位分開記錄。
- 新增：Tomica No.27 Honda CR-V、No.98 Tesla Model S、Tomica Premium Racing Mazda 787B Test Car、Tomica REBORN Mitsubishi Colt Galant GTO、LAWSON 原創 Honda Prelude，以及 FamilyMart 原創 Mitsubishi Lancer Evolution IV、Honda NSX、Toyota GR Supra、Nissan GT-R。
- FamilyMart 4 筆與 LAWSON 1 筆，共 5 筆標記為通路限定；合作／通路名稱分別存於 collaboration_partner、release_channel，未填寫未公布的限量數量。
- No.27／No.98 使用 Tomica 標準比例不固定標示；Mazda 787B Test Car、Colt Galant GTO 保留「官方未公布比例」標示，不臆測比例。
- 同時修正既有 Nissan Fairlady Z RZ34（Premium No.37）的比例：官方頁明列 1/60，資料由「比例不固定」更正為 1:60。
- 目錄 approved 總量由 3,254 增至 **3,263**；Tomica 由 233 增至 **242**，仍為 14 品牌。相同 brand + 非空 product_number 重複群組 0。
- 官方新品來源：https://www.takaratomy.co.jp/products/tomica/new/2702.htm 。
- 圖片仍僅 6 筆有 URL，0 筆授權狀態為 verified；本輪未擅自搬用官方圖片或宣稱已取得圖片授權。

### 6.2 一般汽車規格：CX-30 編成拆分
- 2027 年式 Mazda CX-30 由 1 筆合併資料拆成 4 筆獨立編成，淨增加 3 筆，資料總量 521；價格、動力與尺寸依台灣馬自達官方新聞稿。
- commit：7a2da2b0a715aeafb14fe63df1b1b7c536d71467；三個 Actions（品質檢查、台灣車輛資料驗證、Pages 部署）均成功。

### 6.3 汽車新聞資料品質
- 最新 data/car-news.json：41 篇、15 品牌；重複連結 0、必要欄位缺漏 0、缺圖 2 篇。
- 目前缺圖仍保留待查，不以不相符的車系照片填補；新聞自動更新程式與保留舊聞規則仍待追查。

### 6.4 全站 SEO crawl（2027-01-02）
- OpenSEO 新一輪 crawl 完成 35 頁，audit ID：9f84419a-e150-479c-91e4-7181f71ea3fa；35 頁均成功讀取，未執行 Lighthouse。
- Findings：12 個 missing meta description、10 個 thin-content、1 個 missing H1、1 個 multiple H1、2 個短 meta description；另有 13 個 noindex 頁面及 1 個 canonicalized page（資訊型提示）。
- 12 個缺少描述的頁面多為登入、管理、訂單或會員私有頁，已有 noindex 設定；不應為消除爬蟲警告而把私有頁改成可索引。
- 公開頁面值得優先處理的文字量問題：car-news.html（144 words）、giveaways.html（60）、holiday-center.html（98）、news-center.html（73）、news.html（116）、showcase.html（60）、vendors.html（61）、workshop.html（126）。部分頁面可能由 JavaScript 動態載入資料，需先確認實際使用者畫面再決定是否補靜態說明。
- feature-center.html 缺 H1 但同時 noindex 且 canonical 指向 voting.html；orders.html 有兩個 H1 但屬 noindex 私有頁，暫列低優先修整，不改索引策略。
- Search Console 與 Google Analytics 仍未連接 OpenSEO，故無法提供真實 Google 點擊、曝光或排名數據。

### 6.5 Supabase 安全與郵件
- 最新 Issues 仍有 2 個公開可執行 SECURITY DEFINER RPC（anon／authenticated 角色警告）、外洩密碼防護未啟用、Email OTP 長度低於 8 位數；未擅自更改權限或 Auth 設定。
- 使用者回報自訂 SMTP 已填妥並儲存；Confirm sign up 主旨已修改並儲存。郵件 Body 及實際寄信／驗證連結仍待完成測試。

### 6.6 本輪完成與下一批
- 已修改：一般汽車規格 JSON；Supabase 模型車目錄新增 9 筆、修正 1 筆比例。
- 已驗證：模型目錄 3,263 筆、14 品牌、重複群組 0；汽車規格 521 筆；三個 Actions 成功；SEO crawl 35 頁完成。
- 下一批：擴充 Mini GT、TLV、Tarmac Works、INNO64、POP RACE、AR Box 等品牌的 2027 新品；補足有明確來源及可合法連結的圖片；改善公開動態頁面的可讀內容；逐項端到端測試會員、賣家、抽獎、收藏、社群、預算計算器、雙 AI 與節慶模式。


## 2027-01-02 第七輪：公開功能說明與內容品質改善

### 7.1 合作賣家與抽獎活動
- giveaways.html：更新 meta description，新增活動參加流程說明，涵蓋查看主辦商家／獎品／期間／規則、站內或外部參加方式、截止與得獎公告；保留主辦商家負責獎品及抽獎結果的責任說明。
- vendors.html：更新 meta description，新增申請審核、賣家自行管理商品、店家官方網站／LINE／Facebook／蝦皮連結展示，以及初期免費與交易由賣家平台處理的說明。
- 未修改合作審核、商品權限、抽獎報名或資料表邏輯；本輪只改善頁面說明與搜尋摘要。

### 7.2 汽車情報、模型車情報與會員展示
- car-news.html：補充官方消息、媒體報導、待官方核實資訊的區分，以及台灣上市、售價、編成與海外發表的查證原則。
- news-center.html：補充全球新車新聞與 1:64 模型車情報的資料分流與篩選說明。
- news.html：補充品牌範圍、新品／預購／通路限定分類原則，以及不推測未公布比例、限量數量及台灣到貨日期的說明。
- showcase.html：補充公開展示、私人收藏及電子郵件不公開的說明；不更動會員隱私邏輯。

### 7.3 部署與品質檢查
- 最新頁面內容 commit：203590e43242d3902d968cf46fffbfb8d205573a。
- DCG Site Quality Checks #669：成功；頁面／本機參照／新聞資料檢查、收藏 CSV 匯入測試、台灣車輛資料驗證、模型品牌一致性驗證均成功。
- Deploy static content to Pages #1164：成功。
- 本輪已重新啟動 SEO crawl，audit ID：b64d3c10-5c82-4105-871a-91edd8769e71；啟動時仍在 crawling，待完成後再比較薄內容與描述警告。
- 未改動會員／管理頁 noindex 設定，未為了減少警告而讓私有頁進入搜尋索引。

### 7.4 尚未完成
- SMTP：使用者回報自訂 SMTP 已儲存，Confirm sign up 主旨已更新；Body 與實際寄信、寄件者名稱、驗證連結流程尚待測試。
- 手機版：未以 iPhone Safari 實機測試 hamburger、遮擋、登入表單及橫向導覽。
- 合作賣家、抽獎、收藏、社群、改裝預算、雙 AI、節慶模式仍需逐項端到端驗證。


## 2027-01-02 第八輪：SEO 複查與 Supabase 功能狀態盤點

### 8.1 SEO 複查結果
- 最新 OpenSEO crawl 已完成 35/35 頁，audit ID：b64d3c10-5c82-4105-871a-91edd8769e71。
- Thin-content 警告由 10 降至 6；短 meta description 警告由 2 降至 0。
- 本輪修改的 giveaways.html、vendors.html、car-news.html、news-center.html、news.html、showcase.html 均回傳 HTTP 200、各有 1 個 H1，且 crawl-visible words 已增加至 127–236 words。
- 目前仍有 12 個 missing meta description、6 個 thin-content、1 個 missing H1、1 個 multiple H1；另有 13 個 noindex 頁及 1 個 canonicalized page 的資訊型提示。12 個缺少描述頁面多屬登入／管理／訂單等 noindex 私有頁，保留 noindex 策略。
- Search Console、Google Analytics 未連接 OpenSEO，沒有可驗證的 Google 點擊、曝光或排名資料；本輪未執行 Lighthouse。

### 8.2 Supabase 資料與功能狀態
- 主要資料表目前筆數：dcg_vendors 0、dcg_vendor_products 0、dcg_giveaways 0、dcg_collections 0、dcg_works 0、dcg_posts 0、dcg_holiday_calendar 11、dcg_holiday_tasks 13、dcg_holiday_votes 0。
- 以上空表代表尚無真實使用者／店家／抽獎／收藏／作品資料可供端到端測試，不可據此宣稱功能故障；也不可建立假店家或假會員資料填充。
- 目前 Edge Functions：dcg-dual-ai ACTIVE v15（verify_jwt=true）、shopee-oauth-start ACTIVE v4（verify_jwt=true）、shopee-oauth-callback ACTIVE v5（verify_jwt=false）、shopee-token-refresh ACTIVE v5（verify_jwt=true）。僅確認部署狀態，未完成所有流程的實際請求測試。
- 對 public schema 的 dcg_* 資料表逐一查核，回傳資料表均啟用 RLS。dcg_private_shopee_credentials 與 dcg_private_shopee_oauth_states 兩個私有憑證／OAuth 狀態表沒有一般角色政策，維持 Service Role／Edge Function 專用，不為消除警告而開放。
- Supabase warning 仍有兩個 SECURITY DEFINER RPC 對 anon／authenticated 可執行的警告、外洩密碼防護未啟用、Email OTP 長度不足 8 位。尚未改權限或 Auth 安全設定，待確認公開投票結果的產品需求與使用者影響。

### 8.3 郵件與會員登入
- 使用者回報自訂 SMTP 已儲存；目前未能由可用工具讀取 SMTP 憑證或發送測試郵件。
- Confirm sign up 主旨已回報儲存；Body 修改尚未確認，需在使用者端完成後測試註冊、寄件者顯示、驗證連結、密碼重設信及重新登入。

### 8.4 下一批優先工作
- 繼續擴充 Mini GT、TLV、Tarmac Works、INNO64、POP RACE、AR Box 等 2027 新品，並保持產品編號去重與聯名／通路欄位分離。
- 針對剩餘 6 個 thin-content 頁面，先辨識是否為 JavaScript 動態資料造成的爬蟲低估，再決定是否補充可見說明。
- 會員／店家／抽獎／收藏／作品資料尚空白，需在使用者有真實資料或測試帳號後，進行訪客、會員、管理員三種角色的端到端權限測試。


## 2027-01-02 第九輪：TLV 與 POP RACE 新品批次擴充

### 9.1 本批新增 16 筆模型車
- Tomica Limited Vintage 新增 7 筆，使用 TOMYTEC 官方產品搜尋資料，全部標示 1:64：
  - LV-N392b Mazda Luce Hardtop GSII（Brown，1972）。
  - LV-N392a Mazda Luce Hardtop GSII（Green，1972）。
  - LV-N134c Toyota Corolla 1600GT RS Watanabe Wheels（Blue，1979）。
  - LV-N07d Toyota Corolla 1500GL RS Watanabe Wheels（Silver，1979）。
  - LV-N83d Toyota Crown 2000 Super Saloon Extra（Gold，1978）。
  - LV-N83c Toyota Crown 2000 Super Saloon Extra（Brown，1978）。
  - LV-N386a Nissan Cedric Standard（White，1978）。
- POP RACE 新增 9 筆 1:64 預告商品：
  - PR640502 LBWK Mercedes-AMG GT3 EVO Black。
  - PR640557 LBWK Truck Black。
  - PRDC013 Mitsubishi Lancer Evolution IV Dark Chrome。
  - PR640592 Mazda RX-7 FC3S RE-Amemiya Street7 Chrome。
  - PRDC014 Pandem GR86 Dark Chrome。
  - PR640274 Top Secret GT300 Supra Gold Chrome。
  - PR640582 Pagani Zonda R Nürburgring Lap Time Record。
  - PR640262 POP RACE RE Super G Time Attack TAS 2025。
  - PR640543 Pandem E30 Touring Red。
- POP RACE 的來源為 DiecastSociety 新品報導，並非品牌官方公告；資料備註已標明 Q1 2027 預告及發售時間可能變動，不填寫未確認限量數量。
- 本輪合計新增 16 筆：TLV 7、POP RACE 9；前一批 Tomica 9 筆一併計入本日累計，2027-01-02 當日模型車新增共 **25 筆**。
- 目錄總量由 3,254 增至 **3,279**；Tomica Limited Vintage 1,374、Tomica 242、POP RACE 133；仍為 14 品牌。非空 product_number 重複群組 0。
- 新增資料均未附未授權圖片；圖片 URL 仍為 6 筆、image_license_status=verified 為 0，需另行處理圖片來源與授權。

### 9.2 來源
- TOMYTEC 官方 TLV 產品搜尋：https://minicar.tomytec.co.jp/product/search.html?release=3
- POP RACE Q1 2027 新品報導：https://diecastsociety.com/pop-race-additional-q1-2027-releases-164/；https://diecastsociety.com/new-releases-from-pop-race-164/；https://diecastsociety.com/more-q1-2027-release-pop-race-164/；https://diecastsociety.com/pop-race-new-tooling-164/

### 9.3 待辦
- Mini GT 2027 新品中多數已存在於資料庫；查重後未重複新增。後續只新增缺少且產品編號／車名能確認的款式。
- 持續擴充 AR Box、INNO64、Tarmac Works、Hobby Japan、Para64、Kyosho 等品牌，避免只集中新增 Tomica。


## 2027-01-02 第五輪：TLV 官方新品補錄與自動化查核

### 5.1 模型車資料庫新增（已寫入 Supabase）
- 依 TOMYTEC 官方 TLV 產品目錄補錄 7 筆，均為 1:64、2027 年 1 月預定發售；官方頁面未列出確切日期，因此 release_date 留空，沒有自行填入日期。
- 新增：
  - LV-N360b Lexus LFA（黃色）
  - LV-N361b Lexus LFA Nürburgring Package（消光黑）
  - LV-N77c Mercedes-Benz 190 E（珍珠藍，1992）
  - LV-N77d Mercedes-Benz 190 E（綠色，1992）
  - LV-N284f Toyota Corolla Levin 2-door GT（黃色，1983）
  - LV-64c Toyopet Corona 1500 Deluxe 10萬公里高速行駛公開測試車（1964）
  - LV-222a Toyopet Corona 1500 Deluxe（水藍色，1966）
- 新增前先按品牌＋產品編號查重；以上 7 筆均未存在，故新增 7 筆。
- 資料來源與官方來源均記錄 TOMYTEC 官方產品目錄：https://minicar.tomytec.co.jp/lineup/tlv/
- 圖片網址維持空白，圖片授權狀態標示「待確認」，不直接抓取或轉載未確認授權的商品圖片。

### 5.2 新增後即時驗證
- 模型車目錄：3,286 筆 approved（新增前 3,279）。
- Tomica Limited Vintage：1,381 筆（新增前 1,374）。
- approved 目錄 brand + product_number 重複群組：0。
- 本輪沒有刪除或覆寫既有模型車資料。

### 5.3 新聞自動化 workflow 靜態查核
- `.github/workflows/update-car-news.yml` 已啟用，排程為 UTC 02、04、10、14、22 點（台灣時間 10、12、18、22、06 點）。
- `.github/workflows/update-news.yml` 已啟用，排程為 UTC 22、02、05、08、11、14 點（台灣時間 06、10、13、16、19、22 點）。
- 1:64 新聞收集程式設定 14 天搜尋窗口、7 天舊聞保留窗口，當新資料不足時最多保留 2 篇近期舊聞；夜間 00:00–05:59 台灣時間當日新聞延後至 06:00 後才納入。
- 全球新車新聞收集程式設定 7 天搜尋窗口，最多 120 篇；單次翻譯最多 16 筆，避免免費翻譯端點大量請求。
- 本輪確認 workflow 檔案存在且 state=active；GitHub 連接器未能列出這兩個 workflow 的完整近期排程執行清單，因此未宣稱排程最近每次均成功。

### 5.4 GitHub Actions 狀態
- commit `32186717b53b884ba055c6fb4eb36ac016360759` 的 push workflow 查詢回傳：
  - DCG Site Quality Checks #672：completed / success
  - Deploy static content to Pages #1167：completed / success
- 上述是該 commit 的檢查與部署結果；不代表本輪 Supabase 直接寫入的 7 筆資料已經經過網站前端實機測試。

### 5.5 本輪限制與後續
- 模型車圖片覆蓋仍只有 6／3,286 筆；本輪不以未確認授權的圖片填充。
- 會員驗證信 Body 與實際寄信仍待使用者在 Supabase Dashboard 完成與測試。
- 安全 Advisor 仍有 2 個私有憑證表無 policy（維持 Service Role 專用，不為消除提示而開放）、2 個公開可執行 SECURITY DEFINER 節慶 RPC，以及 Email OTP 長度和外洩密碼防護提醒；本輪未變更這些安全設定。


## 2027-01-02 第十輪：多品牌 1:64 新品批次擴充

### 10.1 本批實際新增 16 筆
- Tarmac Works 新增 7 筆：T64-082-93CHA14 Ferrari 348 Challenge Italy 1993 Fabian Peroni；T64-090-SB LB-Silhouette Works GT Nissan R35 GT-R Type 2 Silver/Blue；T64-104-MG／T64-104-WH LB-ER34 Super Silhouette Skyline；T64-105-EG／T64-105-WH LB-Silhouette Works GT Nissan 35GT-RR；T64G-023-EVA01-B EVA RT Test Type-01 Nissan Silvia S15（MiJo Exclusives USA 通路版本）。
- Mini GT 新增 1 筆：MGT01400 Honda Civic Type R FK8 10 Forward Toys"R"Us 10th Anniversary Edition（Championship White）。
- Hobby Japan 新增 2 筆：HJS641068W Subaru WRX STI Type S Crystal White Pearl；HJS641068BL Subaru WRX STI Type S WR Blue Pearl。
- POP RACE 新增 6 筆：PR640562 Mercedes-AMG GT3 EVO UNO Racing #71 Mumu；PR640563 #98 Momo；PR640583 Nissan Skyline GT-R R32 Pandem Pocket Bunny 32 Yellow；PR640618 Nissan Skyline GT-R R34 Pandem Pocket Bunny 34 Purple；PR640633 Honda Civic Pandem EG6 White/Red；PR640635 Pandem Datsun 620 Grey。
- 先按品牌＋產品編號查重；Mini GT MGT01419、01420、01421、01422、01424、01435 已存在；INNO64 2027 年 2 月查核的 5 款均已存在；Tarmac Works T64-097-BLK 已存在，均未重複新增。
- 本輪預購商品均標示預購或通路資訊；未公布的限量數量與確切發售日留空。圖片 URL 未填，圖片授權狀態維持「待確認」。

### 10.2 新增後即時驗證
- 目錄總量：3,302 筆 approved（本輪前 3,286，淨增加 16）。
- 品牌仍為 14 個；Mini GT 410、Hobby Japan 124、POP RACE 139、Tarmac Works 178、INNO64 124、Tomica 242、Tomica Limited Vintage 1,381。
- approved 目錄 brand + product_number 重複群組：0；本輪沒有刪除或覆寫既有資料。

### 10.3 來源與限制
- Mini GT MGT01400：PulseDrivers 2026-12 目錄及 Syntax Diecast 新品列表；Toys"R"Us 10 週年合作。
- Hobby Japan：Syntax Diecast 新品列表，Q1 2027 預告。
- INNO64 已存在商品核對：DiecastCompany、TOMS、164Hunters 等 2027 年 2 月預購資料。
- Tarmac Works：M&J Toys Hobby64 預購目錄；MiJo 通路限定版本依來源註記。
- POP RACE：品牌日本官方商品頁（PR640563）、DiecastSociety 2027 新品公告及經銷商預購資料；不同經銷商 ETA 不一致，未寫入確切 release_date。
- 本輪未將網路商品照片複製到資料庫，圖片授權仍需逐項確認。

### 10.4 尚待處理
- 本輪已直接寫入 Supabase，尚未確認網站前端是否即時讀取這些資料，也未完成 iPhone 實機驗證。
- 下一批擴充 AR Box、LCD Models、Kyosho、Para64、Johnny Lightning、Bburago，並確認目錄前端資料來源，避免資料庫與靜態 JSON 不一致。
