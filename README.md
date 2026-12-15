# Siêu Thị Thẻ — Official Multi-AI Plugin & MCP Server (v1.3.0)

Official plugin & remote MCP Server for [**Siêu Thị Thẻ**](https://sieuthithe.vn) — the first Vietnamese prepaid card exchange (*đổi thẻ cào*), telco/game softcard catalog (*mua mã thẻ*), and VietQR wallet platform with native **Streamable HTTP MCP**, **1-Click OAuth 2.1 + PKCE + DCR**, **OpenAPI 3.1 REST Bridge**, **Interactive VietQR MCP App**, **Claude Desktop `.mcpb`**, and a **granular AI Permissions Portal** (`https://sieuthithe.vn/mcp/permissions`).

Query live telco/game exchange rates and softcard stock, generate/debug MD5 signatures, inspect detailed sales analytics and revenue breakdowns, create/configure B2B Merchant API connections directly from your IDE, submit prepaid cards, and purchase softcards under user-controlled per-order & daily spending limits.

---

## Architecture

```text
Claude / ChatGPT / Antigravity / Cursor / VS Code / Gemini CLI
        │
        ├── OAuth 2.1 + PKCE (S256) + RFC 7591 DCR ──▶ https://sieuthithe.vn/mcp/oauth
        │       (Claude Connectors, ChatGPT Apps, OAuth MCP clients)
        │
        └── Streamable HTTP + Optional Bearer Token ─▶ https://sieuthithe.vn/mcp
                ├── Public Tools (4)          ──▶ Live fees, softcard stock, API docs, MD5 helper
                └── Scoped Account Tools (11) ──▶ Controlled at https://sieuthithe.vn/mcp/permissions
                                                   (9 granular scopes, spend caps, live audit log)
```

---

## Quick Installation

### 1. Official MCP Registry (`vn.sieuthithe/mcp`) · VS Code / GitHub MCP
Published live on `https://registry.modelcontextprotocol.io/v0.1/servers/vn.sieuthithe%2Fmcp/versions/1.3.0` — discoverable in VS Code MCP Gallery, GitHub MCP Registry, and compatible MCP clients.

### 2. Claude (`claude.ai`) & ChatGPT (`chatgpt.com`) — OAuth 2.1 & OpenAPI 3.1 Actions
- **MCP Server URL (OAuth 2.1 1-Click):** `https://sieuthithe.vn/mcp/oauth`
- **ChatGPT Custom GPT Actions (Web / iOS / Android), Dify & n8n (OpenAPI 3.1):** `https://sieuthithe.vn/api/mcp/openapi.json`
- **Claude Desktop Extension (`.mcpb`, zero-dependency):** `https://sieuthithe.vn/downloads/sieuthithe.mcpb`
- **Universal Multi-IDE Auto-Installer (12+ IDEs):** Run `./install.ps1 -Target auto` (Windows) or `./install.sh --target auto` (macOS/Linux).

### 3. Google Antigravity CLI
```bash
agy plugin install https://github.com/phamdoanduc/sieuthithe-plugin
```

### 4. Anthropic Claude Code
```bash
/plugin marketplace add phamdoanduc/sieuthithe-plugin
/plugin install sieuthithe@sieuthithe
```

### 5. Google Gemini CLI
```bash
gemini extensions install https://github.com/phamdoanduc/sieuthithe-plugin
```

### 6. Cursor / Windsurf / Manual `mcp_config.json`
```json
{
  "mcpServers": {
    "sieuthithe": {
      "url": "https://sieuthithe.vn/mcp",
      "headers": {
        "Authorization": "Bearer ${SIEUTHITHE_API_KEY}"
      }
    }
  }
}
```

### Setting Up `SIEUTHITHE_API_KEY`
- **4 public tools** work immediately with no account or token.
- **Full 15 tools (Recommended):** Create a named AI / MCP Token (`stt_mcp_...`) at [**sieuthithe.vn/mcp/permissions**](https://sieuthithe.vn/mcp/permissions) where you can toggle all **9 granular permission scopes** (all enabled by default) and configure per-order / daily spend caps.
- **Legacy Merchant Partner Key:** Also accepted for read-only & analytics scopes (`wallet:read`, `analytics:read`, `charging:read`, `softcard:read`, `merchant:read`).

---

## Available MCP Tools (16 Tools)

| Tool | Required Scope | Description |
| :--- | :--- | :--- |
| `get_charging_fees` | Public | Live card exchange fees and wrong-value penalties by `telco` and discount `group`. |
| `get_softcard_catalog` | Public | Active telco & game softcards with tier discounts, VND unit prices, and live purchasable stock. |
| `get_api_docs` | Public | Production B2B REST API specifications (`all`, `card_exchange`, `softcard`, `wallet_fund`, `callback`). |
| `generate_md5_sign` | Public | Compute exact MD5 signatures for `card_exchange`, `softcard`, and `wallet_fund` (never logs secrets). |
| `get_wallet_balance` | `wallet:read` | Live VND balance, hold balance, discount tier, granted scopes, and remaining daily spend cap. |
| `get_deposit_info` | `wallet:read` | Active VietQR bank paygates, fee preview, pending deposit QR/memos & Interactive MCP App (`ui://sieuthithe/deposit-qr.html`). |
| `list_wallet_transactions` | `wallet:read` | Recent wallet ledger entries (`limit` 1–50, filterable by `type` and `search`). |
| `get_sales_analytics` | `analytics:read` | Detailed revenue & conversion analytics (per-telco breakdown, softcard spend/savings, deposit/withdraw cashflow, daily series; Admin accounts also see platform P&L). |
| `list_charging_history` | `charging:read` | Recent card exchange submissions (filterable by `telco`, `status`, `request_id`; PINs masked). |
| `list_softcard_orders` | `softcard:read` | Softcard order summaries (`order_code`, totals, status — raw PINs omitted). |
| `list_merchants` | `merchant:read` | List B2B Merchant API apps (`partner_id`, module, callback URL, IP whitelist, active state). |
| `create_merchant_api` | `merchant:write` | Create a new B2B Merchant API app (`CHARGING`, `SOFTCARD`, `RECHARGE`, `WALLET`) & return one-time `partner_key` + `.env` snippet. |
| `update_merchant_api` | `merchant:write` | Update `callback_url` (SSRF-validated), method, format, IP whitelist, name, or active status. |
| `submit_card_exchange` | `charging:write` | Submit a prepaid card for automated exchange with format, duplicate, and anti-spam checks. |
| `buy_softcard` | `softcard:buy` | Purchase softcards using VND wallet balance with strict `request_id` idempotency and atomic per-order / daily spend caps. |
| `get_softcard_order_codes` | `softcard:reveal` | Retrieve card PINs/serials for a specific softcard order owned by the account. |

---

## Security & Permission Controls

- **Granular per-token scopes:** Toggle any of the 9 scopes on/off in real time at `https://sieuthithe.vn/mcp/permissions` without rotating your token.
- **Atomic spending guardrails:** `buy_softcard` enforces both `max_order_amount` and `daily_spend_limit` inside a row-locked DB transaction alongside mandatory `request_id` idempotency.
- **Hard-excluded high-risk operations:** Bank withdrawals, peer wallet transfers, password changes, and 2FA modifications are never exposed via MCP regardless of granted scopes.
- **Transparent AI Audit Log:** Every authenticated tool call is recorded in `mcp_audit_logs` (never logging PINs or keys), visible in `/mcp/permissions`.

---

## Hướng dẫn nhanh (Tiếng Việt)

1. Cài plugin bằng 1 lệnh: `agy plugin install https://github.com/phamdoanduc/sieuthithe-plugin`
2. Truy cập [**sieuthithe.vn/mcp/permissions**](https://sieuthithe.vn/mcp/permissions) để tạo **AI / MCP Token (`stt_mcp_...`)** — mặc định mở sẵn toàn bộ 9 nhóm quyền (xem doanh số, tạo/sửa kết nối API, đổi thẻ, mua mã thẻ có hạn mức an toàn) hoặc tùy chỉnh bật/tắt theo ý muốn.
3. Dán token vào cấu hình MCP rồi hỏi AI ngay trong Antigravity / Cursor / Claude:
   - *"Phân tích doanh số đổi thẻ, mua thẻ và dòng tiền 7 ngày qua trên Siêu Thị Thẻ"*
   - *"Tạo kết nối API đổi thẻ mới rồi tích hợp `/chargingws/v2` + callback bảo mật vào dự án này"*
   - *"Kiểm tra kho rồi mua giúp tôi 1 thẻ Garena 50k"*

---

## Links & Support

- **OAuth 2.1 MCP Endpoint (Claude / ChatGPT):** https://sieuthithe.vn/mcp/oauth
- **Hybrid MCP Endpoint (IDE / Static Token):** https://sieuthithe.vn/mcp
- **AI Permissions Portal:** https://sieuthithe.vn/mcp/permissions
- **MCP & AI Agent Guide:** https://sieuthithe.vn/mcp-guide
- **B2B REST API Docs & Sandbox:** https://sieuthithe.vn/merchant/document
- **AI Discovery File (`llms.txt`):** https://sieuthithe.vn/llms.txt
- **Privacy Policy:** https://sieuthithe.vn/privacy
- **Terms of Service:** https://sieuthithe.vn/terms
- **License:** MIT
