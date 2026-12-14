# Siêu Thị Thẻ — Official Antigravity Plugin & MCP Server

Official Antigravity plugin for [**Siêu Thị Thẻ**](https://sieuthithe.vn) — the first Vietnamese prepaid card exchange (*đổi thẻ cào*), telco/game softcard catalog (*mua mã thẻ*), and VietQR wallet platform with a native **Streamable HTTP MCP Server**.

Query live telco/game exchange rates, check real-time softcard stock, generate and debug MD5 request/callback signatures, inspect wallet balances, and reconcile transaction ledgers directly from your AI coding environment — with **zero local runtime dependencies** and a **strictly read-only** security architecture.

---

## Architecture

```text
Antigravity / AI Agent
        │
        │  HTTPS Streamable HTTP (JSON-RPC 2.0)
        ▼
https://sieuthithe.vn/mcp   (Read-Only MCP Server · 8 Tools)
   ├── Public Tools (4) ──▶ Live fees, softcard stock, API docs, MD5 helper (No key needed)
   └── Auth Tools   (4) ──▶ Wallet balance, ledger, charging & order history (Bearer Partner Key)

Developer Backend (PHP / Node.js / Python)
        │  Guided by bundled `sieuthithe-api` skill (MD5 signing + IP whitelist)
        ▼
https://sieuthithe.vn/chargingws/v2  ·  /api/cardws  ·  /api/walletws
```

---

## Quick Installation

### Option 1: Antigravity Marketplace (1-Click)
Search for **Siêu Thị Thẻ** in the Antigravity Plugins Manager and click **Install**.

### Option 2: Antigravity CLI
```bash
agy plugin install https://github.com/phamdoanduc/sieuthithe-plugin
```

### Option 3: Manual `mcp_config.json`
Add the remote MCP server directly to `~/.gemini/config/mcp_config.json`:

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

### Setting Up `SIEUTHITHE_API_KEY` (Optional for Public Tools)
- The **4 public tools** work immediately without an API key.
- To enable the **4 account reconciliation tools** (`get_wallet_balance`, `list_wallet_transactions`, `list_charging_history`, `list_softcard_orders`), create or copy an active Merchant **Partner Key** at [**sieuthithe.vn/merchant/list**](https://sieuthithe.vn/merchant/list) and paste it when Antigravity prompts for `SIEUTHITHE_API_KEY`.

---

## Available MCP Tools (8 Read-Only Tools)

| Tool | Auth | Description |
| :--- | :--- | :--- |
| `get_charging_fees` | Public | Fetch live prepaid card exchange fees and wrong-value penalties by `telco` and discount `group` (`nhom_ck_1`–`nhom_ck_4`). |
| `get_softcard_catalog` | Public | Browse telco & game softcards (Viettel, Vinaphone, Mobifone, Garena, Zing, Gate, Vcoin) with live discounts, unit prices, and purchasable stock counts. |
| `get_api_docs` | Public | Retrieve live REST API specifications (`all`, `card_exchange`, `softcard`, `wallet_fund`, `callback`). |
| `generate_md5_sign` | Public | Compute and verify exact MD5 signatures for `card_exchange`, `softcard`, and `wallet_fund` payloads (never logs `partner_key`). |
| `get_wallet_balance` | API Key | Return live VND `balance`, `hold_balance`, `wallet_number`, `discount_group`, and `username`. |
| `list_wallet_transactions` | API Key | List recent wallet ledger entries (`limit` 1–50, filterable by `type` and `search`). |
| `list_charging_history` | API Key | Inspect card exchange submissions (`limit` 1–50, filterable by `telco`, `status`, and `request_id`). |
| `list_softcard_orders` | API Key | View softcard order summaries (`limit` 1–50, filterable by `order_code` and `status`). Raw PINs/serials are never returned. |

---

## Bundled Skill: `sieuthithe-api`

The plugin bundles `skills/sieuthithe-api/SKILL.md`, teaching Antigravity:
- Real production endpoints (`/chargingws/v2`, `/api/cardws`, `/api/walletws`, `/api/rechargews`, `/api/client/withdraw`)
- Exact MD5 signature formulas (`md5(partner_key + code + serial)` vs `md5(partner_key + partner_id + command + request_id)`)
- Copy-paste PHP/Laravel, Node.js, and Python integration patterns
- Mandatory callback security checks (timing-safe comparison, `(code, serial)` binding, `status=2` wrong-value handling, and DB row-lock idempotency)

### Example Prompts
- *"Check live Viettel, Vinaphone, Garena, and Zing exchange fees and softcard stock on Siêu Thị Thẻ"*
- *"Integrate Siêu Thị Thẻ card exchange (`/chargingws/v2`) with timing-safe MD5 callback verification in this project"*
- *"Check my Siêu Thị Thẻ wallet balance and reconcile the last 20 charging and wallet transactions"*

---

## Security Model

This MCP server is **strictly read-only by design (`v1`)**:
- **Zero balance deduction risk:** No tool can buy cards, transfer funds, withdraw VND, or mutate account state — even under prompt injection.
- **No raw PIN/serial exposure:** `list_softcard_orders` returns order metadata and totals only; purchased card PINs and serials are redacted.
- **Timing-safe auth & zero secret logging:** Bearer keys are verified against active Merchant records via `hash_equals`, and `generate_md5_sign` never persists or logs `partner_key`.
- **Rate-limited HTTPS:** Served exclusively over HTTPS (`120 req/min` rate limit, `Cache-Control: no-store`).

---

## Hướng dẫn nhanh (Tiếng Việt)

**Siêu Thị Thẻ Plugin** giúp lập trình viên dùng Google Antigravity, Cursor hoặc Claude kết nối trực tiếp tới máy chủ MCP chính thức tại `https://sieuthithe.vn/mcp`:

1. **Cài 1-click** trên Antigravity Plugins Manager hoặc chạy `agy plugin install https://github.com/phamdoanduc/sieuthithe-plugin`.
2. **Dùng ngay 4 công cụ công khai (không cần key):** Tra bảng chiết khấu đổi thẻ thực tế, kiểm tra tồn kho & giá mã thẻ Viettel/Garena/Zing, đọc tài liệu API mới nhất và kiểm thử chữ ký MD5.
3. **Tra cứu ví & đối soát (cần Partner Key):** Lấy Partner Key đang hoạt động tại [sieuthithe.vn/merchant/list](https://sieuthithe.vn/merchant/list) và dán vào biến `SIEUTHITHE_API_KEY`.
4. **An toàn tuyệt đối 100% chỉ đọc (Read-Only):** AI không bao giờ có quyền trừ tiền ví, mua thẻ hay lộ mã PIN thẻ đã mua. Mọi lệnh chi tiêu chỉ thực hiện từ backend của bạn kèm chữ ký MD5 và IP Whitelist.

---

## Links & Support

- **MCP & AI Agent Guide:** https://sieuthithe.vn/mcp-guide
- **B2B REST API Documentation & Sandbox:** https://sieuthithe.vn/merchant/document
- **Merchant API Keys:** https://sieuthithe.vn/merchant/list
- **AI Discovery File (`llms.txt`):** https://sieuthithe.vn/llms.txt
- **License:** MIT
