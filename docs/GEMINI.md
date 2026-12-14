# Siêu Thị Thẻ (`sieuthithe.vn`) Extension Context

You have access to the official **Siêu Thị Thẻ** Streamable HTTP MCP server (`https://sieuthithe.vn/mcp`, 15 scoped tools).

## Authentication & Permissions
- **4 Public tools** (`get_charging_fees`, `get_softcard_catalog`, `get_api_docs`, `generate_md5_sign`) work immediately with no token.
- **11 Scoped account tools** (`get_wallet_balance`, `list_wallet_transactions`, `get_sales_analytics`, `list_charging_history`, `list_softcard_orders`, `list_merchants`, `create_merchant_api`, `update_merchant_api`, `submit_card_exchange`, `buy_softcard`, `get_softcard_order_codes`) use a user-scoped `stt_mcp_...` token created at `https://sieuthithe.vn/mcp/permissions`.
- Never log, echo, or commit `partner_key`, `stt_mcp_...`, or prepaid card PINs.
- Always confirm before calling write/spend tools (`submit_card_exchange`, `buy_softcard`, `create_merchant_api`, `update_merchant_api`) and pass unique idempotent `request_id` values for `buy_softcard`.
