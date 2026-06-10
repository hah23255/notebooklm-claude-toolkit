#!/usr/bin/env bash
# Sync the canonical skills into the plugin and check version consistency.
# Canonical sources (edit these, then run me):
#   .claude/skills/notebooklm/SKILL.md        (vendored: notebooklm skill install)
#   .claude/skills/run-notebooklm/{SKILL.md,smoke.sh}
# The plugin copy of run-notebooklm/SKILL.md intentionally differs in its
# "how to locate the driver" intro and is NOT overwritten; everything else is.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

mkdir -p plugins/notebooklm/skills/notebooklm plugins/notebooklm/skills/run-notebooklm
cp .claude/skills/notebooklm/SKILL.md plugins/notebooklm/skills/notebooklm/SKILL.md
cp .claude/skills/run-notebooklm/smoke.sh plugins/notebooklm/skills/run-notebooklm/smoke.sh
chmod +x plugins/notebooklm/skills/run-notebooklm/smoke.sh

# Version drift check: the vendored SKILL.md header and plugin.json must agree.
SKILL_V=$(grep -om1 'notebooklm-py v[0-9.]*' .claude/skills/notebooklm/SKILL.md | sed 's/.*v//')
PLUGIN_V=$(grep -o '"version": *"[0-9.]*"' plugins/notebooklm/.claude-plugin/plugin.json | grep -o '[0-9.]*')
if [ "$SKILL_V" != "$PLUGIN_V" ]; then
  echo "VERSION DRIFT: vendored skill is v$SKILL_V but plugins/notebooklm plugin.json says v$PLUGIN_V" >&2
  exit 1
fi
echo "Skills synced; versions consistent (v$SKILL_V)."
