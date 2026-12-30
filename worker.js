// worker.js — DCG 1:64 改裝 BOM AI API（Cloudflare Workers）
// 部署後請在 Cloudflare Workers > Settings > Variables and Secrets 設定：
// OPENAI_API_KEY（Secret，必填）
// MODEL_NAME（一般變數，可選，預設 gpt-4o-mini）
// UPSTREAM_URL（一般變數，可選，預設 OpenAI Chat Completions API）

const ALLOWED_ORIGINS = new Set([
  "https://qawsedrftg0966997922-jpg.github.io",
]);

const RATE_LIMIT_PER_MIN = 6;
const DAILY_GLOBAL_CAP = 1500;
const MAX_INPUT_CHARS = 2000;
const MAX_BODY_BYTES = 12000;

// 記憶體限流只適合低流量起步；Workers 多執行個體不共享此 Map。
// 正式公開使用建議改用 Cloudflare Rate Limiting / Durable Objects。
const ipBuckets = new Map();
let globalDay = { key: "", count: 0 };

function getCorsHeaders(origin) {
  const allowed = Boolean(origin && ALLOWED_ORIGINS.has(origin));
  return {
    "Access-Control-Allow-Origin": allowed ? origin : "null",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
    "Access-Control-Max-Age": "86400",
    "Vary": "Origin",
  };
}

function checkRateLimit(ip) {
  const now = Date.now();
  const minuteKey = Math.floor(now / 60000);
  const dayKey = new Date(now).toISOString().slice(0, 10);

  if (globalDay.key !== dayKey) globalDay = { key: dayKey, count: 0 };

  // 清除過期 IP 桶，避免 Map 無限制累積。
  if (ipBuckets.size > 5000) {
    for (const [key, value] of ipBuckets) {
      if (value.minuteKey < minuteKey - 2) ipBuckets.delete(key);
    }
  }

  if (globalDay.count >= DAILY_GLOBAL_CAP) {
    return { ok: false, reason: "DAILY_CAP_REACHED", retryAfter: 3600 };
  }

  const entry = ipBuckets.get(ip);
  if (!entry || entry.minuteKey !== minuteKey) {
    ipBuckets.set(ip, { minuteKey, count: 1 });
  } else {
    if (entry.count >= RATE_LIMIT_PER_MIN) {
      return { ok: false, reason: "RATE_LIMITED", retryAfter: 60 };
    }
    entry.count += 1;
  }

  globalDay.count += 1;
  return { ok: true };
}

async function fetchWithTimeout(url, options, timeoutMs = 12000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    return await fetch(url, { ...options, signal: controller.signal });
  } finally {
    clearTimeout(timer);
  }
}

function json(data, status, headers) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...headers, "Content-Type": "application/json; charset=utf-8" },
  });
}

export default {
  async fetch(request, env) {
    const origin = request.headers.get("Origin") || "";
    const corsHeaders = getCorsHeaders(origin);

    if (request.method === "OPTIONS") {
      if (!ALLOWED_ORIGINS.has(origin)) {
        return new Response(null, { status: 403, headers: corsHeaders });
      }
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    if (request.method !== "POST") {
      return json({ error: "METHOD_NOT_ALLOWED" }, 405, corsHeaders);
    }

    if (!ALLOWED_ORIGINS.has(origin)) {
      return json({ error: "FORBIDDEN_ORIGIN" }, 403, corsHeaders);
    }

    if (!env.OPENAI_API_KEY) {
      return json({ error: "SERVER_NOT_CONFIGURED", message: "AI 服務尚未完成設定。" }, 503, corsHeaders);
    }

    const contentLength = Number(request.headers.get("Content-Length") || 0);
    if (contentLength > MAX_BODY_BYTES) {
      return json({ error: "BODY_TOO_LARGE" }, 413, corsHeaders);
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return json({ error: "INVALID_JSON" }, 400, corsHeaders);
    }

    const bomText = typeof body?.bomText === "string" ? body.bomText.trim() : "";
    const mode = body?.mode === "compat_check" ? "compat_check" : "summary";

    if (!bomText || bomText.length > MAX_INPUT_CHARS) {
      return json({ error: "INVALID_INPUT", maxChars: MAX_INPUT_CHARS }, 400, corsHeaders);
    }

    const ip = request.headers.get("CF-Connecting-IP") || "unknown";
    const limit = checkRateLimit(ip);
    if (!limit.ok) {
      return json(
        { error: limit.reason, message: "請求過於頻繁，請稍後再試。" },
        429,
        { ...corsHeaders, "Retry-After": String(limit.retryAfter) }
      );
    }

    const systemPrompt = mode === "compat_check"
      ? "你是 1:64 壓鑄模型車改裝顧問。針對使用者提供的 BOM 清單，只指出相容性風險、漏買耗材與安全提醒。不得臆測零件尺寸或規格；資料不足時明確標示待確認。使用繁體中文條列。"
      : "你是 1:64 模型車收藏與改裝編輯。用繁體中文精簡摘要清單重點、分類與預算建議。價格未提供時不得自行捏造金額，請標示未提供。";

    const payload = {
      model: env.MODEL_NAME || "gpt-4o-mini",
      temperature: 0.3,
      max_tokens: 500,
      messages: [
        { role: "system", content: systemPrompt },
        { role: "user", content: bomText },
      ],
    };

    const headers = {
      "Content-Type": "application/json",
      Authorization: `Bearer ${env.OPENAI_API_KEY}`,
    };

    let lastStatus = 502;
    for (let attempt = 0; attempt < 2; attempt++) {
      try {
        const res = await fetchWithTimeout(
          env.UPSTREAM_URL || "https://api.openai.com/v1/chat/completions",
          { method: "POST", headers, body: JSON.stringify(payload) },
          12000
        );
        lastStatus = res.status;

        if (res.ok) {
          const data = await res.json();
          const reply = data?.choices?.[0]?.message?.content?.trim() || "";
          if (!reply) return json({ ok: false, error: "EMPTY_UPSTREAM_RESPONSE" }, 502, corsHeaders);
          return json({ ok: true, mode, reply }, 200, corsHeaders);
        }

        if (![429, 502, 503, 504].includes(res.status)) break;
      } catch {
        lastStatus = 504;
      }
      await new Promise((resolve) => setTimeout(resolve, 400 * (attempt + 1)));
    }

    return json(
      { ok: false, error: "UPSTREAM_UNAVAILABLE", status: lastStatus },
      503,
      corsHeaders
    );
  },
};
