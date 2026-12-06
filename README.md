# Pre-release Security Audit — an Agent Skill

An on-demand skill that makes your AI agent run a **full security audit of a whole project before release**, give you a clear, prioritized action list, and fix only what you choose.

It never runs by itself. Nothing happens and no tokens are spent until you explicitly ask for it, which makes it a lightweight alternative to always-on security hooks during development.

## What it does

1. **Understands the context first.** Is it an offline single-player game, a public web app, a mobile app with accounts? Every finding is rated against that real exposure, so you get signal instead of noise.
2. **Refreshes current guidance.** A few focused searches for the newest OWASP Top 10 lists, recent security advisories for your engine, runtime and framework versions, and known CVEs for your exact dependencies. Newer guidance overrides the built-in checklist, and the report says so.
3. **Audits read-only.** It inventories the project, skips generated and vendor folders, and checks git history for leaked secrets and forgotten files. It never runs your code or installs packages during the audit.
4. **Gets an independent review.** A separate subagent that did not write the code audits the project against the core checklist plus the checklists for your stack.
5. **Verifies every finding**, drops false positives and rates each finding on one clear scale: 🔴 Critical · 🟠 High · 🟡 Medium · 🔵 Low · ⚪ Info.
6. **Reports, then asks.** The first screen of the report shows the verdict, a numbered action list (required, recommended, optional) with effort and who can do each action, and the question *"Which actions should I do now?"*
7. **Fixes only what you pick**, after a commit or backup, then re-checks the changed areas and sends a short follow-up.

See an [example report](examples/sample-report.md).

### Depth modes

| Mode | What it covers | When to use |
|---|---|---|
| **quick** | Secrets, dependencies, the most dangerous patterns; one pass | Small changes, frequent checks |
| **standard** (default) | Full checklist with an independent subagent | Before a normal release |
| **deep** | Every source file, all git branches, second verification pass | Payments, accounts, personal data, first public launch |

### Checklists

- **Core (every project):**
  - injection;
  - secrets;
  - authentication and access control;
  - personal data;
  - cryptography (no home-made crypto, hybrid post-quantum TLS where supported, crypto agility);
  - dependencies and supply chain;
  - network;
  - release-build hygiene.
- **Stack-specific, loaded only when relevant:**
  - web frontend and browser games;
  - backend and APIs;
  - AI/LLM apps (prompt injection, agent tools, MCP);
  - game engines (Unity, Unreal, Godot);
  - mobile (iOS, Android).

## Works with

The skill uses the open `SKILL.md` format, so any agent that supports Agent Skills can load it.

| Agent | Status |
|---|---|
| Claude (claude.ai, desktop, mobile) | ✅ Built and tested |
| Claude Code | ✅ Built and tested |
| Other agents with `SKILL.md` support (for example Codex, Gemini CLI, Cursor, GitHub Copilot) | ⚪ Not tested yet |

To install for other agents, use the skills CLI:

```bash
npx skills add WerewolfQND/pre-release-security-audit --agent '*'
```

Agents differ in what they support. Without subagents the audit runs as a separate clean pass instead of an independent review. Without web search it uses the built-in checklists and says so in the report. Some agents read only `SKILL.md` and skip the `references/` files, so their reports may be less structured.

If you test it with another agent, please open an issue with your results. The [test kit](tests/README.md) and its scorecard make that easy.

## Installation

Download **`pre-release-security-audit.zip`** from the [latest release](https://github.com/WerewolfQND/pre-release-security-audit/releases/latest). It contains the skill folder with `SKILL.md` inside.

### Claude apps (claude.ai, desktop, mobile)

Upload `pre-release-security-audit.zip` as it is in the skills section of Claude's settings. Skill support depends on your plan and, for team plans, your organization's settings.

### Claude Code

Unzip the archive into your skills directory:

```bash
# for all your projects
unzip pre-release-security-audit.zip -d ~/.claude/skills/

# or only for one project
unzip pre-release-security-audit.zip -d <your-project>/.claude/skills/
```

On Windows, extract it to `%USERPROFILE%\.claude\skills\` instead. Start a new session and the skill is available.

### Any agent (skills CLI)

```bash
# current project
npx skills add WerewolfQND/pre-release-security-audit

# all your projects
npx skills add WerewolfQND/pre-release-security-audit -g
```

### From source

You can also clone this repository and copy the `pre-release-security-audit` folder into the skills directory yourself.

### Updating

Download the newer release and replace the old skill: upload the new ZIP in Claude's settings, or overwrite the folder in your skills directory.

## Usage

When your project is ready for release, ask your agent in any language, for example:

> Run a pre-release security audit of this project.

> Do a quick security check before we ship.

> Run a deep security audit and fix all critical issues.

By default the agent reports first and asks which actions to take. It fixes things in the same run only when you ask for it, as in the last example. The report is written in the language of your request, or in the language you ask for.

### Works best with

- **Web search**, for the up-to-date guidance step. Without it, the audit falls back to the built-in checklist and says so in the report.
- **Subagents** (Claude Code and Claude apps that support them), for the independent audit. Without them, the agent does a separate clean pass and notes that it was not independent.
- **Access to the whole project** and, ideally, the ability to run it or its tests after fixes.
- **Security scanners you already have** (gitleaks, osv-scanner, npm audit, pip-audit, semgrep). The agent uses them if they are installed and never installs anything without asking.

## Testing the skill

`tests/` contains three small test projects with answer keys and a scorecard:
- **`vulnerable-arcade`**: a browser game with a leaderboard and an AI coach, with about 25 planted problems;
- **`offline-space-shooter`**: an offline Unity game, which checks that severity follows context;
- **`clean-notes-api`**: a carefully written Python API, which checks that the audit does not invent problems.

See [tests/README.md](tests/README.md).

## Repository layout

```
pre-release-security-audit/
├── SKILL.md                    # the workflow
└── references/
    ├── report-template.md      # report format, verdict and action rules
    ├── web-frontend.md
    ├── backend-api.md
    ├── ai-llm-apps.md
    ├── game-engines.md
    └── mobile.md
examples/sample-report.md       # what a report looks like
tests/                          # test projects, answer keys (tests/expected/), setup scripts
CHANGELOG.md
```

## Disclaimer

This skill is a best-effort assistant, **not a guarantee of security** and not a replacement for a professional security review, penetration testing, or dedicated scanning tools. AI reviewers can miss vulnerabilities and report false positives. For anything that handles payments, user accounts, or other people's personal data, get a human security review before release.

Provided "as is", without warranty of any kind. See [LICENSE](LICENSE).

## Contributing

Issues and pull requests are welcome, especially:
- checklist items for stacks not covered yet;
- examples of false positives or missed issues;
- improvements to the report format.

## License

[MIT](LICENSE)
