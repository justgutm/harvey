#!/usr/bin/env bash
# Prints the private dashboard link for this client. Treat it like a password.
cd "$(dirname "$0")/.."
DOMAIN=$(grep '^DOMAIN=' deploy/.env | cut -d= -f2)
LOCAL=$(docker compose -f deploy/docker-compose.prod.yml exec -T harvey python -m harvey dashboard --url | tr -d '\r')
echo "https://${DOMAIN}/#${LOCAL#*#}"
