---
name: sieuthithe-api
description: >-
  Integrate, analyze, and operate on Siêu Thị Thẻ (sieuthithe.vn) — Vietnam's prepaid card exchange (đổi thẻ cào), telco & game softcard store (mua mã thẻ Viettel, Vinaphone, Mobifone, Garena, Zing, Vcoin), VietQR wallet ledger, sales analytics, and B2B Merchant APIs. Use when the user wants to integrate sieuthithe.vn, check live fees or stock, inspect detailed sales analytics, create/update B2B Merchant API connections, submit cards, purchase softcards under spending limits, or debug MD5 signatures via the Siêu Thị Thẻ MCP server.
---

# Siêu Thị Thẻ (`sieuthithe.vn`) API & MCP Guide (v1.3)

Use this skill whenever the user builds, debugs, analyzes, or operates on **Siêu Thị Thẻ** (`https://sieuthithe.vn`), Vietnam's prepaid card exchange, softcard wholesale store, top-up gateway, and VietQR wallet platform.

Base URL: `https://sieuthithe.vn`
Remote MCP Server — OAuth 2.1 (1-click login for Antigravity, ChatGPT, Claude): `https://sieuthithe.vn/mcp/oauth`
Remote MCP Server — Hybrid (Public tools + Static Token): `https://sieuthithe.vn/mcp`
OpenAPI 3.1 & Stateless REST Bridge (ChatGPT Actions / Dify / n8n): `https://sieuthithe.vn/api/mcp/openapi.json`
AI Permissions Portal (manage 9 scopes & spend limits): `https://sieuthithe.vn/mcp/permissions`
Developer Guides & Legal: `https://sieuthithe.vn/mcp-guide` · `https://sieuthithe.vn/merchant/document` · `https://sieuthithe.vn/privacy` · `https://sieuthithe.vn/terms`

---

## 1. MCP Tool Decision Rules (16 Tools · 9 Granular Scopes)

The bundled `sieuthithe` MCP server exposes **4 public tools** (no token required on `/mcp`) and **12 account-scoped tools** (including `get_deposit_info` with Interactive VietQR MCP App `ui://sieuthithe/deposit-qr.html`) controlled via OAuth 2.1 or the user's AI / MCP Token (`stt_mcp_...`) at `https://sieuthithe.vn/mcp/permissions`. Legacy Merchant Partner Keys remain supported for read-only & analytics scopes (`wallet:read`, `analytics:read`, `charging:read`, `softcard:read`, `merchant:read`). Bank withdrawals, peer transfers, password changes, and 2FA modifications are permanently excluded from MCP. Always call `get_deposit_info` automatically when wallet balance is insufficient for `buy_softcard`.

### Public Tools (No API Key Required)

| Tool | When to Call | Key Arguments |
| :--- | :--- | :--- |
| `get_charging_fees` | Always call before quoting card exchange fees/penalties or generating fee tables. Never guess rates from memory. | `telco` (optional, e.g. `VIETTEL`, `GARENA`, `ZING`), `group` (optional: `nhom_ck_1`..`nhom_ck_4`) |
| `get_softcard_catalog` | Always call before quoting softcard discounts, unit prices, `service_code`, denominations, or live purchasable stock counts. | `telco` (optional), `category` (optional), `group` (optional) |
| `get_api_docs` | Call when the user needs the latest live endpoint specification, status codes, or payload contract. | `topic`: `all` \| `card_exchange` \| `softcard` \| `wallet_fund` \| `callback` |
| `generate_md5_sign` | Call when verifying or debugging MD5 signatures for test vectors. Never logs `partner_key`. | `type`: `card_exchange` \| `softcard` \| `wallet_fund` + formula fields |

### Scoped Account Tools (Require `SIEUTHITHE_API_KEY`)

Pass an AI / MCP Token (`stt_mcp_...`, created at `https://sieuthithe.vn/mcp/permissions` with all 9 scopes enabled by default) or a Merchant Partner Key via `Authorization: Bearer <token>` (or `X-API-Key`). If a tool returns `AUTH_REQUIRED` or `INSUFFICIENT_SCOPE`, direct the user to `https://sieuthithe.vn/mcp/permissions` to create a token or toggle the required scope on.

