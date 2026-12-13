# Deployment status and steps

## Current status

HUMANLY is not deployed. There is no public application URL, repository remote, Supabase project, OpenAI credential, Vercel access, or MCP host configuration in the workspace. No deployment is claimed.

## Release sequence after access is provided

1. Connect a Git repository and decide the web implementation/hosting target. The current browser preview is static; it does not provide the required authenticated web application.
2. Create a disposable Supabase project, apply/review migrations, configure Auth redirects, and test RLS and private storage policies.
3. Install MCP dependencies, compile, run protocol tests, configure exact Host/Origin allowlists and HTTPS, then deploy the MCP service.
4. Implement the missing authenticated web backend and connect UI flows to Supabase and server-side OpenAI.
5. Run unit, integration, MCP, and Playwright tests. Fix failures and build the production web bundle.
6. Deploy frontend and MCP server, configure production secrets in provider secret managers, then run the acceptance checklist against the public HTTPS URLs.

Do not deploy the local preview as a production collaboration service. It stores data in browser local storage and has no real account security.
