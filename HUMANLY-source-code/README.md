# HUMANLY: Inclusive AI Collaboration

The source workspace contains a responsive product preview (`index.html`), a Supabase schema/RLS migration, a standalone authenticated MCP server, and source-level preview checks. The browser app remains a **local preview**, not the requested production service: it uses browser storage and does not claim real accounts, cloud persistence, uploads, or AI responses.

## Run and verify the preview

Requires Node.js 20 or newer.

```sh
npm run preview
```

Open `http://127.0.0.1:4173`. The preview server binds to loopback only. To run the source-level tests:

```sh
npm test
```

The preview has a landing page and responsive dashboard screens for overview, documents, meetings, tasks, assistant, accessibility, and activity. Local flows include task draft creation/edit/status/filter/search, preference persistence, file extension/size checks, editable draft saving, and browser read-aloud. It deliberately reports that AI is unavailable; it does not fabricate AI output. Avoid sensitive material in the preview because its records are stored in browser local storage.

## Supabase foundation

Apply `supabase/migrations/0001_humanly.sql` to a new Supabase project. It creates profiles, accessibility preferences, workspaces/memberships, documents/summaries, meetings/summaries, tasks, conversations/messages, activity logs, indexes, ownership RLS, a private file bucket, and signup defaults. Configure email confirmation and redirect URLs in the Supabase project.

The preview itself does not use Supabase Auth or database APIs yet. Do not treat its local name prompt as authentication.

## MCP server

`mcp-server/` uses the official TypeScript MCP SDK with stateless Streamable HTTP transport. It exposes the requested document, meeting, task, accessibility, and workspace tool groups. The server verifies Supabase access tokens, scopes DB operations via that user's RLS context, checks allowed Host and Origin values, writes safe tool activity records, and requires explicit approval arguments for task mutations. AI summary tools need server-side `OPENAI_API_KEY`; they return a configuration error without claiming completion when the key is absent. In-memory AI throttling is per process and is not a distributed rate limiter.

Set these environment variables on the MCP host:

- `SUPABASE_URL`, `SUPABASE_ANON_KEY`
- `PORT`
- `ALLOWED_HOSTS` as comma-separated request host values (for example `mcp.example.com`)
- `ALLOWED_ORIGINS` as comma-separated exact origins (for example `https://app.example.com`)
- `OPENAI_API_KEY` and optionally `OPENAI_MODEL` for summary tools

Deploy only behind HTTPS. MCP clients call `/mcp` and provide a signed-in user's Supabase access token as `Authorization: Bearer …`. `/health` is a basic health check. No service-role credential is needed or used by this MCP scaffold.

## Environment template

`.env.example` lists the variable names. Never put OpenAI or Supabase service-role keys in browser code. The web preview currently has no server-side API routes; the production web integration must be implemented before these browser settings are relevant.

## Audit findings and remaining production work

The directory had no existing Next.js app, auth integration, production deployment, or connected Git repository. The available product implementation was a browser-only prototype plus a SQL migration and MCP server scaffold. This refinement preserved those artifacts and expanded the local product UI and MCP implementation.

The following work remains before production acceptance: connect real Supabase authentication and CRUD to the UI; implement secure upload and PDF/DOCX extraction; persist summaries, conversation history, and activity; wire the web assistant and task approval to agents; finish full tests for SQL/RLS and MCP protocol; add distributed AI rate limits, request size limits, and retention controls; run a dependency install, typecheck, lint, and production builds; then deploy and verify frontend, database, AI, and remote MCP using provider accounts.

No cloud account credentials, Supabase project, OpenAI key, Vercel access, or MCP hosting access were present. No public deployment or integration tests are claimed.

See `docs/` for installation, environment, architecture, database, MCP, deployment, testing, and limitation documents. The release checklist in `outputs/FINAL-ACCEPTANCE.md` marks each requirement PASS, FAIL, or BLOCKED based on available evidence.