| Tool | Required Scope | When to Call | Key Arguments |
| :--- | :--- | :--- | :--- |
| `get_wallet_balance` | `wallet:read` | Check live VND `balance`, `hold_balance`, `wallet_number`, `discount_group`, granted scopes, and remaining daily spend limit. | None |
| `list_wallet_transactions` | `wallet:read` | Reconcile wallet ledger movements (`wallet_histories`), credits, debits, deposits, or refunds. | `limit` (1–50), `type`, `search` |
| `get_sales_analytics` | `analytics:read` | Produce detailed sales/revenue reports: card exchange volume & success rate per telco, softcard spend & discount savings, deposit/withdraw/affiliate cashflow, daily series (+ platform P&L for Admin accounts). | `period` (`today`\|`yesterday`\|`7d`\|`30d`\|`this_month`\|`last_month`\|`all`), `from`, `to`, `include_platform` |
| `list_charging_history` | `charging:read` | Audit card exchange submissions, pending cards (`status=99`), wrong denominations (`status=2`), or match a `request_id`. | `limit` (1–50), `telco`, `status`, `request_id` |
| `list_softcard_orders` | `softcard:read` | Inspect softcard purchase order summaries (`order_code`, `status`, `total_price`; raw PINs omitted). | `limit` (1–50), `order_code`, `status` |
| `list_merchants` | `merchant:read` | Inspect the user's B2B Merchant API connections (`partner_id`, `module`, `callback_url`, `ips`, `active`). | `module` (optional) |
| `create_merchant_api` | `merchant:write` | Provision a brand-new B2B Merchant API app (`CHARGING`, `SOFTCARD`, `RECHARGE`, or `WALLET`) and return one-time `partner_key` + `.env` snippet for immediate project integration. | `name`, `module`, optional `callback_url`, `callback_method`, `callback_format`, `ips` |
| `update_merchant_api` | `merchant:write` | Update an existing Merchant API connection's `callback_url`, method/format, IP whitelist, name, or `active` toggle. | `partner_id`, optional fields |
| `submit_card_exchange` | `charging:write` | Submit a prepaid card for automated exchange after validating card format and active fee schedule. | `telco`, `code`, `serial`, `declared_value`, optional `request_id` |
| `buy_softcard` | `softcard:buy` | Purchase softcard codes from wallet balance under atomic `max_order_amount` & `daily_spend_limit` caps with mandatory `request_id` idempotency. | `service_code`, `value`, `qty`, `request_id` |
| `get_softcard_order_codes` | `softcard:reveal` | Retrieve purchased card PINs, serials, and expiry dates for an existing order owned by the user. | `order_code` or `request_id` |

### Agent Guardrails
- **Always query live data first:** Call `get_charging_fees` and `get_softcard_catalog` before quoting prices, stock, or `service_code` values.
- **Explicit user confirmation before spending or submitting cards:** Before calling `buy_softcard` or `submit_card_exchange`, state the exact product/telco, face value, quantity, and estimated VND cost/payout and obtain the user's explicit go-ahead unless they already gave exact purchase parameters in the same turn.
- **Never commit secrets:** When `create_merchant_api` returns a one-time `partner_key`, place it only in `.env` (gitignored), never in tracked source files.

---

## 2. Live REST API Reference (`https://sieuthithe.vn`)

All JSON endpoints accept `Content-Type: application/json` (and also accept form-encoded / raw JSON body fallback). Each Merchant connection in `https://sieuthithe.vn/merchant/list` is scoped to one module: `CHARGING`, `SOFTCARD`, `RECHARGE`, or `WALLET`.

### 2.1 Card Exchange — `POST /chargingws/v2` (module `CHARGING`)

Aliases: `GET|POST /api/charging` · Fees: `GET /chargingws/v2/getfee?partner_id=<id>&format=grouped` · Serial check: `POST /api/checkcard` (sign: `md5(partner_key + serial)`).

**MD5 Signature Formula (submit, check, and outbound callback):**
```text
sign = callback_sign = md5(partner_key + code + serial)
```

**Request Fields (`command=charging` or `command=check`):**
- `partner_id` (required): Merchant Partner ID (`module=CHARGING`)
- `command` (required): `charging` (submit card) or `check` (re-query status by `request_id` or `code`+`serial`)
- `telco` (required for `charging`): `VIETTEL`, `VINAPHONE`, `MOBIFONE`, `VNMOBI` (aliases `VIETNAMOBILE`, `VNMB`, `VNM` normalize to `VNMOBI`), `GARENA`, `ZING`, `GATE`, `VCOIN`
- `code` (required): Card PIN (`[a-zA-Z0-9]{8,22}`)
- `serial` (required): Card serial (`[a-zA-Z0-9]{8,22}`)
- `amount` (required for `charging`): Declared VND face value (e.g. `10000`, `20000`, `50000`, `100000`, `200000`, `500000`)
- `request_id` (required): Unique partner transaction ID for callback correlation
- `sign` (required when `check_sign=true`): `md5(partner_key + code + serial)`

