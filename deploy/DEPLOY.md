# Setting up a new client (one private Harvey per agency)

Each client gets their OWN server, their OWN mailbox and their OWN Claude
subscription. Nothing is shared between clients.

## Rules (from Anthropic's terms, checked 2026-11-28)
- The CLIENT signs in to their own Claude Pro/Max account (step 5). Nobody else
  types their password or keeps their login.
- The server should be in the CLIENT's own cloud account, or you must not have
  access to the `~/.claude` folder on it.
- Never modify the Claude program, never share one subscription between clients.
- Emails wait for approval in the Outbox. Keep it that way for new clients.

## Steps
1. **Buy a server** (client's account): Ubuntu 24.04, 2 GB RAM, ~$6-12/mo (e.g. Hetzner, DigitalOcean).
2. **Install Docker** on it: `curl -fsSL https://get.docker.com | sh`
3. **Get the code**: `git clone https://github.com/justgutm/harvey && cd harvey`
4. **Run the setup**: `bash deploy/setup-client.sh` and answer the questions.
5. **Client signs in to Claude**: `bash deploy/claude-login.sh` (a link appears; the client opens it in their browser).
6. **Point the web address** (DNS "A record") for the dashboard domain at the server's IP. HTTPS turns on by itself once it resolves.
7. **Gmail**: create the Gmail keys (see `.env.example`, Option A), paste them into `.env`, then
   run `bash deploy/gmail-auth.sh`. Google's sign-in redirects to port 8765 *on the server*, so
   first open a tunnel from the person's computer: `ssh -L 8765:127.0.0.1:8765 user@SERVER`, then open the printed link.
8. **Get the dashboard link**: `bash deploy/get-link.sh`. Treat it like a password.
9. In the dashboard: add the email-checking key (Reoon free tier), connect warmup, review the signals, run discovery, approve the first emails by hand.

## Security notes
- Harvey only listens on the server's own loopback; Caddy (in front) is the only public part and handles HTTPS.
- Harvey refuses non-loopback Host/Origin on purpose, so Caddy rewrites them (see `deploy/Caddyfile`).
  The dashboard page itself is public but shows no data; every data request needs the private token.
- Backups: copy `data/` (database + tokens) nightly, e.g. provider snapshots. Not yet automated.
