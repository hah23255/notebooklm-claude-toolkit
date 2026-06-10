# NotebookLM Integrations — Evaluation & Impact Assessment

*Prepared 2026-06-10 · Scope: 5 packages (skills, plugins, MCP servers, prompt library) · Target environment: Windows desktop (corporate, OneDrive-synced), Claude Code / Claude Desktop*

---

## 1. Executive Summary

Five NotebookLM packages were unpacked, source-inspected, and assessed for functionality, integration surface, authentication fit, and maturity.

**Recommendation: a two-tool stack, plus one reference library.**

| Rank | Package | Score | Role |
|------|---------|-------|------|
| 🥇 1 | **teng-lin/notebooklm-py** (v0.8.0) | **92/100** | Primary engine — CLI + Claude skill, full feature coverage |
| 🥈 2 | **jacob-bd/notebooklm-mcp-cli** (v0.7.3) | **87/100** | Best MCP server (35 tools) if you want tool-call access from Claude Desktop |
| 🥉 3 | **PleasePrompto/notebooklm-mcp** (v2.0.0) | **68/100** | Lightweight Q&A-only MCP; good fallback, narrow scope |
| 4 | **notebooklm-skill** (master) | **52/100** | Simple Claude Code skill; superseded by #1 |
| 5 | **awesome-notebookLM-prompts** | **45/100**\* | Keep as a prompt library for slide/infographic styling (\*scored as reference material, not a tool) |

---

## 2. Package Profiles

### 2.1 teng-lin/notebooklm-py — Python library + CLI + Claude skill
- **Coverage:** the only package with *everything*: notebooks, all source types (URL, YouTube, PDF, Word, EPUB, audio, video, images, Drive), grounded chat with personas, web/Drive research agents, and generation + download of audio overviews (4 formats, 50+ languages), video (incl. Veo 3 styles), slide decks (PPTX export + slide revision), infographics (9 styles), quizzes/flashcards (JSON/MD/HTML export), mind maps (JSON), reports, data tables. Several exports are **not available in the NotebookLM web UI**.
- **Auth:** browser login (`notebooklm login`), **Microsoft Edge support for corporate SSO** (relevant for a TSL-managed machine), browser-cookie import, multi-account profiles, and headless `NOTEBOOKLM_AUTH_JSON`.
- **Maturity:** v0.8.0, ~90% test coverage floor, 6 CI workflows, security policy, stability policy, excellent docs. Active (commits this week).
- **Claude integration:** native SKILL.md (`notebooklm skill install`), agent autonomy rules, subagent patterns. No MCP server — Claude drives it via shell.
- **Risks:** unofficial API (can break when Google changes NotebookLM); Playwright adds ~170 MB; `[cookies]` extra fails on Python 3.13+; long artifact generation times are NotebookLM's, not the tool's.

### 2.2 jacob-bd/notebooklm-mcp-cli — Python CLI + MCP server
- **Coverage:** near-parity with notebooklm-py (all artifact types, research, sharing, downloads) **plus unique extras: cross-notebook query, pipelines, tagging, batch ops**.
- **Integration:** **35 MCP tools** + `nlm` CLI + one-command setup (`nlm setup add claude-code`), `.mcpb` one-click extension for Claude Desktop. Best-in-class MCP surface.
- **Auth:** browser login with cookie persistence (~2–4 weeks) and auto-refresh; supports Chrome/Edge/Brave/Arc via CDP.
- **Risks:** beta; self-described "vibe-coded" (AI-assisted by a non-developer) — working CI and tests mitigate but don't eliminate this; 35 always-loaded tools consume meaningful context (author recommends disabling when idle).

### 2.3 PleasePrompto/notebooklm-mcp — TypeScript MCP server
- **Coverage:** Q&A with citations, add URL/text sources, audio download, notebook library. **No video, slides, infographics, quizzes, mind maps, research.**
- **Strengths:** simplest install (`npx notebooklm-mcp@latest`), headless by default, persistent sessions, tool profiles (5/8/20 tools), explicit Windows + WSL2 support.
- **Risks:** narrow scope; Patchright stealth-automation dependency (licensing/ToS gray zone); no visible CI/tests.