**Built-in Card Format Validation Lengths:**
- `VIETTEL`: PIN 13 or 15, Serial 11 or 14
- `MOBIFONE`: PIN 12, Serial 15
- `VINAPHONE`: PIN 14, Serial 14
- `VNMOBI`: PIN 12, Serial 16
- `GARENA`: PIN 16, Serial 9
- `ZING`: PIN 9, Serial 12
- `VCOIN`: PIN 12, Serial 12

**Status Codes:**
- `1`: Valid card, exact declared value — wallet credited (`amount`).
- `2`: Valid card, wrong declared denomination — penalty applied; use `value`/`card_value` and `amount`, NEVER `declared_value`.
- `3`: Invalid, already used, duplicate on system (`HTTP 409`), or invalid format.
- `4`: Telco/denomination unavailable or under maintenance (`HTTP 400`/`503`).
- `99`: Accepted and pending upstream settlement — wait for callback or poll `command=check`.
- `100`: Invalid `command` or missing parameters (`HTTP 400`).
- `101`: Invalid MD5 `sign` (`HTTP 401`).
- `102`: Invalid/inactive `partner_id`, blocked IP, or locked wallet (`HTTP 403`).
- `103`: Anti-spam limit triggered (`HTTP 429`; excessive failed cards auto-disable the merchant).

**Outbound Settlement Callback Payload** (sent to merchant `callback_url` via `POST` JSON by default, or `POST` FORM / `GET` per merchant setting; 5s timeout, no redirects, public HTTP/HTTPS only):
```json
{
  "status": 1,
  "message": "Thẻ đúng",
  "request_id": "REQ_20260001",
  "declared_value": 100000,
  "value": 100000,
  "card_value": 100000,
  "amount": 85500,
  "code": "312849102938471",
  "serial": "10004918273645",
  "telco": "VIETTEL",
  "trans_id": 1042,
  "callback_sign": "<md5(partner_key + code + serial)>"
}
```

### 2.2 Softcard Store — `POST /api/cardws` (module `SOFTCARD`)

Catalog: `GET /api/cardws/products?partner_id=<id>` (add `&format=list` for raw product array; includes `service_code`, `value`, `discount`, `unit_price`, `stock`, `stock_unlimited`).

**MD5 Signature Formula (ALWAYS enforced fail-closed except `checkavailable`):**
```text
sign = md5(partner_key + partner_id + command + request_id)
```
When calling `command=getbalance` without `request_id`, concatenate `""` for `request_id`.

**Commands:**
- `buycard`: Buy `qty` (1–20) cards of `service_code` + `value`. Pass a unique `request_id` (enforced as an atomic idempotency key — duplicate `request_id` replays the original order without double-charging!). Optional `wallet_number` verifies wallet ownership (`status=111` on mismatch).
- `redownload`: Fetch cards for an existing order by `request_id` and/or `order_code` (use whenever `buycard` returns `status=2` PENDING).
- `checkavailable`: Check stock for `service_code`, `value`, `qty` (no `sign` required).
- `getbalance`: Return owner's VND `balance` and `wallet_number`.

**Softcard Status Codes:**
`1` (COMPLETED, `cards[]` populated) · `2` (PENDING, call `redownload`) · `100` (product not found) · `102` (insufficient balance) · `103`/`108`/`115` (partner invalid/inactive) · `104` (order not found) · `106` (maintenance) · `107` (upstream failed, auto-refunded) · `109` (duplicate `request_id` conflict) · `111`/`112` (wallet mismatch/locked) · `114` (IP not whitelisted) · `116` (invalid MD5 sign) · `118` (out of stock) · `125`/`126` (`qty` invalid or over limit).

### 2.3 Wallet & Balance Movement ("API Quỹ") — `POST /api/walletws`

REST equivalents (`GET|POST`):
- `/api/wallet/balance` (aliases `/api/client/balance`, `/api/client/info`) — `command=getbalance`
- `/api/wallet/history` (alias `/api/client/history`) — `command=history`
- `/api/wallet/transaction` — `command=gettransaction` (`id` and/or `order_code`)
- `/api/wallet/deposits` — `command=getdeposits` (VietQR/bank deposit orders: `PENDING`, `COMPLETED`, `CANCELED`)
- `/api/wallet/withdraws` — `command=getwithdraws` (withdrawal orders: `PENDING`, `PROCESSING`, `HOLD`, `COMPLETED`, `FAILED`, `CANCELED`)

