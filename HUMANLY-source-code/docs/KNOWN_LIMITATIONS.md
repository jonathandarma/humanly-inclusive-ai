# Known limitations

- No real registration, login, password recovery, protected routes, or session persistence.
- Browser UI uses local storage and has no Supabase/Auth/API integration.
- No actual document upload/storage, PDF/DOCX parsing, OCR, chunking, retrieval, QA, or deletion.
- No web-side AI agent orchestration or conversation history. MCP AI tools operate independently when configured.
- No task approval UI, secure approval token, assignment workflow, task deletion, or notification integration. The MCP `approved` boolean is not proof of human consent.
- Workspace membership roles and collaborative record access are not fully implemented end to end.
- MCP host, DB, OpenAI service, output validation, and transport have not been runtime tested; no public endpoint exists.
- AI rate limiting is in-memory and per instance.
- Preview browser stores are not suitable for sensitive content.
- No public release URL, domain, or provider account is configured.
