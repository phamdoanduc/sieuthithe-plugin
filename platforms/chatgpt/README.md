# ChatGPT Setup for Siêu Thị Thẻ (`sieuthithe.vn`)

## Option 1 — ChatGPT Plugins / Connectors (OAuth 2.1 Native)
- **Server URL:** `https://sieuthithe.vn/mcp/oauth`
- **Auth:** OAuth 2.1 + PKCE (auto-discovered via RFC 9728/8414/7591).

## Option 2 — ChatGPT Custom GPT Actions (Web, iOS & Android)
- **OpenAPI 3.1 Schema URL:** `https://sieuthithe.vn/api/mcp/openapi.json`
- **Auth:** API Key (`Bearer`) using your `stt_mcp_...` token from `https://sieuthithe.vn/mcp/permissions`.