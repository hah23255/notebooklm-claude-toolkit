#!/usr/bin/env bash
# SessionStart hook: make sure the notebooklm CLI is available.
# Quiet and non-fatal — a missing CLI should never block a session.
command -v notebooklm >/dev/null 2>&1 && exit 0

# Debian/Ubuntu often ship only pip3; fall back through the variants.
if command -v pip >/dev/null 2>&1; then
  PIP="pip"
elif command -v pip3 >/dev/null 2>&1; then
  PIP="pip3"
elif command -v python3 >/dev/null 2>&1; then
  PIP="python3 -m pip"
else
  exit 0
fi
$PIP install --quiet "notebooklm-py[browser]" >/dev/null 2>&1 || true
# Note: 'notebooklm login' additionally needs 'playwright install chromium'
# (~130 MB) — deliberately NOT done here; headless NOTEBOOKLM_AUTH_JSON auth
# works without it.
exit 0