### 2.4 notebooklm-skill (master) — Claude Code skill (Python + Patchright)
- **Coverage:** auth, notebook library, Q&A only. Fresh browser per question (slow), no artifact generation, no source upload automation, no tests, no version.
- **Verdict:** everything it does, notebooklm-py's skill does better. No reason to run both.

### 2.5 awesome-notebookLM-prompts — curated prompt collection
- **Coverage:** 20+ high-quality slide/infographic design prompts (newspaper, minimalist, manga, magazine, neon, watercolor…). No code, no integration.
- **Verdict:** not a competitor — a **complement**. Use its prompts as the `--prompt`/style input when generating slides and infographics with tool #1 or #2. Directly relevant to this repo's infographics workflow.

---

## 3. Scoring Matrix

Weights: Functionality 30 · Claude integration 20 · Auth & Windows fit 15 · Maturity/tests/docs 20 · Maintenance activity 15.

| Criterion (weight) | notebooklm-py | mcp-cli | notebooklm-mcp | skill-master | awesome-prompts |
|---|---|---|---|---|---|
| Functionality (30) | **29** | 28 | 14 | 8 | 6 |
| Claude integration (20) | 17 | **19** | 15 | 12 | 2 |
| Auth & Windows fit (15) | **14** | 13 | 12 | 8 | 15 |
| Maturity: tests/docs/CI (20) | **19** | 15 | 12 | 9 | 10 |
| Maintenance activity (15) | **13** | 12 | 15 | 15 | 12 |
| **Total (100)** | **92** | **87** | **68** | **52** | **45** |

---

## 4. Impact Assessment

| Benefit | Delivered by | Impact |
|---|---|---|
| Automate podcast/video/slide/infographic generation from sources | notebooklm-py, mcp-cli | **High** — replaces manual NotebookLM UI clicking; enables batch production for the LinkedIn pipeline |
| Exports unavailable in web UI (PPTX slides, quiz/flashcard JSON, mind-map JSON) | notebooklm-py | **High** — feeds the repo's SEMANTIC-GRAPH/mosaic workflow directly |
| Grounded, citation-backed Q&A from Claude | all three tools | **Medium-High** — zero-hallucination research answers |
| Conversational tool-calling from Claude Desktop | mcp-cli (35 tools) | **Medium** — convenience over CLI; costs context window |
| Corporate SSO login (Edge) | notebooklm-py | **High for TSL-managed device** |
| Consistent visual styles for slides/infographics | awesome-prompts | **Medium** — quality/brand consistency |
| **Risk (all tools):** unofficial APIs, may break on Google changes; ToS gray zone; treat auth state as a credential; rate limits (~50 queries/day free tier) | — | Mitigate: pin versions, keep `auth refresh` scheduled, prefer a Plus account for volume |

---

## 5. Recommended Setup (Windows desktop)

```powershell
# 1. Primary engine + Claude skill
pip install "notebooklm-py[browser]"
playwright install chromium
notebooklm login                      # or: notebooklm login --browser msedge   (corporate SSO)
notebooklm skill install              # installs the /notebooklm skill for Claude Code
notebooklm doctor                     # verify: all checks pass

# 2. Optional: MCP server for Claude Desktop tool-calling
uv tool install notebooklm-mcp-cli
nlm login
nlm setup add claude-code             # or the .mcpb one-click extension for Claude Desktop

# 3. Keep awesome-notebookLM-prompts/ as your style library for slide/infographic prompts
```

Skip `notebooklm-mcp` (v2) and `notebooklm-skill` — both are strict subsets of the above.

**Version note:** the uploaded notebooklm-py is the unreleased v0.8.0 main branch; PyPI's latest release is v0.7.1. Install from PyPI (as above) per the project's own guidance — don't install from main.
