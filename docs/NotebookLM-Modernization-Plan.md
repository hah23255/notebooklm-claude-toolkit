# NotebookLM Ecosystem — PR/Issue Analysis, Tech-Debt Evaluation & Modernization Plan

*Prepared 2026-06-10 · Sources: live GitHub PRs, issues, releases, and changelogs for all five upstream repos, plus static analysis of the uploaded source trees · Companion to: NotebookLM-Integrations-Evaluation.md*

---

## 1. Executive Summary

PR and issue data confirms — and sharpens — the earlier evaluation. The five projects split into two architectural camps, and the camp determines their fate:

| Camp | Projects | How they talk to NotebookLM | Observed outcome |
|---|---|---|---|
| **Internal RPC clients** | notebooklm-py · notebooklm-mcp-cli | Reverse-engineered batchexecute RPC + cookie auth | High velocity, issues burned down to ~zero, automated breakage detection |
| **Browser/DOM scrapers** | PleasePrompto notebooklm-mcp · notebooklm-skill | Patchright drives the web UI via CSS selectors | Breaking every Google UI redesign; maintainers stalled/absent; community fixes pile up unmerged |

**Headline findings:**

1. **notebooklm-py is about to absorb the MCP niche.** Its PR **#1484** (4/5 tasks complete) adds an official transport-neutral MCP server — 25 tools, stdio + HTTP, `.mcpb` Claude Desktop bundle, ~1,000 unit tests. When it merges, one vendor covers skill + CLI + MCP, eliminating the main reason to run jacob-bd's tool alongside it.
2. **v0.8.0 of notebooklm-py is an imminent breaking release** (fail-loud error contract, typed not-found sentinels, deprecation removals — ADR-0019). It is previewable today via `NOTEBOOKLM_FUTURE_ERRORS=1`.
3. **jacob-bd/notebooklm-mcp-cli is healthy but fire-fighting.** 0 open issues/PRs, releases near-daily — but ~50–60% of all historical bugs are auth, and an SSRF vulnerability shipped in v0.7.2 and had to be reverted within 24h (v0.7.3). Capable, fast, less disciplined.
4. **Both PleasePrompto projects should be removed from consideration.** The skill has had **zero owner commits in 6.5 months** with 12 unreviewed PRs (1 merge in its lifetime); the MCP server is 6 weeks silent with 6 unmerged community fixes for selector breakage that is happening *right now* (audio download, add_source, answer extraction all currently broken).
5. **awesome-notebookLM-prompts** is alive but narrow: slides-only, single curator, no coverage of infographics/audio/mind-maps. Useful as a style library, nothing more.

---

## 2. Repo Health Snapshot (live data, 2026-06-10)

