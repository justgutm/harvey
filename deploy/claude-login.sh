#!/usr/bin/env bash
# The CLIENT runs this and signs in with THEIR OWN Claude Pro/Max account.
# Harvey's operator must not type the client's password or see their tokens.
cd "$(dirname "$0")/.."
docker compose -f deploy/docker-compose.prod.yml exec harvey claude login
