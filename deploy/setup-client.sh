#!/usr/bin/env bash
# Sets up ONE private Harvey for ONE agency client on a Linux server that has
# Docker. Run from the repo root:  bash deploy/setup-client.sh
# It never asks for, stores or prints the client's Claude password or tokens.
set -euo pipefail
cd "$(dirname "$0")/.."

command -v docker >/dev/null || { echo "Docker is not installed. See deploy/DEPLOY.md step 2."; exit 1; }
[ -f harvey.local.yaml ] && { echo "harvey.local.yaml already exists: this server is already set up. Delete it only if you want to start over."; exit 1; }

ask() { local v; read -r -p "$1 " v; printf '%s' "$v"; }
echo "Answer a few questions about the agency (press Enter after each)."
export AGENCY_NAME;        AGENCY_NAME=$(ask "Agency name:")
export AGENCY_DESCRIPTION; AGENCY_DESCRIPTION=$(ask "One sentence: what does the agency do, and for whom?")
export SENDER_NAME;        SENDER_NAME=$(ask "Name that signs the emails:")
export SENDER_ROLE;        SENDER_ROLE=$(ask "Their job title (e.g. Founder):")
export SENDER_EMAIL;       SENDER_EMAIL=$(ask "Sending mailbox address (on a secondary domain):")
export BENEFIT_1;          BENEFIT_1=$(ask "Main benefit clients get (short):")
export BENEFIT_2;          BENEFIT_2=$(ask "Second benefit:")
export BENEFIT_3;          BENEFIT_3=$(ask "Third benefit:")
export PRIMARY_OFFER;      PRIMARY_OFFER=$(ask "Main service/offer (e.g. Website redesign from \$2,000):")
export ENTRY_OFFER;        ENTRY_OFFER=$(ask "Free/low-risk first step (e.g. free 10-minute website review):")
export BOOKING_URL;        BOOKING_URL=$(ask "Calendar booking link:")
export TARGET_INDUSTRY_1;  TARGET_INDUSTRY_1=$(ask "Target industry 1 (e.g. dentists):")
export TARGET_INDUSTRY_2;  TARGET_INDUSTRY_2=$(ask "Target industry 2 (e.g. roofers):")
export TARGET_CITY_1;      TARGET_CITY_1=$(ask "Target city (e.g. Denver, CO):")
export TIMEZONE;           TIMEZONE=$(ask "Client time zone (e.g. America/Denver):")
export POSTAL_ADDRESS;     POSTAL_ADDRESS=$(ask "Business postal address (required by US email law):")
export WARMUP_START_DATE;  WARMUP_START_DATE=$(ask "Date the mailbox warmup started (YYYY-MM-DD, blank if not yet):")
export DOMAIN;             DOMAIN=$(ask "Web address for the dashboard (e.g. pipeline.clientagency.com):")

python3 - <<'PY'
import os, re, yaml
t = open("presets/agency/harvey.preset.yaml").read()
t = re.sub(r"\{\{(\w+)\}\}", lambda m: os.environ.get(m.group(1), "").replace('"', "'"), t)
yaml.safe_load(t)                      # refuse to write a broken file
open("harvey.local.yaml", "w").write(t)
PY
[ -f .env ] || cp .env.example .env
chmod 600 .env
printf 'DOMAIN=%s\nHARVEY_UID=%s\nHARVEY_GID=%s\n' "$DOMAIN" "$(id -u)" "$(id -g)" > deploy/.env
mkdir -p data "$HOME/.claude"

docker compose -f deploy/docker-compose.prod.yml up -d --build
docker compose -f deploy/docker-compose.prod.yml exec -T harvey python -m harvey signals --confirm free >/dev/null

cat <<MSG

Done. Remaining steps (see deploy/DEPLOY.md):
  1. Point the DNS record for $DOMAIN at this server's IP.
  2. The CLIENT signs in to Claude themselves:  bash deploy/claude-login.sh
  3. Add the Gmail keys to .env, then:           bash deploy/gmail-auth.sh
  4. Get the private dashboard link:             bash deploy/get-link.sh
MSG
