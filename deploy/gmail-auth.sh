#!/usr/bin/env bash
# One-time Gmail sign-in. Harvey's Gmail login normally opens a browser on the
# same machine; on a server, open the link it prints in your own browser.
cd "$(dirname "$0")/.."
docker compose -f deploy/docker-compose.prod.yml exec harvey python -m harvey gmail auth
