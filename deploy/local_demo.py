"""Try Harvey with the agency preset on YOUR OWN computer (Windows, Mac or Linux).

Run from the harvey folder, after `pip install -e .`:
    python deploy/local_demo.py
It asks a few questions, writes harvey.local.yaml, turns on the free signals,
finds businesses (free OpenStreetMap) and opens the dashboard.
Nothing is sent. Emails Harvey writes wait in the Outbox for your approval.
"""
import re
import subprocess
import sys
from pathlib import Path

import yaml

root = Path(__file__).resolve().parent.parent
target = root / "harvey.local.yaml"
if target.exists():
    sys.exit("harvey.local.yaml already exists. Delete that file to start over.")

def ask(q, default=""):
    a = input(f"{q} ").strip()
    return a or default

def ask_timezone():
    import pytz
    while True:
        tz = ask("Time zone, full name (e.g. Asia/Kolkata):", "Asia/Kolkata")
        if tz in pytz.all_timezones_set:
            return tz
        print("  Not a valid name. It looks like Continent/City, for example Asia/Kolkata or America/Denver.")

v = {
    "AGENCY_NAME": ask("Demo agency name (any name is fine):", "Demo Agency"),
    "TARGET_INDUSTRY_1": ask("Who should it find? Industry 1 (e.g. dentists):", "dentists"),
    "TARGET_INDUSTRY_2": ask("Industry 2 (e.g. roofers):", "roofers"),
    "TARGET_CITY_1": ask("City (e.g. Denver, CO):", "Denver, CO"),
    "TIMEZONE": ask_timezone(),
    "SENDER_NAME": "Demo Sender", "SENDER_ROLE": "Founder", "SENDER_EMAIL": "demo@example.com",
    "AGENCY_DESCRIPTION": "We help local businesses get more customers online.",
    "BENEFIT_1": "More enquiries", "BENEFIT_2": "A faster website", "BENEFIT_3": "Better local search",
    "PRIMARY_OFFER": "Website and local SEO", "ENTRY_OFFER": "free 10-minute website review",
    "BOOKING_URL": "https://example.com/book",
}
text = (root / "presets/agency/harvey.preset.yaml").read_text(encoding="utf-8")
text = re.sub(r"\{\{(\w+)\}\}", lambda m: v.get(m.group(1), "").replace('"', "'"), text)
yaml.safe_load(text)  # refuse to write a broken file
target.write_text(text, encoding="utf-8")

def harvey(*args):
    print("\n>>> harvey", *args)
    return subprocess.run([sys.executable, "-m", "harvey", *args], cwd=root).returncode

if harvey("signals", "--confirm", "free") != 0:
    sys.exit("Stopped: signals step failed. Send the red text above to Claude.")
if harvey("discover") != 0:
    sys.exit("Stopped: discovery failed. Send the red text above to Claude.")
print("\nOpening the dashboard. Copy the private link it prints into your browser.")
harvey("dashboard")