**Dual Auth (fail-closed, 60 req/min):**
1. **Merchant Mode (`module=WALLET`):** `partner_id` + `sign = md5(partner_key + partner_id + command + request_id)` + optional Merchant IP whitelist.
2. **Personal API Token Mode:** `X-Api-Key: <token>` or `Authorization: Bearer <token>` (or `api_key` param) + optional User IP whitelist.

**Zero-Gap Cursor Polling Pattern:** Pass `after_id=<last_id>` (and optional `direction=CREDIT|DEBIT`, `type=charging,softcard,recharge,deposit,withdraw,transfer,refund,affiliate,admin_adjust`, `limit=1..100`). API switches to `mode="cursor"` returning entries with `id > after_id` ordered `ASC`. Persist `latest_id` and repeat while `has_more === true`.

### 2.4 Recharge Topup & Client Withdraw (Summary)
- **Recharge (`POST /api/rechargews`, `module=RECHARGE`):** `command` = `topup` | `getstatus` | `productlist` | `getbalance`. Sign = `md5(partner_key + partner_id + command + request_id)` (always enforced).
- **Client Withdraw (`POST /api/client/withdraw`, `POST /api/client/get_order`, `GET /api/client/withdraw_banks`):** Authenticated via personal `api_key` (`X-Api-Key` / `Authorization: Bearer`) and **strictly requires at least one configured User IP Whitelist entry** (fail-closed `HTTP 403` when empty). Pass `request_id` for idempotency.

---

## 3. Production Integration Templates

### 3.1 PHP / Laravel — Submit Card & Verify Settlement Callback

```php
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;

// 1. Submit card to /chargingws/v2
function submitCard(string $telco, string $code, string $serial, int $amount, string $requestId): array
{
    $partnerId  = (string) config('services.sieuthithe.partner_id');
    $partnerKey = (string) config('services.sieuthithe.partner_key');

    $response = Http::timeout(15)->acceptJson()->post('https://sieuthithe.vn/chargingws/v2', [
        'telco'      => strtoupper($telco),
        'code'       => $code,
        'serial'     => $serial,
        'amount'     => $amount,
        'request_id' => $requestId,
        'partner_id' => $partnerId,
        'sign'       => md5($partnerKey . $code . $serial),
        'command'    => 'charging',
    ]);

    return $response->json() ?? [];
}

// 2. Callback controller (MUST return HTTP 200 within 5s, idempotent + timing-safe)
function handleChargingCallback(Request $request)
{
    $partnerKey   = (string) config('services.sieuthithe.partner_key');
    $requestId    = trim((string) $request->input('request_id', ''));
    $code         = trim((string) $request->input('code', ''));
    $serial       = trim((string) $request->input('serial', ''));
    $callbackSign = trim((string) $request->input('callback_sign', ''));
    $status       = (int) $request->input('status', 3);
    $actualValue  = (int) $request->input('value', $request->input('card_value', 0));
    $creditedAmt  = (int) $request->input('amount', 0);

    // Verify signature using timing-safe comparison
    $expected = md5($partnerKey . $code . $serial);
    if ($callbackSign === '' || ! hash_equals($expected, strtolower($callbackSign))) {
        return response()->json(['ok' => false, 'message' => 'Invalid signature'], 401);
    }

    return DB::transaction(function () use ($requestId, $code, $serial, $status, $actualValue, $creditedAmt, $partnerKey, $callbackSign) {
        $tx = DB::table('card_orders')->where('request_id', $requestId)->lockForUpdate()->first();
        if (! $tx) {
            return response()->json(['ok' => false, 'message' => 'Not found'], 404);
        }

        // Bind callback strictly to stored (code, serial)
        $boundSign = md5($partnerKey . $tx->code . $tx->serial);
        if (! hash_equals((string) $tx->code, $code) || ! hash_equals((string) $tx->serial, $serial) || ! hash_equals($boundSign, strtolower($callbackSign))) {
            return response()->json(['ok' => false, 'message' => 'Card mismatch'], 422);
        }

        // Idempotent acknowledgement on retry
        if ($tx->status !== 'PENDING') {
            return response()->json(['ok' => true, 'already_processed' => true]);
        }

        if ($status === 1 || $status === 2) {
            // IMPORTANT: For status=2 (wrong denomination), NEVER credit declared_value!
            $credit = $creditedAmt > 0 ? $creditedAmt : 0;
            DB::table('card_orders')->where('id', $tx->id)->update([
                'status'       => $status === 1 ? 'SUCCESS' : 'WRONG_VALUE',
                'actual_value' => $actualValue,
                'credited_vnd' => $credit,
                'updated_at'   => now(),
            ]);
            // Credit user balance here inside the same DB transaction
        } else {
            DB::table('card_orders')->where('id', $tx->id)->update([
                'status'     => 'FAILED',
                'updated_at' => now(),
            ]);
        }

        return response()->json(['ok' => true]);
    });
}
```

