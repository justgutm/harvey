# Development status (Agency Pipeline Engine on Harvey)
Updated: 2026-11-28. Model: one private Harvey per client; client-paid Claude Pro/Max.

## Done
- Audit of Harvey v0.2.1 (tests: 2962 pass).
- `presets/agency/`: client config template + recommended signal list.
- `deploy/`: Docker + Caddy HTTPS recipe, setup script, Claude/Gmail login helpers, DEPLOY.md.

## Verified
- Dashboard behind a header-rewriting proxy (same rewrite as the Caddyfile): shell 200, data without token 401, with token 200. Tested with a stand-in Python proxy.

## NOT verified (do before first client)
- `docker compose up` build and Caddy HTTPS on a real server.
- `setup-client.sh` end to end; Claude login inside the container; Gmail OAuth via tunnel.
- Whether Anthropic accepts a 24/7 automated loop on Pro/Max (see project audit doc).

## Next
- Weekly client report (real DB numbers). Backups. Deliverability + onboarding checklists.
- Run a dry demo on a test mailbox.

## Deployment status
Nothing deployed.

## Update 2026-11-28 (demo run, cloud sandbox)
- Preset applied to a scratch copy: `signals --confirm free` OK (26 confirmed), config loads.
- Bug found and fixed by the demo: preset lacked required `persona.linkedin`.
- Live discovery could NOT run in the cloud sandbox (network blocked: geocoding 403) and Claude is not signed in there. Live demo must run on a real computer: `python deploy/local_demo.py (Windows) or bash deploy/local-demo.sh (Mac/Linux)`.
- Added `deploy/local-demo.sh` for the laptop test.
