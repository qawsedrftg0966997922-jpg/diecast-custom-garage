# DCG BOM AI — Cloudflare Worker 部署

## 目前狀態
- Worker 原始碼：`worker.js`（專案根目錄）
- API 模式：`summary`（清單摘要）、`compat_check`（相容性檢查）
- 前端尚未綁定正式 Worker 網址；部署完成後，需把 Worker URL 設定到 BOM 頁面的 API 設定，再進行實際呼叫測試。

## Cloudflare 部署步驟
1. 登入 Cloudflare Dashboard，開啟 **Workers & Pages**。
2. 建立 Worker，名稱可用 `dcg-bom-ai`。
3. 將 GitHub 專案根目錄的 `worker.js` 全文貼入 Worker 編輯器並部署。
4. 到 Worker 的 **Settings → Variables and Secrets** 新增：
   - `OPENAI_API_KEY`：選擇 **Secret**，貼上 OpenAI API Key。
   - `MODEL_NAME`：一般變數，可不填，預設為 `gpt-4o-mini`。
   - `UPSTREAM_URL`：一般變數，可不填，預設為 OpenAI Chat Completions API。
5. 儲存並重新部署。

## API 呼叫格式
`POST https://<你的-worker-名稱>.<你的帳號>.workers.dev`

標頭：`Content-Type: application/json`

摘要：
```json
{ "mode": "summary", "bomText": "輪圈：4 個；輪胎：4 條；底盤螺絲：M1.4" }
```

相容性檢查：
```json
{ "mode": "compat_check", "bomText": "輪圈：4 個；輪胎：4 條；底盤螺絲：M1.4" }
```

成功時回傳 `{ "ok": true, "mode": "...", "reply": "..." }`。

## 安全與限制
- 只允許 DCG GitHub Pages 網域：`https://qawsedrftg0966997922-jpg.github.io`。
- 單次輸入上限 2,000 字；每個 IP 每分鐘最多 6 次；全域每日上限 1,500 次。
- 目前限流使用 Worker 記憶體，重新啟動或多執行個體不會共享計數。正式公開前應改用 Cloudflare Rate Limiting、Durable Objects 或其他共享儲存方案。
- CORS 不是使用者身分驗證。若此 API 只供登入會員使用，還需要在 Worker 加入伺服器端身分驗證，不能只依賴前端隱藏按鈕。
- 不要把 OpenAI API Key 放入 GitHub、HTML、JavaScript 前端或公開訊息。