### 3.2 Node.js (ESM / TypeScript) — Buy Softcard & Verify Callback

```js
import crypto from 'node:crypto';

const md5 = (input) => crypto.createHash('md5').update(input, 'utf8').digest('hex');

export function verifyCallbackSign(partnerKey, code, serial, receivedSign) {
  if (typeof receivedSign !== 'string' || receivedSign.length !== 32) return false;
  const expected = Buffer.from(md5(`${partnerKey}${code}${serial}`), 'utf8');
  const provided = Buffer.from(receivedSign.toLowerCase(), 'utf8');
  return expected.length === provided.length && crypto.timingSafeEqual(expected, provided);
}

export async function buySoftcard({ serviceCode, value, qty = 1, requestId }) {
  const partnerId = process.env.SIEUTHITHE_SOFTCARD_PARTNER_ID;
  const partnerKey = process.env.SIEUTHITHE_SOFTCARD_PARTNER_KEY;
  const command = 'buycard';

  const res = await fetch('https://sieuthithe.vn/api/cardws', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify({
      partner_id: partnerId,
      command,
      request_id: requestId,
      service_code: serviceCode,
      value,
      qty,
      sign: md5(`${partnerKey}${partnerId}${command}${requestId}`),
    }),
  });

  const data = await res.json();
  // status === 1 -> cards ready in data.cards
  // status === 2 -> pending; retry with command='redownload' using the same request_id/order_code
  return data;
}
```

### 3.3 Python — Cursor-Poll Wallet Transactions & Verify Sign

```python
import hashlib
import hmac
import os
import requests

def md5_hex(raw: str) -> str:
    return hashlib.md5(raw.encode("utf-8")).hexdigest()

def verify_callback_sign(partner_key: str, code: str, serial: str, received_sign: str) -> bool:
    expected = md5_hex(f"{partner_key}{code}{serial}")
    return hmac.compare_digest(expected, (received_sign or "").strip().lower())

def poll_wallet_credits(after_id: int) -> tuple[list[dict], int]:
    token = os.environ["SIEUTHITHE_PERSONAL_API_TOKEN"]
    resp = requests.get(
        "https://sieuthithe.vn/api/wallet/history",
        params={"after_id": after_id, "direction": "CREDIT", "limit": 50},
        headers={"X-Api-Key": token, "Accept": "application/json"},
        timeout=15,
    )
    resp.raise_for_status()
    body = resp.json()
    return body.get("items", []), int(body.get("latest_id", after_id))
```

---

## 4. Security Checklist (Enforce in Every Generated Integration)

1. **Zero hardcoded credentials:** Always store `partner_id`, `partner_key`, and personal `api_token` in `.env` / secrets manager — never commit them to git or echo them in logs.
2. **Timing-safe signature verification:** Always verify `callback_sign` with `hash_equals` (PHP), `crypto.timingSafeEqual` (Node.js), or `hmac.compare_digest` (Python) — never `==` / `===`.
3. **Bind callback to stored `(code, serial)`:** Look up the pending row by `request_id` and confirm both `code` and `serial` match the original submission before verifying `callback_sign`.
4. **Never credit `declared_value` blindly:** On `status=2` (wrong denomination), `value`/`card_value` is the real face value and `amount` is the penalized payout. Always check `status` explicitly (`1` vs `2` vs `3`/`4`).
5. **Idempotent settlement & purchases:** Lock the transaction row (`FOR UPDATE`) before crediting on callback retries, and always send a deterministic `request_id` on `buycard`, `charging`, `topup`, and `withdraw`.
6. **IP Whitelisting & HTTPS callbacks:** Configure server IP allowlists at `https://sieuthithe.vn/merchant/list` (mandatory for `/api/client/withdraw`), use a public HTTPS `callback_url`, and return HTTP 200 within 5 seconds.
