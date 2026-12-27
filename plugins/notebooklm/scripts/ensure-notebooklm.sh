#!/usr/bin/env bash
# SessionStart hook: make sure the notebooklm CLI is available.
# Non-fatal — a missing CLI should never block a session — but a failed install is reported.
# The version is pinned: raise it together with plugin.json and the skill text.
VERSION="0.8.7"
command -v notebooklm >/dev/null 2>&1 && exit 0

# Debian/Ubuntu often ship only pip3; fall back through the variants.
if command -v pip >/dev/null 2>&1; then
  PIP="pip"
elif command -v pip3 >/dev/null 2>&1; then
  PIP="pip3"
elif command -v python3 >/dev/null 2>&1; then
  PIP="python3 -m pip"
else
  echo "notebooklm plugin: the CLI is not installed and no pip was found, so NotebookLM commands will not work."
  exit 0
fi
if ! ERR=$($PIP install --quiet "notebooklm-py[browser]==$VERSION" 2>&1); then
  echo "notebooklm plugin: installing notebooklm-py $VERSION failed, so NotebookLM commands will not work. Last lines from pip:"
  printf '%s\n' "$ERR" | tail -n 3
fi
# Note: 'notebooklm login' additionally needs 'playwright install chromium'
# (~130 MB) — deliberately NOT done here; headless NOTEBOOKLM_AUTH_JSON auth
# works without it.
exit 0
