# Installation

## Local UI preview

Requirements: Node.js 20+ and npm. From the project root:

```sh
npm run preview
```

Open `http://127.0.0.1:4173`. This loopback-only server serves the static browser preview. It does not implement accounts, database persistence, uploads to cloud storage, or AI requests.

Run automated source-level tests with:

```sh
npm test
```

## MCP service

Requires Node.js 22+, npm registry access, and a Supabase project. From `mcp-server/`, set the environment described in `ENVIRONMENT_SETUP.md`, then run `npm install`, `npm run build`, and `npm start`. The current environment could not retrieve npm packages, so this sequence is documented but not build-verified.

Apply the SQL migration in `supabase/migrations/0001_humanly.sql` to a new Supabase project before using tools. Do not point an unreviewed initial migration at a production database.
