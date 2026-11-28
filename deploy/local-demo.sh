#!/usr/bin/env bash
# Try Harvey with the agency preset on YOUR OWN computer (Mac/Linux/WSL).
# Needs: Python 3.11+, and the Claude app/CLI already signed in (`claude login`).
# Emails stay in the Outbox for approval. Nothing is sent from this script.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f harvey.local.yaml ] && { echo "harvey.local.yaml exists already: delete it to start over."; exit 1; }
PY=$(command -v python3.13 || command -v python3.12 || command -v python3.11 || true)
[ -n "$PY" ] || { echo "Need Python 3.11 or newer."; exit 1; }
[ -d .venv ] || "$PY" -m venv .venv
. .venv/bin/activate
pip install -q -e .
ask() { local v; read -r -p "$1 " v; printf '%s' "$v"; }
export AGENCY_NAME;  AGENCY_NAME=$(ask "Demo agency name (any name is fine):")
export TARGET_INDUSTRY_1; TARGET_INDUSTRY_1=$(ask "Who should it find? Industry 1 (e.g. dentists):")
export TARGET_INDUSTRY_2; TARGET_INDUSTRY_2=$(ask "Industry 2 (e.g. roofers):")
export TARGET_CITY_1; TARGET_CITY_1=$(ask "City (e.g. Denver, CO):")
export TIMEZONE;     TIMEZONE=$(ask "Time zone (e.g. Asia/Kolkata):")
export SENDER_NAME="Demo Sender" SENDER_ROLE="Founder" SENDER_EMAIL="demo@example.com"
export AGENCY_DESCRIPTION="We help local businesses get more customers online."
export BENEFIT_1="More enquiries" BENEFIT_2="A faster website" BENEFIT_3="Better local search"
export PRIMARY_OFFER="Website and local SEO" ENTRY_OFFER="free 10-minute website review"
export BOOKING_URL="https://example.com/book" POSTAL_ADDRESS="" WARMUP_START_DATE="" DOMAIN=""
python - <<'PY'
import os, re, yaml
t = open("presets/agency/harvey.preset.yaml").read()
t = re.sub(r"\{\{(\w+)\}\}", lambda m: os.environ.get(m.group(1), "").replace('"', "'"), t)
yaml.safe_load(t)
open("harvey.local.yaml", "w").write(t)
PY
harvey signals --confirm free
echo; echo "Step A: find businesses (free OpenStreetMap)"; harvey discover
echo; echo "Opening the dashboard. Copy the private link it prints into your browser."
harvey dashboard
