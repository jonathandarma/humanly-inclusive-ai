# Database schema

Migration: `supabase/migrations/0001_humanly.sql`.

| Table | Purpose / key relationships |
|---|---|
| `profiles` | One profile per `auth.users` row. |
| `accessibility_preferences` | One user-controlled preference record per user. |
| `workspaces` | Workspace owned by an auth user. |
| `workspace_members` | Workspace/user membership and role. |
| `documents` | Owner, optional workspace, storage path, extraction text, status. |
| `document_summaries` | Saved JSON summaries linked to documents and creator. |
| `meetings` | Owner, optional workspace, transcript, status. |
| `meeting_summaries` | Saved JSON minutes linked to a meeting and creator. |
| `tasks` | Owner, optional workspace/assignee/source document/source meeting, priority, due date, status. |
| `conversations` | User-owned conversation metadata. |
| `messages` | User-owned messages linked to conversations. |
| `activity_logs` | User-owned action records with JSON details. |

UUID keys, foreign keys, status/enum checks, timestamps, indexes, user-scoped RLS, private storage bucket policy, and profile/preferences signup trigger are defined in SQL. Document and meeting rows can only be written with an owned or member workspace. Task source references are checked against the current user's records. Workspace sharing behavior is not fully implemented in application routes.

No migration, RLS runtime test, or cross-user database test has run. Review the SQL and deploy it to a disposable Supabase project before production.
