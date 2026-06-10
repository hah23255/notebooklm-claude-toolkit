# Claude Context: NotebookLM Claude Toolkit

NotebookLM automation for Claude Code: skills + plugin + optional MCP server,
distributed as a plugin marketplace.

## Conventions

- **Canonical skills live in `.claude/skills/`** — edit there, never in
  `plugins/*/skills/`. After editing, run
  `bash plugins/notebooklm/scripts/sync-skills.sh` (copies into the plugin and
  enforces version consistency with `plugin.json`).
- The plugin copy of `run-notebooklm/SKILL.md` intentionally differs only in
  how the driver is located (plugin base dir vs `git rev-parse`); the sync
  script does not overwrite it.
- `plugins/notebooklm-mcp` contains **config only** — the MCP server code stays
  upstream (`notebooklm-mcp-cli`, pinned in its `plugin.json`). Bump the pin
  deliberately; check upstream CHANGELOG for auth/security fixes first.
- Version policy: `plugins/notebooklm` version == vendored notebooklm-py skill
  version; `plugins/notebooklm-mcp` version == pinned notebooklm-mcp-cli version.

## Verify

`/run-notebooklm` or `bash .claude/skills/run-notebooklm/smoke.sh`
(exit 0 ready · 2 unauthenticated · 3 broken · 1 unexpected).

Local end-to-end plugin test:

```bash
claude plugin marketplace add "$(pwd)"
claude plugin install notebooklm@notebooklm-toolkit --scope user
claude plugin list   # expect: Status √ enabled
```

## Upgrade playbook

See README "Maintenance" and `docs/NotebookLM-Modernization-Plan.md`
(phased plan: v0.8.0 breaking release, official MCP migration, auth hardening).
