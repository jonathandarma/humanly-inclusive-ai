# Environment setup

Copy `.env.example` for reference. Keep production secrets in the hosting provider's secret manager.

## MCP host

- `SUPABASE_URL`: Supabase project URL.
- `SUPABASE_ANON_KEY`: project anon/publishable key; the MCP server forwards each authenticated user's JWT so RLS remains active.
- `OPENAI_API_KEY`: server-side key used by MCP summary tools.
- `OPENAI_MODEL`: optional model name; defaults in code to `gpt-4.1-mini`.
- `PORT`: HTTP listener port.
- `ALLOWED_HOSTS`: exact comma-separated `Host` header values accepted by `/mcp`.
- `ALLOWED_ORIGINS`: exact browser origins allowed to call `/mcp`; no wildcard is used.

Use HTTPS at the cloud edge and configure the exact externally observed host/origin values. `/health` does not require authentication and returns only service status.

## Web preview

The static preview uses no environment variables. The `NEXT_PUBLIC_*` Supabase values in the template are reserved for a future web integration and are not read by `index.html`. There is no web server API to safely consume `OPENAI_API_KEY` yet. Never put private keys in the HTML or browser storage.
