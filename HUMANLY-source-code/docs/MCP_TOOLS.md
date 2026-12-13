# MCP tools

Transport: official TypeScript MCP SDK, stateless Streamable HTTP at `/mcp`. The server authenticates the Supabase Bearer access token, checks the configured Host/Origin allowlists, passes the JWT to Supabase for RLS, and emits an `/health` status endpoint.

All tools use Zod input schemas and a common Zod output envelope (`ok`, optional `data`, optional `error`). The SDK declares and validates the structured output. Every invocation writes a safe `activity_logs` record. Tool source has not been compiled or run with MCP Inspector because npm registry access failed in this environment.

| Tool | Behavior |
|---|---|
| `list_documents` | List the signed-in user's documents. |
| `get_document` | Read one document and saved summaries. |
| `search_document` | Search extracted text with a bounded substring query. |
| `summarize_document` | Call configured OpenAI Responses with structured output and save a summary. |
| `list_meetings` | List the signed-in user's meetings. |
| `get_meeting` | Read one transcript and saved minutes. |
| `summarize_meeting` | Generate evidence-grounded structured minutes and save them. |
| `extract_meeting_actions` | Return saved action suggestions; no assignment. |
| `list_tasks` | List tasks, optionally by status. |
| `get_task` | Read one task. |
| `create_task_draft` | Insert an unassigned pending task after an approval argument. |
| `update_task_status` | Update status after an approval argument. |
| `get_user_preferences` | Read user-controlled accessibility preferences. |
| `adapt_content` | Format text into bullets or steps; plain-language mode reports that AI is needed. |
| `generate_accessible_summary` | Generate a structured summary for supplied language/complexity preferences. |
| `get_workspace_overview` | Return document, meeting, and task counts for the caller. |
| `get_recent_activities` | Read the caller's recent activity records. |

The `approved` boolean is a request parameter, not cryptographic proof of human consent. A production host must present and enforce a human confirmation step before sending mutating tool calls. No task assignment or notification tool is implemented.