| Repo | Stars | Open issues | Open PRs | Last push | Latest release | Verdict |
|---|---|---|---|---|---|---|
| teng-lin/notebooklm-py | 16,200 | **1** (maintainer's own P3) | 2 | **today** | v0.7.1 (Jun 7) | 🟢 Exceptional |
| jacob-bd/notebooklm-mcp-cli | 4,800 | **0** | **0** | Jun 9 | v0.7.3 (Jun 9) | 🟢 Very active |
| PleasePrompto/notebooklm-mcp | 2,700 | 7 | 6 (all community, unmerged) | May 1 | v2.0.0 (May 1) | 🟡 Stalled |
| PleasePrompto/notebooklm-skill | 7,000 | 7 | 12 (unmerged) | **Nov 21, 2025** | v1.3.0 (Nov 2025) | 🔴 Abandoned |
| serenakeyitan/awesome-notebookLM-prompts | 3,700 | 1 (noise) | 1 (docs) | May 13 | n/a | 🟡 Niche, single-author |

> Star count is a lagging indicator: the *abandoned* skill has 7k stars; the best-engineered project's data is in its issue tracker, not its badge.

---

## 3. What the PRs and Issues Reveal — Per Project

### 3.1 teng-lin/notebooklm-py

- **Issue hygiene:** 1,500+ lifetime issue numbers, essentially all closed. The single open issue (#1537) is the maintainer's own P3 follow-up.
- **June 7–10 sprint (15+ merged PRs):** security hardening (redaction registry #1530, download-redirect re-validation #1532), auth (L3 headless re-auth #1525, CDP credential source #1534, PSIDTS dedup #1526), data correctness (tz-aware timestamps #1528/#1531/#1536), observability (RPC drift counter #1498, doctor surfacing #1533).
- **In-flight:** official MCP server (#1484, near-complete); community MCP PR #1347 likely superseded.
- **Engineered resilience to Google changes:** a bot auto-files "RPC ID Mismatch Detected" issues (3 events since Jan 2026), `rpc-breakage` label, drift counters, lint gates on positional RPC decoding, VCR cassettes. Breakage is *detected and patched within days* rather than discovered by users.
- **Debt is tracked, not hidden:** ADR-numbered burndown issues (monkeypatch allowlist drain ADR-0007, services-boundary scanner ADR-0008, v0.8.0 error contract ADR-0019).
- **Residual weak spots:** historical asyncio loop-affinity bugs (#1225, #1169, #1000); the new L3 headless re-auth makes the persisted browser profile an account-equivalent credential — **local use only, never on a hosted server** (the project's own security note).

### 3.2 jacob-bd/notebooklm-mcp-cli

- **Zero open issues/PRs** — but via rapid-fire triage, not absence of bugs. 111 closed PRs, 626+ commits.
- **Auth is the perpetual fault line (~50–60% of bugs):** cookie split-brain between CLI and MCP server (#161/#217/#224), Chrome profile path changes (#222), Chrome 136 CDP localhost-only breaking WSL2 (#155), CSRF token (`SNlM0e`) removed from NotebookLM HTML (#105), Netscape cookie-parser edge cases.
- **Security debt is real:** SSRF + disk-leak shipped in v0.7.2's ChatGPT file bridge (#220), reverted in v0.7.3 within 24h; earlier TOCTOU credential-file race, path traversal fixes (#133), a 16-item security remediation PR (#136) closed unmerged.
- **Windows/WSL is a recurring battleground** (no_proxy httpx crash #221, PowerShell UTF-8 #172, WinError 10013 IPv6 #108) — relevant to your desktop, though fixes do land fast.
- **Quality signal:** reactive sprints (5 PRs by one contributor in one day) rather than systematic design; "[codex] Restore runtime contracts" (#152) suggests AI-assisted fixes with incomplete verification.

### 3.3 PleasePrompto/notebooklm-mcp (v2.0.0)

- **Currently broken in three places** due to Google UI changes since May 1: audio-download selector (#46), add_source dialog (#53/#55), follow-up questions blocked by citation tooltip overlay (#48). Plus an HTTP-transport concurrency bug (#56) and non-ASCII title failures (#59).
- **Six community fix PRs sit unmerged for 3–6 weeks**; no maintainer response on any open issue. The May 1 "triage" was a bulk-close event tied to the v2.0.0 rewrite, not ongoing maintenance.
- **Architectural flaw:** CSS/aria-label selectors scattered across `src/tools/` and `src/browser/` with no abstraction layer — every Google redesign is a multi-file breakage; `safeSleep` timers instead of DOM-condition waits. Zero test files in the source tree.

### 3.4 PleasePrompto/notebooklm-skill

- **Abandoned:** no owner commit since Nov 21, 2025; 12 open PRs, 7 open issues, **one PR merged in the repo's lifetime**.
- Known-broken core: stale-answer capture via `elements[-1]` polling (#25, community fix #42 unmerged); Windows crashes (GBK/UTF-8/pip-lock — 5 unmerged PRs); auth profile selection (#30); no auth TTL (#37).
- The README itself points users toward the (also-stalled) MCP server as the maintained sibling.

### 3.5 serenakeyitan/awesome-notebookLM-prompts

- Single curator, README-only repo, last touched May 13. Covers **slides styling only** — no infographic, audio, or mind-map prompts, no tracking of 2025–26 NotebookLM feature additions. Use as a static style library; expect no upstream evolution.

---

## 4. Tech-Debt Evaluation

Scored 1 (crippling) – 10 (clean). *Architecture* = inherent fragility of the integration approach; *Process* = how debt is managed.

| Debt dimension | notebooklm-py | mcp-cli | PP/notebooklm-mcp | PP/skill |
|---|---|---|---|---|
| Architecture (RPC vs DOM) | 7 — RPC drift, but instrumented | 6 — RPC + HTML-scraped CSRF | 3 — raw selectors, no abstraction | 3 — same, plus per-question browser |
| Auth robustness | 8 — 3-layer refresh, env-var path, Edge SSO | 6 — works, but #1 bug source | 4 — profile reuse, no TTL | 2 — broken profile selection |
| Test/CI discipline | 9 — 488 test files, 90% floor, 6 workflows | 7 — pytest + 4 workflows | 2 — lint only, no tests | 1 — none |
| Security posture | 9 — redaction registry, redirect allowlists, SECURITY.md | 5 — SSRF shipped/reverted; reactive | 4 — Patchright stealth gray zone | 3 — same + stale creds on disk |
| Maintenance liveness | 10 — daily, solo but AI-velocity | 9 — near-daily, multi-contributor | 4 — 6 wks silent, PRs queueing | 1 — 6.5 months dead |
| Platform debt (Windows) | 8 — CI on 3.10–3.14; cookies extra broken on 3.13+ | 6 — recurring WSL/Windows bugs, fixed fast | 5 — WSL2 supported, fragile | 2 — 5 unmerged Windows fixes |
| Dependency hygiene | 9 — documented upper-bound policy, uv.lock | 7 — sane caps | 5 — Node 18 floor (EOL), zod 3, MCP SDK ^1.0.0 unpinned drift | 4 — requirements.txt, no lock |
| **Weighted debt grade** | **A− (8.6)** | **B (6.6)** | **D+ (3.9)** | **F (2.3)** |

**Systemic debt all four tools share:** no contract with Google. Every project is one NotebookLM change away from breakage; the differentiator is detection-and-repair time — days (RPC camp, automated canaries) versus weeks-to-never (DOM camp, user-reported).

---

## 5. Technology & Capability Assessment

| Capability axis | State of the art (today) | Where it's heading |
|---|---|---|
| Feature coverage | notebooklm-py & mcp-cli at near-parity: all artifact types, research agents, sharing, batch | notebooklm-py adds slide revision, source labels; mcp-cli adds cinematic video, pipelines/tagging |
| Claude integration | Skill (notebooklm-py) vs 35 MCP tools (mcp-cli) | **Converging:** notebooklm-py PR #1484 ships 25 MCP tools + `.mcpb` bundle → single-vendor skill+MCP |
| Auth technology | Cookie storage_state + env-var headless path | notebooklm-py L1 token refresh → L2 RotateCookies → L3 headless re-auth (just shipped); keepalive next (#1537) |
| Breakage resilience | Manual fixes | Automated drift canaries + decode-error counters (notebooklm-py only) |
| Runtime | Python 3.10–3.14 (RPC camp) | DOM camp stuck: Node ≥18 (EOL Apr 2025) / unpinned Patchright |
| API stability | None stable | notebooklm-py v0.8.0 brings the first *formal* error contract (ADR-0019) — closest thing to a stable surface in this ecosystem |

---

## 6. Modernization Plan

Your current stack (this repo + desktop): **notebooklm-py 0.7.1** skill + Claude Code plugin, marketplace-distributed. The plan keeps one principle: **standardize on the RPC camp, single-vendor where possible, and ride notebooklm-py's release train.**

### Phase 0 — Now (this week)
1. **Stay on notebooklm-py v0.7.1** (current PyPI release; the repo plugin already pins behavior to it).
2. **Drop both PleasePrompto packages from the stack** — delete the uploaded zips from your toolkit folder; their function is fully covered, and both are unmaintained with live breakage.
3. **Keep awesome-notebookLM-prompts** as a static style library in `Desktop\notebookLM\prompts\` for slide/infographic generation prompts. Treat it as frozen content; no update channel needed.
4. **Defer installing jacob-bd/notebooklm-mcp-cli** unless you need MCP tool-calling *immediately* — the official notebooklm-py MCP server (PR #1484) is weeks away and removes the need for a second vendor. If you do install it now, pin `==0.7.3` (first post-SSRF version) and plan to retire it in Phase 2.

### Phase 1 — Prepare for v0.8.0 (breaking release, imminent)
1. **Opt into the future error contract early:** run with `NOTEBOOKLM_FUTURE_ERRORS=1` in test sessions to surface any of our automation that relies on old lenient error returns.
2. **Watch the release:** subscribe to teng-lin/notebooklm-py releases. v0.8.0 changes error/return contracts (fail-loud, typed sentinels) and removes deprecations.
3. On release: `pip install -U "notebooklm-py[browser]"`, re-run `notebooklm skill install --scope project --force` to refresh the vendored SKILL.md, bump `notebooklm-plugin/.claude-plugin/plugin.json` version, re-test with the repo's `smoke.sh`, push.

### Phase 2 — Consolidate on the official MCP server (when PR #1484 merges)
1. Add the `notebooklm-mcp` console script (uvx-compatible) or `.mcpb` desktop bundle to Claude Desktop on your Windows machine — 25 tools across notebooks/sources/chat/notes/artifacts/research.
2. Extend `notebooklm-plugin/` with an `.mcp.json` entry referencing the official server, so the plugin delivers skill + MCP in one install. Re-publish via the repo marketplace.
3. Retire jacob-bd mcp-cli if installed in Phase 0 (uninstall; its unique extras — cross-notebook query, pipelines, tagging — are the only reasons to keep it).

### Phase 3 — Harden auth for unattended use
1. **Desktop:** `notebooklm login --browser msedge` (corporate SSO on the TSL machine); schedule `notebooklm auth refresh` weekly (Task Scheduler) to keep cookies warm.
2. **Headless/Cowork sessions:** keep using `NOTEBOOKLM_AUTH_JSON`. When on ≥0.8.0, optionally enable L3 re-auth (`refresh_auth(allow_headless=True)`) — **only on the local desktop, never in hosted/remote environments** (the persisted profile is an account-equivalent credential).
3. Treat `storage_state.json` / the browser profile as secrets: exclude from OneDrive sync (`Desktop\notebookLM` is OneDrive-synced — keep credentials in `%USERPROFILE%\.notebooklm\`, which the tool does by default; don't copy them into the synced folder).

### Phase 4 — Ongoing hygiene (quarterly)
1. Re-run the repo smoke test after every NotebookLM UI/feature announcement and every notebooklm-py minor release.
2. Watch the `rpc-breakage` label upstream — it's the early-warning channel for Google-side changes.
3. Pin versions in the plugin's SessionStart hook once v0.8.0 lands (`notebooklm-py==0.8.x`) to avoid surprise breaking upgrades mid-session; review the pin quarterly.
4. Rate-limit awareness: free tier ~50 queries/day; consider NotebookLM Plus if Phase 2 MCP usage becomes routine.

### Updated scores after live-data review

| Package | Static score (prior report) | Adjusted | Why |
|---|---|---|---|
| notebooklm-py | 92 | **95** | 16.2k stars, ~zero open issues, automated breakage detection, official MCP imminent |
| notebooklm-mcp-cli | 87 | **84** | SSRF incident + auth bug concentration; still excellent velocity |
| PP/notebooklm-mcp | 68 | **48** | Live selector breakage, 6 wks unmaintained, community fixes ignored |
| PP/notebooklm-skill | 52 | **25** | Abandoned 6.5 months; do not deploy |
| awesome-prompts | 45 | **45** | Unchanged — static reference content |

---

## 7. Risks & Mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Google changes RPC IDs / auth flow | High (3 events since Jan) | Outage hours–days | Ride notebooklm-py's canary+patch train; pin versions; smoke test before workflows |
| v0.8.0 breaking changes hit our automation | Medium | Script failures | Phase 1 early opt-in via `NOTEBOOKLM_FUTURE_ERRORS=1` |
| Credential leakage via OneDrive sync | Medium | Account compromise | Keep auth state out of synced folders (Phase 3.3) |
| ToS exposure (unofficial automation) | Low–medium | Account action | Personal-scale use, no mass automation, prefer Plus account |
| Single-maintainer bus factor (teng-lin) | Low | Slow decay | 16k-star community + clean MIT codebase = forkable; mcp-cli is the fallback vendor |
