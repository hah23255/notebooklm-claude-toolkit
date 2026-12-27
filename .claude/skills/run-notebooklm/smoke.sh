#!/usr/bin/env bash
# Smoke test / driver for the NotebookLM CLI integration.
# Exit codes: 0 = ready (installed + authenticated)
#             2 = installed but NOT authenticated (run 'notebooklm login'
#                 or set NOTEBOOKLM_AUTH_JSON)
#             3 = CLI broken or not installed
#             1 = unexpected script error (set -u abort etc.)
set -u

say() { printf '%s\n' "$*"; }

# 1. CLI installed and importable?
if ! command -v notebooklm >/dev/null 2>&1; then
  say "FAIL: 'notebooklm' CLI not on PATH. Install with:"
  say "  pip install 'notebooklm-py[browser]==0.8.7'"
  exit 3
fi
VERSION=$(notebooklm --version 2>&1) || { say "FAIL: notebooklm --version errored: $VERSION"; exit 3; }
say "OK: $VERSION"

# 2. Help surface sane (catches broken entry points / partial installs)?
HELP=$(notebooklm --help 2>&1) || { say "FAIL: 'notebooklm --help' errored"; exit 3; }
if ! printf '%s' "$HELP" | grep -qi "usage"; then
  say "FAIL: 'notebooklm --help' produced no usage text"
  exit 3
fi
# Informational only: section heading may be renamed by upstream releases.
printf '%s' "$HELP" | grep -q "Artifact Actions" \
  && say "OK: CLI command surface present (notebooks, sources, artifacts)" \
  || say "WARN: 'Artifact Actions' heading not found in --help (upstream may have renamed it)"

# 3. Auth state. Env-var fast path takes precedence over the profile file.
if [ -n "${NOTEBOOKLM_AUTH_JSON:-}" ]; then
  say "INFO: NOTEBOOKLM_AUTH_JSON is set (headless env-var auth fast path)"
fi
# Gate on doctor's exit code (1 = unauthenticated), not on grepping its
# rich-rendered table: narrow COLUMNS wraps cell text and breaks greps.
DOCTOR=$(notebooklm doctor 2>&1)
DOCTOR_EXIT=$?
say "$DOCTOR"
if [ "$DOCTOR_EXIT" -ne 0 ]; then
  say ""
  say "NOT AUTHENTICATED (doctor exit $DOCTOR_EXIT). Options:"
  say "  - Interactive machine:  playwright install chromium   (one-time)"
  say "                          notebooklm login"
  say "  - Headless/CI:          export NOTEBOOKLM_AUTH_JSON=\"\$(cat storage_state.json)\""
  say "    (generate storage_state.json with 'notebooklm login' on a machine with a browser)"
  exit 2
fi

# 4. Authenticated — prove a real round-trip to NotebookLM (bounded).
say ""
say "Authenticated. Listing notebooks as a live round-trip check..."
if timeout 60 notebooklm list 2>&1; then
  say "READY: NotebookLM CLI is fully operational."
  exit 0
else
  say "FAIL: authenticated but 'notebooklm list' errored or timed out (expired cookies?"
  say "      run 'notebooklm auth refresh' — needs 'playwright install chromium' once)"
  exit 2
fi
