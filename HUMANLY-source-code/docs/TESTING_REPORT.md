# Testing report

## Executed

- `npm test`: **6 passed, 0 failed**. Covers preview landing/entry, local state/task status, accessibility preference behavior, transparent no-AI behavior, MCP source contract checks, and static migration RLS/source ownership checks.
- `node --check scripts/preview.mjs`: passed.
- `npm run preview`: process started and reported its loopback URL. HTTP/browser access was then denied by the sandbox's socket policy, so no page response or visual inspection was verified.

## Blocked or not run

- MCP `npm install`: failed with `ENOTFOUND registry.npmjs.org`.
- `npm run build` was attempted and failed because `tsc` is unavailable after dependency installation was blocked.
- ESLint, dependency audit, and production build were not run; packages/compiler are unavailable.
- Supabase migration/auth/storage/data isolation integration tests: not run; there is no project configuration or credential.
- OpenAI integration and timeout tests: not run; there is no API key.
- MCP Inspector/discovery/valid+invalid tool calls: not run; dependencies and service are not available.
- Playwright desktop/tablet/mobile workflows and browser console review: not run; browser runner could not reach the local server.
- Production acceptance workflow: blocked because no production services or public deployment exist.

The six passing tests are source/preview checks, not end-to-end or production evidence.
