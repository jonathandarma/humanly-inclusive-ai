# Architecture

## Current implementation

- `index.html`: responsive, single-page local preview. It uses browser local storage for explicitly local draft state and provides no real authentication.
- `scripts/preview.mjs`: minimal Node HTTP server bound to `127.0.0.1` for the preview.
- `supabase/migrations/0001_humanly.sql`: PostgreSQL tables, indexes, triggers, RLS policies, and private storage bucket policy. The migration has not been applied to a Supabase project.
- `mcp-server/src/index.ts`: stateless Streamable HTTP MCP server. It verifies Supabase user JWTs, creates a Supabase client using that user's token, registers Zod input/output schemas, logs tool names/outcomes, and calls OpenAI for summary tools when configured.

## Not integrated

The browser preview does not call the MCP service, Supabase, or OpenAI. There is no web API, registration/login flow, extraction pipeline, or actual multi-agent orchestrator. MCP summary tools provide document/meeting/accessibility summaries; that does not implement all five requested collaborating agents. The MCP server is not deployed or protocol-verified.

## Trust boundaries

The browser preview is non-sensitive and local-only. Supabase RLS is the intended data boundary for MCP operations. Source text is placed in user input while system instructions tell the model to treat it as untrusted data. A single AI request is capped at 80,000 characters and longer documents fail explicitly because chunked processing is not implemented. Tool activity logging records tool name, success, and duration but not source text or bearer tokens. AI throttling is in-memory per process and must be replaced for multi-instance production use.
