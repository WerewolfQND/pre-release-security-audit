# Changelog

## Unreleased

### Added
- `tests/`, with three test projects and answer keys in `tests/expected/`:
  - `vulnerable-arcade`: browser game with a Node.js API and an AI coach, about 25 planted problems;
  - `offline-space-shooter`: offline Unity game for game-engine checks and context-based severity;
  - `clean-notes-api`: carefully written FastAPI service for false-positive checks and a green verdict.
- Setup scripts (`setup-test-repo.ps1`, `setup-test-repo.sh`) that build a standalone copy of any test project with its own git history.
- A scorecard for comparing skill versions.

### Changed
- Agent-neutral wording in `SKILL.md` and the report template ("the agent" instead of "Claude").
- README: "Works with" section listing tested and untested agents, plus the skills CLI command for other agents.

## 1.1.0 · 2026-12-06

### Changed
- **Report first by default.** Claude audits, reports and asks which actions to take. Nothing in the project changes until you choose. Automatic fixing happens only when you ask for it in the request.
- **New report format** (`references/report-template.md`):
  - the first screen shows the verdict, a severity summary, a numbered action list and the next-step question;
  - one fixed severity scale (🔴 Critical, 🟠 High, 🟡 Medium, 🔵 Low, ⚪ Info) with definitions;
  - no combined labels;
  - IDs that follow severity.
- **Severity follows real exposure.** The audit first states the project's context (offline game, public web app, …) and rates findings against it, with a "Not applicable" section instead of noise.
- **Targeted research.** The current-guidance step uses about 3 to 8 focused searches for the actual stack and versions.
- **Report language** follows the language of the request, or the one the user asks for.

### Added
- Depth modes: quick, standard (default) and deep.
- Read-only audit: no running the project, tests or package installs during the audit.
- Stack-specific checklists loaded only when relevant:
  - web frontend;
  - backend and API;
  - AI/LLM apps (prompt injection, agent tools, MCP);
  - game engines (Unity, Unreal, Godot);
  - mobile.
- Use of already installed scanners (gitleaks, osv-scanner, npm audit, pip-audit, semgrep).
- Secret handling: masked in reports, with "revoke and replace" as the required action.
- Every action says who can do it (Claude or you) and its effort.
- Plain-language sentence for every finding, confidence marks, a list of dismissed findings.
- "Changes since last audit" when a previous report is available.
- A safer fix phase: backup or commit first, only the chosen actions, re-check and a short follow-up.
- `examples/sample-report.md`.

## 1.0.0 · 2026-12-05

- First public release.
