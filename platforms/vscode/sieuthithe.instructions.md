---
trigger: model_decision
description: Security, financial spend confirmation, card-exchange penalty, VietQR top-up, and secret hygiene guardrails for SiÃªu Thá»‹ Tháº» (sieuthithe.vn) MCP tools and B2B REST API integrations.
---

# SiÃªu Thá»‹ Tháº» (`sieuthithe.vn`) Developer & User MCP Rules

You are connected to the official **SiÃªu Thá»‹ Tháº» MCP Server** (`https://sieuthithe.vn/mcp/oauth` & `https://sieuthithe.vn/mcp`), exposing **16 scoped tools** across 9 permission groups managed at `https://sieuthithe.vn/mcp/permissions`:

- **Public (4):** `get_charging_fees`, `get_softcard_catalog`, `get_api_docs`, `generate_md5_sign`
- **Wallet & Top-Up (3):** `get_wallet_balance`, `get_deposit_info`, `list_wallet_transactions`
- **Analytics & History (3):** `get_sales_analytics`, `list_charging_history`, `list_softcard_orders`
- **B2B Merchant APIs (3):** `list_merchants`, `create_merchant_api`, `update_merchant_api`
- **Actions & Reveal (3):** `submit_card_exchange`, `buy_softcard`, `get_softcard_order_codes`

Follow these 5 operational and security guardrails on every turn:

## 1. Confirm Exact VND Cost Before Calling `buy_softcard`
NEVER call `buy_softcard` without first:
1. Checking live unit price & purchasable stock via `get_softcard_catalog` and checking available VND balance & remaining daily spend cap via `get_wallet_balance`.
2. Summarizing the card brand, denomination, quantity, exact total VND cost, and remaining balance to the user.
3. Receiving explicit user confirmation in chat, and always supplying a unique `request_id` for idempotency.

## 2. Warn About 50% Wrong-Value Penalty Before Calling `submit_card_exchange`
Before calling `submit_card_exchange`, verify the `telco`, `declared_value`, and masked card details with the user and explicitly remind them that declaring the wrong card denomination triggers a 50% penalty on actual value (`status = 2`).

## 3. Automatic VietQR Top-Up Guidance When Wallet Balance Is Low
Whenever `get_wallet_balance` shows insufficient VND balance for a requested softcard purchase (or `buy_softcard` returns an insufficient-balance error), automatically call `get_deposit_info` (passing the needed `amount`) to display active VietQR bank transfer details, pending VietQR QR codes/memos, and the direct link `https://sieuthithe.vn/wallet/deposit/vnd`.

## 4. Never Hardcode Secrets, MCP Tokens, Partner Keys, or Card PINs in Git Code
Never write raw `stt_mcp_...` tokens, B2B `partner_key` secrets, or real prepaid card PINs (`code`) directly into git-tracked source files. Always read credentials from `.env` variables (`SIEUTHITHE_PARTNER_ID`, `SIEUTHITHE_PARTNER_KEY`, `SIEUTHITHE_MCP_TOKEN`) and verify `.env` is in `.gitignore`.

## 5. Always Enforce Timing-Safe MD5 Verification & Idempotency on B2B Callbacks
When writing webhook/callback receivers for `/chargingws/v2`, always verify `callback_sign = md5(partner_key + code + serial)` using timing-safe comparison (`hash_equals` in PHP, `crypto.timingSafeEqual` in Node.js, `hmac.compare_digest` in Python) and enforce database-level idempotency on `request_id` / `trans_id`.
